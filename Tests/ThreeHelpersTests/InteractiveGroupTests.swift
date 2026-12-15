import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("InteractiveGroup")
struct InteractiveGroupTests {
    @Test("Raycasts pointer events against child meshes")
    func interactive() {
        let group = InteractiveGroup()
        let mesh = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
        group.add(mesh)
        let camera = PerspectiveCamera(60, 1, 0.1, 100)
        camera.position.set(0, 0, 5)
        camera.updateMatrixWorld()
        camera.updateProjectionMatrix()
        #expect(group.onPointerEvent(0, 0) == nil)
        group.listenToPointerEvents(camera: camera)
        #expect(group.listening && group.camera === camera)
        let hit = group.onPointerEvent(0, 0, type: "click")
        #expect(hit === mesh)
        #expect(group.lastIntersected === mesh)
        #expect(group.lastEventType == "click")
        #expect(group.lastUV != nil)
        #expect(group.onPointerEvent(1, 1) == nil)
        let controller = Object3D()
        group.listenToXRControllerEvents(controller)
        #expect(group.controllers.count == 1)
        group.listenToXRControllerEvents(controller)
        #expect(group.controllers.count == 1)
        group.disconnectXrControllerEvents(controller)
        #expect(group.controllers.isEmpty)
        group.disconnect()
        #expect(!group.listening && group.camera == nil)
    }
}
