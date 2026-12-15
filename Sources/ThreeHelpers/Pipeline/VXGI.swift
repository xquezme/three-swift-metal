import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeNodes
import ThreeObjects
import ThreeRenderMetal
import ThreeTextures
import simd

/// Number of floats in one voxel triangle record.
///
/// The record stores three positions as vec4 values, the albedo with the side flag,
/// and the emissive color with one unused value.
///
/// ```js
/// const record = new Float32Array( TRIANGLE_STRIDE );
/// ```
///
/// ```swift
/// let record = [CGFloat](repeating: 0, count: TRIANGLE_STRIDE)
/// ```
public let TRIANGLE_STRIDE: Int = 20

private let vxgiImageSampleSize = 64
private let vxgiPositionQuantization: CGFloat = 131072
private let vxgiMaxEdgeSubvoxels: CGFloat = 16
private let vxgiBounceConeCount = 8
private let vxgiTemporalShift: CGFloat = 5.588238
private let vxgiTemporalCycle = 64
private let vxgiEpsilon: CGFloat = 1e-6
private let vxgiDirections: [(axis: Int, sign: CGFloat)] = [
    (0, 1), (0, -1), (1, 1), (1, -1), (2, 1), (2, -1),
]

private let vxgiSRGBLUT: [CGFloat] = (0..<256).map { index in
    let c = CGFloat(index) / 255
    return c < 0.04045 ? c * 0.0773993808 : pow(c * 0.9478672986 + 0.0521327014, 2.4)
}

// MARK: - CPU 3D texture

/// A CPU 3D texture with a full float mip chain and trilinear sampling.
///
/// The texture mirrors the `Storage3DTexture` resources of the voxel volume.
/// It uses clamp-to-edge wrapping and blends adjacent mip levels by the level value.
///
/// ```js
/// const value = opacityNode.sample( uvw ).level( lod );
/// ```
///
/// ```swift
/// let value = opacityNode.sample(uvw, level: lod)
/// ```
@MainActor
public final class VXGITexture3D {
    @ThreeMemberwiseInit
    struct Mip {
        var width: Int
        var height: Int
        var depth: Int
        var values: [SIMD4<Double>]

        static func zero(width: Int, height: Int, depth: Int) -> Mip {
            let w = max(1, width)
            let h = max(1, height)
            let d = max(1, depth)
            return Mip(
                width: w,
                height: h,
                depth: d,
                values: [SIMD4<Double>](repeating: SIMD4<Double>(repeating: 0), count: w * h * d),
            )
        }
    }

    /// The resource name.
    public var name: String = ""

    var mips: [Mip]

    /// Creates an empty 1x1x1 texture.
    public init() {
        mips = [Mip.zero(width: 1, height: 1, depth: 1)]
    }

    init(mips: [Mip]) {
        self.mips = mips.isEmpty ? [Mip.zero(width: 1, height: 1, depth: 1)] : mips
    }

    /// The width of the finest level.
    public var width: Int { mips.first?.width ?? 0 }

    /// The height of the finest level.
    public var height: Int { mips.first?.height ?? 0 }

    /// The depth of the finest level.
    public var depth: Int { mips.first?.depth ?? 0 }

    /// The number of mip levels.
    public var levelCount: Int { mips.count }

    func replace(mips: [Mip]) {
        self.mips = mips.isEmpty ? [Mip.zero(width: 1, height: 1, depth: 1)] : mips
    }

    /// Returns one texel of the given mip level.
    public func load(_ x: Int, _ y: Int, _ z: Int, level: Int = 0) -> Vector4 {
        let value = value(x: x, y: y, z: z, level: level)
        return Vector4(value.x, value.y, value.z, value.w)
    }

    func value(x: Int, y: Int, z: Int, level: Int) -> SIMD4<Double> {
        guard level >= 0, level < mips.count else {
            return SIMD4<Double>(repeating: 0)
        }
        let mip = mips[level]
        guard x >= 0, x < mip.width, y >= 0, y < mip.height, z >= 0, z < mip.depth else {
            return SIMD4<Double>(repeating: 0)
        }
        return mip.values[(z * mip.height + y) * mip.width + x]
    }

    func setValue(_ value: SIMD4<Double>, x: Int, y: Int, z: Int, level: Int) {
        guard level >= 0, level < mips.count else { return }
        let mip = mips[level]
        guard x >= 0, x < mip.width, y >= 0, y < mip.height, z >= 0, z < mip.depth else { return }
        mips[level].values[(z * mip.height + y) * mip.width + x] = value
    }

    /// Samples the texture at normalized coordinates and a fractional mip level.
    public func sample(_ uvw: Vector3, level: CGFloat = 0) -> Vector4 {
        let value = sampleSIMD(SIMD3<Double>(uvw.x, uvw.y, uvw.z), level: level)
        return Vector4(value.x, value.y, value.z, value.w)
    }

    /// Samples the texture at normalized coordinates with a default level.
    public func sample(_ uvw: Vector3) -> Vector4 {
        sample(uvw, level: 0)
    }

    func sampleSIMD(_ uvw: SIMD3<Double>, level: CGFloat) -> SIMD4<Double> {
        guard !mips.isEmpty else { return SIMD4<Double>(repeating: 0) }
        let maxLevel = CGFloat(mips.count - 1)
        let clamped = min(max(level, 0), maxLevel)
        let lower = Int(floor(clamped))
        let upper = min(lower + 1, mips.count - 1)
        let fraction = clamped - CGFloat(lower)
        let a = sampleLevel(mips[lower], uvw)
        guard upper != lower, fraction > 0 else { return a }
        let b = sampleLevel(mips[upper], uvw)
        return a + (b - a) * SIMD4<Double>(repeating: fraction)
    }

    private func sampleLevel(_ mip: Mip, _ uvw: SIMD3<Double>) -> SIMD4<Double> {
        let w = mip.width
        let h = mip.height
        let d = mip.depth
        guard w > 0, h > 0, d > 0 else { return SIMD4<Double>(repeating: 0) }
        let xf = min(max(uvw.x * CGFloat(w) - 0.5, 0), CGFloat(w - 1))
        let yf = min(max(uvw.y * CGFloat(h) - 0.5, 0), CGFloat(h - 1))
        let zf = min(max(uvw.z * CGFloat(d) - 0.5, 0), CGFloat(d - 1))
        let x0 = Int(floor(xf))
        let y0 = Int(floor(yf))
        let z0 = Int(floor(zf))
        let x1 = min(x0 + 1, w - 1)
        let y1 = min(y0 + 1, h - 1)
        let z1 = min(z0 + 1, d - 1)
        let tx = SIMD4<Double>(repeating: xf - CGFloat(x0))
        let ty = SIMD4<Double>(repeating: yf - CGFloat(y0))
        let tz = SIMD4<Double>(repeating: zf - CGFloat(z0))

        let row0 = (z0 * h + y0) * w
        let row1 = (z0 * h + y1) * w
        let row2 = (z1 * h + y0) * w
        let row3 = (z1 * h + y1) * w
        let values = mip.values
        let v000 = values[row0 + x0]
        let v100 = values[row0 + x1]
        let v010 = values[row1 + x0]
        let v110 = values[row1 + x1]
        let v001 = values[row2 + x0]
        let v101 = values[row2 + x1]
        let v011 = values[row3 + x0]
        let v111 = values[row3 + x1]
        let c00 = v000 + (v100 - v000) * tx
        let c10 = v010 + (v110 - v010) * tx
        let c01 = v001 + (v101 - v001) * tx
        let c11 = v011 + (v111 - v011) * tx
        let c0 = c00 + (c10 - c00) * ty
        let c1 = c01 + (c11 - c01) * ty
        return c0 + (c1 - c0) * tz
    }
}

// MARK: - Scene collector types

/// Options for `collectSceneTriangles`.
///
/// ```js
/// const result = collectSceneTriangles( scene, {
///   bounds, layers, exclude, subVoxelSize: 0.5, maxEdge: 16, minOpacity: 0.1
/// } );
/// ```
///
/// ```swift
/// let result = collectSceneTriangles(scene, options: VXGISceneCollectionOptions(
///     bounds: bounds,
///     layers: Layers(),
///     exclude: [],
///     subVoxelSize: 0.5,
///     maxEdge: 16,
///     minOpacity: 0.1
/// ))
/// ```
@ThreeMemberwiseInit
public struct VXGISceneCollectionOptions: Sendable {
    /// Triangles outside these bounds are skipped.
    public var bounds: Box3 = Box3()
    /// Objects must pass this layer test.
    @ThreeInit(default: Layers())
    public var layers: Layers
    /// Objects to skip.
    @ThreeInit(default: [])
    public var exclude: [Object3D]
    /// Size of a sub-voxel in world units.
    @ThreeInit(default: 1)
    public var subVoxelSize: CGFloat
    /// Maximum triangle edge length in sub-voxels before subdivision.
    @ThreeInit(default: 16)
    public var maxEdge: CGFloat
    /// Triangles with a lower opacity are skipped.
    @ThreeInit(default: 0.1)
    public var minOpacity: CGFloat
}

/// The flat world-space triangle records and triangle count.
public struct VXGITriangleCollection: Sendable {
    /// The triangle records with `TRIANGLE_STRIDE` floats per triangle.
    public var data: [CGFloat]
    /// The number of triangle records.
    public var count: Int

    public init(data: [CGFloat] = [], count: Int? = nil) {
        self.data = data
        self.count = count ?? (data.count / TRIANGLE_STRIDE)
    }
}

/// Options for `computeSolidVoxels`.
@ThreeMemberwiseInit
public struct VXGISolidVoxelOptions: Sendable {
    /// The minimum corner of the voxel grid.
    @ThreeInit(default: Vector3(0, 0, 0))
    public var boundsMin: Vector3
    /// The size of a voxel in world units.
    @ThreeInit(default: 1)
    public var voxelSize: CGFloat
    /// The number of voxels per axis.
    @ThreeInit(default: Vector3(1, 1, 1))
    public var gridSize: Vector3
    /// Objects must pass this layer test.
    @ThreeInit(default: Layers())
    public var layers: Layers
    /// Objects to skip.
    @ThreeInit(default: [])
    public var exclude: [Object3D]
}

// MARK: - Scene collection

/// Computes the world-space bounding box of all voxelizable meshes in a scene.
///
/// ```js
/// const bounds = computeSceneBounds( scene, layers, exclude, new THREE.Box3() );
/// ```
///
/// ```swift
/// var bounds = Box3()
/// computeSceneBounds(scene, layers: layers, exclude: [], target: &bounds)
/// ```
@MainActor
@discardableResult
public func computeSceneBounds(
    _ scene: Scene,
    layers: Layers = Layers(),
    exclude: [Object3D] = [],
    target: inout Box3,
) -> Box3 {
    target.makeEmpty()
    scene.traverseVisible { object in
        if vxgiIsVoxelizable(object, layers: layers, exclude: exclude) {
            target.expandByObject(object, true)
        }
    }
    return target
}

/// Computes the world-space bounding box of all voxelizable meshes in a scene.
@MainActor
@discardableResult
public func computeSceneBounds(
    _ scene: Scene,
    layers: Layers = Layers(),
    exclude: [Object3D] = [],
) -> Box3 {
    var target = Box3()
    return computeSceneBounds(scene, layers: layers, exclude: exclude, target: &target)
}

/// Computes the world-space bounding box of all voxelizable meshes in a scene.
@MainActor
@discardableResult
public func computeSceneBounds(
    scene: Scene,
    layers: Layers = Layers(),
    exclude: [Object3D] = [],
    target: inout Box3,
) -> Box3 {
    computeSceneBounds(scene, layers: layers, exclude: exclude, target: &target)
}

/// Collects world-space triangle records for the voxel volume.
///
/// ```js
/// const { data, count } = collectSceneTriangles( scene, options );
/// ```
///
/// ```swift
/// let triangles = collectSceneTriangles(scene, options: options)
/// ```
@MainActor
public func collectSceneTriangles(
    _ scene: Scene,
    options: VXGISceneCollectionOptions,
) -> VXGITriangleCollection {
    VXGISceneCollector(options: options).collect(scene)
}

/// Collects world-space triangle records from a name-keyed options dictionary.
@MainActor
public func collectSceneTriangles(
    _ scene: Scene,
    options: [String: Any] = [:],
) -> VXGITriangleCollection {
    let bounds = options["bounds"] as? Box3 ?? Box3()
    let layers = options["layers"] as? Layers ?? Layers()
    let exclude = options["exclude"] as? [Object3D] ?? []
    let subVoxelSize = vxgiFloatOption(options, "subVoxelSize", 1)
    let maxEdge = vxgiFloatOption(options, "maxEdge", vxgiMaxEdgeSubvoxels)
    let minOpacity = vxgiFloatOption(options, "minOpacity", 0.1)
    return collectSceneTriangles(
        scene,
        options: VXGISceneCollectionOptions(
            bounds: bounds,
            layers: layers,
            exclude: exclude,
            subVoxelSize: subVoxelSize,
            maxEdge: maxEdge,
            minOpacity: minOpacity,
        ),
    )
}

/// Collects world-space triangle records for the voxel volume.
@MainActor
public func collectSceneTriangles(
    scene: Scene,
    options: VXGISceneCollectionOptions,
) -> VXGITriangleCollection {
    collectSceneTriangles(scene, options: options)
}

/// Marks sub-voxels inside closed meshes so cones starting inside them are blocked.
///
/// ```js
/// computeSolidVoxels( scene, options, target );
/// ```
///
/// ```swift
/// var solid = [UInt8](repeating: 0, count: voxelCount)
/// computeSolidVoxels(scene, options: options, target: &solid)
/// ```
@MainActor
public func computeSolidVoxels(
    _ scene: Scene,
    options: VXGISolidVoxelOptions,
    target: inout [UInt8],
) {
    let gx = max(0, Int(options.gridSize.x.rounded()))
    let gy = max(0, Int(options.gridSize.y.rounded()))
    let gz = max(0, Int(options.gridSize.z.rounded()))
    let required = gx * gy * gz
    if target.count < required {
        target.append(contentsOf: [UInt8](repeating: 0, count: required - target.count))
    }
    var closedGeometries: [ObjectIdentifier: Bool] = [:]
    scene.traverseVisible { object in
        guard vxgiIsVoxelizable(object, layers: options.layers, exclude: options.exclude),
            let mesh = object as? Mesh,
            vxgiHasSolidMaterials(mesh)
        else { return }
        let geometry = mesh.geometry
        let key = ObjectIdentifier(geometry)
        let closed: Bool
        if let cached = closedGeometries[key] {
            closed = cached
        } else {
            let value = vxgiIsClosed(geometry) && vxgiFacesOutwards(geometry)
            closedGeometries[key] = value
            closed = value
        }
        guard closed else { return }
        if let instanced = object as? InstancedMesh {
            for index in 0..<instanced.count {
                var matrix = Matrix4()
                instanced.getMatrixAt(index, &matrix)
                matrix.premultiply(instanced.matrixWorld)
                vxgiFillInterior(
                    geometry: geometry,
                    matrix: matrix,
                    boundsMin: options.boundsMin,
                    voxelSize: options.voxelSize,
                    gridX: gx,
                    gridY: gy,
                    gridZ: gz,
                    target: &target,
                )
            }
        } else {
            vxgiFillInterior(
                geometry: geometry,
                matrix: object.matrixWorld,
                boundsMin: options.boundsMin,
                voxelSize: options.voxelSize,
                gridX: gx,
                gridY: gy,
                gridZ: gz,
                target: &target,
            )
        }
    }
}

