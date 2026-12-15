import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath
import ThreeNodes
import ThreeObjects
import ThreeTextures

private func clusteredCeil(_ value: CGFloat) -> CGFloat { ceil(value) }
private func clusteredCos(_ value: CGFloat) -> CGFloat { cos(value) }
private func clusteredSin(_ value: CGFloat) -> CGFloat { sin(value) }
private func clusteredPow(_ base: CGFloat, _ exponent: CGFloat) -> CGFloat { pow(base, exponent) }

/// Forward+ clustered lighting node for point and spot lights.
///
/// The view frustum is split into screen tiles and exponential depth slices. Each
/// cluster stores the point and spot lights that intersect its view-space bounds.
///
/// ```js
/// const lights = clusteredLights( 1024, 32, 24, 64 );
/// ```
///
/// ```swift
/// let lights = ClusteredLightsNode()
/// lights.setLights([pointLight, spotLight])
/// lights.setSize(width: 1280, height: 720)
/// ```
@MainActor
public final class ClusteredLightsNode: Node {
    /// The Three.js node type name.
    public static let type = "ClusteredLightsNode"

    private static let positionRow = 0
    private static let colorRow = 1
    private static let spotRow = 2
    private static let boundsRow = 3
    private static let rowCount = 4

    /// Whether this object is a clustered lights node.
    public var isClusteredLightsNode: Bool { true }
    /// Maximum number of clustered point and spot lights.
    public var maxLights: Int
    /// Screen tile size in pixels.
    public var tileSize: Int
    /// Number of exponential depth slices.
    public var zSlices: Int
    /// Per-cluster light list capacity.
    public var maxLightsPerCluster: Int

    /// The shaded surface normal node.
    public var surfaceNormal: Node
    /// The shaded surface position node.
    public var surfacePosition: Node
    /// The camera used for view-space light data.
    public var camera: Camera?
    /// The fitted grid dimensions.
    public private(set) var gridDimensions: Vector2 = Vector2()
    /// The fitted buffer size.
    public private(set) var bufferSize: Vector2 = Vector2()
    /// The number of clusters in the current grid.
    public private(set) var clusterCount: Int = 0
    /// The number of active clustered lights.
    public private(set) var lightCount: Int = 0
    /// The camera near plane used by the grid.
    public private(set) var cameraNear: CGFloat = 0.1
    /// The camera far plane used by the grid.
    public private(set) var cameraFar: CGFloat = 100
    /// Lights assigned to clustered shading.
    public private(set) var clusteredLights: [Light] = []
    /// Lights that stay on the default per-light path.
    public private(set) var materialLights: [Light] = []
    /// The light data texture with four rows per light.
    public private(set) var lightsTexture: DataTexture
    /// The per-slice light range texture.
    public private(set) var zSliceRangesTexture: DataTexture
    /// The per-cluster light index texture.
    public private(set) var clusterLightIndexTexture: DataTexture

    private var lightsData: [CGFloat]
    private var zSliceRangesData: [CGFloat]
    private var clusterLightIndexData: [CGFloat]
    private var gridDimensionsUniform: UniformNode
    private var clusterStorageSizeUniform: UniformNode
    private var cameraNearUniform: UniformNode
    private var cameraFarUniform: UniformNode
    private var cameraViewMatrixUniform: UniformNode

