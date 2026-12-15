import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeRenderMetal

@MainActor
@Suite("AsciiEffect")
struct AsciiEffectTests {
    @Test("Renders ASCII frames from scene pixels")
    func ascii() throws {
        let renderer = try MetalRenderer(offscreenWidth: 64, offscreenHeight: 32)
        let effect = AsciiEffect(renderer: renderer, charSet: " .:-=+*#%@")
        #expect(effect.options.resolution == 0.15)
        #expect(effect.options.scale == 1)
        effect.setSize(64, 32)
        let scene = Scene()
        scene.background = Color(0x808080)
        scene.add(Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial()))
        let camera = PerspectiveCamera(60, 1, 0.1, 100)
        camera.position.set(0, 0, 4)
        effect.render(scene: scene, camera: camera)
        #expect(!effect.lastFrame.isEmpty)
        #expect(effect.lastFrame.contains("\n"))
        #expect(effect.lastFrame.split(separator: "\n").count > 0)
        effect.dispose()
        #expect(effect.lastFrame.isEmpty)
    }
}
