import CoreGraphics
import Foundation
import Testing
import ThreeControls
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("DragControls")
struct DragControlsTests {
    private func makeSetup() -> (Scene, Mesh, PerspectiveCamera, TestControlsHost, DragControls) {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        camera.position.set(0, 0, 5)
        camera.updateMatrixWorld(true)
        let scene = Scene()
        let mesh = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
        scene.add(mesh)
        scene.updateMatrixWorld(true)
        let host = TestControlsHost()
        let controls = DragControls([mesh], camera, host)
        return (scene, mesh, camera, host, controls)
    }

    @Test("Defaults")
    func defaults() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        let mesh = Mesh()
        let host = TestControlsHost()
        let controls = DragControls([mesh], camera, host)

        #expect(controls.objects.count == 1)
        #expect(controls.objects[0] === mesh)
        #expect(controls.object === camera)
        #expect(controls.domElement === host)
        #expect(controls.recursive)
        #expect(!controls.transformGroup)
        #expect(controls.rotateSpeed == 1)
        #expect(controls.mouseButtons.LEFT == ControlsMouseAction.pan.rawValue)
        #expect(controls.mouseButtons.MIDDLE == ControlsMouseAction.pan.rawValue)
        #expect(controls.mouseButtons.RIGHT == ControlsMouseAction.rotate.rawValue)
        #expect(controls.touches.ONE == ControlsTouchAction.pan.rawValue)
        #expect(controls.state == -1)
    }

    @Test("Raycast pick and pan drag on a mesh")
    func panDrag() {
        let (_, mesh, _, host, controls) = makeSetup()
        var events: [String] = []
        var eventObjects: [Object3D?] = []
        for name in ["dragstart", "drag", "dragend"] {
            controls.addEventListener(name) { event in
                events.append(name)
                eventObjects.append(event.value("object", as: Object3D.self))
            }
        }

        controls.handlePointerDown(
            ControlsPointerEvent(pointerId: 1, clientX: 400, clientY: 300, button: 0)
        )
        #expect(controls.state == 0)
        #expect(events == ["dragstart"])
        #expect(eventObjects.compactMap { $0 }.first === mesh)
        #expect(host.cursor == "move")

        controls.handlePointerMove(
            ControlsPointerEvent(pointerId: 1, clientX: 450, clientY: 300, button: -1)
        )
        let expectedX = 0.125 * 5 * tan(25 * CGFloat.pi / 180)
        #expect(closeTo(mesh.position.x, expectedX, tolerance: 0.001))
        #expect(closeTo(mesh.position.y, 0, tolerance: 0.001))
        #expect(closeTo(mesh.position.z, 0, tolerance: 0.001))
        #expect(events == ["dragstart", "drag"])

        controls.handlePointerUp(
            ControlsPointerEvent(pointerId: 1, clientX: 450, clientY: 300, button: 0)
        )
        #expect(events == ["dragstart", "drag", "dragend"])
        #expect(eventObjects.compactMap { $0 }.last === mesh)
        #expect(controls.state == -1)
        #expect(host.cursor == "auto")
    }

    @Test("Rotate drag rotates the picked mesh")
    func rotateDrag() {
        let (_, mesh, _, _, controls) = makeSetup()
        var dragCount = 0
        controls.addEventListener("drag") { _ in dragCount += 1 }

        controls.handlePointerDown(
            ControlsPointerEvent(pointerId: 1, clientX: 400, clientY: 300, button: 2)
        )
        #expect(controls.state == 1)
        controls.handlePointerMove(
            ControlsPointerEvent(pointerId: 1, clientX: 500, clientY: 300, button: -1)
        )
        controls.handlePointerUp(
            ControlsPointerEvent(pointerId: 1, clientX: 500, clientY: 300, button: 2)
        )

        #expect(dragCount == 1)
        #expect(closeTo(mesh.quaternion.y, sin(0.125), tolerance: 0.001))
        #expect(closeTo(mesh.position, Vector3(), tolerance: 0.001))
    }

    @Test("Hover events on a mesh")
    func hover() {
        let (_, mesh, _, host, controls) = makeSetup()
        var hoverOn = 0
        var hoverOff = 0
        var hoveredObject: Object3D?
        controls.addEventListener("hoveron") { event in
            hoverOn += 1
            hoveredObject = event.value("object", as: Object3D.self)
        }
        controls.addEventListener("hoveroff") { _ in hoverOff += 1 }

        controls.handlePointerMove(
            ControlsPointerEvent(pointerId: 1, pointerType: .mouse, clientX: 400, clientY: 300)
        )
        #expect(hoverOn == 1)
        #expect(hoverOff == 0)
        #expect(hoveredObject === mesh)
        #expect(host.cursor == "pointer")

        controls.handlePointerMove(
            ControlsPointerEvent(pointerId: 1, pointerType: .mouse, clientX: 10, clientY: 10)
        )
        #expect(hoverOn == 1)
        #expect(hoverOff == 1)
        #expect(host.cursor == "auto")
    }

    @Test("Group transform selection")
    func transformGroup() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        camera.position.set(0, 0, 5)
        camera.updateMatrixWorld(true)
        let scene = Scene()
        let group = Group()
        let mesh = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
        group.add(mesh)
        scene.add(group)
        scene.updateMatrixWorld(true)
        let controls = DragControls([mesh], camera, TestControlsHost())
        controls.transformGroup = true

        var selected: Object3D?
        controls.addEventListener("dragstart") { event in
            selected = event.value("object", as: Object3D.self)
        }
        controls.handlePointerDown(
            ControlsPointerEvent(pointerId: 1, clientX: 400, clientY: 300, button: 0)
        )
        #expect(selected === group)
        controls.handlePointerUp(
            ControlsPointerEvent(pointerId: 1, clientX: 400, clientY: 300, button: 0)
        )
    }

    @Test("Disabled controls ignore input and dispose disconnects")
    func lifecycle() {
        let (_, mesh, _, host, controls) = makeSetup()
        controls.enabled = false
        controls.handlePointerDown(
            ControlsPointerEvent(pointerId: 1, clientX: 400, clientY: 300, button: 0)
        )
        #expect(controls.state == -1)
        #expect(closeTo(mesh.position, Vector3(), tolerance: 0.001))
        controls.enabled = true
        controls.dispose()
        #expect(host.cursor == "auto")
    }
}