    /// Creates a clustered lights node.
    ///
    /// - Parameters:
    ///   - maxLights: Maximum number of point and spot lights.
    ///   - tileSize: Screen tile size in pixels.
    ///   - zSlices: Number of exponential depth slices.
    ///   - maxLightsPerCluster: Per-cluster light list capacity.
    ///   - surfaceNormal: The shaded normal. Defaults to the view-space normal.
    ///   - surfacePosition: The shaded position. Defaults to the view-space position.
    public init(
        maxLights: Int = 1024,
        tileSize: Int = 32,
        zSlices: Int = 24,
        maxLightsPerCluster: Int = 64,
        surfaceNormal: Node? = nil,
        surfacePosition: Node? = nil,
    ) {
        let resolvedMaxLights = Swift.max(1, maxLights)
        let resolvedTileSize = Swift.max(1, tileSize)
        let resolvedZSlices = Swift.max(1, zSlices)
        let resolvedClusterCapacity = Swift.max(1, maxLightsPerCluster)
        self.maxLights = resolvedMaxLights
        self.tileSize = resolvedTileSize
        self.zSlices = resolvedZSlices
        self.maxLightsPerCluster = resolvedClusterCapacity
        self.surfaceNormal = surfaceNormal ?? normalView()
        self.surfacePosition = surfacePosition ?? positionView()
        let group = renderGroup()
        gridDimensionsUniform = UniformNode(Vector2(), nodeType: "vec2", group: group)
            .setName("clusteredGridDimensions")
        clusterStorageSizeUniform = UniformNode(
            Vector2(CGFloat(resolvedClusterCapacity), 1),
            nodeType: "vec2",
            group: group,
        ).setName("clusteredStorageSize")
        cameraNearUniform = UniformNode(CGFloat(0.1), nodeType: "float", group: group)
            .setName("clusteredCameraNear")
        cameraFarUniform = UniformNode(CGFloat(100), nodeType: "float", group: group)
            .setName("clusteredCameraFar")
        cameraViewMatrixUniform = UniformNode(Matrix4(), nodeType: "mat4", group: group)
            .setName("clusteredCameraViewMatrix")
        let initialLightsData = [CGFloat](repeating: 0, count: resolvedMaxLights * 4 * Self.rowCount)
        let initialZSliceRanges = [CGFloat](repeating: 0, count: resolvedZSlices * 4)
        let initialClusterIndexes = [CGFloat](repeating: 0, count: resolvedClusterCapacity * 4)
        lightsData = initialLightsData
        zSliceRangesData = initialZSliceRanges
        clusterLightIndexData = initialClusterIndexes
        lightsTexture = Self.makeTexture(
            initialLightsData,
            width: resolvedMaxLights,
            height: Self.rowCount,
            name: "clusteredLightsData",
        )
        zSliceRangesTexture = Self.makeTexture(
            initialZSliceRanges,
            width: resolvedZSlices,
            height: 1,
            name: "clusteredZSliceRanges",
        )
        clusterLightIndexTexture = Self.makeTexture(
            initialClusterIndexes,
            width: resolvedClusterCapacity,
            height: 1,
            name: "clusteredLightIndexes",
        )
        super.init("vec3")
        updateType = .render
        updateBeforeType = .render
    }

    private static func makeTexture(
        _ data: [CGFloat],
        width: Int,
        height: Int,
        name: String,
    ) -> DataTexture {
        let texture = DataTexture(
            TypedArray(data, kind: .float32),
            width,
            height,
            RGBAFormat,
            FloatType,
        )
        texture.name = name
        texture.minFilter = NearestFilter
        texture.magFilter = NearestFilter
        texture.needsUpdate = true
        return texture
    }

    private func writeTexture(
        _ texture: DataTexture,
        data: [CGFloat],
        width: Int,
        height: Int,
    ) {
        texture.image = .typedArray(
            TypedArray(data, kind: .float32),
            width: width,
            height: height,
            depth: 0,
        )
        texture.needsUpdate = true
    }

    /// Configures the node with scene lights.
    ///
    /// Point and spot lights without shadows or projected maps are clustered. All
    /// other lights stay on the default per-light path.
    ///
    /// ```js
    /// clustered.setLights( lights );
    /// ```
    ///
    /// ```swift
    /// clustered.setLights([pointLight, spotLight])
    /// ```
    @discardableResult
    public func setLights(_ lights: [Light]) -> Self {
        materialLights.removeAll()
        clusteredLights.removeAll()
        for light in lights {
            if isClusteredLight(light) {
                clusteredLights.append(light)
            } else {
                materialLights.append(light)
            }
        }
        return self
    }

    private func isClusteredLight(_ light: Light) -> Bool {
        if light.castShadow { return false }
        if let spot = light as? SpotLight {
            return spot.map == nil
        }
        return light is PointLight
    }

    /// Returns the lights that are not clustered.
    ///
    /// ```js
    /// const builtin = clustered.getBuiltinLights();
    /// ```
    ///
    /// ```swift
    /// let builtin = clustered.getBuiltinLights()
    /// ```
    public func getBuiltinLights() -> [Light] {
        materialLights
    }