/// Marks sub-voxels inside closed meshes and returns one byte per voxel.
@MainActor
@discardableResult
public func computeSolidVoxels(
    _ scene: Scene,
    options: VXGISolidVoxelOptions,
) -> [UInt8] {
    let gx = max(0, Int(options.gridSize.x.rounded()))
    let gy = max(0, Int(options.gridSize.y.rounded()))
    let gz = max(0, Int(options.gridSize.z.rounded()))
    var target = [UInt8](repeating: 0, count: gx * gy * gz)
    computeSolidVoxels(scene, options: options, target: &target)
    return target
}

/// Marks sub-voxels inside closed meshes from a name-keyed options dictionary.
@MainActor
public func computeSolidVoxels(
    _ scene: Scene,
    options: [String: Any],
    target: inout [UInt8],
) {
    let boundsMin = options["boundsMin"] as? Vector3 ?? Vector3()
    let voxelSize = vxgiFloatOption(options, "voxelSize", 1)
    let gridSize = options["gridSize"] as? Vector3 ?? Vector3(1, 1, 1)
    let layers = options["layers"] as? Layers ?? Layers()
    let exclude = options["exclude"] as? [Object3D] ?? []
    computeSolidVoxels(
        scene,
        options: VXGISolidVoxelOptions(
            boundsMin: boundsMin,
            voxelSize: voxelSize,
            gridSize: gridSize,
            layers: layers,
            exclude: exclude,
        ),
        target: &target,
    )
}

@MainActor
@discardableResult
private func vxgiIsVoxelizable(_ object: Object3D, layers: Layers, exclude: [Object3D]) -> Bool {
    guard object is Mesh else { return false }
    if object is SkyMesh || object is BatchedMesh { return false }
    if !layers.test(object.layers) { return false }
    if exclude.contains(where: { $0 === object }) { return false }
    return true
}

@MainActor
private func vxgiHasSolidMaterials(_ mesh: Mesh) -> Bool {
    let materials = mesh.materialArray ?? [mesh.material]
    for material in materials
    where !material.visible || material.side != FrontSide || material.transparent || material.alphaTest > 0 {
        return false
    }
    return true
}

private struct VXGIImageSampler: Sendable {
    let data: [UInt8]
    let width: Int
    let height: Int
    let srgb: Bool
}

private enum VXGIImageCacheEntry {
    case missing
    case sampler(VXGIImageSampler)
}

@MainActor
private final class VXGIMaterialInfo {
    let unlit: Bool
    let side: Int
    let opacity: CGFloat
    let alphaTest: CGFloat
    let color: Color?
    let emissive: Color?
    let emissiveIntensity: CGFloat
    var map: Texture?
    var mapSampler: VXGIImageSampler?
    var emissiveMap: Texture?
    var emissiveMapSampler: VXGIImageSampler?

    init(
        unlit: Bool,
        side: Int,
        opacity: CGFloat,
        alphaTest: CGFloat,
        color: Color?,
        emissive: Color?,
        emissiveIntensity: CGFloat,
        map: Texture?,
        mapSampler: VXGIImageSampler?,
        emissiveMap: Texture?,
        emissiveMapSampler: VXGIImageSampler?,
    ) {
        self.unlit = unlit
        self.side = side
        self.opacity = opacity
        self.alphaTest = alphaTest
        self.color = color
        self.emissive = emissive
        self.emissiveIntensity = emissiveIntensity
        self.map = map
        self.mapSampler = mapSampler
        self.emissiveMap = emissiveMap
        self.emissiveMapSampler = emissiveMapSampler
    }
}

@MainActor
private final class VXGISceneCollector {
    let options: VXGISceneCollectionOptions
    let maxEdgeSq: CGFloat
    var buffer: [CGFloat] = []
    var materialCache: [ObjectIdentifier: VXGIMaterialInfo] = [:]
    var imageCache: [String: VXGIImageCacheEntry] = [:]

    init(options: VXGISceneCollectionOptions) {
        self.options = options
        let edge = options.maxEdge * options.subVoxelSize
        maxEdgeSq = edge * edge
        buffer.reserveCapacity(1024 * TRIANGLE_STRIDE)
    }

    func collect(_ scene: Scene) -> VXGITriangleCollection {
        scene.traverseVisible { object in
            guard vxgiIsVoxelizable(object, layers: options.layers, exclude: options.exclude),
                let mesh = object as? Mesh
            else { return }
            if let instanced = object as? InstancedMesh {
                for index in 0..<instanced.count {
                    var matrix = Matrix4()
                    instanced.getMatrixAt(index, &matrix)
                    matrix.premultiply(instanced.matrixWorld)
                    processMesh(mesh, matrixWorld: matrix)
                }
            } else {
                processMesh(mesh, matrixWorld: mesh.matrixWorld)
            }
        }
        let data = buffer
        return VXGITriangleCollection(data: data, count: data.count / TRIANGLE_STRIDE)
    }

    func imageSampler(for texture: Texture) -> VXGIImageSampler? {
        if texture is CompressedTexture { return nil }
        let key = texture.uuid
        if let entry = imageCache[key] {
            switch entry {
            case .missing: return nil
            case .sampler(let sampler): return sampler
            }
        }
        var sampler: VXGIImageSampler?
        if let image = texture.image {
            let srgb = texture.colorSpace == SRGBColorSpace
            switch image {
            case .typedArray(let array, let width, let height, _):
                if let array, width > 0, height > 0,
                    let bytes = vxgiImageBytes(from: array),
                    bytes.count == width * height * 4
                {
                    sampler = VXGIImageSampler(data: bytes, width: width, height: height, srgb: srgb)
                }
            case .data(let data, let width, let height, _):
                if width > 0, height > 0, data.count == width * height * 4 {
                    sampler = VXGIImageSampler(
                        data: [UInt8](data),
                        width: width,
                        height: height,
                        srgb: srgb,
                    )
                }
            case .cgImage(let cgImage):
                if let down = vxgiDownsample(cgImage) {
                    sampler = VXGIImageSampler(
                        data: down.data,
                        width: down.width,
                        height: down.height,
                        srgb: srgb,
                    )
                }
            case .canvas(let canvas):
                if let cgImage = canvas.cgImage, let down = vxgiDownsample(cgImage) {
                    sampler = VXGIImageSampler(
                        data: down.data,
                        width: down.width,
                        height: down.height,
                        srgb: srgb,
                    )
                }
            default:
                break
            }
        }
        imageCache[key] = sampler.map { .sampler($0) } ?? .missing
        return sampler
    }

    func materialInfo(for material: Material) -> VXGIMaterialInfo {
        let key = ObjectIdentifier(material)
        if let cached = materialCache[key] { return cached }
        let unlit = material is MeshBasicMaterial || material is MeshBasicNodeMaterial
        let properties = vxgiMaterialProperties(material)
        var infoMap: Texture?
        var mapSampler: VXGIImageSampler?
        if let map = properties.map, let sampler = imageSampler(for: map) {
            infoMap = map
            mapSampler = sampler
            if map.matrixAutoUpdate { map.updateMatrix() }
        }
        var infoEmissiveMap: Texture?
        var emissiveMapSampler: VXGIImageSampler?
        if !unlit, let emissiveMap = properties.emissiveMap,
            let sampler = imageSampler(for: emissiveMap)
        {
            infoEmissiveMap = emissiveMap
            emissiveMapSampler = sampler
            if emissiveMap.matrixAutoUpdate { emissiveMap.updateMatrix() }
        }
        let info = VXGIMaterialInfo(
            unlit: unlit,
            side: material.side == BackSide ? 1 : (material.side == DoubleSide ? 2 : 0),
            opacity: material.transparent ? material.opacity : 1,
            alphaTest: material.alphaTest,
            color: properties.color,
            emissive: unlit ? nil : properties.emissive,
            emissiveIntensity: properties.emissiveIntensity,
            map: infoMap,
            mapSampler: mapSampler,
            emissiveMap: infoEmissiveMap,
            emissiveMapSampler: emissiveMapSampler,
        )
        materialCache[key] = info
        return info
    }

    func processMesh(_ mesh: Mesh, matrixWorld: Matrix4) {
        let geometry = mesh.geometry
        guard let position = geometry.getAttribute("position") else { return }
        let index = geometry.index
        let materials = mesh.materialArray ?? [mesh.material]
        let vertexCount = index?.count ?? position.count
        var groups = geometry.groups
        if mesh.materialArray == nil || groups.isEmpty {
            groups = [GeometryGroup(start: 0, count: vertexCount, materialIndex: 0)]
        }
        let rangeStart = geometry.drawRange.start
        let rangeEnd: Int
        if geometry.drawRange.count.isFinite {
            let count = max(0, Int(geometry.drawRange.count.rounded(.towardZero)))
            rangeEnd = min(vertexCount, rangeStart + count)
        } else {
            rangeEnd = vertexCount
        }

        func vertexIndex(_ i: Int) -> Int {
            guard let index else { return i }
            return Int(index.getX(i).rounded())
        }

        for group in groups {
            guard group.materialIndex >= 0, group.materialIndex < materials.count else { continue }
            let material = materials[group.materialIndex]
            guard material.visible else { continue }
            let info = materialInfo(for: material)
            if info.opacity < options.minOpacity { continue }
            let uvAttribute: (any GeometryAttribute)? =
                info.map != nil
                ? geometry.getAttribute((info.map?.channel ?? 0) > 0 ? "uv\(info.map?.channel ?? 0)" : "uv")
                : nil
            let emissiveUVAttribute: (any GeometryAttribute)? =
                info.emissiveMap != nil
                ? geometry.getAttribute(
                    (info.emissiveMap?.channel ?? 0) > 0
                        ? "uv\(info.emissiveMap?.channel ?? 0)"
                        : "uv"
                )
                : nil
            let start = max(group.start, rangeStart)
            let end = min(group.start + group.count, rangeEnd)
            var i = start
            while i + 2 < end {
                let ia = vertexIndex(i)
                let ib = vertexIndex(i + 1)
                let ic = vertexIndex(i + 2)
                var a = Vector3(position.getX(ia), position.getY(ia), position.getZ(ia))
                var b = Vector3(position.getX(ib), position.getY(ib), position.getZ(ib))
                var c = Vector3(position.getX(ic), position.getY(ic), position.getZ(ic))
                a.applyMatrix4(matrixWorld)
                b.applyMatrix4(matrixWorld)
                c.applyMatrix4(matrixWorld)
                var box = Box3()
                box.makeEmpty()
                box.expandByPoint(a)
                box.expandByPoint(b)
                box.expandByPoint(c)
                i += 3
                guard options.bounds.intersectsBox(box) else { continue }
                guard box.min.distanceToSquared(box.max) >= 1e-14 else { continue }

                var alpha = info.opacity
                var albedo = info.color?.clone() ?? Color(1, 1, 1)
                if let uvAttribute, let map = info.map, let sampler = info.mapSampler {
                    let u = (uvAttribute.getX(ia) + uvAttribute.getX(ib) + uvAttribute.getX(ic)) / 3
                    let v = (uvAttribute.getY(ia) + uvAttribute.getY(ib) + uvAttribute.getY(ic)) / 3
                    var sampleColor = Color()
                    alpha *= vxgiSampleTexture(map, sampler, Vector2(u, v), &sampleColor)
                    albedo.multiply(sampleColor)
                }
                if info.alphaTest > 0 && alpha < info.alphaTest { continue }
                if alpha < options.minOpacity { continue }

                var emissive = Color(0, 0, 0)
                if info.unlit {
                    emissive = albedo.clone()
                    albedo.setRGB(0, 0, 0)
                } else if let baseEmissive = info.emissive {
                    emissive = baseEmissive.clone()
                    emissive.multiplyScalar(info.emissiveIntensity)
                    if let emissiveUVAttribute,
                        let emissiveMap = info.emissiveMap,
                        let sampler = info.emissiveMapSampler
                    {
                        let u =
                            (emissiveUVAttribute.getX(ia)
                                + emissiveUVAttribute.getX(ib)
                                + emissiveUVAttribute.getX(ic)) / 3
                        let v =
                            (emissiveUVAttribute.getY(ia)
                                + emissiveUVAttribute.getY(ib)
                                + emissiveUVAttribute.getY(ic)) / 3
                        var sampleColor = Color()
                        _ = vxgiSampleTexture(emissiveMap, sampler, Vector2(u, v), &sampleColor)
                        emissive.multiply(sampleColor)
                    }
                }
                emit(a: a, b: b, c: c, albedo: albedo, emissive: emissive, side: info.side)
            }
        }
    }

    func emit(a: Vector3, b: Vector3, c: Vector3, albedo: Color, emissive: Color, side: Int) {
        var stack: [Vector3] = [a, b, c]
        while stack.count >= 3 {
            let cc = stack.removeLast()
            let bb = stack.removeLast()
            let aa = stack.removeLast()
            let ab = vxgiSub(bb, aa).lengthSq()
            let bc = vxgiSub(cc, bb).lengthSq()
            let ca = vxgiSub(aa, cc).lengthSq()
            let longest = max(ab, max(bc, ca))
            if longest > maxEdgeSq {
                if longest == ab {
                    let mid = vxgiScale(vxgiAdd(aa, bb), 0.5)
                    stack.append(contentsOf: [aa, mid, cc])
                    stack.append(contentsOf: [mid, bb, cc])
                } else if longest == bc {
                    let mid = vxgiScale(vxgiAdd(bb, cc), 0.5)
                    stack.append(contentsOf: [aa, bb, mid])
                    stack.append(contentsOf: [aa, mid, cc])
                } else {
                    let mid = vxgiScale(vxgiAdd(cc, aa), 0.5)
                    stack.append(contentsOf: [aa, bb, mid])
                    stack.append(contentsOf: [mid, bb, cc])
                }
                continue
            }
            buffer.append(aa.x)
            buffer.append(aa.y)
            buffer.append(aa.z)
            buffer.append(0)
            buffer.append(bb.x)
            buffer.append(bb.y)
            buffer.append(bb.z)
            buffer.append(0)
            buffer.append(cc.x)
            buffer.append(cc.y)
            buffer.append(cc.z)
            buffer.append(0)
            buffer.append(albedo.r)
            buffer.append(albedo.g)
            buffer.append(albedo.b)
            buffer.append(CGFloat(side))
            buffer.append(emissive.r)
            buffer.append(emissive.g)
            buffer.append(emissive.b)
            buffer.append(0)
        }
    }
}

