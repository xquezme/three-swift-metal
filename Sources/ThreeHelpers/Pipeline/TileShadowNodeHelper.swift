import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeNodes
import ThreeObjects
import ThreeTextures

/// Errors raised by ``TileShadowNodeHelper``.
///
/// ```js
/// throw new Error( 'THREE.TileShadowNode instance is required for TileShadowNodeHelper.' );
/// ```
///
/// ```swift
/// do {
///     _ = try TileShadowNodeHelper(tileShadowNode: nil)
/// } catch {
///     // handle the missing node
/// }
/// ```
public enum TileShadowNodeHelperError: Error, LocalizedError, Sendable {
    /// The tile shadow node is missing.
    case missingTileShadowNode

    /// The error description.
    public var errorDescription: String? {
        "TileShadowNode instance is required for TileShadowNodeHelper."
    }
}

/// Visual debug helper for ``TileShadowNode``.
///
/// The helper adds one screen-space display quad and one camera helper for each tile.
///
/// ```js
/// const helper = new TileShadowNodeHelper( tileShadowNode );
/// scene.add( helper );
/// ```
///
/// ```swift
/// let helper = TileShadowNodeHelper(tileShadowNode: tileShadowNode)
/// scene.add(helper)
/// ```
@MainActor
public final class TileShadowNodeHelper: Group {
    /// The tile shadow node being debugged.
    public let tileShadowNode: TileShadowNode
    /// The tile shadow configuration.
    public let config: TileShadowNodeConfig
    /// The tile subdivisions.
    public let tiles: [TileShadowTile]
    /// The debug display meshes.
    public private(set) var debugMeshes: [Mesh] = []
    /// The debug shadow camera helpers.
    public private(set) var shadowCamHelpers: [CameraHelper?] = []
    /// Whether the helper created its debug visuals.
    public private(set) var initialized = false
    /// The viewport size used by the screen-space display quads.
    public var screenSize: Vector2 {
        didSet { screenSizeUniform.setValue(screenSize) }
    }

    private var screenSizeUniform: UniformNode

    /// Creates a helper with a default tile shadow node.
    ///
    /// ```js
    /// const helper = new TileShadowNodeHelper( tileShadowNode );
    /// ```
    ///
    /// ```swift
    /// let helper = TileShadowNodeHelper()
    /// ```
    public required init() {
        let node = TileShadowNode(light: DirectionalLight())
        tileShadowNode = node
        config = node.config
        tiles = node.tiles
        screenSize = Vector2(1280, 720)
        screenSizeUniform = UniformNode(
            Vector2(1280, 720),
            nodeType: "vec2",
            group: renderGroup(),
        ).setName("tileShadowHelperScreenSize")
        super.init()
        type = "TileShadowNodeHelper"
    }

    /// Creates a helper for a tile shadow node.
    ///
    /// ```js
    /// const helper = new TileShadowNodeHelper( tileShadowNode );
    /// ```
    ///
    /// ```swift
    /// let helper = TileShadowNodeHelper(tileShadowNode: tileShadowNode)
    /// ```
    public init(tileShadowNode: TileShadowNode) {
        self.tileShadowNode = tileShadowNode
        config = tileShadowNode.config
        tiles = tileShadowNode.tiles
        screenSize = Vector2(1280, 720)
        screenSizeUniform = UniformNode(
            Vector2(1280, 720),
            nodeType: "vec2",
            group: renderGroup(),
        ).setName("tileShadowHelperScreenSize")
        super.init()
        type = "TileShadowNodeHelper"
    }

    /// Creates a helper from an optional tile shadow node.
    ///
    /// ```js
    /// const helper = new TileShadowNodeHelper( tileShadowNode );
    /// ```
    ///
    /// ```swift
    /// let helper = try TileShadowNodeHelper(tileShadowNode: tileShadowNode)
    /// ```
    public convenience init(tileShadowNode: TileShadowNode?) throws {
        guard let tileShadowNode else {
            throw TileShadowNodeHelperError.missingTileShadowNode
        }
        self.init(tileShadowNode: tileShadowNode)
    }