    /// Sets the cluster grid size from a framebuffer size.
    ///
    /// ```js
    /// clustered.setSize( 1280, 720 );
    /// ```
    ///
    /// ```swift
    /// clustered.setSize(width: 1280, height: 720)
    /// ```
    @discardableResult
    public func setSize(width: CGFloat, height: CGFloat) -> Self {
        let fitWidth = Int(clusteredCeil(Swift.max(width, 1) / CGFloat(tileSize))) * tileSize
        let fitHeight = Int(clusteredCeil(Swift.max(height, 1) / CGFloat(tileSize))) * tileSize
        let nx = Swift.max(1, fitWidth / tileSize)
        let ny = Swift.max(1, fitHeight / tileSize)
        let count = nx * ny * zSlices
        let capacity = maxLightsPerCluster
        clusterCount = count
        bufferSize = Vector2(CGFloat(fitWidth), CGFloat(fitHeight))
        gridDimensions = Vector2(CGFloat(nx), CGFloat(ny))
        gridDimensionsUniform.setValue(gridDimensions)
        clusterStorageSizeUniform.setValue(Vector2(CGFloat(capacity), CGFloat(Swift.max(1, count))))
        clusterLightIndexData = [CGFloat](repeating: 0, count: Swift.max(1, count) * capacity * 4)
        writeTexture(
            clusterLightIndexTexture,
            data: clusterLightIndexData,
            width: capacity,
            height: Swift.max(1, count),
        )
        return self
    }

    /// Refits the grid to the last buffer size.
    ///
    /// ```js
    /// clustered.updateSize();
    /// ```
    ///
    /// ```swift
    /// clustered.updateSize()
    /// ```
    public func updateSize() {
        guard bufferSize.x > 0, bufferSize.y > 0 else { return }
        _ = setSize(width: bufferSize.x, height: bufferSize.y)
    }

    private func spotDirection(_ light: SpotLight) -> Vector3 {
        let lightPosition = light.getWorldPosition()
        let targetPosition = light.target.getWorldPosition()
        var direction = lightPosition.clone()
        direction.sub(targetPosition)
        if direction.lengthSq() < 0.00000001 {
            direction.set(0, 0, 1)
        }
        return direction.normalize()
    }

    private func boundingSphereCenter(_ light: Light) -> Vector3 {
        var center = light.getWorldPosition()
        guard let spot = light as? SpotLight, spot.distance > 0 else { return center }
        let angle = Swift.min(spot.angle, CGFloat.pi / 2)
        let offset =
            angle > CGFloat.pi / 4
            ? spot.distance * clusteredCos(angle)
            : spot.distance / (2 * clusteredCos(angle))
        let direction = spotDirection(spot)
        center.addScaledVector(direction, -offset)
        return center
    }

    private func boundingSphereRadius(_ light: Light) -> CGFloat {
        let distance: CGFloat
        let isSpot: Bool
        var angle: CGFloat = 0
        if let spot = light as? SpotLight {
            distance = spot.distance
            isSpot = true
            angle = Swift.min(spot.angle, CGFloat.pi / 2)
        } else if let point = light as? PointLight {
            distance = point.distance
            isSpot = false
        } else {
            return -1
        }
        if distance <= 0 { return -1 }
        if isSpot {
            return angle > CGFloat.pi / 4
                ? distance * clusteredSin(angle)
                : distance / (2 * clusteredCos(angle))
        }
        return distance
    }

