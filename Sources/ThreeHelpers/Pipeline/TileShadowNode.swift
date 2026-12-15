import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeNodes
import ThreeObjects
import ThreeTextures

/// Configuration options for ``TileShadowNode``.
public struct TileShadowNodeConfig: Sendable, Equatable {
    /// The number of tiles along the X axis.
    public var tilesX: Int
    /// The number of tiles along the Y axis.
    public var tilesY: Int
    /// The resolution of one tile.
    public var resolution: Vector2
    /// The depth texture data type.
    public var depthType: TextureDataType
    /// Whether debug mode is enabled.
    public var debug: Bool

    /// Creates a tiled shadow configuration.
    public init(
        tilesX: Int = 2,
        tilesY: Int = 2,
        resolution: Vector2 = Vector2(512, 512),
        depthType: TextureDataType = UnsignedIntType,
        debug: Bool = false,
    ) {
        self.tilesX = max(1, tilesX)
        self.tilesY = max(1, tilesY)
        self.resolution = resolution
        self.depthType = depthType
        self.debug = debug
    }
}

/// Construction options for ``TileShadowNode``.
@ThreeMemberwiseInit
public struct TileShadowNodeOptions: Sendable, Equatable {
    /// The number of tiles along the X axis.
    @ThreeInit(default: 2)
    public var tilesX: Int
    /// The number of tiles along the Y axis.
    @ThreeInit(default: 2)
    public var tilesY: Int
    /// The resolution of one tile. Defaults to the light shadow map size.
    @ThreeInit(default: nil)
    public var resolution: Vector2?
    /// The depth texture data type.
    @ThreeInit(default: UnsignedIntType)
    public var depthType: TextureDataType
    /// Whether debug mode is enabled.
    @ThreeInit(default: false)
    public var debug: Bool
}

/// A tile subdivision of a shadow map.
@ThreeMemberwiseInit
public struct TileShadowTile: Sendable, Equatable {
    /// The horizontal range from `0` to `1`.
    public var x: [CGFloat]
    /// The vertical range from `0` to `1`.
    public var y: [CGFloat]
    /// The tile index from left to right and top to bottom.
    public var index: Int
}

/// The orthographic bounds of the source shadow camera.
@ThreeMemberwiseInit
public struct TileShadowBounds: Sendable, Equatable {
    /// The top bound.
    public var top: CGFloat
    /// The bottom bound.
    public var bottom: CGFloat
    /// The left bound.
    public var left: CGFloat
    /// The right bound.
    public var right: CGFloat

    /// The full width.
    public var width: CGFloat { right - left }
    /// The full height.
    public var height: CGFloat { top - bottom }
}

/// A tile light, shadow and camera entry.
@MainActor
public final class TileShadowEntry {
    /// The tile light.
    public let light: DirectionalLight
    /// The tile shadow configuration.
    public let shadow: LightShadow
    /// The tile shadow camera.
    public let camera: Camera
    /// The depth texture layer index.
    public let depthLayer: Int
    /// An optional node for this tile.
    public var shadowNode: Node?

    /// Creates a tile shadow entry.
    public init(
        light: DirectionalLight,
        shadow: LightShadow,
        camera: Camera,
        depthLayer: Int,
        shadowNode: Node? = nil,
    ) {
        self.light = light
        self.shadow = shadow
        self.camera = camera
        self.depthLayer = depthLayer
        self.shadowNode = shadowNode
    }
}
@ThreeMemberwiseInit

/// Node data for a tiled shadow coordinate lookup.
@MainActor
public struct TileShadowCoordNodes {
    /// The world position in shadow clip space.
    public let shadowPosition: Node
    /// The normalized shadow coordinates.
    public let shadowCoord: Node
    /// The selected tile coordinates.
    public let tile: Node
    /// The depth layer index.
    public let depthLayer: Node
    /// The tile-local shadow coordinate.
    public let tileCoord: Node
}
@ThreeMemberwiseInit

/// A render item for one tiled shadow pass.
@MainActor
public struct TileShadowRenderItem {
    /// The tile light.
    public let light: DirectionalLight
    /// The tile shadow configuration.
    public let shadow: LightShadow
    /// The tile shadow camera.
    public let camera: Camera
    /// The depth texture layer index.
    public let depthLayer: Int
}