@MainActor
private func vxgiMaterialProperties(
    _ material: Material
) -> (color: Color?, emissive: Color?, emissiveIntensity: CGFloat, map: Texture?, emissiveMap: Texture?) {
    if let m = material as? MeshStandardMaterial {
        return (m.color, m.emissive, m.emissiveIntensity, m.map, m.emissiveMap)
    }
    if let m = material as? MeshLambertMaterial {
        return (m.color, m.emissive, m.emissiveIntensity, m.map, m.emissiveMap)
    }
    if let m = material as? MeshPhongMaterial {
        return (m.color, m.emissive, m.emissiveIntensity, m.map, m.emissiveMap)
    }
    if let m = material as? MeshToonMaterial {
        return (m.color, m.emissive, m.emissiveIntensity, m.map, m.emissiveMap)
    }
    if let m = material as? MeshBasicMaterial {
        return (m.color, nil, 1, m.map, nil)
    }
    if let m = material as? MeshMatcapMaterial {
        return (m.color, nil, 1, m.map, nil)
    }
    if let m = material as? NodeMaterial {
        return (m.color, nil, 1, m.map, nil)
    }
    if let m = material as? MeshDepthMaterial {
        return (nil, nil, 1, m.map, nil)
    }
    if let m = material as? MeshDistanceMaterial {
        return (nil, nil, 1, m.map, nil)
    }
    return (nil, nil, 1, nil, nil)
}

private func vxgiImageBytes(from array: TypedArray) -> [UInt8]? {
    switch array.kind {
    case .uint8, .uint8Clamped:
        var bytes = [UInt8](repeating: 0, count: array.length)
        for index in 0..<array.length {
            bytes[index] = UInt8(clamping: Int(array[index].rounded()))
        }
        return bytes
    case .int8:
        var bytes = [UInt8](repeating: 0, count: array.length)
        for index in 0..<array.length {
            bytes[index] = UInt8(truncatingIfNeeded: Int(array[index].rounded()))
        }
        return bytes
    default:
        return nil
    }
}

@MainActor
private func vxgiDownsample(_ image: CGImage) -> (data: [UInt8], width: Int, height: Int)? {
    let size = vxgiImageSampleSize
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    let bitmapInfo =
        CGImageAlphaInfo.premultipliedLast.rawValue
        | CGBitmapInfo.byteOrder32Big.rawValue
    guard
        let context = CGContext(
            data: nil,
            width: size,
            height: size,
            bitsPerComponent: 8,
            bytesPerRow: size * 4,
            space: colorSpace,
            bitmapInfo: bitmapInfo,
        )
    else { return nil }
    context.interpolationQuality = .high
    context.draw(image, in: CGRect(x: 0, y: 0, width: size, height: size))
    guard let pointer = context.data else { return nil }
    let raw = pointer.assumingMemoryBound(to: UInt8.self)
    let bytesPerRow = context.bytesPerRow
    var bytes = [UInt8](repeating: 0, count: size * size * 4)
    if bytesPerRow == size * 4 {
        bytes.withUnsafeMutableBytes { destination in
            destination.copyMemory(from: UnsafeRawBufferPointer(start: raw, count: size * size * 4))
        }
    } else {
        for row in 0..<size {
            let source = raw.advanced(by: row * bytesPerRow)
            bytes.withUnsafeMutableBytes { buffer in
                let destination = buffer.baseAddress!.advanced(by: row * size * 4)
                destination.copyMemory(from: source, byteCount: size * 4)
            }
        }
    }
    return (bytes, size, size)
}

@MainActor
private func vxgiSampleTexture(
    _ texture: Texture,
    _ sampler: VXGIImageSampler,
    _ uv: Vector2,
    _ target: inout Color,
) -> CGFloat {
    var transformed = uv
    texture.transformUv(&transformed)
    let x = min(sampler.width - 1, max(0, Int(floor(transformed.x * CGFloat(sampler.width)))))
    let y = min(sampler.height - 1, max(0, Int(floor(transformed.y * CGFloat(sampler.height)))))
    let index = (y * sampler.width + x) * 4
    let data = sampler.data
    guard index + 3 < data.count else {
        target.setRGB(0, 0, 0)
        return 0
    }
    if sampler.srgb {
        target.setRGB(
            vxgiSRGBLUT[Int(data[index])],
            vxgiSRGBLUT[Int(data[index + 1])],
            vxgiSRGBLUT[Int(data[index + 2])],
        )
    } else {
        target.setRGB(
            CGFloat(data[index]) / 255,
            CGFloat(data[index + 1]) / 255,
            CGFloat(data[index + 2]) / 255,
        )
    }
    return CGFloat(data[index + 3]) / 255
}

// MARK: - Solid voxel geometry

@MainActor
private func vxgiIsClosed(_ geometry: BufferGeometry) -> Bool {
    guard let position = geometry.getAttribute("position") else { return false }
    let index = geometry.index
    let count = index?.count ?? position.count
    let vertexCount = position.count
    guard vertexCount > 0 else { return false }
    var minX = position.getX(0)
    var minY = position.getY(0)
    var minZ = position.getZ(0)
    var maxX = minX
    var maxY = minY
    var maxZ = minZ
    for vertex in 1..<vertexCount {
        let x = position.getX(vertex)
        let y = position.getY(vertex)
        let z = position.getZ(vertex)
        if x < minX { minX = x }
        if y < minY { minY = y }
        if z < minZ { minZ = z }
        if x > maxX { maxX = x }
        if y > maxY { maxY = y }
        if z > maxZ { maxZ = z }
    }
    let scaleX = vxgiPositionQuantization / max(maxX - minX, 1e-9)
    let scaleY = vxgiPositionQuantization / max(maxY - minY, 1e-9)
    let scaleZ = vxgiPositionQuantization / max(maxZ - minZ, 1e-9)

    var tableSize = 1
    while tableSize < max(vertexCount, 1) * 2 { tableSize <<= 1 }
    let vertexMask = tableSize - 1
    var vertexKeys = [Int32](repeating: 0, count: tableSize * 3)
    var vertexSlots = [Int32](repeating: -1, count: tableSize)
    var vertexIds = [Int32](repeating: 0, count: vertexCount)
    var uniqueVertices: Int32 = 0

    for vertex in 0..<vertexCount {
        let x = Int32(((position.getX(vertex) - minX) * scaleX).rounded())
        let y = Int32(((position.getY(vertex) - minY) * scaleY).rounded())
        let z = Int32(((position.getZ(vertex) - minZ) * scaleZ).rounded())
        let hash = vxgiIMul(x, 73_856_093) ^ vxgiIMul(y, 19_349_663) ^ vxgiIMul(z, 83_492_791)
        var slot = Int(hash & Int32(truncatingIfNeeded: vertexMask))
        while vertexSlots[slot] != -1
            && (vertexKeys[slot * 3] != x
                || vertexKeys[slot * 3 + 1] != y
                || vertexKeys[slot * 3 + 2] != z)
        {
            slot = (slot + 1) & vertexMask
        }
        if vertexSlots[slot] == -1 {
            vertexSlots[slot] = uniqueVertices
            vertexKeys[slot * 3] = x
            vertexKeys[slot * 3 + 1] = y
            vertexKeys[slot * 3 + 2] = z
            uniqueVertices += 1
        }
        vertexIds[vertex] = vertexSlots[slot]
    }

    var edgeTableSize = 1
    while edgeTableSize < max(count, 1) * 2 { edgeTableSize <<= 1 }
    let edgeMask = edgeTableSize - 1
    var edgeKeys = [Int32](repeating: -1, count: edgeTableSize * 2)
    var edgeParity = [UInt8](repeating: 0, count: edgeTableSize)
    var openEdges = 0

    func toggleEdge(_ first: Int32, _ second: Int32) {
        var a = first
        var b = second
        if a > b { swap(&a, &b) }
        let hash = vxgiIMul(a, 73_856_093) ^ vxgiIMul(b, 19_349_663)
        var slot = Int(hash & Int32(truncatingIfNeeded: edgeMask))
        while edgeKeys[slot * 2] != -1
            && (edgeKeys[slot * 2] != a || edgeKeys[slot * 2 + 1] != b)
        {
            slot = (slot + 1) & edgeMask
        }
        edgeKeys[slot * 2] = a
        edgeKeys[slot * 2 + 1] = b
        edgeParity[slot] ^= 1
        openEdges += edgeParity[slot] == 1 ? 1 : -1
    }

    func indexAt(_ i: Int) -> Int {
        guard let index else { return i }
        return Int(index.getX(i).rounded())
    }

    var i = 0
    while i + 2 < count {
        let a = vertexIds[indexAt(i)]
        let b = vertexIds[indexAt(i + 1)]
        let c = vertexIds[indexAt(i + 2)]
        i += 3
        if a == b || b == c || c == a { continue }
        toggleEdge(a, b)
        toggleEdge(b, c)
        toggleEdge(c, a)
    }
    return openEdges == 0
}

private func vxgiIMul(_ a: Int32, _ b: Int32) -> Int32 {
    Int32(truncatingIfNeeded: Int64(a) * Int64(b))
}

@MainActor
private func vxgiFacesOutwards(_ geometry: BufferGeometry) -> Bool {
    guard let position = geometry.getAttribute("position"), position.count > 0 else { return false }
    let index = geometry.index
    let count = index?.count ?? position.count
    let minX = position.getX(0)
    let minY = position.getY(0)
    let minZ = position.getZ(0)
    var volume: CGFloat = 0
    var i = 0
    while i + 2 < count {
        let ia = index != nil ? Int(index!.getX(i).rounded()) : i
        let ib = index != nil ? Int(index!.getX(i + 1).rounded()) : i + 1
        let ic = index != nil ? Int(index!.getX(i + 2).rounded()) : i + 2
        let a = Vector3(
            position.getX(ia) - minX,
            position.getY(ia) - minY,
            position.getZ(ia) - minZ,
        )
        let b = Vector3(
            position.getX(ib) - minX,
            position.getY(ib) - minY,
            position.getZ(ib) - minZ,
        )
        let c = Vector3(
            position.getX(ic) - minX,
            position.getY(ic) - minY,
            position.getZ(ic) - minZ,
        )
        var bc = Vector3()
        bc.crossVectors(b, c)
        volume += a.dot(bc)
        i += 3
    }
    return volume > 0
}

@MainActor
private func vxgiFillInterior(
    geometry: BufferGeometry,
    matrix: Matrix4,
    boundsMin: Vector3,
    voxelSize: CGFloat,
    gridX: Int,
    gridY: Int,
    gridZ: Int,
    target: inout [UInt8],
) {
    guard let position = geometry.getAttribute("position"), voxelSize > 0 else { return }
    let index = geometry.index
    let count = index?.count ?? position.count
    let invSubVoxel = 2 / voxelSize
    let columnsY = gridY * 2
    let columnsZ = gridZ * 2
    let length = gridX * 2
    var columns: [Int: [CGFloat]] = [:]

    func indexAt(_ i: Int) -> Int {
        guard let index else { return i }
        return Int(index.getX(i).rounded())
    }

    var i = 0
    while i + 2 < count {
        let ia = indexAt(i)
        let ib = indexAt(i + 1)
        let ic = indexAt(i + 2)
        i += 3
        var a = Vector3(position.getX(ia), position.getY(ia), position.getZ(ia))
        a.applyMatrix4(matrix)
        a.sub(boundsMin)
        a.multiplyScalar(invSubVoxel)
        var b = Vector3(position.getX(ib), position.getY(ib), position.getZ(ib))
        b.applyMatrix4(matrix)
        b.sub(boundsMin)
        b.multiplyScalar(invSubVoxel)
        var c = Vector3(position.getX(ic), position.getY(ic), position.getZ(ic))
        c.applyMatrix4(matrix)
        c.sub(boundsMin)
        c.multiplyScalar(invSubVoxel)
        let area = vxgiEdgeFunction(a, b, c.y, c.z)
        if area == 0 { continue }
        if area < 0 {
            let swapValue = b
            b = c
            c = swapValue
        }
        let minY = min(a.y, min(b.y, c.y))
        let maxY = max(a.y, max(b.y, c.y))
        let minZ = min(a.z, min(b.z, c.z))
        let maxZ = max(a.z, max(b.z, c.z))
        let j0 = max(Int(ceil(minY - 0.5)), 0)
        let j1 = min(Int(floor(maxY - 0.5)), columnsY - 1)
        let k0 = max(Int(ceil(minZ - 0.5)), 0)
        let k1 = min(Int(floor(maxZ - 0.5)), columnsZ - 1)
        guard j0 <= j1, k0 <= k1 else { continue }
        for k in k0...k1 {
            for j in j0...j1 {
                let y = CGFloat(j) + 0.5
                let z = CGFloat(k) + 0.5
                let wa = vxgiEdgeFunction(b, c, y, z)
                let wb = vxgiEdgeFunction(c, a, y, z)
                let wc = vxgiEdgeFunction(a, b, y, z)
                if vxgiIsInside(wa, b, c), vxgiIsInside(wb, c, a), vxgiIsInside(wc, a, b) {
                    let column = j + k * columnsY
                    let crossing = (wa * a.x + wb * b.x + wc * c.x) / (wa + wb + wc)
                    columns[column, default: []].append(crossing)
                }
            }
        }
    }

    for column in columns.keys.sorted() {
        guard let crossings = columns[column], crossings.count % 2 == 0 else { continue }
        let sorted = crossings.sorted()
        let j = column % columnsY
        let k = (column - j) / columnsY
        let offset = gridX * ((j >> 1) + gridY * (k >> 1))
        let bitsYZ = ((j & 1) << 1) | ((k & 1) << 2)
        var n = 0
        while n < sorted.count {
            let i0 = max(Int(ceil(sorted[n] - 0.5)), 0)
            let i1 = min(Int(ceil(sorted[n + 1] - 0.5)), length)
            if i0 < i1 {
                for x in i0..<i1 {
                    let index = offset + (x >> 1)
                    guard index >= 0, index < target.count else { continue }
                    target[index] |= UInt8(1 << ((x & 1) | bitsYZ))
                }
            }
            n += 2
        }
    }
}

private func vxgiEdgeFunction(_ a: Vector3, _ b: Vector3, _ y: CGFloat, _ z: CGFloat) -> CGFloat {
    (a.y - y) * (b.z - z) - (a.z - z) * (b.y - y)
}

private func vxgiIsInside(_ w: CGFloat, _ a: Vector3, _ b: Vector3) -> Bool {
    if w != 0 { return w > 0 }
    let dz = b.z - a.z
    return dz < 0 || (dz == 0 && b.y > a.y)
}

// MARK: - Volume

/// Holds the voxel representation of a scene for voxel cone tracing.
///
/// The volume stores an anisotropic opacity mip chain, a direct radiance level, and a
/// radiance mip chain with cached indirect bounces. The native implementation runs the
/// voxelization, filtering, light injection, and bounce passes on the CPU.
///
/// ```js
/// const volume = new VXGIVolume( 128 );
/// volume.update( renderer, scene );
/// ```
///
/// ```swift
/// let volume = VXGIVolume(resolution: 128)
/// volume.update(renderer, scene)
/// ```
@MainActor
public final class VXGIVolume {
    /// Number of voxels along the longest axis of the bounds.
    public var resolution: Int

    /// The requested world-space bounds. If empty, the bounds are computed from the scene.
    public var bounds: Box3