    /// Updates light data, slice ranges and cluster assignments for a camera.
    ///
    /// ```js
    /// clustered.updateBefore( frame );
    /// ```
    ///
    /// ```swift
    /// clustered.updateLightsData(camera: camera)
    /// ```
    @discardableResult
    public func updateLightsData(
        camera: Camera? = nil,
        near: CGFloat? = nil,
        far: CGFloat? = nil,
    ) -> Self {
        if let camera {
            self.camera = camera
            camera.updateWorldMatrix(true, false)
        }
        let viewMatrix = camera?.matrixWorldInverse ?? Matrix4()
        var resolvedNear = near ?? cameraNear
        var resolvedFar = far ?? cameraFar
        if near == nil, let perspective = camera as? PerspectiveCamera {
            resolvedNear = perspective.near
        } else if near == nil, let orthographic = camera as? OrthographicCamera {
            resolvedNear = orthographic.near
        }
        if far == nil, let perspective = camera as? PerspectiveCamera {
            resolvedFar = perspective.far
        } else if far == nil, let orthographic = camera as? OrthographicCamera {
            resolvedFar = orthographic.far
        }
        resolvedNear = Swift.max(resolvedNear, 0.0001)
        if resolvedFar <= resolvedNear {
            resolvedFar = resolvedNear + 1
        }
        cameraNear = resolvedNear
        cameraFar = resolvedFar
        cameraNearUniform.setValue(resolvedNear)
        cameraFarUniform.setValue(resolvedFar)
        cameraViewMatrixUniform.setValue(viewMatrix)

        let count = Swift.min(clusteredLights.count, maxLights)
        lightCount = count
        let lineSize = maxLights * 4
        for index in lightsData.indices {
            lightsData[index] = 0
        }

        var viewZ = [CGFloat](repeating: 0, count: count)
        var order = Array(0..<count)
        var centers = [Vector3](repeating: Vector3(), count: count)
        var radii = [CGFloat](repeating: -1, count: count)
        for index in 0..<count {
            let light = clusteredLights[index]
            let center = boundingSphereCenter(light)
            centers[index] = center
            radii[index] = boundingSphereRadius(light)
            var viewCenter = center.clone()
            viewCenter.applyMatrix4(viewMatrix)
            viewZ[index] = viewCenter.z
        }
        order.sort { viewZ[$0] < viewZ[$1] }

        for position in 0..<count {
            let light = clusteredLights[order[position]]
            let offset = position * 4
            let worldPosition = light.getWorldPosition()
            var rowOffset = lineSize * Self.positionRow + offset
            lightsData[rowOffset] = worldPosition.x
            lightsData[rowOffset + 1] = worldPosition.y
            lightsData[rowOffset + 2] = worldPosition.z
            lightsData[rowOffset + 3] = lightDistance(for: light)

            rowOffset = lineSize * Self.colorRow + offset
            lightsData[rowOffset] = light.color.r * light.intensity
            lightsData[rowOffset + 1] = light.color.g * light.intensity
            lightsData[rowOffset + 2] = light.color.b * light.intensity
            lightsData[rowOffset + 3] = lightDecay(for: light)

            rowOffset = lineSize * Self.spotRow + offset
            if let spot = light as? SpotLight {
                let coneCos = clusteredCos(spot.angle)
                let penumbraCos = clusteredCos(spot.angle * (1 - spot.penumbra))
                let scale = 1 / Swift.max(penumbraCos - coneCos, 0.0001)
                let direction = spotDirection(spot)
                var scaled = direction.clone()
                scaled.multiplyScalar(scale)
                lightsData[rowOffset] = scaled.x
                lightsData[rowOffset + 1] = scaled.y
                lightsData[rowOffset + 2] = scaled.z
                lightsData[rowOffset + 3] = coneCos * scale
            } else {
                lightsData[rowOffset] = 0
                lightsData[rowOffset + 1] = 0
                lightsData[rowOffset + 2] = 0
                lightsData[rowOffset + 3] = -1
            }

            let center = centers[order[position]]
            rowOffset = lineSize * Self.boundsRow + offset
            lightsData[rowOffset] = center.x
            lightsData[rowOffset + 1] = center.y
            lightsData[rowOffset + 2] = center.z
            lightsData[rowOffset + 3] = radii[order[position]]
        }
        writeTexture(lightsTexture, data: lightsData, width: maxLights, height: Self.rowCount)

        for index in zSliceRangesData.indices {
            zSliceRangesData[index] = 0
        }
        let farOverNear = resolvedFar / resolvedNear
        for slice in 0..<zSlices {
            let sliceNear = -(resolvedNear * clusteredPow(farOverNear, CGFloat(slice) / CGFloat(zSlices)))
            let sliceFar = -(resolvedNear * clusteredPow(farOverNear, CGFloat(slice + 1) / CGFloat(zSlices)))
            var rangeStart = count
            var rangeEnd = 0
            for position in 0..<count {
                let vz = viewZ[order[position]]
                let radiusValue = lightsData[lineSize * Self.boundsRow + position * 4 + 3]
                let radius = radiusValue >= 0 ? radiusValue : resolvedFar
                if vz + radius >= sliceFar && vz - radius <= sliceNear {
                    if position < rangeStart { rangeStart = position }
                    if position + 1 > rangeEnd { rangeEnd = position + 1 }
                }
            }
            if rangeStart >= count {
                rangeStart = 0
                rangeEnd = 0
            }
            zSliceRangesData[slice * 4] = CGFloat(rangeStart)
            zSliceRangesData[slice * 4 + 1] = CGFloat(rangeEnd)
        }
        writeTexture(
            zSliceRangesTexture,
            data: zSliceRangesData,
            width: zSlices,
            height: 1,
        )

        if clusterCount > 0 {
            assignClusters(
                count: count,
                viewMatrix: viewMatrix,
                projectionMatrix: camera?.projectionMatrix ?? Matrix4(),
            )
        }
        return self
    }