/// Splits one light shadow map into multiple tiles.
///
/// Each tile has its own light, shadow camera and projection bounds. The node builds
/// tiled shadow coordinates and samples a depth texture supplied as explicit data.
///
/// ```js
/// const tileShadow = new TileShadowNode( light, { tilesX: 2, tilesY: 2 } );
/// ```
///
/// ```swift
/// let tileShadow = TileShadowNode(light: light)
/// tileShadow.initialize(parent: scene)
/// ```
@MainActor
public final class TileShadowNode: Node {
    /// The Three.js node type name.
    public static let type = "TileShadowNode"

    /// The original light source.
    public let originalLight: Light
    /// The resolved tile configuration.
    public var config: TileShadowNodeConfig
    /// Whether debug mode is enabled.
    public var debug: Bool
    /// The source shadow camera bounds.
    public var shadowSize: TileShadowBounds
    /// The initial light direction.
    public var initialLightDirection: Vector3
    /// The tile subdivisions.
    public var tiles: [TileShadowTile]
    /// The generated tile lights.
    public private(set) var lights: [DirectionalLight] = []
    /// The generated tile entries.
    public private(set) var shadowNodes: [TileShadowEntry] = []
    /// The tiled shadow depth texture.
    public var depthTexture: DepthTexture?
    /// An explicit shadow texture for node sampling.
    public var shadowTexture: Texture?
    /// The generated shadow sampling node.
    public var shadowMapNode: Node?
    /// Whether the tile lights and cameras are initialized.
    public private(set) var isInitialized = false

    /// Creates a tiled shadow node.
    ///
    /// ```js
    /// const node = new TileShadowNode( light, { tilesX: 2, tilesY: 2 } );
    /// ```
    ///
    /// ```swift
    /// let node = TileShadowNode(light: light)
    /// ```
    public init(light: Light, options: TileShadowNodeOptions = TileShadowNodeOptions()) {
        let resolution = options.resolution ?? Self.defaultMapSize(for: light)
        config = TileShadowNodeConfig(
            tilesX: options.tilesX,
            tilesY: options.tilesY,
            resolution: resolution,
            depthType: options.depthType,
            debug: options.debug,
        )
        originalLight = light
        debug = config.debug
        shadowSize = Self.bounds(for: light)
        tiles = Self.makeTiles(tilesX: config.tilesX, tilesY: config.tilesY)
        initialLightDirection = Vector3(0, -1, 0)
        super.init("float")
        updateLightDirection()
    }

    private static func shadow(of light: Light) -> LightShadow? {
        if let directional = light as? DirectionalLight { return directional.shadow }
        if let spot = light as? SpotLight { return spot.shadow }
        if let point = light as? PointLight { return point.shadow }
        return nil
    }

    private static func defaultMapSize(for light: Light) -> Vector2 {
        shadow(of: light)?.mapSize.clone() ?? Vector2(512, 512)
    }

    private static func bounds(for light: Light) -> TileShadowBounds {
        guard let shadow = shadow(of: light),
            let camera = shadow.camera as? OrthographicCamera
        else {
            return TileShadowBounds(top: 1, bottom: -1, left: -1, right: 1)
        }
        return TileShadowBounds(
            top: CGFloat(camera.top),
            bottom: CGFloat(camera.bottom),
            left: CGFloat(camera.left),
            right: CGFloat(camera.right),
        )
    }

    private static func makeTiles(tilesX: Int, tilesY: Int) -> [TileShadowTile] {
        var tiles: [TileShadowTile] = []
        let tileWidth = 1 / CGFloat(tilesX)
        let tileHeight = 1 / CGFloat(tilesY)
        for y in 0..<tilesY {
            for x in 0..<tilesX {
                tiles.append(
                    TileShadowTile(
                        x: [CGFloat(x) * tileWidth, CGFloat(x + 1) * tileWidth],
                        y: [CGFloat(tilesY - 1 - y) * tileHeight, CGFloat(tilesY - y) * tileHeight],
                        index: y * tilesX + x,
                    )
                )
            }
        }
        return tiles
    }

    private func targetObject(for light: Light) -> Object3D? {
        if let directional = light as? DirectionalLight { return directional.target }
        if let spot = light as? SpotLight { return spot.target }
        return nil
    }

    /// Generates tile subdivisions for a tile grid.
    ///
    /// ```js
    /// const tiles = node.generateTiles( 2, 2 );
    /// ```
    ///
    /// ```swift
    /// let tiles = node.generateTiles(2, 2)
    /// ```
    public func generateTiles(_ tilesX: Int, _ tilesY: Int) -> [TileShadowTile] {
        Self.makeTiles(tilesX: Swift.max(1, tilesX), tilesY: Swift.max(1, tilesY))
    }