    /// The effective world-space bounds of the voxel grid.
    public private(set) var worldBounds: Box3

    /// Only meshes that pass this layer test are voxelized.
    public var layers: Layers

    /// Number of cached indirect bounces stored in the volume.
    public var bounces: Int

    /// Triangles with a lower opacity are not voxelized.
    public var minOpacity: CGFloat

    /// Whether coarser radiance levels are filtered directionally.
    public var directionalRadiance: Bool

    /// Maximum number of lights injected into the volume.
    public var maxLights: Int

    /// Set to `true` to re-voxelize the scene in the next update.
    public var needsUpdate: Bool

    /// Set to `true` to re-inject lighting in the next update.
    public var lightingNeedsUpdate: Bool

    /// Maximum cone length in world units. `0` means unbounded.
    public var maxDistance: CGFloat

    /// Step size relative to the texel size of the sampled mip level.
    public var stepScale: CGFloat

    /// Aperture in degrees of visibility cones traced towards lights.
    public var shadowConeAngle: CGFloat

    /// Aperture in degrees of the cones used for cached bounces.
    public var bounceConeAngle: CGFloat

    /// The minimum corner of the volume.
    public var boundsMinNode: Vector3

    /// The size of the volume.
    public var volumeSizeNode: Vector3

    /// The size of a voxel.
    public var voxelSizeNode: CGFloat

    /// The highest valid mip level of the voxel textures.
    public var maxLevelNode: CGFloat

    /// The per-axis opacity and occupancy mip chain.
    public let opacityNode: VXGITexture3D

    /// The premultiplied radiance mip chain.
    public let radianceNode: VXGITexture3D

    /// The directional radiance texture for the coarser levels.
    public let directionalNode: VXGITexture3D

    /// The width of one direction block of the directional texture in texels.
    public var directionalWidthNode: CGFloat

    /// The effective maximum cone length in world units.
    public var traceDistanceNode: CGFloat {
        maxDistance > 0 ? maxDistance : 1e10
    }

    /// The voxel grid dimensions.
    public private(set) var gridSize: Vector3 = Vector3()

    /// The number of mip levels.
    public private(set) var levels: Int = 1

    /// The total number of voxels at level zero.
    public private(set) var voxelCount: Int = 0

    /// Whether the grid resources are allocated.
    public private(set) var isAllocated: Bool = false

    /// The number of collected triangle records.
    public private(set) var triangleCount: Int = 0

    /// The collected triangle records.
    public private(set) var triangleData: [CGFloat] = []

    /// The 2x2x2 sub-voxel occupancy bits of every voxel.
    public private(set) var occupancy: [UInt32] = []

    /// The triangle identifier of every occupied voxel.
    public private(set) var triangleIds: [UInt32] = []

    /// The solid interior sub-voxel bits.
    public private(set) var solidVoxels: [UInt8] = []

    let pingPongRadianceNode = VXGITexture3D()
    let pingPongDirectionalNode = VXGITexture3D()
    let directNode = VXGITexture3D()
    var normalNode: VXGITexture3D?

    private var _directional = false
    private var lights: [VXGILight] = []
    private var lightKey = ""

    /// Creates a new volume.
    public init(resolution: Int = 128) {
        self.resolution = resolution
        bounds = Box3()
        worldBounds = Box3()
        layers = Layers()
        bounces = 1
        minOpacity = 0.1
        directionalRadiance = false
        maxLights = 8
        needsUpdate = true
        lightingNeedsUpdate = true
        maxDistance = 0
        stepScale = 0.5
        shadowConeAngle = 10
        bounceConeAngle = 60
        boundsMinNode = Vector3()
        volumeSizeNode = Vector3(1, 1, 1)
        voxelSizeNode = 1
        maxLevelNode = 0
        opacityNode = VXGITexture3D()
        radianceNode = VXGITexture3D()
        directionalNode = VXGITexture3D()
        directionalWidthNode = 1
        opacityNode.name = "VXGI.Opacity"
        radianceNode.name = "VXGI.Radiance"
        directionalNode.name = "VXGI.Directional"
        pingPongRadianceNode.name = "VXGI.RadiancePingPong"
        pingPongDirectionalNode.name = "VXGI.DirectionalPingPong"
        directNode.name = "VXGI.Direct"
    }

    /// Creates a new volume.
    public convenience init(_ resolution: Int) {
        self.init(resolution: resolution)
    }

    /// Updates the volume. Voxelizes the scene when needed and injects lighting when needed.
    ///
    /// ```js
    /// volume.update( renderer, scene );
    /// ```
    ///
    /// ```swift
    /// volume.update(renderer, scene)
    /// ```
    public func update(_ renderer: MetalRenderer, _ scene: Scene) {
        updateInternal(scene, shadowMapsEnabled: renderer.shadowMap.enabled)
    }

    /// Updates the volume. Voxelizes the scene when needed and injects lighting when needed.
    public func update(renderer: MetalRenderer, scene: Scene) {
        update(renderer, scene)
    }

    /// Updates the volume without a renderer.
    public func update(_ scene: Scene) {
        updateInternal(scene, shadowMapsEnabled: false)
    }

    /// Updates the volume without a renderer.
    public func update(scene: Scene) {
        update(scene)
    }

    private func updateInternal(_ scene: Scene, shadowMapsEnabled: Bool) {
        if scene.matrixWorldAutoUpdate {
            scene.updateMatrixWorld()
        }
        if needsUpdate || !isAllocated || _directional != directionalRadiance {
            voxelize(scene)
            needsUpdate = false
            lightingNeedsUpdate = true
        }
        let key = collectLights(scene, shadowMapsEnabled: shadowMapsEnabled)
        if lightingNeedsUpdate || key != lightKey {
            lightKey = key
            updateLighting()
            lightingNeedsUpdate = false
        }
    }

    /// Frees the internal voxel data.
    public func dispose() {
        opacityNode.replace(mips: [VXGITexture3D.Mip.zero(width: 1, height: 1, depth: 1)])
        radianceNode.replace(mips: [VXGITexture3D.Mip.zero(width: 1, height: 1, depth: 1)])
        directionalNode.replace(mips: [VXGITexture3D.Mip.zero(width: 1, height: 1, depth: 1)])
        pingPongRadianceNode.replace(mips: [VXGITexture3D.Mip.zero(width: 1, height: 1, depth: 1)])
        pingPongDirectionalNode.replace(mips: [VXGITexture3D.Mip.zero(width: 1, height: 1, depth: 1)])
        directNode.replace(mips: [VXGITexture3D.Mip.zero(width: 1, height: 1, depth: 1)])
        normalNode = nil
        occupancy = []
        triangleIds = []
        solidVoxels = []
        triangleData = []
        triangleCount = 0
        voxelCount = 0
        isAllocated = false
    }

    // MARK: Voxelization

    private func voxelize(_ scene: Scene) {
        let exclude: [Object3D] = []
        var box: Box3
        if bounds.isEmpty() {
            box = computeSceneBounds(scene, layers: layers, exclude: exclude)
        } else {
            box = bounds.clone()
        }
        if box.isEmpty() {
            box.min.set(-1, -1, -1)
            box.max.set(1, 1, 1)
        }
        var size = Vector3()
        box.getSize(&size)
        let resolutionValue = max(8, resolution)
        var voxelSize = max(size.x, max(size.y, size.z)) / CGFloat(resolutionValue)
        if !(voxelSize > 0) { voxelSize = 1 }
        var levels = Int(floor(log2(CGFloat(resolutionValue)))) - 2
        levels = max(1, min(8, levels))
        let multiple = 1 << (levels - 1)
        func gridDim(_ extent: CGFloat) -> Int {
            let cells = Int(ceil(extent / voxelSize)) + 2
            return ((cells + multiple - 1) / multiple) * multiple
        }
        let gx = gridDim(size.x)
        let gy = gridDim(size.y)
        let gz = gridDim(size.z)
        levels = min(levels, Int(floor(log2(CGFloat(max(gx, gy))))) + 1)

        var minWorld = box.min.clone()
        minWorld.subScalar(voxelSize)
        var volumeSize = Vector3(CGFloat(gx), CGFloat(gy), CGFloat(gz))
        volumeSize.multiplyScalar(voxelSize)
        boundsMinNode = minWorld
        volumeSizeNode = volumeSize
        voxelSizeNode = voxelSize
        maxLevelNode = CGFloat(levels - 1)
        worldBounds.set(minWorld, vxgiAdd(minWorld, volumeSize))

        if !isAllocated
            || gridSize.x != CGFloat(gx)
            || gridSize.y != CGFloat(gy)
            || gridSize.z != CGFloat(gz)
            || self.levels != levels
            || _directional != directionalRadiance
        {
            allocateGrid(x: gx, y: gy, z: gz, levels: levels)
        }

        let volumeBox = Box3(boundsMinNode, vxgiAdd(boundsMinNode, volumeSizeNode))
        let collection = collectSceneTriangles(
            scene,
            options: VXGISceneCollectionOptions(
                bounds: volumeBox,
                layers: layers,
                exclude: exclude,
                subVoxelSize: voxelSize * 0.5,
                maxEdge: vxgiMaxEdgeSubvoxels,
                minOpacity: minOpacity,
            ),
        )
        triangleCount = collection.count
        triangleData = collection.data

        solidVoxels = [UInt8](repeating: 0, count: ((voxelCount + 3) / 4) * 4)
        if gridSize.x == CGFloat(gx), gridSize.y == CGFloat(gy), gridSize.z == CGFloat(gz) {
            computeSolidVoxels(
                scene,
                options: VXGISolidVoxelOptions(
                    boundsMin: boundsMinNode,
                    voxelSize: voxelSize,
                    gridSize: Vector3(CGFloat(gx), CGFloat(gy), CGFloat(gz)),
                    layers: layers,
                    exclude: exclude,
                ),
                target: &solidVoxels,
            )
        }
        occupancy = [UInt32](repeating: 0, count: voxelCount)
        triangleIds = [UInt32](repeating: 0, count: voxelCount)
        if triangleCount > 0 {
            voxelizeTriangles()
        }
        resolveOpacityLevelZero()
        buildOpacityMips()
    }

    private func allocateGrid(x: Int, y: Int, z: Int, levels: Int) {
        gridSize = Vector3(CGFloat(x), CGFloat(y), CGFloat(z))
        self.levels = levels
        voxelCount = x * y * z
        let directional = directionalRadiance
        _directional = directional
        directionalWidthNode = directional ? CGFloat((x + 1) / 2) : 1

        var opacityMips: [VXGITexture3D.Mip] = []
        opacityMips.reserveCapacity(levels)
        for level in 0..<levels {
            opacityMips.append(
                .zero(width: x >> level, height: y >> level, depth: z >> level)
            )
        }
        opacityNode.replace(mips: opacityMips)
        opacityNode.name = "VXGI.Opacity"

        let radianceLevels = directional ? 1 : levels
        let radianceMips = vxgiZeroMips(x: x, y: y, z: z, levels: radianceLevels)
        radianceNode.replace(mips: radianceMips)
        radianceNode.name = "VXGI.Radiance"
        pingPongRadianceNode.replace(mips: radianceMips)
        pingPongRadianceNode.name = "VXGI.RadiancePingPong"
        directNode.replace(mips: vxgiZeroMips(x: x, y: y, z: z, levels: 1))
        directNode.name = "VXGI.Direct"

        if directional {
            let hx = (x + 1) / 2
            let hy = (y + 1) / 2
            let hz = (z + 1) / 2
            let directionalLevels = max(levels - 1, 1)
            var directionalMips: [VXGITexture3D.Mip] = []
            directionalMips.reserveCapacity(directionalLevels)
            for level in 0..<directionalLevels {
                let blockWidth = max(1, hx >> level)
                let height = max(1, hy >> level)
                let depth = max(1, hz >> level)
                directionalMips.append(
                    .zero(width: 6 * blockWidth, height: height, depth: depth)
                )
            }
            directionalNode.replace(mips: directionalMips)
            directionalNode.name = "VXGI.Directional"
            pingPongDirectionalNode.replace(mips: directionalMips)
            pingPongDirectionalNode.name = "VXGI.DirectionalPingPong"
            normalNode = VXGITexture3D(mips: vxgiZeroMips(x: x, y: y, z: z, levels: 1))
            normalNode?.name = "VXGI.Normal"
        } else {
            directionalNode.replace(mips: [VXGITexture3D.Mip.zero(width: 6, height: 1, depth: 1)])
            directionalNode.name = "VXGI.Directional"
            pingPongDirectionalNode.replace(mips: [VXGITexture3D.Mip.zero(width: 1, height: 1, depth: 1)])
            normalNode = nil
        }
        occupancy = [UInt32](repeating: 0, count: voxelCount)
        triangleIds = [UInt32](repeating: 0, count: voxelCount)
        solidVoxels = [UInt8](repeating: 0, count: ((voxelCount + 3) / 4) * 4)
        isAllocated = true
    }