    private func lightDistance(for light: Light) -> CGFloat {
        if let point = light as? PointLight { return point.distance }
        if let spot = light as? SpotLight { return spot.distance }
        return 0
    }

    private func lightDecay(for light: Light) -> CGFloat {
        if let point = light as? PointLight { return point.decay }
        if let spot = light as? SpotLight { return spot.decay }
        return 2
    }

    private func assignClusters(
        count: Int,
        viewMatrix: Matrix4,
        projectionMatrix: Matrix4,
    ) {
        let nx = Swift.max(1, Int(gridDimensions.x))
        let ny = Swift.max(1, Int(gridDimensions.y))
        let nz = zSlices
        let clusterDiameter = maxLightsPerCluster
        let lineSize = maxLights * 4
        let projection = projectionMatrix.elements
        let projX = projection[0]
        let projY = projection[5]
        let invFocalX = projX == 0 ? 1 : 1 / projX
        let invFocalY = projY == 0 ? 1 : 1 / projY
        let farOverNear = cameraFar / cameraNear
        for index in clusterLightIndexData.indices {
            clusterLightIndexData[index] = 0
        }
        for clusterIndex in 0..<clusterCount {
            let cx = clusterIndex % nx
            let cy = (clusterIndex / nx) % ny
            let cz = clusterIndex / (nx * ny)
            let ndcXMin = CGFloat(cx) * 2 / CGFloat(nx) - 1
            let ndcXMax = CGFloat(cx + 1) * 2 / CGFloat(nx) - 1
            let ndcYMax = 1 - CGFloat(cy) * 2 / CGFloat(ny)
            let ndcYMin = 1 - CGFloat(cy + 1) * 2 / CGFloat(ny)
            let zNearCluster = -(cameraNear * clusteredPow(farOverNear, CGFloat(cz) / CGFloat(nz)))
            let zFarCluster = -(cameraNear * clusteredPow(farOverNear, CGFloat(cz + 1) / CGFloat(nz)))
            let scaleNearX = -zNearCluster * invFocalX
            let scaleFarX = -zFarCluster * invFocalX
            let scaleNearY = -zNearCluster * invFocalY
            let scaleFarY = -zFarCluster * invFocalY
            let xMinNear = ndcXMin * scaleNearX
            let xMaxNear = ndcXMax * scaleNearX
            let xMinFar = ndcXMin * scaleFarX
            let xMaxFar = ndcXMax * scaleFarX
            let yMinNear = ndcYMin * scaleNearY
            let yMaxNear = ndcYMax * scaleNearY
            let yMinFar = ndcYMin * scaleFarY
            let yMaxFar = ndcYMax * scaleFarY
            let aabbMin = Vector3(
                Swift.min(xMinNear, xMinFar),
                Swift.min(yMinNear, yMinFar),
                zFarCluster,
            )
            let aabbMax = Vector3(
                Swift.max(xMaxNear, xMaxFar),
                Swift.max(yMaxNear, yMaxFar),
                zNearCluster,
            )
            let rangeStart = Int(zSliceRangesData[cz * 4])
            let rangeEnd = Swift.min(count, Int(zSliceRangesData[cz * 4 + 1]))
            let rowStart = clusterIndex * clusterDiameter * 4
            var slot = 0
            if rangeStart < rangeEnd {
                for position in rangeStart..<rangeEnd {
                    guard slot < clusterDiameter else { break }
                    let rowOffset = lineSize * Self.boundsRow + position * 4
                    let center = Vector3(
                        lightsData[rowOffset],
                        lightsData[rowOffset + 1],
                        lightsData[rowOffset + 2],
                    )
                    var viewCenter = center.clone()
                    viewCenter.applyMatrix4(viewMatrix)
                    let radius = lightsData[rowOffset + 3]
                    let closest = Vector3(
                        Swift.max(aabbMin.x, Swift.min(viewCenter.x, aabbMax.x)),
                        Swift.max(aabbMin.y, Swift.min(viewCenter.y, aabbMax.y)),
                        Swift.max(aabbMin.z, Swift.min(viewCenter.z, aabbMax.z)),
                    )
                    var difference = viewCenter.clone()
                    difference.sub(closest)
                    let distanceSq = difference.lengthSq()
                    let intersects = radius < 0 || distanceSq <= radius * radius
                    if intersects {
                        clusterLightIndexData[rowStart + slot * 4] = CGFloat(position + 1)
                        slot += 1
                    }
                }
            }
        }
        writeTexture(
            clusterLightIndexTexture,
            data: clusterLightIndexData,
            width: clusterDiameter,
            height: Swift.max(1, clusterCount),
        )
    }