    /// Creates the debug display quads and camera helpers.
    ///
    /// ```js
    /// helper.init();
    /// ```
    ///
    /// ```swift
    /// helper.initialize()
    /// ```
    public func initialize() {
        guard tileShadowNode.shadowNodes.count == tiles.count else { return }
        dispose()
        let tilesX = config.tilesX
        let tilesY = config.tilesY
        for index in 0..<tiles.count {
            let material = NodeMaterial()
            material.transparent = true
            material.depthTest = false
            material.depthWrite = false
            material.side = DoubleSide
            let display = Mesh(PlaneGeometry(1, 1), material)
            display.renderOrder = 9_999_999
            display.frustumCulled = false

            let col = index % tilesX
            let row = index / tilesX
            let aspectRatio = screenSizeUniform.x.div(screenSizeUniform.y)
            let maxTiles = CGFloat(max(tilesX, tilesY))
            let displaySize = float(0.8 / maxTiles)
            let margin = float(0.01)
            let cornerOffset = float(0.05)
            let xBase = float(-1)
                .add(cornerOffset)
                .add(displaySize.div(2).div(aspectRatio))
                .add(float(CGFloat(col)).mul(displaySize.div(aspectRatio).add(margin)))
            let yBase = float(1)
                .sub(cornerOffset)
                .sub(displaySize.div(2))
                .sub(float(CGFloat(row)).mul(displaySize.add(margin)))
            let scaledX = positionLocal().x.mul(displaySize.div(aspectRatio))
            let scaledY = positionLocal().y.mul(displaySize)
            let finalPosition = vec2(scaledX.add(xBase), scaledY.add(yBase))
            material.vertexNode = vec4(finalPosition.x, finalPosition.y, float(0), float(1))

            if let depthTexture = tileShadowNode.depthTexture {
                let flippedUV = vec2(uv().x, float(1).sub(uv().y))
                let sampledDepth = TextureNode(depthTexture, uvNode: flippedUV).x
                let r = float(0.5 + CGFloat(index % 3) * 0.16)
                let g = float(0.5 + CGFloat(index % 2) * 0.25)
                let b = float(0.7 + CGFloat(index % 4) * 0.075)
                let color = vec3(r, g, b).mul(sampledDepth).saturate()
                material.fragmentNode = vec4(color, float(1))
            } else {
                material.fragmentNode = vec4(float(1), float(0), float(1), float(1))
            }

            add(display)
            debugMeshes.append(display)

            if index < tileShadowNode.shadowNodes.count {
                let entry = tileShadowNode.shadowNodes[index]
                let cameraHelper = CameraHelper(entry.camera)
                add(cameraHelper)
                shadowCamHelpers.append(cameraHelper)
            } else {
                shadowCamHelpers.append(nil)
            }
        }
        initialized = true
    }

    /// Updates the debug camera helpers.
    ///
    /// ```js
    /// helper.update();
    /// ```
    ///
    /// ```swift
    /// helper.update()
    /// ```
    public func update() {
        if !initialized {
            initialize()
        }
        for helper in shadowCamHelpers {
            if let helper {
                helper.update()
                helper.updateMatrixWorld(true)
            }
        }
    }

    /// Removes all debug objects.
    ///
    /// ```js
    /// helper.dispose();
    /// ```
    ///
    /// ```swift
    /// helper.dispose()
    /// ```
    public override func dispose() {
        for mesh in debugMeshes {
            mesh.geometry.dispose()
            mesh.material.dispose()
            remove(mesh)
        }
        for helper in shadowCamHelpers {
            if let helper {
                remove(helper)
                helper.dispose()
            }
        }
        debugMeshes.removeAll()
        shadowCamHelpers.removeAll()
        initialized = false
        super.dispose()
    }
}
