import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeRenderMetal

@MainActor
@Suite("InteractionManager")
struct InteractionManagerTests {
    @Test("Projects registered meshes into viewport transforms")
    func manager() throws {
        let renderer = try MetalRenderer(offscreenWidth: 320, offscreenHeight: 240)
        let manager = InteractionManager()
        #expect(manager.objects.isEmpty)
        let mesh = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
        let mesh2 = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
        manager.add(mesh, mesh2)
        manager.add(mesh)
        #expect(manager.objects.count == 2)
        manager.remove(mesh2)
        #expect(manager.objects.count == 1)
        manager.update()
        #expect(manager.transforms.isEmpty)
        let camera = PerspectiveCamera(60, 1.5, 0.1, 100)
        camera.position.set(0, 0, 4)
        manager.connect(renderer: renderer, camera: camera)
        manager.viewportSize = Vector2(320, 240)
        manager.update()
        #expect(manager.transforms[ObjectIdentifier(mesh)] != nil)
        manager.disconnect()
        #expect(manager.camera == nil && manager.transforms.isEmpty)
    }
}