    /// Returns the light data vector at a row and light index.
    ///
    /// ```js
    /// const position = clustered.lightsTexture.image.data;
    /// ```
    ///
    /// ```swift
    /// let position = clustered.getLightData(index: 0, row: 0)
    /// ```
    public func getLightData(index: Int, row: Int) -> Vector4 {
        guard index >= 0, index < maxLights, row >= 0, row < Self.rowCount else {
            return Vector4()
        }
        let offset = row * maxLights * 4 + index * 4
        return Vector4(
            lightsData[offset],
            lightsData[offset + 1],
            lightsData[offset + 2],
            lightsData[offset + 3],
        )
    }

    /// Returns the sorted range of lights for a depth slice.
    ///
    /// ```js
    /// const range = clustered._zSliceRangesData;
    /// ```
    ///
    /// ```swift
    /// let range = clustered.getZSliceRange(slice: 0)
    /// ```
    public func getZSliceRange(slice: Int) -> (start: Int, end: Int) {
        guard slice >= 0, slice < zSlices else { return (0, 0) }
        return (
            Int(zSliceRangesData[slice * 4]),
            Int(zSliceRangesData[slice * 4 + 1]),
        )
    }

    /// Returns a stored light index for a cluster slot.
    ///
    /// ```js
    /// const lightIndex = lightIndexes.element( cluster ).element( slot );
    /// ```
    ///
    /// ```swift
    /// let lightIndex = clustered.getClusterLightIndex(clusterIndex: 0, slot: 0)
    /// ```
    public func getClusterLightIndex(clusterIndex: Int, slot: Int) -> Int {
        guard clusterIndex >= 0, clusterIndex < clusterCount,
            slot >= 0, slot < maxLightsPerCluster
        else { return 0 }
        let offset = (clusterIndex * maxLightsPerCluster + slot) * 4
        return Int(clusterLightIndexData[offset])
    }

    /// Returns the number of lights assigned to a cluster.
    ///
    /// ```js
    /// const count = lightIndexes.element( cluster ).length;
    /// ```
    ///
    /// ```swift
    /// let count = clustered.getClusterLightCount(clusterIndex: 0)
    /// ```
    public func getClusterLightCount(clusterIndex: Int) -> Int {
        guard clusterIndex >= 0, clusterIndex < clusterCount else { return 0 }
        var count = 0
        for slot in 0..<maxLightsPerCluster {
            let value = getClusterLightIndex(clusterIndex: clusterIndex, slot: slot)
            if value == 0 { break }
            count += 1
        }
        return count
    }

    private func fragmentClusterIndexNode() -> Node {
        let screenCoordinate = ExpressionNode("in.position.xy", type: "vec2")
        let screenTile = screenCoordinate.div(float(CGFloat(tileSize))).floor()
        let nx = int(gridDimensionsUniform.x)
        let ny = int(gridDimensionsUniform.y)
        let viewDepth = positionView().z.negate().max(float(0.000001))
        let invLog = float(1).div(cameraFarUniform.div(cameraNearUniform).log())
        let sliceFloat = viewDepth.div(cameraNearUniform).log()
            .mul(invLog)
            .mul(float(CGFloat(zSlices)))
        let zSlice = sliceFloat.floor().clamp(float(0), float(CGFloat(zSlices - 1)))
        return int(screenTile.x)
            .add(int(screenTile.y).mul(nx))
            .add(int(zSlice).mul(nx.mul(ny)))
    }

