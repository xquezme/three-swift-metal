import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeRenderMetal

@MainActor
@Suite("OutlineEffect")
struct OutlineEffectTests {
    @Test("Renders with outline effect settings")
    func outline() async throws {
        let renderer = try MetalRenderer(offscreenWidth: 64, offscreenHeight: 64)
        let effect = OutlineEffect(renderer: renderer)
        #expect(effect.enabled && effect.autoClear)
        #expect(effect.parameters.defaultThickness == 0.003)
        #expect(effect.parameters.defaultAlpha == 1)
        #expect(!effect.parameters.defaultKeepAlive)
        effect.parameters.defaultThickness = 0.01
        effect.parameters.defaultKeepAlive = true
        #expect(effect.parameters.defaultThickness == 0.01)
        let scene = Scene()
        scene.add(Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial()))
        let camera = PerspectiveCamera(60, 1, 0.1, 100)
        camera.position.set(0, 0, 4)
        effect.render(scene: scene, camera: camera)
        effect.enabled = false
        effect.render(scene: scene, camera: camera)
        effect.setSize(128, 64)
        let image = try await renderer.readPixels()
        #expect(image.width == 128 && image.height == 64)
        effect.dispose()
        #expect(!effect.enabled)
    }
}
