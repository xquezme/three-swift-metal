import Foundation
import Testing
import ThreeControls
import ThreeCore
import ThreeMath
import ThreeObjects

@MainActor
@Suite("FlyControls")
struct FlyControlsTests {
    @Test("Defaults")
    func defaults() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        let host = TestControlsHost()
        let controls = FlyControls(camera, host)

        #expect(controls.object === camera)
        #expect(controls.domElement === host)
        #expect(controls.movementSpeed == 1)
        #expect(controls.rollSpeed == 0.005)
        #expect(!controls.dragToLook)
        #expect(!controls.autoForward)
        #expect(controls.enabled)
    }

    @Test("Keyboard movement")
    func movement() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        let controls = FlyControls(camera, TestControlsHost())

        controls.handleKeyDown(ControlsKeyEvent(key: "w", code: "KeyW"))
        controls.update(1.0)
        #expect(closeTo(camera.position, Vector3(0, 0, -1), tolerance: 0.001))

        controls.handleKeyUp(ControlsKeyEvent(key: "w", code: "KeyW"))
        controls.update(1.0)
        #expect(closeTo(camera.position, Vector3(0, 0, -1), tolerance: 0.001))

        controls.handleKeyDown(ControlsKeyEvent(key: "s", code: "KeyS"))
        controls.update(1.0)
        #expect(closeTo(camera.position, Vector3(0, 0, 0), tolerance: 0.001))
        controls.handleKeyUp(ControlsKeyEvent(key: "s", code: "KeyS"))
    }

    @Test("Keyboard rotation and roll")
    func rotation() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        let controls = FlyControls(camera, TestControlsHost())

        controls.handleKeyDown(ControlsKeyEvent(key: "ArrowUp", code: "ArrowUp"))
        controls.update(1.0)
        #expect(closeTo(camera.quaternion.x, 0.005, tolerance: 0.0001))
        #expect(closeTo(camera.quaternion.y, 0, tolerance: 0.0001))
        #expect(closeTo(camera.quaternion.z, 0, tolerance: 0.0001))

        let rotated = camera.quaternion.clone()
        controls.handleKeyUp(ControlsKeyEvent(key: "ArrowUp", code: "ArrowUp"))
        controls.update(1.0)
        #expect(closeTo(camera.quaternion.x, rotated.x, tolerance: 0.0001))
        #expect(closeTo(camera.quaternion.w, rotated.w, tolerance: 0.0001))

        controls.handleKeyDown(ControlsKeyEvent(key: "q", code: "KeyQ"))
        controls.update(1.0)
        #expect(camera.quaternion.z > 0.001)
        controls.handleKeyUp(ControlsKeyEvent(key: "q", code: "KeyQ"))
    }

    @Test("Drag to look")
    func dragToLook() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        let controls = FlyControls(camera, TestControlsHost())
        controls.dragToLook = true

        controls.handlePointerDown(
            ControlsPointerEvent(pointerId: 1, clientX: 400, clientY: 300, button: 0)
        )
        controls.handlePointerMove(
            ControlsPointerEvent(pointerId: 1, clientX: 600, clientY: 300, button: -1)
        )
        controls.update(1.0)
        #expect(closeTo(camera.quaternion.y, -0.0025, tolerance: 0.0001))

        controls.handlePointerUp(
            ControlsPointerEvent(pointerId: 1, clientX: 600, clientY: 300, button: 0)
        )
        let rotated = camera.quaternion.clone()
        controls.update(1.0)
        #expect(closeTo(camera.quaternion.y, rotated.y, tolerance: 0.0001))
    }

    @Test("Pointer drag moves forward and back")
    func pointerMovement() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        let controls = FlyControls(camera, TestControlsHost())

        controls.handlePointerDown(
            ControlsPointerEvent(pointerId: 1, clientX: 100, clientY: 100, button: 0)
        )
        controls.update(1.0)
        #expect(closeTo(camera.position.z, -1, tolerance: 0.001))
        controls.handlePointerUp(
            ControlsPointerEvent(pointerId: 1, clientX: 100, clientY: 100, button: 0)
        )
        controls.update(1.0)
        #expect(closeTo(camera.position.z, -1, tolerance: 0.001))
    }

    @Test("Auto forward")
    func autoForward() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        let controls = FlyControls(camera, TestControlsHost())
        controls.autoForward = true

        controls.handleKeyDown(ControlsKeyEvent(key: "ArrowUp", code: "ArrowUp"))
        controls.handleKeyDown(ControlsKeyEvent(key: "ArrowUp", code: "ArrowUp"))
        controls.handleKeyUp(ControlsKeyEvent(key: "ArrowUp", code: "ArrowUp"))
        controls.update(1.0)
        #expect(closeTo(camera.position.z, -1, tolerance: 0.001))

        controls.handlePointerCancel()
        controls.update(1.0)
        #expect(closeTo(camera.position.z, -2, tolerance: 0.001))
    }

    @Test("Dispose")
    func dispose() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        let host = TestControlsHost()
        let controls = FlyControls(camera, host)
        controls.dispose()
        #expect(controls.domElement === host)
    }
}
