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
@Suite("Water2 and SSR reflector")
struct Water2AndReflectorTests {
    @Test("Creates and renders dual-pass water")
    func water2() throws {
        let renderer = try MetalRenderer(offscreenWidth: 64, offscreenHeight: 64)
        let scene = Scene()
        let water = Water2(geometry: PlaneGeometry(10, 10))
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
        #expect(water.isWater)
        #expect(water.visible)
        #expect(water.material.transparent)
        water.dispose()
    }

    @Test("Creates SSR reflector and renders reflection")
    func reflectorForSSR() throws {
        let renderer = try MetalRenderer(offscreenWidth: 64, offscreenHeight: 64)
        let scene = Scene()
        let reflector = ReflectorForSSRPass(geometry: PlaneGeometry(10, 10))
        scene.add(reflector)
        let box = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
        box.position.set(0, 1, 0)
        scene.add(box)
        let camera = PerspectiveCamera(60, 1, 0.1, 100)
        camera.position.set(0, 2, 5)
        camera.lookAt(Vector3(0, 1, 0))
        scene.updateMatrixWorld(true)
        reflector.doRender(renderer: renderer, scene: scene, camera: camera)
        #expect(reflector.isReflectorForSSRPass)
        #expect(reflector.getRenderTarget() != nil)
        #expect(reflector.maxDistance == 180)
        #expect(reflector.opacity == 0.5)
        reflector.dispose()
    }
    @Test("Reports native capabilities")
    func capabilities() {
        #expect(WebGL.isWebGL2Available() == false)
        #expect(WebGL.isColorSpaceAvailable("srgb"))
        #expect(WebGL.getWebGL2ErrorMessage().contains("MetalRenderer"))
        #expect(WebGPU.isAvailable() == false)
        #expect(WebGPU.getErrorMessage().contains("MetalRenderer"))
    }
}