    /// Updates the initial light direction from the light and target positions.
    ///
    /// ```js
    /// node.updateLightDirection();
    /// ```
    ///
    /// ```swift
    /// node.updateLightDirection()
    /// ```
    public func updateLightDirection() {
        let lightPosition = originalLight.getWorldPosition()
        let target = targetObject(for: originalLight)?.getWorldPosition() ?? Vector3()
        var direction = target.clone()
        direction.sub(lightPosition)
        if direction.lengthSq() < 0.00000001 {
            direction.set(0, -1, 0)
        }
        initialLightDirection = direction.normalize()
    }

    private func syncLightTransformation(tileLight: DirectionalLight, sourceLight: Light) {
        let sourceWorldPosition = sourceLight.getWorldPosition()
        let targetWorldPosition = targetObject(for: sourceLight)?.getWorldPosition() ?? Vector3()
        var forward = targetWorldPosition.clone()
        forward.sub(sourceWorldPosition)
        let targetDistance = forward.length()
        if targetDistance > 0 {
            forward.normalize()
        } else {
            forward.set(0, 0, -1)
        }
        tileLight.position.copy(sourceWorldPosition)
        var tileTargetPosition = sourceWorldPosition.clone()
        tileTargetPosition.addScaledVector(forward, targetDistance)
        tileLight.target.position.copy(tileTargetPosition)
        var worldQuaternion = Quaternion()
        sourceLight.getWorldQuaternion(&worldQuaternion)
        tileLight.quaternion.copy(worldQuaternion)
        tileLight.scale.copy(sourceLight.scale)
        tileLight.updateMatrix()
        tileLight.updateMatrixWorld(true)
        tileLight.target.updateMatrix()
        tileLight.target.updateMatrixWorld(true)
    }

    private func configureTileCamera(
        _ camera: Camera,
        tile: TileShadowTile,
        bounds: TileShadowBounds,
        near: CGFloat,
        far: CGFloat,
    ) {
        guard let orthographic = camera as? OrthographicCamera else { return }
        let fullWidth = CGFloat(bounds.width)
        let fullHeight = CGFloat(bounds.height)
        let boundLeft = CGFloat(bounds.left)
        let boundBottom = CGFloat(bounds.bottom)
        orthographic.left = boundLeft + tile.x[0] * fullWidth
        orthographic.right = boundLeft + tile.x[1] * fullWidth
        orthographic.bottom = boundBottom + tile.y[0] * fullHeight
        orthographic.top = boundBottom + tile.y[1] * fullHeight
        orthographic.near = near
        orthographic.far = far
        orthographic.updateProjectionMatrix()
    }

    /// Creates the tile lights, shadows and cameras.
    ///
    /// ```js
    /// node.init( builder );
    /// ```
    ///
    /// ```swift
    /// node.initialize(parent: scene)
    /// ```
    public func initialize(parent: Object3D? = nil) {
        let resolvedParent = parent ?? originalLight.parent
        disposeLightsAndNodes()
        let width = Swift.max(1, Int(config.resolution.x))
        let height = Swift.max(1, Int(config.resolution.y))
        let tileCount = tiles.count
        let texture = DepthTexture(
            width,
            height,
            config.depthType,
            UVMapping,
            ClampToEdgeWrapping,
            ClampToEdgeWrapping,
            NearestFilter,
            NearestFilter,
            1,
            DepthFormat,
            tileCount,
        )
        texture.name = "ShadowDepthArrayTexture"
        depthTexture = texture
        let sourceShadow = Self.shadow(of: originalLight)
        let sourceCamera = sourceShadow?.camera
        let near: CGFloat
        let far: CGFloat
        if let orthographic = sourceCamera as? OrthographicCamera {
            near = orthographic.near
            far = orthographic.far
        } else {
            near = 0.1
            far = 500
        }
        for index in 0..<tileCount {
            let tileLight = DirectionalLight()
            tileLight.castShadow = true
            tileLight.color.copy(originalLight.color)
            tileLight.intensity = originalLight.intensity
            if let sourceShadow {
                tileLight.shadow.copy(sourceShadow)
            }
            tileLight.shadow.bias = sourceShadow?.bias ?? 0
            tileLight.shadow.mapSize.copy(config.resolution)
            configureTileCamera(
                tileLight.shadow.camera,
                tile: tiles[index],
                bounds: shadowSize,
                near: near,
                far: far,
            )
            if let resolvedParent {
                resolvedParent.add(tileLight)
                resolvedParent.add(tileLight.target)
            }
            syncLightTransformation(tileLight: tileLight, sourceLight: originalLight)
            tileLight.shadow.camera.updateWorldMatrix(true, false)
            tileLight.shadow.camera.updateMatrixWorld(true)
            lights.append(tileLight)
            shadowNodes.append(
                TileShadowEntry(
                    light: tileLight,
                    shadow: tileLight.shadow,
                    camera: tileLight.shadow.camera,
                    depthLayer: index,
                )
            )
        }
        isInitialized = true
    }

