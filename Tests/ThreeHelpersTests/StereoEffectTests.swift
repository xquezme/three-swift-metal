import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeRenderMetal

@MainActor
@Suite("StereoEffect")
struct StereoEffectTests {
    @Test("Renders left and right stereo views")
    func stereo() async throws {
        let renderer = try MetalRenderer(offscreenWidth: 64, offscreenHeight: 32)
        let scene = Scene()
        let mesh = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
        scene.add(mesh)
        let camera = PerspectiveCamera(60, 1.5, 0.1, 100)
        camera.position.set(0, 0, 5)
        let effect = StereoEffect(renderer: renderer)
        effect.setEyeSeparation(0.08)
        effect.setSize(128, 64)
        effect.render(scene: scene, camera: camera)
        let image = try await renderer.readPixels()
        #expect(image.width == 128)
        #expect(image.height == 64)
    }
}