    private func voxelizeTriangles() {
        let gx = Int(gridSize.x.rounded())
        let gy = Int(gridSize.y.rounded())
        let gz = Int(gridSize.z.rounded())
        let invSubVoxel = 2 / voxelSizeNode
        let boundsMin = boundsMinNode
        let subSize = Vector3(CGFloat(gx * 2), CGFloat(gy * 2), CGFloat(gz * 2))
        let tris = triangleData
        let count = triangleCount

        for triangleIndex in 0..<count {
            let base = triangleIndex * TRIANGLE_STRIDE
            guard base + 12 < tris.count else { break }
            var p0 = Vector3(tris[base], tris[base + 1], tris[base + 2])
            p0.sub(boundsMin)
            p0.multiplyScalar(invSubVoxel)
            var p1 = Vector3(tris[base + 4], tris[base + 5], tris[base + 6])
            p1.sub(boundsMin)
            p1.multiplyScalar(invSubVoxel)
            var p2 = Vector3(tris[base + 8], tris[base + 9], tris[base + 10])
            p2.sub(boundsMin)
            p2.multiplyScalar(invSubVoxel)
            let n = vxgiCross(vxgiSub(p1, p0), vxgiSub(p2, p0))
            let anX = abs(n.x)
            let anY = abs(n.y)
            let anZ = abs(n.z)
            let isZ = anZ >= anX && anZ >= anY
            let isY = !isZ && anY >= anX
            func swizzle(_ v: Vector3) -> Vector3 {
                if isZ { return v }
                if isY { return Vector3(v.z, v.x, v.y) }
                return Vector3(v.y, v.z, v.x)
            }
            let q0 = swizzle(p0)
            let q1 = swizzle(p1)
            let q2 = swizzle(p2)
            let nq = swizzle(n)
            let sd = swizzle(subSize)
            let qminX = min(q0.x, min(q1.x, q2.x))
            let qminY = min(q0.y, min(q1.y, q2.y))
            let qminZ = min(q0.z, min(q1.z, q2.z))
            let qmaxX = max(q0.x, max(q1.x, q2.x))
            let qmaxY = max(q0.y, max(q1.y, q2.y))
            let qmaxZ = max(q0.z, max(q1.z, q2.z))
            let qmin = Vector3(qminX, qminY, qminZ)
            let qmax = Vector3(qmaxX, qmaxY, qmaxZ)
            let i0 = max(Int(floor(qmin.x)), 0)
            let i1 = min(Int(floor(qmax.x)), Int(sd.x) - 1)
            let j0 = max(Int(floor(qmin.y)), 0)
            let j1 = min(Int(floor(qmax.y)), Int(sd.y) - 1)
            guard i0 <= i1, j0 <= j1, abs(nq.z) > 0 else { continue }
            let areaSign: CGFloat = nq.z > 0 ? 1 : (nq.z < 0 ? -1 : 0)
            let e0 = vxgiMakeEdge(q0.x, q0.y, q1.x, q1.y, areaSign)
            let e1Edge = vxgiMakeEdge(q1.x, q1.y, q2.x, q2.y, areaSign)
            let e2Edge = vxgiMakeEdge(q2.x, q2.y, q0.x, q0.y, areaSign)
            let halfExtent = 0.5 * (abs(nq.x) + abs(nq.y)) / abs(nq.z)

            for i in i0...i1 {
                for j in j0...j1 {
                    let cx = CGFloat(i) + 0.5
                    let cy = CGFloat(j) + 0.5
                    let d0 = vxgiEdgeDot(e0, cx, cy)
                    let d1 = vxgiEdgeDot(e1Edge, cx, cy)
                    let d2 = vxgiEdgeDot(e2Edge, cx, cy)
                    guard d0 >= 0, d1 >= 0, d2 >= 0 else { continue }
                    let wc =
                        q0.z
                        - (nq.x * (cx - q0.x) + nq.y * (cy - q0.y)) / nq.z
                    let k0 = max(Int(floor(max(wc - halfExtent, qmin.z))), 0)
                    let k1 = min(Int(floor(min(wc + halfExtent, qmax.z))), Int(sd.z) - 1)
                    guard k0 <= k1 else { continue }
                    for k in k0...k1 {
                        let sx: Int
                        let sy: Int
                        let sz: Int
                        if isZ {
                            sx = i
                            sy = j
                            sz = k
                        } else if isY {
                            sx = j
                            sy = k
                            sz = i
                        } else {
                            sx = k
                            sy = i
                            sz = j
                        }
                        let vx = sx >> 1
                        let vy = sy >> 1
                        let vz = sz >> 1
                        let bit = (sx & 1) | ((sy & 1) << 1) | ((sz & 1) << 2)
                        let index = vx + gx * (vy + gy * vz)
                        guard index >= 0, index < voxelCount else { continue }
                        occupancy[index] |= UInt32(1) << UInt32(bit)
                        triangleIds[index] = UInt32(triangleIndex + 1)
                    }
                }
            }
        }
    }

    private func resolveOpacityLevelZero() {
        let gx = Int(gridSize.x.rounded())
        let gy = Int(gridSize.y.rounded())
        var values = [SIMD4<Double>](repeating: SIMD4<Double>(repeating: 0), count: voxelCount)
        for index in 0..<voxelCount {
            let x = index % gx
            let y = (index / gx) % gy
            let z = index / (gx * gy)
            let solidBits = UInt32(solidVoxels[index])
            let bits = occupancy[index] | solidBits
            let opacityX = vxgiCoverage(bits, 0x03, 0x0C, 0x30, 0xC0)
            let opacityY = vxgiCoverage(bits, 0x05, 0x0A, 0x50, 0xA0)
            let opacityZ = vxgiCoverage(bits, 0x11, 0x22, 0x44, 0x88)
            let occupied = CGFloat(bits.nonzeroBitCount) / 8
            values[(z * gy + y) * gx + x] = SIMD4<Double>(opacityX, opacityY, opacityZ, occupied)
        }
        opacityNode.mips[0].values = values
    }

    private func buildOpacityMips() {
        guard levels > 1 else { return }
        let gx = Int(gridSize.x.rounded())
        let gy = Int(gridSize.y.rounded())
        let gz = Int(gridSize.z.rounded())
        for level in 1..<levels {
            let w = gx >> level
            let h = gy >> level
            let d = gz >> level
            let sourceValues = opacityNode.mips[level - 1].values
            let sourceW = gx >> (level - 1)
            let sourceH = gy >> (level - 1)
            var out = [SIMD4<Double>](repeating: SIMD4<Double>(repeating: 0), count: w * h * d)
            for z in 0..<d {
                for y in 0..<h {
                    for x in 0..<w {
                        let baseX = x * 2
                        let baseY = y * 2
                        let baseZ = z * 2
                        var children = [SIMD4<Double>](repeating: SIMD4<Double>(repeating: 0), count: 8)
                        for c in 0..<8 {
                            let cx = c & 1
                            let cy = (c >> 1) & 1
                            let cz = (c >> 2) & 1
                            children[c] =
                                sourceValues[
                                    ((baseZ + cz) * sourceH + (baseY + cy)) * sourceW + (baseX + cx)
                                ]
                        }
                        var opacityX: CGFloat = 0
                        var opacityY: CGFloat = 0
                        var opacityZ: CGFloat = 0
                        var occupied: CGFloat = 0
                        for a in 0..<2 {
                            for b in 0..<2 {
                                opacityX += vxgiCombine(
                                    children[a * 2 + b * 4].x,
                                    children[1 + a * 2 + b * 4].x,
                                )
                                opacityY += vxgiCombine(
                                    children[a + b * 4].y,
                                    children[a + 1 * 2 + b * 4].y,
                                )
                                opacityZ += vxgiCombine(
                                    children[a + b * 2].z,
                                    children[a + b * 2 + 4].z,
                                )
                            }
                        }
                        for c in 0..<8 { occupied += children[c].w }
                        out[(z * h + y) * w + x] = SIMD4<Double>(
                            opacityX * 0.25,
                            opacityY * 0.25,
                            opacityZ * 0.25,
                            occupied * 0.125,
                        )
                    }
                }
            }
            opacityNode.mips[level].values = out
        }
    }

    // MARK: Lighting

    private func collectLights(_ scene: Scene, shadowMapsEnabled: Bool) -> String {
        var collected: [VXGILight] = []
        if maxLights > 0 {
            scene.traverseVisible { object in
                guard collected.count < self.maxLights, let light = object as? Light else { return }
                let type: Int
                if let directional = light as? DirectionalLight {
                    type = 0
                    var position = Vector3()
                    position.setFromMatrixPosition(light.matrixWorld)
                    var targetPosition = Vector3()
                    targetPosition.setFromMatrixPosition(directional.target.matrixWorld)
                    var direction = vxgiSub(position, targetPosition)
                    direction.normalize()
                    collected.append(
                        VXGILight(
                            type: type,
                            position: position,
                            direction: direction,
                            distance: 0,
                            color: Vector3(
                                light.color.r * light.intensity,
                                light.color.g * light.intensity,
                                light.color.b * light.intensity,
                            ),
                            decay: 2,
                            cosOuter: 0,
                            cosInner: 0,
                        )
                    )
                } else if let spot = light as? SpotLight {
                    type = 2
                    var position = Vector3()
                    position.setFromMatrixPosition(light.matrixWorld)
                    var targetPosition = Vector3()
                    targetPosition.setFromMatrixPosition(spot.target.matrixWorld)
                    var direction = vxgiSub(targetPosition, position)
                    direction.normalize()
                    collected.append(
                        VXGILight(
                            type: type,
                            position: position,
                            direction: direction,
                            distance: spot.distance,
                            color: Vector3(
                                light.color.r * light.intensity,
                                light.color.g * light.intensity,
                                light.color.b * light.intensity,
                            ),
                            decay: spot.decay,
                            cosOuter: cos(spot.angle),
                            cosInner: cos(spot.angle * (1 - spot.penumbra)),
                        )
                    )
                } else if let point = light as? PointLight {
                    type = 1
                    var position = Vector3()
                    position.setFromMatrixPosition(light.matrixWorld)
                    collected.append(
                        VXGILight(
                            type: type,
                            position: position,
                            direction: Vector3(),
                            distance: point.distance,
                            color: Vector3(
                                light.color.r * light.intensity,
                                light.color.g * light.intensity,
                                light.color.b * light.intensity,
                            ),
                            decay: point.decay,
                            cosOuter: 0,
                            cosInner: 0,
                        )
                    )
                }
            }
        }
        lights = collected
        var key = shadowMapsEnabled ? "S" : "N"
        for light in collected {
            key += "|\(light.type),\(vxgiQuantize(light.position.x, 1000)),"
            key += "\(vxgiQuantize(light.position.y, 1000)),\(vxgiQuantize(light.position.z, 1000)),"
            key += "\(vxgiQuantize(light.direction.x, 10000)),\(vxgiQuantize(light.direction.y, 10000)),"
            key += "\(vxgiQuantize(light.direction.z, 10000)),\(vxgiQuantize(light.distance, 1000)),"
            key += "\(vxgiQuantize(light.color.x, 1000)),\(vxgiQuantize(light.color.y, 1000)),"
            key += "\(vxgiQuantize(light.color.z, 1000)),\(vxgiQuantize(light.decay, 1000)),"
            key += "\(vxgiQuantize(light.cosOuter, 10000)),\(vxgiQuantize(light.cosInner, 10000))"
        }
        key += "|\(bounces),\(vxgiQuantize(bounceConeAngle, 1000)),"
        key += "\(vxgiQuantize(shadowConeAngle, 1000)),\(vxgiQuantize(stepScale, 1000)),"
        key += "\(vxgiQuantize(maxDistance, 1000))"
        return key
    }

    private func updateLighting() {
        let bounceCount = max(0, bounces)
        var index = bounceCount % 2
        injectLighting(to: index)
        computeRadianceMips(index)
        for _ in 0..<bounceCount {
            let target = 1 - index
            computeBounce(source: index, target: target)
            computeRadianceMips(target)
            index = target
        }
    }

    private func injectLighting(to index: Int) {
        let gx = Int(gridSize.x.rounded())
        let gy = Int(gridSize.y.rounded())
        let voxelSize = voxelSizeNode
        let destination = index == 0 ? radianceNode : pingPongRadianceNode
        let tracer = createConeTracer(self, options: VXGIConeTracerOptions(maxSteps: 256))
        let tanHalfAngle = tan(vxgiDegToRad(shadowConeAngle * 0.5))
        let invPi = 1 / CGFloat.pi
        var directValues = directNode.mips[0].values
        var radianceValues = destination.mips[0].values
        var normalValues = normalNode?.mips[0].values

        for idx in 0..<voxelCount {
            let bits = occupancy[idx]
            var result = SIMD4<Double>(repeating: 0)
            var encodedNormal = SIMD4<Double>(repeating: 0)
            let triangleId = triangleIds[idx]
            if bits != 0, triangleId != 0 {
                let x = idx % gx
                let y = (idx / gx) % gy
                let z = idx / (gx * gy)
                if let surface = vxgiSurface(coords: (x, y, z), triangleId: triangleId) {
                    encodedNormal = SIMD4<Double>(
                        surface.normal.x * 0.5 + 0.5,
                        surface.normal.y * 0.5 + 0.5,
                        surface.normal.z * 0.5 + 0.5,
                        1,
                    )
                    var irradiance = Vector3()
                    for light in lights {
                        var lightDirection: Vector3
                        var lightDistance: CGFloat = 1e10
                        var attenuation: CGFloat = 1
                        if light.type == 0 {
                            lightDirection = light.direction
                        } else {
                            let lightVector = vxgiSub(light.position, surface.position)
                            lightDistance = lightVector.length()
                            if lightDistance > 0 {
                                lightDirection = vxgiScale(lightVector, 1 / lightDistance)
                            } else {
                                lightDirection = Vector3()
                            }
                            attenuation = vxgiDistanceAttenuation(
                                distance: lightDistance,
                                cutoff: light.distance,
                                decay: light.decay,
                            )
                            if light.type == 2 {
                                let axisDot =
                                    -(light.direction.x * lightDirection.x
                                    + light.direction.y * lightDirection.y
                                    + light.direction.z * lightDirection.z)
                                attenuation *= vxgiSmoothstep(light.cosOuter, light.cosInner, axisDot)
                            }
                        }
                        let rawNdl =
                            surface.normal.x * lightDirection.x
                            + surface.normal.y * lightDirection.y
                            + surface.normal.z * lightDirection.z
                        let ndl = surface.side == 2 ? abs(rawNdl) : max(rawNdl, 0)
                        guard ndl > 0, attenuation > 0 else { continue }
                        let origin = vxgiAdd(
                            surface.position,
                            vxgiScale(surface.normal, voxelSize * 1.5),
                        )
                        let occlusion = tracer(
                            origin,
                            lightDirection,
                            tanHalfAngle,
                            lightDistance - voxelSize,
                        )
                        let visibility = 1 - occlusion.alpha
                        let scale = attenuation * ndl * visibility
                        irradiance.x += light.color.x * scale
                        irradiance.y += light.color.y * scale
                        irradiance.z += light.color.z * scale
                    }
                    let radianceR = surface.albedo.x * irradiance.x * invPi + surface.emissive.x
                    let radianceG = surface.albedo.y * irradiance.y * invPi + surface.emissive.y
                    let radianceB = surface.albedo.z * irradiance.z * invPi + surface.emissive.z
                    let occupied = CGFloat(bits.nonzeroBitCount) / 8
                    result = SIMD4<Double>(
                        radianceR * occupied,
                        radianceG * occupied,
                        radianceB * occupied,
                        occupied,
                    )
                }
            }
            directValues[idx] = result
            radianceValues[idx] = result
            if normalNode != nil {
                normalValues?[idx] = encodedNormal
            }
        }
        directNode.mips[0].values = directValues
        destination.mips[0].values = radianceValues
        if let normalValues {
            normalNode?.mips[0].values = normalValues
        }
    }

    private func computeBounce(source: Int, target: Int) {
        let gx = Int(gridSize.x.rounded())
        let gy = Int(gridSize.y.rounded())
        let voxelSize = voxelSizeNode
        let sourceRadiance = source == 0 ? radianceNode : pingPongRadianceNode
        let targetRadiance = target == 0 ? radianceNode : pingPongRadianceNode
        let sourceDirectional: VXGITexture3D? =
            _directional
            ? (source == 0 ? directionalNode : pingPongDirectionalNode)
            : nil
        let tracer = createConeTracer(
            self,
            options: VXGIConeTracerOptions(
                radianceNode: sourceRadiance,
                directionalNode: sourceDirectional,
                maxSteps: 128,
            ),
        )
        let tanHalfAngle = tan(vxgiDegToRad(bounceConeAngle * 0.5))
        let directValues = directNode.mips[0].values
        let traceDistance = traceDistanceNode
        var output = [SIMD4<Double>](repeating: SIMD4<Double>(repeating: 0), count: voxelCount)
        for idx in 0..<voxelCount {
            let bits = occupancy[idx]
            let triangleId = triangleIds[idx]
            var result = SIMD4<Double>(repeating: 0)
            if bits != 0, triangleId != 0 {
                let x = idx % gx
                let y = (idx / gx) % gy
                let z = idx / (gx * gy)
                if let surface = vxgiSurface(coords: (x, y, z), triangleId: triangleId) {
                    let direct = directValues[idx]
                    let rotation = vxgiHash(UInt32(truncatingIfNeeded: idx))
                    let origin = vxgiAdd(
                        surface.position,
                        vxgiScale(surface.normal, voxelSize * 1.5),
                    )
                    let gathered = gather(
                        tracer,
                        origin,
                        surface.normal,
                        vxgiBounceConeCount,
                        tanHalfAngle,
                        traceDistance,
                        rotation,
                        0.5,
                    )
                    let bounceX = surface.albedo.x * gathered.color.x
                    let bounceY = surface.albedo.y * gathered.color.y
                    let bounceZ = surface.albedo.z * gathered.color.z
                    result = SIMD4<Double>(
                        direct.x + bounceX * direct.w,
                        direct.y + bounceY * direct.w,
                        direct.z + bounceZ * direct.w,
                        direct.w,
                    )
                }
            }
            output[idx] = result
        }
        targetRadiance.mips[0].values = output
    }

