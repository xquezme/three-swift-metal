import Foundation
import Testing
import ThreeControls
import ThreeCore
import ThreeMath
import ThreeObjects

@MainActor
@Suite("PointerLockControls")
struct PointerLockControlsTests {
    @Test("Defaults")
    func defaults() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        let host = TestControlsHost()
        let controls = PointerLockControls(camera, host)

        #expect(controls.object === camera)
        #expect(controls.domElement === host)
        #expect(!controls.isLocked)
        #expect(controls.minPolarAngle == 0)
        #expect(closeTo(controls.maxPolarAngle, .pi))
        #expect(controls.pointerSpeed == 1)
        #expect(controls.getObject() === camera)
        #expect(closeTo(controls.getDirection(), Vector3(0, 0, -1)))

        var target = Vector3()
        let result = controls.getDirection(&target)
        #expect(result.equals(target))
        #expect(closeTo(target, Vector3(0, 0, -1)))
    }

    @Test("Lock and unlock")
    func lockAndUnlock() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        let host = TestControlsHost()
        let controls = PointerLockControls(camera, host)
        var lockCount = 0
        var unlockCount = 0
        controls.addEventListener("lock") { _ in lockCount += 1 }
        controls.addEventListener("unlock") { _ in unlockCount += 1 }

        controls.lock()
        #expect(host.pointerLockRequests == [false])
        #expect(host.isPointerLocked)
        controls.handlePointerLockChange()
        #expect(controls.isLocked)
        #expect(lockCount == 1)

        controls.unlock()
        #expect(host.exitPointerLockCalls == 1)
        #expect(!host.isPointerLocked)
        controls.handlePointerLockChange()
        #expect(!controls.isLocked)
        #expect(unlockCount == 1)

        controls.lock(unadjustedMovement: true)
        #expect(host.pointerLockRequests == [false, true])
    }

    @Test("Move forward and right")
    func movement() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        camera.updateMatrixWorld(true)
        let controls = PointerLockControls(camera, TestControlsHost())

        controls.moveForward(2)
        #expect(closeTo(camera.position, Vector3(0, 0, -2), tolerance: 0.001))
        controls.moveRight(3)
        #expect(closeTo(camera.position, Vector3(3, 0, -2), tolerance: 0.001))

        controls.enabled = false
        controls.moveForward(5)
        controls.moveRight(5)
        #expect(closeTo(camera.position, Vector3(3, 0, -2), tolerance: 0.001))
    }

    @Test("Pointer movement rotates the camera")
    func look() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        let controls = PointerLockControls(camera, TestControlsHost())
        var changeCount = 0
        controls.addEventListener("change") { _ in changeCount += 1 }

        controls.isLocked = false
        controls.handlePointerMove(
            ControlsPointerEvent(pointerId: 1, movementX: 100, movementY: 50)
        )
        #expect(changeCount == 0)
        #expect(camera.quaternion.equals(Quaternion()))

        controls.isLocked = true
        controls.handlePointerMove(
            ControlsPointerEvent(pointerId: 1, movementX: 100, movementY: 50)
        )
        #expect(changeCount == 1)

        var euler = Euler(0, 0, 0, .yxz)
        euler.setFromQuaternion(camera.quaternion)
        #expect(closeTo(euler.x, -0.1, tolerance: 0.001))
        #expect(closeTo(euler.y, -0.2, tolerance: 0.001))
        #expect(closeTo(euler.z, 0, tolerance: 0.001))

        let rotated = camera.quaternion.clone()
        controls.handlePointerMove(
            ControlsPointerEvent(pointerId: 1, movementX: 0, movementY: 0)
        )
        #expect(closeTo(camera.quaternion.x, rotated.x, tolerance: 0.0001))
    }

    @Test("Polar angle limits clamp pitch")
    func pitchLimits() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        let controls = PointerLockControls(camera, TestControlsHost())
        controls.isLocked = true
        controls.maxPolarAngle = .pi / 4
        controls.minPolarAngle = 0

        controls.handlePointerMove(
            ControlsPointerEvent(pointerId: 1, movementX: 0, movementY: 1000)
        )
        var euler = Euler(0, 0, 0, .yxz)
        euler.setFromQuaternion(camera.quaternion)
        #expect(closeTo(euler.x, .pi / 4, tolerance: 0.001))

        let secondCamera = PerspectiveCamera(50, 1, 0.1, 1000)
        let secondControls = PointerLockControls(secondCamera, TestControlsHost())
        secondControls.isLocked = true
        secondControls.minPolarAngle = .pi / 4
        secondControls.handlePointerMove(
            ControlsPointerEvent(pointerId: 1, movementX: 0, movementY: -1000)
        )
        var secondEuler = Euler(0, 0, 0, .yxz)
        secondEuler.setFromQuaternion(secondCamera.quaternion)
        #expect(closeTo(secondEuler.x, .pi / 4, tolerance: 0.001))
    }

    @Test("Dispose")
    func dispose() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        let controls = PointerLockControls(camera, TestControlsHost())
        controls.dispose()
        #expect(controls.getObject() === camera)
    }
}
