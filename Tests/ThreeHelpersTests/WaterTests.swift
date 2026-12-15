import CoreGraphics
import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeRenderMetal

@MainActor
@Suite("Water")
struct WaterTests {
    @Test("Creates options and uniforms")
    func options() {
        let water = Water(
            geometry: PlaneGeometry(4, 4),
            options: .init(textureWidth: 32, textureHeight: 16, alpha: 0.8, distortionScale: 5),
        )
        #expect(water.isWater)
        #expect(water.type == "Water")
        #expect(water.getRenderTarget() != nil)
        #expect((water.material as? ShaderMaterial)?.uniforms["alpha"] != nil)
        #expect((water.material as? ShaderMaterial)?.uniforms["distortionScale"] != nil)
        water.setTime(2)
        #expect((water.material as? ShaderMaterial)?.uniforms["time"] != nil)
        water.dispose()
    }

    @Test("Renders water through before-render hook")
    func rendersWater() throws {
        let renderer = try MetalRenderer(offscreenWidth: 64, offscreenHeight: 64)
        let scene = Scene()
        let water = Water(geometry: PlaneGeometry(10, 10))
        water.rotation.x = -CGFloat.pi / 2
        scene.add(water)
        let box = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
        box.position.set(0, 1, 0)
        scene.add(box)
        let camera = PerspectiveCamera(60, 1, 0.1, 100)
        camera.position.set(0, 2, 5)
        camera.lookAt(Vector3(0, 1, 0))
        scene.updateMatrixWorld(true)
        renderer.render(scene, camera)
        #expect(water.visible)
        #expect(water.onBeforeRender != nil)
        water.dispose()
    }
}