    /// Updates tile transforms and shadow camera projections.
    ///
    /// ```js
    /// node.update();
    /// ```
    ///
    /// ```swift
    /// node.update()
    /// ```
    public func update() {
        let sourceShadow = Self.shadow(of: originalLight)
        if let orthographic = sourceShadow?.camera as? OrthographicCamera {
            shadowSize = TileShadowBounds(
                top: CGFloat(orthographic.top),
                bottom: CGFloat(orthographic.bottom),
                left: CGFloat(orthographic.left),
                right: CGFloat(orthographic.right),
            )
        }
        let sourceNear: CGFloat
        let sourceFar: CGFloat
        if let orthographic = sourceShadow?.camera as? OrthographicCamera {
            sourceNear = orthographic.near
            sourceFar = orthographic.far
        } else {
            sourceNear = 0.1
            sourceFar = 500
        }
        for index in 0..<lights.count {
            let tileLight = lights[index]
            let tile = tiles[index]
            syncLightTransformation(tileLight: tileLight, sourceLight: originalLight)
            configureTileCamera(
                tileLight.shadow.camera,
                tile: tile,
                bounds: shadowSize,
                near: sourceNear,
                far: sourceFar,
            )
            tileLight.shadow.camera.updateMatrixWorld(true)
            shadowNodes[index].shadow.needsUpdate = true
        }
        if let orthographic = sourceShadow?.camera as? OrthographicCamera {
            orthographic.updateProjectionMatrix()
        }
        sourceShadow?.updateMatrices(originalLight)
    }

    /// Builds node data for the tiled shadow coordinate lookup.
    ///
    /// ```js
    /// const coords = node.setup( builder );
    /// ```
    ///
    /// ```swift
    /// let coords = node.setupShadowCoord()
    /// ```
    public func setupShadowCoord(
        worldPosition: Node? = nil,
        worldNormal: Node? = nil,
    ) -> TileShadowCoordNodes {
        let sourceShadow = Self.shadow(of: originalLight)
        sourceShadow?.updateMatrices(originalLight)
        let matrix = sourceShadow?.matrix.clone() ?? Matrix4()
        let shadowMatrix = UniformNode(matrix, nodeType: "mat4", group: renderGroup())
            .setName("tileShadowMatrix")
        let normalBias = UniformNode(sourceShadow?.normalBias ?? 0, nodeType: "float", group: renderGroup())
            .setName("tileShadowNormalBias")
        let position = worldPosition ?? positionWorld()
        let normal = worldNormal ?? normalWorld()
        let shadowPosition = shadowMatrix.mul(
            vec4(position.add(normal.mul(normalBias)), float(1))
        )
        let denominator = shadowPosition.w.max(float(0.000001))
        let shadowCoord = shadowPosition.xyz.div(denominator)
        let tilesX = CGFloat(config.tilesX)
        let tilesY = CGFloat(config.tilesY)
        let grid = shadowCoord.xy.mul(vec2(tilesX, tilesY))
        let tile = grid.floor().clamp(
            vec2(float(0), float(0)),
            vec2(tilesX - 1, tilesY - 1),
        )
        let depthLayer = int(tile.y.mul(tilesX).add(tile.x))
        let localCoord = grid.sub(tile)
        let tileCoord = vec3(localCoord.x, localCoord.y, shadowCoord.z)
        return TileShadowCoordNodes(
            shadowPosition: shadowPosition,
            shadowCoord: shadowCoord,
            tile: tile,
            depthLayer: depthLayer,
            tileCoord: tileCoord,
        )
    }