    private func clusterLightCountNode(zSlice: Node?) -> Node {
        let ownIndex = fragmentClusterIndexNode()
        let clusterIndex: Node
        if let zSlice {
            let screenCoordinate = ExpressionNode("in.position.xy", type: "vec2")
            let screenTile = screenCoordinate.div(float(CGFloat(tileSize))).floor()
            let nx = int(gridDimensionsUniform.x)
            let ny = int(gridDimensionsUniform.y)
            let customIndex = int(screenTile.x)
                .add(int(screenTile.y).mul(nx))
                .add(int(zSlice).mul(nx.mul(ny)))
            clusterIndex = zSlice.greaterThanEqual(int(0)).select(customIndex, ownIndex)
        } else {
            clusterIndex = ownIndex
        }
        let result = int(0).toVar("clusterLightCount")
        let stack = StackNode()
        stack.addToStack(result)
        let loop = Loop(maxLightsPerCluster) { slot, builder in
            let uv = vec2(
                float(slot).add(0.5).div(self.clusterStorageSizeUniform.x),
                float(clusterIndex).add(0.5).div(self.clusterStorageSizeUniform.y),
            )
            let sample = TextureNode(self.clusterLightIndexTexture, uvNode: uv).x
            let lightIndex = int(sample)
            let addCount = If(lightIndex.greaterThan(int(0))) { bodyBuilder in
                _ = bodyBuilder.build(result.addAssign(int(1)), "void")
            }
            _ = builder.build(addCount, "void")
        }
        stack.addToStack(loop)
        stack.outputNode = result
        return stack
    }

    /// Returns a node with the light count of the fragment's cluster.
    ///
    /// ```js
    /// const count = clustered.getClusterLightCount( int( -1 ) );
    /// ```
    ///
    /// ```swift
    /// let count = clustered.getClusterLightCount()
    /// ```
    public func getClusterLightCount() -> Node {
        clusterLightCountNode(zSlice: nil)
    }

    /// Returns a node with the light count of a depth slice.
    ///
    /// A negative slice selects the fragment's own cluster.
    ///
    /// ```js
    /// const count = clustered.getClusterLightCount( zSlice );
    /// ```
    ///
    /// ```swift
    /// let count = clustered.getClusterLightCount(zSlice: zSliceNode)
    /// ```
    public func getClusterLightCount(zSlice: Node) -> Node {
        clusterLightCountNode(zSlice: zSlice)
    }

    /// Returns a node with the light count of a fixed depth slice.
    ///
    /// ```js
    /// const count = clustered.getClusterLightCount( 2 );
    /// ```
    ///
    /// ```swift
    /// let count = clustered.getClusterLightCount(zSlice: 2)
    /// ```
    public func getClusterLightCount(zSlice: Int) -> Node {
        clusterLightCountNode(zSlice: int(zSlice))
    }

    /// Returns a node that evaluates the clustered light contribution.
    ///
    /// ```js
    /// const lighting = clustered;
    /// material.colorNode = albedo.mul( lighting );
    /// ```
    ///
    /// ```swift
    /// let lighting = clustered.makeShadingNode()
    /// material.colorNode = albedo.mul(lighting)
    /// ```
    public func makeShadingNode(normal: Node? = nil, position: Node? = nil) -> Node {
        ClusteredShadingNode(
            owner: self,
            normal: normal ?? surfaceNormal,
            position: position ?? surfacePosition,
        )
    }