    private func computeRadianceMips(_ index: Int) {
        if _directional {
            let radiance = index == 0 ? radianceNode : pingPongRadianceNode
            let directional = index == 0 ? directionalNode : pingPongDirectionalNode
            computeDirectionalMips(radiance: radiance, directional: directional)
        } else {
            let radiance = index == 0 ? radianceNode : pingPongRadianceNode
            computeIsotropicRadianceMips(radiance)
        }
    }

    private func computeIsotropicRadianceMips(_ radiance: VXGITexture3D) {
        guard levels > 1 else { return }
        let gx = Int(gridSize.x.rounded())
        let gy = Int(gridSize.y.rounded())
        let gz = Int(gridSize.z.rounded())
        for level in 1..<levels {
            let w = gx >> level
            let h = gy >> level
            let d = gz >> level
            let sourceW = gx >> (level - 1)
            let sourceH = gy >> (level - 1)
            let source = radiance.mips[level - 1].values
            var out = [SIMD4<Double>](repeating: SIMD4<Double>(repeating: 0), count: w * h * d)
            for z in 0..<d {
                for y in 0..<h {
                    for x in 0..<w {
                        var sum = SIMD4<Double>(repeating: 0)
                        for cz in 0..<2 {
                            for cy in 0..<2 {
                                for cx in 0..<2 {
                                    let index =
                                        (((z * 2 + cz) * sourceH + (y * 2 + cy)) * sourceW
                                            + (x * 2 + cx))
                                    sum += source[index]
                                }
                            }
                        }
                        out[(z * h + y) * w + x] = sum * SIMD4<Double>(repeating: 0.125)
                    }
                }
            }
            radiance.mips[level].values = out
        }
    }

    private func computeDirectionalMips(radiance: VXGITexture3D, directional: VXGITexture3D) {
        guard levels > 1, let normalNode else { return }
        let gx = Int(gridSize.x.rounded())
        let gy = Int(gridSize.y.rounded())
        let gz = Int(gridSize.z.rounded())
        let normalValues = normalNode.mips[0].values
        let opacityValues = opacityNode.mips

        for level in 1..<levels {
            let w = gx >> level
            let h = gy >> level
            let d = gz >> level
            let targetMip = directional.mips[level - 1]
            let targetW = targetMip.width
            let targetH = targetMip.height
            var out = [SIMD4<Double>](repeating: SIMD4<Double>(repeating: 0), count: targetW * targetH * d)
            let opW = gx >> (level - 1)
            let opH = gy >> (level - 1)
            let opValues = opacityValues[level - 1].values
            let sourceW = gx
            let sourceH = gy
            let radianceValues = radiance.mips[0].values
            let sourceDirectional = level > 1 ? directional.mips[level - 2] : nil
            let sourceDirValues = sourceDirectional?.values
            let sourceDirW = sourceDirectional?.width ?? 0
            let sourceDirH = sourceDirectional?.height ?? 0
            let blockWidth = w
            for z in 0..<d {
                for y in 0..<h {
                    for x in 0..<w {
                        let baseX = x * 2
                        let baseY = y * 2
                        let baseZ = z * 2
                        var childOpacity = [SIMD4<Double>](repeating: SIMD4<Double>(repeating: 0), count: 8)
                        var childNormal = [Vector3](repeating: Vector3(), count: 8)
                        var childRadiance = [SIMD4<Double>](repeating: SIMD4<Double>(repeating: 0), count: 8)
                        for c in 0..<8 {
                            let ox = c & 1
                            let oy = (c >> 1) & 1
                            let oz = (c >> 2) & 1
                            let bx = baseX + ox
                            let by = baseY + oy
                            let bz = baseZ + oz
                            childOpacity[c] = opValues[(bz * opH + by) * opW + bx]
                            if level == 1 {
                                let normalIndex = (bz * sourceH + by) * sourceW + bx
                                let encoded = normalValues[normalIndex]
                                childNormal[c] = Vector3(
                                    encoded.x * 2 - 1,
                                    encoded.y * 2 - 1,
                                    encoded.z * 2 - 1,
                                )
                                childRadiance[c] = radianceValues[normalIndex]
                            }
                        }
                        for direction in 0..<6 {
                            let axis = vxgiDirections[direction].axis
                            let sign = vxgiDirections[direction].sign
                            var childValues = [SIMD4<Double>](repeating: SIMD4<Double>(repeating: 0), count: 8)
                            if level == 1 {
                                let tx = axis == 0 ? -sign : 0
                                let ty = axis == 1 ? -sign : 0
                                let tz = axis == 2 ? -sign : 0
                                for c in 0..<8 {
                                    let n = childNormal[c]
                                    let dotValue = n.x * tx + n.y * ty + n.z * tz
                                    let weight = vxgiSmoothstep(0, 0.3, dotValue)
                                    childValues[c] = childRadiance[c] * SIMD4<Double>(repeating: weight)
                                }
                            } else if let sourceDirValues {
                                let blockOffset = direction * blockWidth * 2
                                for c in 0..<8 {
                                    let ox = c & 1
                                    let oy = (c >> 1) & 1
                                    let oz = (c >> 2) & 1
                                    let sx = baseX + blockOffset + ox
                                    let sy = baseY + oy
                                    let sz = baseZ + oz
                                    childValues[c] = sourceDirValues[(sz * sourceDirH + sy) * sourceDirW + sx]
                                }
                            }
                            var sum = SIMD4<Double>(repeating: 0)
                            let frontBit = sign > 0 ? 0 : 1
                            for c in 0..<8 {
                                let axisBit = (c >> axis) & 1
                                if axisBit != frontBit { continue }
                                let front = c
                                let back = c ^ (1 << axis)
                                let opacity = vxgiComponent(childOpacity[front], axis)
                                sum +=
                                    childValues[front]
                                    + childValues[back] * SIMD4<Double>(repeating: 1 - opacity)
                            }
                            let outX = x + direction * blockWidth
                            let outIndex = (z * targetH + y) * targetW + outX
                            out[outIndex] = sum * SIMD4<Double>(repeating: 0.25)
                        }
                    }
                }
            }
            directional.mips[level - 1].values = out
        }
    }

    private func vxgiSurface(
        coords: (x: Int, y: Int, z: Int),
        triangleId: UInt32,
    ) -> VXGISurface? {
        guard triangleId > 0 else { return nil }
        let base = (Int(triangleId) - 1) * TRIANGLE_STRIDE
        let tris = triangleData
        guard base >= 0, base + TRIANGLE_STRIDE <= tris.count else { return nil }
        let a = Vector3(tris[base], tris[base + 1], tris[base + 2])
        let b = Vector3(tris[base + 4], tris[base + 5], tris[base + 6])
        let c = Vector3(tris[base + 8], tris[base + 9], tris[base + 10])
        var normal = vxgiCross(vxgiSub(b, a), vxgiSub(c, a))
        let length = normal.length()
        if length > 0 {
            normal.multiplyScalar(1 / length)
        }
        let side = Int(tris[base + 15].rounded())
        if side == 1 {
            normal.negate()
        }
        let voxelSize = voxelSizeNode
        let position = Vector3(
            boundsMinNode.x + (CGFloat(coords.x) + 0.5) * voxelSize,
            boundsMinNode.y + (CGFloat(coords.y) + 0.5) * voxelSize,
            boundsMinNode.z + (CGFloat(coords.z) + 0.5) * voxelSize,
        )
        let albedo = Vector3(tris[base + 12], tris[base + 13], tris[base + 14])
        let emissive = Vector3(tris[base + 16], tris[base + 17], tris[base + 18])
        return VXGISurface(
            position: position,
            normal: normal,
            albedo: albedo,
            side: side,
            emissive: emissive,
        )
    }
}

private struct VXGILight: Sendable {
    let type: Int
    let position: Vector3
    let direction: Vector3
    let distance: CGFloat
    let color: Vector3
    let decay: CGFloat
    let cosOuter: CGFloat
    let cosInner: CGFloat
}

private struct VXGISurface: Sendable {
    let position: Vector3
    let normal: Vector3
    let albedo: Vector3
    let side: Int
    let emissive: Vector3
}

private func vxgiAdd(_ a: Vector3, _ b: Vector3) -> Vector3 {
    Vector3(a.x + b.x, a.y + b.y, a.z + b.z)
}

private func vxgiSub(_ a: Vector3, _ b: Vector3) -> Vector3 {
    Vector3(a.x - b.x, a.y - b.y, a.z - b.z)
}

private func vxgiScale(_ a: Vector3, _ scalar: CGFloat) -> Vector3 {
    Vector3(a.x * scalar, a.y * scalar, a.z * scalar)
}

private func vxgiCross(_ a: Vector3, _ b: Vector3) -> Vector3 {
    Vector3(
        a.y * b.z - a.z * b.y,
        a.z * b.x - a.x * b.z,
        a.x * b.y - a.y * b.x,
    )
}

private struct VXGIEdge2D: Sendable {
    let ax: CGFloat
    let ay: CGFloat
    let nx: CGFloat
    let ny: CGFloat
    let bias: CGFloat
}

private func vxgiMakeEdge(
    _ ax: CGFloat,
    _ ay: CGFloat,
    _ bx: CGFloat,
    _ by: CGFloat,
    _ sign: CGFloat,
) -> VXGIEdge2D {
    let nx = (ay - by) * sign
    let ny = (bx - ax) * sign
    let bias = 0.5 * (abs(nx) + abs(ny))
    return VXGIEdge2D(ax: ax, ay: ay, nx: nx, ny: ny, bias: bias)
}

private func vxgiEdgeDot(_ edge: VXGIEdge2D, _ x: CGFloat, _ y: CGFloat) -> CGFloat {
    edge.nx * (x - edge.ax) + edge.ny * (y - edge.ay) + edge.bias
}

@MainActor
private func vxgiZeroMips(x: Int, y: Int, z: Int, levels: Int) -> [VXGITexture3D.Mip] {
    var result: [VXGITexture3D.Mip] = []
    result.reserveCapacity(max(levels, 1))
    for level in 0..<max(levels, 1) {
        result.append(
            .zero(width: x >> level, height: y >> level, depth: z >> level)
        )
    }
    return result
}

private func vxgiCoverage(
    _ bits: UInt32,
    _ m0: UInt32,
    _ m1: UInt32,
    _ m2: UInt32,
    _ m3: UInt32,
) -> CGFloat {
    var value: CGFloat = 0
    if (bits & m0) != 0 { value += 0.25 }
    if (bits & m1) != 0 { value += 0.25 }
    if (bits & m2) != 0 { value += 0.25 }
    if (bits & m3) != 0 { value += 0.25 }
    return value
}

private func vxgiCombine(_ a: CGFloat, _ b: CGFloat) -> CGFloat {
    1 - (1 - a) * (1 - b)
}

private func vxgiComponent(_ value: SIMD4<Double>, _ axis: Int) -> CGFloat {
    switch axis {
    case 0: return value.x
    case 1: return value.y
    default: return value.z
    }
}

private func vxgiFloatOption(_ options: [String: Any], _ key: String, _ defaultValue: CGFloat) -> CGFloat {
    if let value = options[key] as? CGFloat { return value }
    if let value = options[key] as? Double { return CGFloat(value) }
    if let value = options[key] as? NSNumber { return value.doubleValue }
    return defaultValue
}

private func vxgiQuantize(_ value: CGFloat, _ scale: CGFloat) -> Int {
    guard value.isFinite else { return 0 }
    return Int((value * scale).rounded())
}

private func vxgiDegToRad(_ degrees: CGFloat) -> CGFloat {
    degrees * CGFloat.pi / 180
}

private func vxgiSmoothstep(_ edge0: CGFloat, _ edge1: CGFloat, _ x: CGFloat) -> CGFloat {
    if edge0 == edge1 { return x >= edge1 ? 1 : 0 }
    let t = min(max((x - edge0) / (edge1 - edge0), 0), 1)
    return t * t * (3 - 2 * t)
}

private func vxgiDistanceAttenuation(distance: CGFloat, cutoff: CGFloat, decay: CGFloat) -> CGFloat {
    let falloff = 1 / max(pow(distance, decay), 0.01)
    if cutoff > 0 {
        let ratio = distance / cutoff
        let ratio2 = ratio * ratio
        let window = min(max(1 - ratio2 * ratio2, 0), 1)
        return falloff * window * window
    }
    return falloff
}

private func vxgiHash(_ seed: UInt32) -> CGFloat {
    let state = seed &* 747_796_405 &+ 2_891_336_453
    let shift = (state >> 28) &+ 4
    let word = ((state >> shift) ^ state) &* 277_803_737
    let result = (word >> 22) ^ word
    return CGFloat(result) * (1 / 4_294_967_296)
}

private func vxgiInterleavedGradientNoise(_ position: Vector2) -> CGFloat {
    let projection = position.x * 0.06711056 + position.y * 0.00583715
    let fracProjection = projection - floor(projection)
    let value = 52.9829189 * fracProjection
    return value - floor(value)
}

// MARK: - Cone tracing

/// The gathered radiance, accumulated occlusion, and distance-weighted AO of a cone.
@ThreeMemberwiseInit
public struct VXGIConeSample: Sendable {
    /// The mean radiance along the cone.
    @ThreeInit(default: Vector3(0, 0, 0))
    public var color: Vector3
    /// The accumulated occlusion.
    @ThreeInit(default: 0)
    public var alpha: CGFloat
    /// The distance-weighted ambient occlusion.
    @ThreeInit(default: 0)
    public var ao: CGFloat
}

/// Options for `createConeTracer`.
@ThreeMemberwiseInit
public struct VXGIConeTracerOptions: Sendable {
    /// The radiance texture to gather from. If `nil`, only occlusion is computed.
    @ThreeInit(default: nil)
    public var radianceNode: VXGITexture3D?
    /// The directional radiance texture of the coarser levels.
    @ThreeInit(default: nil)
    public var directionalNode: VXGITexture3D?
    /// Upper bound of steps per cone.
    @ThreeInit(default: 128)
    public var maxSteps: Int
}