    /// Builds a node that samples a tiled shadow depth texture.
    ///
    /// ```js
    /// const shadow = node.setup( builder );
    /// ```
    ///
    /// ```swift
    /// let shadow = node.makeShadowNode(texture: depthTexture)
    /// ```
    public func makeShadowNode(texture: Texture? = nil) -> Node {
        if lights.isEmpty {
            initialize(parent: originalLight.parent)
        }
        let sourceShadow = Self.shadow(of: originalLight)
        let resolvedTexture = texture ?? shadowTexture ?? depthTexture
        guard let resolvedTexture else {
            let errorNode = ExpressionNode("1.0f", type: "float")
            return errorNode
        }
        let coords = setupShadowCoord()
        let storedDepth = TextureNode(resolvedTexture, uvNode: coords.tileCoord.xy).x
        let bias = UniformNode(sourceShadow?.bias ?? 0, nodeType: "float", group: renderGroup())
            .setName("tileShadowBias")
        let intensity = UniformNode(sourceShadow?.intensity ?? 1, nodeType: "float", group: renderGroup())
            .setName("tileShadowIntensity")
        let reference = coords.tileCoord.z.sub(bias)
        let inBounds = coords.tileCoord.x.greaterThanEqual(float(0))
            .and(coords.tileCoord.x.lessThanEqual(float(1)))
            .and(coords.tileCoord.y.greaterThanEqual(float(0)))
            .and(coords.tileCoord.y.lessThanEqual(float(1)))
            .and(coords.tileCoord.z.greaterThanEqual(float(0)))
            .and(reference.lessThanEqual(float(1)))
        let comparison = reference.lessThanEqual(storedDepth).select(float(1), float(0))
        let factor = inBounds.select(comparison, float(1))
        return float(1).mix(factor, intensity)
    }

    /// Builds the tiled shadow sampling node.
    ///
    /// ```js
    /// const shadow = node.setup( builder );
    /// ```
    ///
    /// ```swift
    /// let shadow = node.setup()
    /// ```
    public func setup(builder: NodeBuilder? = nil) -> Node {
        let node = makeShadowNode()
        shadowMapNode = node
        return node
    }

    /// Builds per-tile render items with current transforms and camera layers.
    ///
    /// ```js
    /// node.updateShadow( frame );
    /// ```
    ///
    /// ```swift
    /// let items = node.makeRenderPlan(scene: scene, camera: camera)
    /// ```
    public func makeRenderPlan(scene: Scene, camera: Camera) -> [TileShadowRenderItem] {
        if lights.isEmpty {
            initialize(parent: originalLight.parent)
        }
        scene.updateMatrixWorld(true)
        update()
        var items: [TileShadowRenderItem] = []
        for (index, entry) in shadowNodes.enumerated() {
            if (entry.camera.layers.mask & 0xFFFF_FFFE) == 0 {
                entry.camera.layers.mask = camera.layers.mask
            }
            let shadow = entry.shadow
            shadow.updateMatrices(entry.light)
            items.append(
                TileShadowRenderItem(
                    light: entry.light,
                    shadow: shadow,
                    camera: entry.camera,
                    depthLayer: index,
                )
            )
        }
        return items
    }

    override public func updateBefore(_ frame: NodeFrame) {
        let sourceShadow = Self.shadow(of: originalLight)
        let needsUpdate = (sourceShadow?.needsUpdate ?? false) || (sourceShadow?.autoUpdate ?? true)
        if needsUpdate {
            update()
            sourceShadow?.needsUpdate = false
        }
    }

    /// Removes tile lights and releases the depth texture.
    ///
    /// ```js
    /// node.disposeLightsAndNodes();
    /// ```
    ///
    /// ```swift
    /// node.disposeLightsAndNodes()
    /// ```
    public func disposeLightsAndNodes() {
        for light in lights {
            light.target.removeFromParent()
            light.removeFromParent()
        }
        lights.removeAll()
        shadowNodes.removeAll()
        depthTexture?.dispose()
        depthTexture = nil
        shadowMapNode = nil
        isInitialized = false
    }

    /// Releases tile resources.
    ///
    /// ```js
    /// node.dispose();
    /// ```
    ///
    /// ```swift
    /// node.disposeResources()
    /// ```
    public func disposeResources() {
        disposeLightsAndNodes()
        super.dispose()
    }

    override public func childNodes() -> [Node] {
        shadowMapNode.map { [$0] } ?? []
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String { "float" }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let node = makeShadowNode()
        shadowMapNode = node
        return builder.build(node, outputType ?? "float")
    }
}
