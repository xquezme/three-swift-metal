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
@Suite("Reflector")
struct ReflectorTests {
    @Test("Creates options and reflection camera")
    func optionsAndCamera() throws {
        let reflector = Reflector(
            geometry: PlaneGeometry(4, 4),
            options: .init(textureWidth: 32, textureHeight: 16, clipBias: 0.01),
        )
        #expect(reflector.isReflector)
        #expect(reflector.type == "Reflector")
        #expect(reflector.getRenderTarget() != nil)
        let camera = PerspectiveCamera(60, 1, 0.1, 100)
        let first = reflector.getReflectionCamera(camera)
        let second = reflector.getReflectionCamera(camera)
        #expect(first === second)
        #expect(first !== camera)
        reflector.forceUpdate = true
        reflector.dispose()
    }

    @Test("Renders reflection through before-render hook")
    func rendersReflection() throws {
        let renderer = try MetalRenderer(offscreenWidth: 64, offscreenHeight: 64)
        let scene = Scene()
        let reflector = Reflector(geometry: PlaneGeometry(10, 10))
        reflector.rotation.x = -CGFloat.pi / 2
        scene.add(reflector)
        let target = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
        target.position.set(0, 1, 0)
        scene.add(target)
        let camera = PerspectiveCamera(60, 1, 0.1, 100)
        camera.position.set(0, 2, 5)
        camera.lookAt(Vector3(0, 1, 0))
        scene.updateMatrixWorld(true)
        renderer.render(scene, camera)
        #expect(reflector.visible)
        #expect(reflector.forceUpdate == false)
        #expect(reflector.onBeforeRender != nil)
        reflector.dispose()
    }
}