/// A ray intersection with the bounds of a volume.
///
/// ```js
/// const { tEnter, tExit } = intersectVolume( volume, origin, direction );
/// ```
///
/// ```swift
/// let hit = intersectVolume(volume, origin, direction)
/// ```
@MainActor
public func intersectVolume(
    _ volume: VXGIVolume,
    _ origin: Vector3,
    _ direction: Vector3,
) -> (tEnter: CGFloat, tExit: CGFloat) {
    let boundsMin = volume.boundsMinNode
    let boundsMax = vxgiAdd(boundsMin, volume.volumeSizeNode)
    let safeX = abs(direction.x) < vxgiEpsilon ? vxgiEpsilon : direction.x
    let safeY = abs(direction.y) < vxgiEpsilon ? vxgiEpsilon : direction.y
    let safeZ = abs(direction.z) < vxgiEpsilon ? vxgiEpsilon : direction.z
    let invX = 1 / safeX
    let invY = 1 / safeY
    let invZ = 1 / safeZ
    let t0x = (boundsMin.x - origin.x) * invX
    let t0y = (boundsMin.y - origin.y) * invY
    let t0z = (boundsMin.z - origin.z) * invZ
    let t1x = (boundsMax.x - origin.x) * invX
    let t1y = (boundsMax.y - origin.y) * invY
    let t1z = (boundsMax.z - origin.z) * invZ
    let nearX = min(t0x, t1x)
    let nearY = min(t0y, t1y)
    let nearZ = min(t0z, t1z)
    let farX = max(t0x, t1x)
    let farY = max(t0y, t1y)
    let farZ = max(t0z, t1z)
    let tEnter = max(max(nearX, nearY), max(nearZ, 0))
    let tExit = min(min(farX, farY), farZ)
    return (tEnter, tExit)
}

/// A ray intersection with the bounds of a volume.
@MainActor
public func intersectVolume(
    _ volume: VXGIVolume,
    origin: Vector3,
    direction: Vector3,
) -> (tEnter: CGFloat, tExit: CGFloat) {
    intersectVolume(volume, origin, direction)
}

@MainActor
private func vxgiSampleDirectionalSIMD(
    _ volume: VXGIVolume,
    _ directionalNode: VXGITexture3D,
    _ uvw: SIMD3<Double>,
    _ level: CGFloat,
    _ direction: Vector3,
) -> SIMD4<Double> {
    let wx = direction.x * direction.x
    let wy = direction.y * direction.y
    let wz = direction.z * direction.z
    let halfTexel = exp2(ceil(level)) * 0.5 / max(volume.directionalWidthNode, vxgiEpsilon)
    let u = min(max(uvw.x, halfTexel), 1 - halfTexel)
    var result = SIMD4<Double>(repeating: 0)
    let components = (direction.x, direction.y, direction.z)
    for axis in 0..<3 {
        let component: CGFloat
        switch axis {
        case 0: component = components.0
        case 1: component = components.1
        default: component = components.2
        }
        let block = CGFloat(axis * 2 + (component < 0 ? 1 : 0))
        let blockU = (block + u) / 6
        let sample = directionalNode.sampleSIMD(SIMD3<Double>(blockU, uvw.y, uvw.z), level: level)
        let weight: CGFloat
        switch axis {
        case 0: weight = wx
        case 1: weight = wy
        default: weight = wz
        }
        result += sample * SIMD4<Double>(repeating: weight)
    }
    return result
}

/// Samples the directional radiance blocks along the three color components.
///
/// ```js
/// const radiance = sampleDirectional( volume, directionalNode, uvw, lod - 1, direction );
/// ```
///
/// ```swift
/// let radiance = sampleDirectional(volume, directionalNode, uvw, lod - 1, direction)
/// ```
@MainActor
public func sampleDirectional(
    _ volume: VXGIVolume,
    _ directionalNode: VXGITexture3D,
    _ uvw: Vector3,
    _ level: CGFloat,
    _ direction: Vector3,
) -> Vector4 {
    let value = vxgiSampleDirectionalSIMD(
        volume,
        directionalNode,
        SIMD3<Double>(uvw.x, uvw.y, uvw.z),
        level,
        direction,
    )
    return Vector4(value.x, value.y, value.z, value.w)
}

/// Samples the directional radiance blocks along the three color components.
@MainActor
public func sampleDirectional(
    _ volume: VXGIVolume,
    directionalNode: VXGITexture3D,
    uvw: Vector3,
    level: CGFloat,
    direction: Vector3,
) -> Vector4 {
    sampleDirectional(volume, directionalNode, uvw, level, direction)
}

/// Traces a cone through a voxel volume.
///
/// ```js
/// const trace = createConeTracer( volume, { radianceNode: volume.radianceNode } );
/// const cone = trace( origin, direction, tanHalfAngle, maxDistance );
/// ```
///
/// ```swift
/// let trace = createConeTracer(volume, options: VXGIConeTracerOptions(radianceNode: volume.radianceNode))
/// let cone = trace(origin, direction, tanHalfAngle, maxDistance)
/// ```
@MainActor
public struct VXGIConeTracer {
    /// The volume.
    public let volume: VXGIVolume
    /// Maximum number of steps per cone.
    public let maxSteps: Int
    private let radianceTexture: VXGITexture3D?
    private let directionalTexture: VXGITexture3D?

    init(volume: VXGIVolume, options: VXGIConeTracerOptions) {
        self.volume = volume
        maxSteps = options.maxSteps
        radianceTexture = options.radianceNode
        directionalTexture = options.directionalNode
    }

    /// Traces a cone and returns the gathered radiance, occlusion, and AO.
    public func callAsFunction(
        _ origin: Vector3,
        _ direction: Vector3,
        _ tanHalfAngle: CGFloat,
        _ maxDistance: CGFloat,
        _ aoDistance: CGFloat? = nil,
    ) -> VXGIConeSample {
        var color = Vector3()
        var alpha: CGFloat = 0
        var ao: CGFloat = 0
        let hit = intersectVolume(volume, origin, direction)
        let boundsMin = volume.boundsMinNode
        let volumeSize = volume.volumeSizeNode
        let voxelSize = volume.voxelSizeNode
        let maxLevel = volume.maxLevelNode
        let stepScale = volume.stepScale
        let directionWeights = (
            direction.x * direction.x,
            direction.y * direction.y,
            direction.z * direction.z,
        )
        let aoFalloff: CGFloat?
        if let aoDistance {
            aoFalloff = aoDistance > 0 ? 1 / max(aoDistance, vxgiEpsilon) : 0
        } else {
            aoFalloff = nil
        }
        var t = max(hit.tEnter, voxelSize)
        let limit = min(hit.tExit, maxDistance)
        if hit.tExit > t {
            for _ in 0..<maxSteps {
                if t >= limit || alpha >= 0.98 { break }
                let diameter = max(t * 2 * tanHalfAngle, voxelSize)
                let lod = min(max(log2(diameter / voxelSize), 0), maxLevel)
                let px = origin.x + direction.x * t
                let py = origin.y + direction.y * t
                let pz = origin.z + direction.z * t
                let uvw = SIMD3<Double>(
                    (px - boundsMin.x) / volumeSize.x,
                    (py - boundsMin.y) / volumeSize.y,
                    (pz - boundsMin.z) / volumeSize.z,
                )
                let opacity = volume.opacityNode.sampleSIMD(uvw, level: lod)
                let dotOpacity =
                    opacity.x * directionWeights.0
                    + opacity.y * directionWeights.1
                    + opacity.z * directionWeights.2
                let clampedOpacity = min(max(dotOpacity, 0), 1)
                let a = 1 - pow(1 - clampedOpacity, stepScale)
                let weight = a * (1 - alpha)
                if let radianceTexture {
                    let radiance: SIMD4<Double>
                    if let directionalTexture {
                        if lod < 1 {
                            radiance = radianceTexture.sampleSIMD(uvw, level: 0)
                        } else {
                            radiance = vxgiSampleDirectionalSIMD(
                                volume,
                                directionalTexture,
                                uvw,
                                lod - 1,
                                direction,
                            )
                        }
                    } else {
                        radiance = radianceTexture.sampleSIMD(uvw, level: lod)
                    }
                    let denominator = max(radiance.w, 1e-4)
                    color.x += radiance.x / denominator * weight
                    color.y += radiance.y / denominator * weight
                    color.z += radiance.z / denominator * weight
                }
                alpha += weight
                if let aoFalloff {
                    ao += a * (1 - ao) / (t * aoFalloff + 1)
                }
                t += voxelSize * exp2(lod) * stepScale
            }
        }
        return VXGIConeSample(color: color, alpha: alpha, ao: ao)
    }

    /// Traces a cone and returns the gathered radiance, occlusion, and AO.
    public func callAsFunction(
        origin: Vector3,
        direction: Vector3,
        tanHalfAngle: CGFloat,
        maxDistance: CGFloat,
        aoDistance: CGFloat? = nil,
    ) -> VXGIConeSample {
        callAsFunction(origin, direction, tanHalfAngle, maxDistance, aoDistance)
    }
}

/// Creates a cone tracing function for a voxel volume.
///
/// ```js
/// const trace = createConeTracer( volume, { radianceNode: volume.radianceNode } );
/// ```
///
/// ```swift
/// let trace = createConeTracer(volume, options: VXGIConeTracerOptions(radianceNode: volume.radianceNode))
/// ```
@MainActor
public func createConeTracer(
    _ volume: VXGIVolume,
    options: VXGIConeTracerOptions = VXGIConeTracerOptions(),
) -> VXGIConeTracer {
    VXGIConeTracer(volume: volume, options: options)
}

/// Creates a cone tracing function for a voxel volume.
@MainActor
public func createConeTracer(
    volume: VXGIVolume,
    options: VXGIConeTracerOptions = VXGIConeTracerOptions(),
) -> VXGIConeTracer {
    createConeTracer(volume, options: options)
}

/// The mean radiance and ambient occlusion of a cone gather.
@ThreeMemberwiseInit
public struct VXGIGatherResult: Sendable {
    /// The mean radiance of the cones.
    @ThreeInit(default: Vector3(0, 0, 0))
    public var color: Vector3
    /// The mean ambient occlusion of the cones.
    @ThreeInit(default: 0)
    public var ao: CGFloat
}

/// Traces stratified cosine-weighted cones around a normal and averages them.
///
/// ```js
/// const { color, ao } = gather( trace, origin, normal, 8, tanHalfAngle, maxDistance, rotation, elevation );
/// ```
///
/// ```swift
/// let result = gather(trace, origin, normal, 8, tanHalfAngle, maxDistance, rotation, elevation)
/// ```
@MainActor
public func gather(
    _ trace: VXGIConeTracer,
    _ origin: Vector3,
    _ normal: Vector3,
    _ coneCount: Int,
    _ tanHalfAngle: CGFloat,
    _ maxDistance: CGFloat,
    _ rotation: CGFloat,
    _ elevation: CGFloat,
    _ aoDistance: CGFloat? = nil,
) -> VXGIGatherResult {
    guard coneCount > 0 else { return VXGIGatherResult() }
    let up = abs(normal.y) < 0.99 ? Vector3(0, 1, 0) : Vector3(1, 0, 0)
    var tangent = vxgiCross(normal, up)
    tangent.normalize()
    let bitangent = vxgiCross(normal, tangent)
    var color = Vector3()
    var ao: CGFloat = 0
    let countFloat = CGFloat(coneCount)
    for cone in 0..<coneCount {
        let u1 = (CGFloat(cone) + elevation) / countFloat
        let u2 = vxgiFract(CGFloat(cone) * 0.618034 + rotation)
        let sinTheta = sqrt(u1)
        let cosTheta = sqrt(1 - u1)
        let phi = u2 * CGFloat.pi * 2
        let sinPhi = sin(phi)
        let cosPhi = cos(phi)
        var direction = Vector3(
            tangent.x * (cosPhi * sinTheta)
                + bitangent.x * (sinPhi * sinTheta)
                + normal.x * cosTheta,
            tangent.y * (cosPhi * sinTheta)
                + bitangent.y * (sinPhi * sinTheta)
                + normal.y * cosTheta,
            tangent.z * (cosPhi * sinTheta)
                + bitangent.z * (sinPhi * sinTheta)
                + normal.z * cosTheta,
        )
        direction.normalize()
        let sample = trace(origin, direction, tanHalfAngle, maxDistance, aoDistance)
        color.add(sample.color)
        if aoDistance != nil { ao += sample.ao }
    }
    let inverse = 1 / countFloat
    return VXGIGatherResult(
        color: vxgiScale(color, inverse),
        ao: ao * inverse,
    )
}

/// Traces stratified cosine-weighted cones around a normal and averages them.
@MainActor
public func gather(
    _ trace: VXGIConeTracer,
    origin: Vector3,
    normal: Vector3,
    coneCount: Int,
    tanHalfAngle: CGFloat,
    maxDistance: CGFloat,
    rotation: CGFloat,
    elevation: CGFloat,
    aoDistance: CGFloat? = nil,
) -> VXGIGatherResult {
    gather(
        trace,
        origin,
        normal,
        coneCount,
        tanHalfAngle,
        maxDistance,
        rotation,
        elevation,
        aoDistance,
    )
}

private func vxgiFract(_ value: CGFloat) -> CGFloat {
    value - floor(value)
}

// MARK: - Irradiance

/// Options for `vxgiIrradiance`.
@ThreeMemberwiseInit
public struct VXGIIrradianceOptions: Sendable {
    /// Number of cones per sample.
    @ThreeInit(default: 8)
    public var coneCount: Int
}

/// A world-space diffuse irradiance sampler for a prepared voxel volume.
///
/// ```js
/// const irradiance = vxgiIrradiance( volume, { coneCount: 8 } );
/// const color = irradiance( position, normal );
/// ```
///
/// ```swift
/// let irradiance = vxgiIrradiance(volume, coneCount: 8)
/// let color = irradiance(position, normal)
/// ```
@MainActor
public struct VXGIIrradianceSampler {
    /// The sampled volume.
    public let volume: VXGIVolume
    /// Number of cones per sample.
    public let coneCount: Int
    private let trace: VXGIConeTracer

    init(volume: VXGIVolume, coneCount: Int) {
        self.volume = volume
        self.coneCount = coneCount
        trace = createConeTracer(
            volume,
            options: VXGIConeTracerOptions(
                radianceNode: volume.radianceNode,
                directionalNode: volume.directionalRadiance ? volume.directionalNode : nil,
            ),
        )
    }

    /// Samples diffuse irradiance at a world position and normal.
    public func callAsFunction(
        _ position: Vector3,
        _ normal: Vector3,
        _ sample: CGFloat = 0,
    ) -> Vector3 {
        sampleIrradiance(position, normal, sample, screenCoordinate: nil)
    }

    /// Samples diffuse irradiance at a world position and normal.
    public func callAsFunction(
        position: Vector3,
        normal: Vector3,
        sample: CGFloat = 0,
    ) -> Vector3 {
        sampleIrradiance(position, normal, sample, screenCoordinate: nil)
    }

