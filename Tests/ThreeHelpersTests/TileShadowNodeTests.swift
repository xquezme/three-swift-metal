import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeNodes
import ThreeObjects

@MainActor
@Suite("TileShadowNode")
struct TileShadowNodeTests {
    @Test("Generates tile lights, cameras, shader nodes, and debug helper")
    func tilesAndHelper() throws {
        let light = DirectionalLight(0xffffff, 2)
        light.position.set(4, 8, 6)
        light.updateMatrixWorld()
        if let orthographic = light.shadow.camera as? OrthographicCamera {
            orthographic.left = -10
            orthographic.right = 10
            orthographic.top = 10
            orthographic.bottom = -10
            orthographic.near = 1
            orthographic.far = 50
            orthographic.updateProjectionMatrix()
        }
        light.shadow.mapSize = Vector2(256, 256)
        var options = TileShadowNodeOptions()
        options.tilesX = 2
        options.tilesY = 2

        let node = TileShadowNode(light: light, options: options)
        #expect(node.type == "TileShadowNode")
        #expect(node.tiles.count == 4)
        #expect(node.tiles[0].x == [0, 0.5])
        #expect(node.tiles[0].y == [0.5, 1])
        #expect(node.tiles[0].index == 0)
        #expect(node.tiles[3].index == 3)
        #expect(node.config.resolution == Vector2(256, 256))
        #expect(node.initialLightDirection.length() > 0)
        #expect(node.generateTiles(2, 2).count == 4)

        let scene = Scene()
        scene.add(light)
        scene.add(light.target)
        node.initialize(parent: scene)
        #expect(node.isInitialized)
        #expect(node.lights.count == 4)
        #expect(node.shadowNodes.count == 4)
        #expect(node.depthTexture?.depth == 4)
        #expect(node.depthTexture?.name == "ShadowDepthArrayTexture")

        let tileCamera = node.shadowNodes[0].camera as? OrthographicCamera
        #expect(tileCamera?.left == -10)
        #expect(tileCamera?.right == 0)
        #expect(tileCamera?.top == 10)
        #expect(tileCamera?.bottom == 0)
        #expect(tileCamera?.near == 1)
        #expect(tileCamera?.far == 50)

        node.updateLightDirection()
        node.update()

        let coords = node.setupShadowCoord()
        let builder = NodeBuilder()
        #expect(coords.depthLayer.getNodeType(builder) == "int")
        #expect(coords.shadowPosition.getNodeType(builder) == "vec4")
        #expect(coords.tileCoord.getNodeType(builder) == "vec3")

        let shadowNode = node.makeShadowNode()
        let material = NodeMaterial()
        material.colorNode = vec3(shadowNode)
        let program = try material.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(program.errors.isEmpty)
        #expect(program.source.contains("tileShadowMatrix"))
        #expect(program.source.contains("tileShadowBias"))
        #expect(program.source.contains("tileShadowIntensity"))
        #expect(program.source.contains("tileShadowNormalBias"))
        #expect(!program.textures.isEmpty)

        let setupNode = node.setup()
        #expect(setupNode is Node)
        #expect(node.shadowMapNode != nil)

        let directMaterial = NodeMaterial()
        directMaterial.colorNode = vec3(node)
        let directProgram = try directMaterial.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(directProgram.errors.isEmpty)
        #expect(directProgram.source.contains("tileShadowMatrix"))

        let camera = PerspectiveCamera(60, 1, 0.1, 100)
        camera.position.set(0, 2, 6)
        camera.lookAt(Vector3(0, 0, 0))
        camera.updateMatrixWorld()
        let plan = node.makeRenderPlan(scene: scene, camera: camera)
        #expect(plan.count == 4)
        #expect(plan[0].depthLayer == 0)
        #expect(plan[3].depthLayer == 3)

        let helper = TileShadowNodeHelper(tileShadowNode: node)
        #expect(helper.config.tilesX == 2)
        #expect(helper.tiles.count == 4)
        helper.screenSize = Vector2(800, 600)
        helper.initialize()
        #expect(helper.initialized)
        #expect(helper.debugMeshes.count == 4)
        #expect(helper.shadowCamHelpers.count == 4)
        helper.update()

        let helperMaterial = helper.debugMeshes[0].material as? NodeMaterial
        #expect(helperMaterial != nil)
        let helperProgram = try helperMaterial?.buildShaderProgram(geometry: PlaneGeometry(1, 1))
        #expect(helperProgram?.errors.isEmpty == true)
        #expect(helperProgram?.source.contains("tileShadowHelperScreenSize") == true)
        #expect(helperProgram?.textures.count == 1)

        #expect(throws: TileShadowNodeHelperError.self) {
            _ = try TileShadowNodeHelper(tileShadowNode: nil)
        }

        helper.dispose()
        #expect(helper.debugMeshes.isEmpty)
        #expect(helper.shadowCamHelpers.isEmpty)
        #expect(!helper.initialized)

        node.disposeResources()
        #expect(node.lights.isEmpty)
        #expect(node.shadowNodes.isEmpty)
    }
}
