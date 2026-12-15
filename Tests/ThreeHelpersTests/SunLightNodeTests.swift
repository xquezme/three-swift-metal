import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeNodes
import ThreeObjects
import ThreeRenderMetal

@MainActor
@Suite("SunLightNode")
struct SunLightNodeTests {
    @Test("Builds sun light and shadow nodes")
    func sun() {
        let light = SunLight()
        let node = SunLightNode(light: light)
        #expect(SunLightNode.type == "SunLightNode")
        #expect(node.light === light)
        #expect(node.colorNode == light.color)
        let shadowNode = node.setupShadowNode()
        #expect(shadowNode.light === light)
        #expect(shadowNode.shadow === light.shadow)
        #expect(shadowNode.cascadeCount == 2)
        #expect(shadowNode.maxFar == 100)
        let direct = node.setupDirect()
        #expect(direct.lightColor == light.color)
        #expect(direct.lightDirection.length() >= 0)
        let scene = Scene()
        shadowNode.setup(scene)
        #expect(shadowNode.scene === scene)
        shadowNode.vsmPass()
        let created = sunShadow(light: light)
        #expect(created.light === light)
        #expect(SunShadowNode.type == "SunShadowNode")
    }

    @Test("Fits two cascade cameras and updates atlas viewports")
    func cascades() throws {
        let light = SunLight()
        light.position.set(4, 8, 6)
        light.updateMatrixWorld()
        let shadow = light.shadow
        #expect(shadow.getViewportCount() == 2)
        #expect(shadow.getFrameExtents() == Vector2(2, 1))
        #expect(shadow.getCamera(0) !== shadow.getCamera(1))
        let camera = PerspectiveCamera(60, 1.5, 0.1, 100)
        camera.position.set(0, 2, 8)
        camera.updateMatrixWorld()
        camera.updateProjectionMatrix()
        shadow.updateMatrices(light: light, viewCamera: camera)
        #expect(shadow.cameras.count == 2)
        #expect(shadow.matrices.count == 2)
        #expect(shadow.frustums.count == 2)
        #expect(shadow.cascadeData.count == 2)
        #expect(shadow.cascadeSplits.count == 3)
        #expect(shadow.cascadeSplits[0] == camera.near)
        #expect(shadow.cascadeSplits[2] == camera.far)
        #expect(shadow.cascadeSplits[1] > camera.near && shadow.cascadeSplits[1] < camera.far)
        #expect(shadow.cascadeData[0].x == -1e10)
        #expect(shadow.cascadeData[0].y == shadow.cascadeSplits[1])
        #expect(shadow.cascadeData[1].x == shadow.cascadeData[0].z)
        #expect(shadow.cascadeData[1].y == camera.far)
        #expect((shadow.getViewport(0)?.x ?? 9) < 0.01)
        #expect((shadow.getViewport(1)?.x ?? 0) > 1)
        #expect(shadow.getViewport(0)?.z ?? 0 > 0)
        let cascadeCamera = shadow.getCamera(0) as! OrthographicCamera
        #expect(cascadeCamera.right > 0)
        #expect(cascadeCamera.far > cascadeCamera.near)
        #expect(shadow.getMatrix(0) != shadow.getMatrix(1))
    }

    @Test("Emits TSL cascade blending shader code")
    func shaderEmission() throws {
        let light = SunLight()
        light.position.set(3, 5, 2)
        light.updateMatrixWorld()
        let camera = PerspectiveCamera(60, 1.5, 0.1, 80)
        camera.position.set(0, 1, 5)
        camera.updateMatrixWorld()
        camera.updateProjectionMatrix()
        let shadowNode = sunShadow(light: light)
        let graph = shadowNode.setupShadow(builder: NodeBuilder(), viewCamera: camera)
        let material = MeshBasicNodeMaterial()
        material.fragmentNode = vec4(graph, graph, graph, float(1))
        let program = try material.buildShaderProgram()
        #expect(program.errors.isEmpty)
        #expect(program.source.contains("sunShadowCascades"))
        #expect(program.source.contains("sunShadowValue"))
        #expect(program.source.contains("sunCascade0"))
        #expect(program.source.contains("sunCascade1"))
        #expect(program.source.contains("sunShadowMatrix0"))
        #expect(program.source.contains("sunShadowMatrix1"))
        #expect(program.source.contains("sunCascadeShadow"))
        #expect(program.source.contains("smoothstep"))
        #expect(program.source.contains("sunShadowFactor"))
        #expect(program.source.contains("sunShadowIntensity"))
        #expect(!program.textures.isEmpty)
        #expect(shadowNode.atlasSize == Vector2(2048, 1024))
    }
}