    /// Samples diffuse irradiance at a world position, normal, and screen coordinate.
    public func sampleIrradiance(
        _ position: Vector3,
        _ normal: Vector3,
        _ sample: CGFloat = 0,
        screenCoordinate: Vector2?,
    ) -> Vector3 {
        let coordinate = screenCoordinate ?? Vector2(position.x, position.y)
        let shift = Vector2(
            coordinate.x + sample * vxgiTemporalShift,
            coordinate.y + sample * vxgiTemporalShift,
        )
        let elevation = vxgiInterleavedGradientNoise(
            Vector2(shift.x + vxgiTemporalShift, shift.y + 3.14159)
        )
        let rotation = vxgiInterleavedGradientNoise(shift)
        let origin = vxgiAdd(
            position,
            vxgiScale(normal, volume.voxelSizeNode * 1.5),
        )
        let result = gather(
            trace,
            origin,
            normal,
            coneCount,
            tan(CGFloat.pi / 9),
            volume.traceDistanceNode,
            rotation,
            elevation,
        )
        return vxgiScale(result.color, CGFloat.pi)
    }
}

/// Creates a world-space diffuse irradiance sampler for a prepared voxel volume.
///
/// ```js
/// const irradiance = vxgiIrradiance( volume, { coneCount: 8 } );
/// ```
///
/// ```swift
/// let irradiance = vxgiIrradiance(volume, coneCount: 8)
/// ```
@MainActor
public func vxgiIrradiance(
    _ volume: VXGIVolume,
    coneCount: Int = 8,
) -> VXGIIrradianceSampler {
    VXGIIrradianceSampler(volume: volume, coneCount: coneCount)
}

/// Creates a world-space diffuse irradiance sampler for a prepared voxel volume.
@MainActor
public func vxgiIrradiance(
    _ volume: VXGIVolume,
    options: VXGIIrradianceOptions,
) -> VXGIIrradianceSampler {
    VXGIIrradianceSampler(volume: volume, coneCount: options.coneCount)
}

/// Creates a world-space diffuse irradiance sampler for a prepared voxel volume.
@MainActor
public func vxgiIrradiance(
    volume: VXGIVolume,
    coneCount: Int = 8,
) -> VXGIIrradianceSampler {
    VXGIIrradianceSampler(volume: volume, coneCount: coneCount)
}

// MARK: - VXGI node

/// One evaluated GI and AO sample.
@ThreeMemberwiseInit
public struct VXGISample: Sendable {
    /// The indirect diffuse irradiance.
    @ThreeInit(default: Vector3(0, 0, 0))
    public var color: Vector3
    /// The ambient occlusion visibility.
    @ThreeInit(default: 1)
    public var ao: CGFloat

    /// The indirect diffuse irradiance.
    public var gi: Vector3 {
        get { color }
        set { color = newValue }
    }
}

/// A pass texture node that samples the CPU voxel GI result.
@MainActor
public final class VXGIPassTextureNode: Node {
    /// The source voxel GI node.
    public let node: VXGINode
    /// Whether this node exposes ambient occlusion instead of GI.
    public let isAO: Bool
    /// An optional texture for downstream sampling.
    public var texture: Texture?

    public init(node: VXGINode, isAO: Bool) {
        self.node = node
        self.isAO = isAO
        texture = nil
        super.init(isAO ? "float" : "vec4")
        name = isAO ? "VXGI.AO" : "VXGI.GI"
    }

    /// Evaluates the represented AO or GI value at a surface point.
    public func evaluate(
        _ position: Vector3,
        _ normal: Vector3,
        sample: CGFloat = 0,
        screenCoordinate: Vector2? = nil,
    ) -> CGFloat {
        let result = node.evaluate(position, normal, sample: sample, screenCoordinate: screenCoordinate)
        return isAO ? result.ao : result.color.x
    }

    /// Evaluates the represented sample at a surface point.
    public func evaluateSample(
        _ position: Vector3,
        _ normal: Vector3,
        sample: CGFloat = 0,
        screenCoordinate: Vector2? = nil,
    ) -> VXGISample {
        node.evaluate(position, normal, sample: sample, screenCoordinate: screenCoordinate)
    }
}

/// Voxel-based global illumination with approximate voxel cone tracing.
///
/// The native implementation evaluates the volume on the CPU. Call `updateBefore` or
/// `volume.update` before sampling with `evaluate`.
///
/// ```js
/// const node = vxgi( depthNode, normalNode, scene, camera, 128 );
/// ```
///
/// ```swift
/// let node = vxgi(depthNode, normalNode, scene, camera, 128)
/// ```
@MainActor
public final class VXGINode {
    /// The Three.js node type name.
    public static let type = "VXGINode"

    /// The node type name.
    public var type: String { Self.type }
    /// Whether this object is a node.
    public var isNode: Bool { true }
    /// The depth texture node that represents the scene depth.
    public var depthNode: Node?
    /// The normal texture node that represents view-space normals.
    public var normalNode: Node?
    /// The scene to voxelize.
    public var scene: Scene
    /// The camera the scene is rendered with.
    public var camera: Camera
    /// The voxel volume.
    public var volume: VXGIVolume
    /// Number of cones traced per pixel.
    public var coneCount: Int
    /// Aperture of the diffuse cones in degrees.
    public var coneAngle: CGFloat
    /// Intensity of the indirect diffuse irradiance.
    public var giIntensity: CGFloat
    /// Power applied to AO.
    public var aoIntensity: CGFloat
    /// The darkest AO visibility value.
    public var aoMinVisibility: CGFloat
    /// Occluder distance where AO falls to half.
    public var aoDistance: CGFloat
    /// Offset of cone origins along the surface normal in voxels.
    public var normalOffset: CGFloat
    /// Debug visualization mode.
    public var debug: Int
    /// Mip level shown by the debug visualization.
    public var debugLevel: CGFloat
    /// Whether temporal filtering is active.
    public var useTemporalFiltering: Bool
    /// When the node updates.
    public var updateBeforeType: NodeUpdateType = .frame
    /// The output size set by `setSize`.
    public private(set) var outputSize: Vector2
    /// The current temporal frame within the temporal cycle.
    public private(set) var frame: Int

    private var _aoNode: VXGIPassTextureNode?
    private var _giNode: VXGIPassTextureNode?

    /// Creates a voxel GI node.
    public init(
        depthNode: Node?,
        normalNode: Node?,
        scene: Scene,
        camera: Camera,
        resolution: Int = 128,
    ) {
        self.depthNode = depthNode
        self.normalNode = normalNode
        self.scene = scene
        self.camera = camera
        volume = VXGIVolume(resolution: resolution)
        coneCount = 3
        coneAngle = 40
        giIntensity = 1
        aoIntensity = 1
        aoMinVisibility = 0
        aoDistance = 1
        normalOffset = 1.5
        debug = 0
        debugLevel = 0
        useTemporalFiltering = true
        outputSize = Vector2(1, 1)
        frame = 0
        updateBeforeType = .frame
    }

    /// Creates a voxel GI node.
    public convenience init(
        _ depthNode: Node?,
        _ normalNode: Node?,
        _ scene: Scene,
        _ camera: Camera,
        _ resolution: Int = 128,
    ) {
        self.init(
            depthNode: depthNode,
            normalNode: normalNode,
            scene: scene,
            camera: camera,
            resolution: resolution,
        )
    }

    /// Number of cached indirect bounces.
    public var bounces: Int {
        get { volume.bounces }
        set {
            volume.bounces = newValue
            volume.lightingNeedsUpdate = true
        }
    }

    /// Whether the coarser radiance levels are filtered directionally.
    public var directionalRadiance: Bool {
        get { volume.directionalRadiance }
        set { volume.directionalRadiance = newValue }
    }

    /// Set to `true` to re-voxelize the scene in the next frame.
    public var needsUpdate: Bool {
        get { volume.needsUpdate }
        set { volume.needsUpdate = newValue }
    }

    /// Set to `true` to re-inject lighting in the next frame.
    public var lightingNeedsUpdate: Bool {
        get { volume.lightingNeedsUpdate }
        set { volume.lightingNeedsUpdate = newValue }
    }

    /// Returns the AO result node.
    public func getAONode() -> VXGIPassTextureNode {
        if let _aoNode { return _aoNode }
        let node = VXGIPassTextureNode(node: self, isAO: true)
        _aoNode = node
        return node
    }

    /// Returns the GI result node.
    public func getGINode() -> VXGIPassTextureNode {
        if let _giNode { return _giNode }
        let node = VXGIPassTextureNode(node: self, isAO: false)
        _giNode = node
        return node
    }

    /// Sets the output size of the effect.
    public func setSize(_ width: Int, _ height: Int) {
        outputSize.set(CGFloat(width), CGFloat(height))
    }

    /// Sets the output size of the effect.
    public func setSize(width: Int, height: Int) {
        setSize(width, height)
    }

    /// Updates the volume before a frame.
    public func updateBefore(_ frame: NodeFrame) {
        self.frame = useTemporalFiltering ? frame.frameId % vxgiTemporalCycle : 0
        volume.update(scene)
    }

    /// Builds the AO node for a node material.
    public func setup(_ builder: NodeBuilder) -> Node? {
        volume.update(scene)
        return getAONode()
    }

    /// Evaluates the GI and AO sample at a world position and normal.
    @discardableResult
    public func evaluate(
        _ position: Vector3,
        _ normal: Vector3,
        sample: CGFloat = 0,
        screenCoordinate: Vector2? = nil,
    ) -> VXGISample {
        var normalizedNormal = normal.clone()
        normalizedNormal.normalize()
        let coordinate = screenCoordinate ?? Vector2(position.x, position.y)
        let noiseOffset = (CGFloat(frame) + sample) * vxgiTemporalShift
        let shift = Vector2(coordinate.x + noiseOffset, coordinate.y + noiseOffset)
        let rotation = vxgiInterleavedGradientNoise(shift)
        let elevation = vxgiInterleavedGradientNoise(
            Vector2(shift.x + vxgiTemporalShift, shift.y + 3.14159)
        )
        let trace = createConeTracer(
            volume,
            options: VXGIConeTracerOptions(
                radianceNode: volume.radianceNode,
                directionalNode: volume.directionalRadiance ? volume.directionalNode : nil,
            ),
        )
        let origin = vxgiAdd(
            position,
            vxgiScale(normalizedNormal, volume.voxelSizeNode * normalOffset),
        )
        let gathered = gather(
            trace,
            origin,
            normalizedNormal,
            coneCount,
            tan(vxgiDegToRad(coneAngle * 0.5)),
            volume.traceDistanceNode,
            rotation,
            elevation,
            aoDistance,
        )
        var color = vxgiScale(gathered.color, giIntensity * CGFloat.pi)
        let oneMinus = min(max(1 - gathered.ao, 0), 1)
        var ao = aoMinVisibility + (1 - aoMinVisibility) * pow(oneMinus, aoIntensity)
        if debug > 0 {
            let debugResult = debugVisualization(position)
            color = debugResult.color
            ao = debugResult.ao
        }
        return VXGISample(color: color, ao: ao)
    }

    /// Evaluates the GI and AO sample at a world position and normal.
    @discardableResult
    public func evaluate(
        position: Vector3,
        normal: Vector3,
        sample: CGFloat = 0,
        screenCoordinate: Vector2? = nil,
    ) -> VXGISample {
        evaluate(position, normal, sample: sample, screenCoordinate: screenCoordinate)
    }

    private func debugVisualization(_ worldPosition: Vector3) -> (color: Vector3, ao: CGFloat) {
        var color = Vector3()
        let ao: CGFloat = 1
        let cameraPosition = camera.getWorldPosition()
        let delta = vxgiSub(worldPosition, cameraPosition)
        let surfaceDistance = delta.length()
        var direction = delta.clone()
        if surfaceDistance > 0 {
            direction.multiplyScalar(1 / surfaceDistance)
        }
        let level = debugLevel
        let texel = volume.voxelSizeNode * exp2(level)
        guard texel > 0 else { return (color, ao) }
        let boundsMin = volume.boundsMinNode
        let volumeSize = volume.volumeSizeNode
        let levelSize = Vector3(
            volumeSize.x / texel,
            volumeSize.y / texel,
            volumeSize.z / texel,
        )
        let hit = intersectVolume(volume, cameraPosition, direction)
        let tMax = min(hit.tExit, surfaceDistance)
        var t = hit.tEnter
        var steps = 0
        while steps < 512 {
            if t >= tMax { break }
            let px = cameraPosition.x + direction.x * t
            let py = cameraPosition.y + direction.y * t
            let pz = cameraPosition.z + direction.z * t
            let uvw = Vector3(
                (px - boundsMin.x) / volumeSize.x,
                (py - boundsMin.y) / volumeSize.y,
                (pz - boundsMin.z) / volumeSize.z,
            )
            let snapped = Vector3(
                (floor(uvw.x * levelSize.x) + 0.5) / levelSize.x,
                (floor(uvw.y * levelSize.y) + 0.5) / levelSize.y,
                (floor(uvw.z * levelSize.z) + 0.5) / levelSize.z,
            )
            if debug == 1 {
                let radiance: Vector4
                if !volume.directionalRadiance {
                    radiance = volume.radianceNode.sample(snapped, level: level)
                } else if level < 1 {
                    radiance = volume.radianceNode.sample(snapped, level: 0)
                } else {
                    radiance = sampleDirectional(
                        volume,
                        volume.directionalNode,
                        snapped,
                        level - 1,
                        direction,
                    )
                }
                if radiance.w > 0.01 {
                    color = Vector3(
                        radiance.x / radiance.w,
                        radiance.y / radiance.w,
                        radiance.z / radiance.w,
                    )
                    break
                }
            } else {
                let opacity = volume.opacityNode.sample(snapped, level: level)
                if opacity.w > 0.01 {
                    color = Vector3(opacity.x, opacity.y, opacity.z)
                    break
                }
            }
            t += texel * 0.25
            steps += 1
        }
        return (color, ao)
    }

    /// Frees the internal volume resources.
    public func dispose() {
        volume.dispose()
        _aoNode?.texture?.dispose()
        _giNode?.texture?.dispose()
        _aoNode?.texture = nil
        _giNode?.texture = nil
    }
}

/// Creates a voxel GI node.
///
/// ```js
/// const node = vxgi( depthNode, normalNode, scene, camera, 128 );
/// ```
///
/// ```swift
/// let node = vxgi(depthNode, normalNode, scene, camera, 128)
/// ```
@MainActor
public func vxgi(
    _ depthNode: Node?,
    _ normalNode: Node?,
    _ scene: Scene,
    _ camera: Camera,
    _ resolution: Int = 128,
) -> VXGINode {
    VXGINode(
        depthNode: depthNode,
        normalNode: normalNode,
        scene: scene,
        camera: camera,
        resolution: resolution,
    )
}

/// Creates a voxel GI node.
@MainActor
public func vxgi(
    depthNode: Node?,
    normalNode: Node?,
    scene: Scene,
    camera: Camera,
    resolution: Int = 128,
) -> VXGINode {
    VXGINode(
        depthNode: depthNode,
        normalNode: normalNode,
        scene: scene,
        camera: camera,
        resolution: resolution,
    )
}
