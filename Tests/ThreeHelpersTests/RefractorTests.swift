import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeRenderMetal

@MainActor
@Suite("Refractor")
struct RefractorTests {
    @Test("Creates options and virtual camera")
    func optionsAndCamera() {
        let refractor = Refractor(
            geometry: PlaneGeometry(4, 4),
            options: .init(textureWidth: 32, textureHeight: 16, clipBias: 0.01),
        )
        #expect(refractor.isRefractor)
        #expect(refractor.type == "Refractor")
        #expect(refractor.getRenderTarget() != nil)
        #expect(refractor.camera.matrixAutoUpdate == false)
        refractor.dispose()
    }

    @Test("Renders refraction through before-render hook")
    func rendersRefraction() throws {
        let renderer = try MetalRenderer(offscreenWidth: 64, offscreenHeight: 64)
        let scene = Scene()
        let refractor = Refractor(geometry: PlaneGeometry(10, 10))
        refractor.position.set(0, 0, -3)
        scene.add(refractor)
        let target = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
        target.position.set(0, 0, -6)
        scene.add(target)
        let camera = PerspectiveCamera(60, 1, 0.1, 100)
        camera.position.set(0, 0, 3)
        camera.lookAt(Vector3(0, 0, -6))
        scene.updateMatrixWorld(true)
        renderer.render(scene, camera)
        #expect(refractor.visible)
        #expect(refractor.onBeforeRender != nil)
        refractor.dispose()
    }
}
