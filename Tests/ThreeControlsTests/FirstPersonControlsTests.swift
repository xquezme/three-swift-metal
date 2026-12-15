import Foundation
import Testing
import ThreeControls
import ThreeCore
import ThreeMath
import ThreeObjects

@MainActor
@Suite("FirstPersonControls")
struct FirstPersonControlsTests {
    @Test("Defaults")
    func defaults() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        let host = TestControlsHost()
        let controls = FirstPersonControls(camera, host)

        #expect(controls.object === camera)
        #expect(controls.domElement === host)
        #expect(controls.movementSpeed == 1)
        #expect(controls.lookSpeed == 0.005)
        #expect(controls.activeLook)
        #expect(controls.dampingFactor == 0.1)
        #expect(controls.lookVertical)
        #expect(!controls.autoForward)
        #expect(!controls.heightSpeed)
        #expect(controls.heightCoef == 1)
        #expect(controls.heightMin == 0)
        #expect(controls.heightMax == 1)
        #expect(!controls.constrainVertical)
        #expect(controls.verticalMin == 0)
        #expect(closeTo(controls.verticalMax, .pi))
        #expect(!controls.mouseDragOn)
        #expect(controls.enabled)
    }

    @Test("Forward movement eases toward speed")
    func forwardMovement() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        let controls = FirstPersonControls(camera, TestControlsHost())

        controls.handleKeyDown(ControlsKeyEvent(key: "w", code: "KeyW"))
        controls.update(1.0)
        #expect(closeTo(camera.position, Vector3(0, 0, -0.1), tolerance: 0.001))

        controls.update(1.0)
        #expect(closeTo(camera.position, Vector3(0, 0, -0.29), tolerance: 0.001))

        controls.handleKeyUp(ControlsKeyEvent(key: "w", code: "KeyW"))
        controls.update(1.0)
        #expect(closeTo(camera.position.z, -0.461, tolerance: 0.001))
    }

    @Test("Strafe movement")
    func strafe() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        let controls = FirstPersonControls(camera, TestControlsHost())

        controls.handleKeyDown(ControlsKeyEvent(key: "d", code: "KeyD"))
        controls.update(1.0)
        #expect(closeTo(camera.position.x, 0.1, tolerance: 0.001))
        #expect(closeTo(camera.position.z, 0, tolerance: 0.001))
        controls.handleKeyUp(ControlsKeyEvent(key: "d", code: "KeyD"))

        let leftCamera = PerspectiveCamera(50, 1, 0.1, 1000)
        let leftControls = FirstPersonControls(leftCamera, TestControlsHost())
        leftControls.handleKeyDown(ControlsKeyEvent(key: "a", code: "KeyA"))
        leftControls.update(1.0)
        #expect(closeTo(leftCamera.position.x, -0.1, tolerance: 0.001))
    }

    @Test("Pointer drag looks around")
    func pointerLook() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        let controls = FirstPersonControls(camera, TestControlsHost())

        controls.handlePointerDown(
            ControlsPointerEvent(pointerId: 1, clientX: 10, clientY: 10, button: 0)
        )
        #expect(controls.mouseDragOn)
        controls.handlePointerMove(
            ControlsPointerEvent(pointerId: 1, clientX: 110, clientY: 10, button: -1)
        )
        controls.update(1.0)

        var direction = Vector3()
        camera.getWorldDirection(&direction)
        let expected = sin(MathUtils.degToRad(0.05))
        #expect(closeTo(direction.x, expected, tolerance: 0.0001))
        #expect(closeTo(direction.z, -1, tolerance: 0.0005))

        controls.handlePointerUp(
            ControlsPointerEvent(pointerId: 1, clientX: 110, clientY: 10, button: 0)
        )
        #expect(!controls.mouseDragOn)
    }

    @Test("Auto forward moves along look direction")
    func autoForward() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        let controls = FirstPersonControls(camera, TestControlsHost())
        controls.autoForward = true

        controls.update(1.0)
        #expect(closeTo(camera.position, Vector3(0, 0, -0.1), tolerance: 0.001))
    }

    @Test("Look at target")
    func lookAt() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        let controls = FirstPersonControls(camera, TestControlsHost())

        let result = controls.lookAt(10, 0, 0)
        #expect(result === controls)
        var direction = Vector3()
        camera.getWorldDirection(&direction)
        #expect(closeTo(direction.x, 1, tolerance: 0.001))

        controls.lookAt(Vector3(0, 0, -10))
        camera.getWorldDirection(&direction)
        #expect(closeTo(direction.z, -1, tolerance: 0.001))
    }

    @Test("Dispose")
    func dispose() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        let controls = FirstPersonControls(camera, TestControlsHost())
        controls.dispose()
        #expect(controls.enabled)
    }
}