    fileprivate func buildShading(
        _ builder: NodeBuilder,
        normal: Node,
        position: Node,
    ) -> String {
        let lighting = vec3(CGFloat(0), CGFloat(0), CGFloat(0)).toVar("clusteredLighting")
        _ = builder.build(lighting, "vec3")

        let nx = int(gridDimensionsUniform.x)
        let ny = int(gridDimensionsUniform.y)
        let screenCoordinate = ExpressionNode("in.position.xy", type: "vec2")
        let screenTile = screenCoordinate.div(float(CGFloat(tileSize))).floor()
        let viewDepth = positionView().z.negate().max(float(0.000001))
        let invLog = float(1).div(cameraFarUniform.div(cameraNearUniform).log())
        let sliceFloat = viewDepth.div(cameraNearUniform).log()
            .mul(invLog)
            .mul(float(CGFloat(zSlices)))
        let zSlice = sliceFloat.floor().clamp(float(0), float(CGFloat(zSlices - 1)))
        let clusterIndex = int(screenTile.x)
            .add(int(screenTile.y).mul(nx))
            .add(int(zSlice).mul(nx.mul(ny)))
            .toVar("clusteredClusterIndex")
        _ = builder.build(clusterIndex, "int")

        let loop = Loop(self.maxLightsPerCluster) { slot, loopBuilder in
            let uv = vec2(
                float(slot).add(0.5).div(self.clusterStorageSizeUniform.x),
                float(clusterIndex).add(0.5).div(self.clusterStorageSizeUniform.y),
            )
            let lightIndex = int(TextureNode(self.clusterLightIndexTexture, uvNode: uv).x)
                .toVar("clusteredLightIndex")
            _ = loopBuilder.build(lightIndex, "int")
            let lightActive = If(lightIndex.greaterThan(int(0))) { activeBuilder in
                let zeroBased = lightIndex.sub(int(1))
                let column = float(zeroBased).add(0.5).div(float(CGFloat(self.maxLights)))
                let rowUV: (Int) -> Node = { row in
                    vec2(column, float(CGFloat(row) + 0.5).div(float(CGFloat(Self.rowCount))))
                }
                let dataA = texture(self.lightsTexture, rowUV(Self.positionRow))
                let dataB = texture(self.lightsTexture, rowUV(Self.colorRow))
                let dataC = texture(self.lightsTexture, rowUV(Self.spotRow))
                let viewPosition = self.cameraViewMatrixUniform
                    .mul(vec4(dataA.xyz, float(1)))
                    .xyz
                let distance = dataA.w
                let color = dataB.rgb
                let decay = dataB.w
                let spotDirection = self.cameraViewMatrixUniform
                    .mul(vec4(dataC.xyz, float(0)))
                    .xyz
                let spotOffset = dataC.w
                let lightVector = viewPosition.sub(position)
                let lightDistance = lightVector.length().max(float(0.000001))
                let lightDirection = lightVector.div(lightDistance)
                let spotAttenuation = lightDirection.dot(spotDirection).sub(spotOffset).smoothstep(float(0), float(1))
                let inRange = distance.equal(float(0))
                    .or(lightVector.dot(lightVector).lessThanEqual(distance.mul(distance)))
                let lightingCondition = inRange.and(spotAttenuation.greaterThan(float(0)))
                let applyLight = If(lightingCondition) { applyBuilder in
                    let attenuation = dynamicLightDistanceAttenuation.call([
                        lightDistance,
                        distance,
                        decay,
                    ])
                    let cosine = normal.dot(lightDirection).max(float(0))
                    let contribution =
                        color
                        .mul(spotAttenuation)
                        .mul(attenuation)
                        .mul(cosine)
                    _ = applyBuilder.build(lighting.assign(lighting.add(contribution)), "void")
                }
                _ = activeBuilder.build(applyLight, "void")
            }
            _ = loopBuilder.build(lightActive, "void")
        }
        _ = builder.build(loop, "void")
        return builder.build(lighting, "vec3")
    }

    override public func childNodes() -> [Node] {
        [surfaceNormal, surfacePosition]
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String { "vec3" }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        buildShading(builder, normal: surfaceNormal, position: surfacePosition)
    }

    override public func updateBefore(_ frame: NodeFrame) {
        if let camera {
            updateLightsData(camera: camera, near: cameraNear, far: cameraFar)
        } else if clusterCount > 0 {
            updateLightsData(camera: nil, near: cameraNear, far: cameraFar)
        }
    }

    /// Releases the GPU textures owned by this node.
    ///
    /// ```js
    /// clustered.dispose();
    /// ```
    ///
    /// ```swift
    /// clustered.disposeResources()
    /// ```
    public func disposeResources() {
        lightsTexture.dispose()
        zSliceRangesTexture.dispose()
        clusterLightIndexTexture.dispose()
        super.dispose()
    }
}

@MainActor
private final class ClusteredShadingNode: Node {
    private let owner: ClusteredLightsNode
    private let normal: Node
    private let position: Node

    init(owner: ClusteredLightsNode, normal: Node, position: Node) {
        self.owner = owner
        self.normal = normal
        self.position = position
        super.init("vec3")
    }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    override public func childNodes() -> [Node] {
        [normal, position]
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String { "vec3" }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        owner.buildShading(builder, normal: normal, position: position)
    }
}

/// Creates a clustered lights node.
///
/// ```js
/// const lights = clusteredLights( 1024, 32, 24, 64 );
/// ```
///
/// ```swift
/// let lights = clusteredLights(
///     maxLights: 1024,
///     tileSize: 32,
///     zSlices: 24,
///     maxLightsPerCluster: 64
/// )
/// ```
@MainActor
public func clusteredLights(
    maxLights: Int = 1024,
    tileSize: Int = 32,
    zSlices: Int = 24,
    maxLightsPerCluster: Int = 64,
) -> ClusteredLightsNode {
    ClusteredLightsNode(
        maxLights: maxLights,
        tileSize: tileSize,
        zSlices: zSlices,
        maxLightsPerCluster: maxLightsPerCluster,
    )
}
