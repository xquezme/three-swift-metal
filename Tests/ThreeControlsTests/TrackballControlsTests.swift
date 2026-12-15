import Foundation
import Testing
import ThreeControls
import ThreeCore
import ThreeMath
import ThreeObjects

@MainActor
@Suite("TrackballControls")
struct TrackballControlsTests {
    @Test("Defaults")
    func defaults() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        camera.position.set(0, 0, 5)
        let controls = TrackballControls(camera, TestControlsHost())

        #expect(controls.rotateSpeed == 1)
        #expect(controls.zoomSpeed == 1.2)
        #expect(controls.panSpeed == 0.3)
        #expect(controls.rollSpeed == 1)
        #expect(!controls.noRotate)
        #expect(!controls.noZoom)
        #expect(!controls.noPan)
        #expect(!controls.multiTouchRoll)
        #expect(!controls.staticMoving)
        #expect(controls.dynamicDampingFactor == 0.2)
        #expect(controls.minDistance == 0)
        #expect(controls.maxDistance == .infinity)
        #expect(controls.minZoom == 0)
        #expect(controls.maxZoom == .infinity)
        #expect(controls.keyCodes == ["KeyA", "KeyS", "KeyD"])
        #expect(controls.mouseButtons.LEFT == ControlsMouseAction.rotate.rawValue)
        #expect(controls.mouseButtons.MIDDLE == ControlsMouseAction.dolly.rawValue)
        #expect(controls.mouseButtons.RIGHT == ControlsMouseAction.pan.rawValue)
        #expect(controls.target.equals(Vector3()))
        #expect(controls.screen == ControlsRect(left: 0, top: 0, width: 800, height: 600))
        #expect(closeTo(camera.position, Vector3(0, 0, 5)))
    }

    @Test("Rotate drag")
    func rotate() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        camera.position.set(0, 0, 5)
        let controls = TrackballControls(camera, TestControlsHost())
        controls.staticMoving = true

        var startCount = 0
        var endCount = 0
        var changeCount = 0
        controls.addEventListener("start") { _ in startCount += 1 }
        controls.addEventListener("end") { _ in endCount += 1 }
        controls.addEventListener("change") { _ in changeCount += 1 }

        controls.handlePointerDown(
            ControlsPointerEvent(pointerId: 1, clientX: 400, clientY: 200, button: 0)
        )
        #expect(controls.state == 0)
        controls.handlePointerMove(
            ControlsPointerEvent(pointerId: 1, clientX: 500, clientY: 200, button: -1)
        )
        controls.update()
        controls.handlePointerUp(
            ControlsPointerEvent(pointerId: 1, clientX: 500, clientY: 200, button: 0)
        )

        let sinAngle = sin(0.25)
        let cosAngle = cos(0.25)
        #expect(closeTo(camera.position.x, -5 * sinAngle, tolerance: 0.001))
        #expect(closeTo(camera.position.y, 0, tolerance: 0.001))
        #expect(closeTo(camera.position.z, 5 * cosAngle, tolerance: 0.001))
        #expect(closeTo(camera.position.distanceTo(controls.target), 5, tolerance: 0.001))
        #expect(startCount == 1)
        #expect(endCount == 1)
        #expect(changeCount == 1)
        #expect(controls.state == -1)
    }

    @Test("Wheel zoom")
    func zoom() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        camera.position.set(0, 0, 5)
        let controls = TrackballControls(camera, TestControlsHost())
        controls.staticMoving = true

        controls.handleWheel(
            ControlsWheelEvent(clientX: 400, clientY: 300, deltaY: -100)
        )
        controls.update()
        #expect(closeTo(camera.position, Vector3(0, 0, 4.85), tolerance: 0.001))

        controls.handleWheel(
            ControlsWheelEvent(clientX: 400, clientY: 300, deltaY: 100, deltaMode: .line)
        )
        controls.update()
        // A line delta is scaled by 0.01, giving a zoom-out factor greater than one.
        #expect(camera.position.z > 4.85)
    }

    @Test("Pan drag")
    func pan() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        camera.position.set(0, 0, 5)
        let controls = TrackballControls(camera, TestControlsHost())
        controls.staticMoving = true

        controls.handlePointerDown(
            ControlsPointerEvent(pointerId: 1, clientX: 400, clientY: 300, button: 2)
        )
        #expect(controls.state == 2)
        controls.handlePointerMove(
            ControlsPointerEvent(pointerId: 1, clientX: 500, clientY: 300, button: -1)
        )
        controls.update()
        controls.handlePointerUp(
            ControlsPointerEvent(pointerId: 1, clientX: 500, clientY: 300, button: 2)
        )

        #expect(closeTo(camera.position, Vector3(-0.1875, 0, 5), tolerance: 0.001))
        #expect(closeTo(controls.target, Vector3(-0.1875, 0, 0), tolerance: 0.001))
    }

    @Test("Min and max distance clamp")
    func distanceLimits() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        camera.position.set(0, 0, 5)
        let controls = TrackballControls(camera, TestControlsHost())

        controls.maxDistance = 3
        controls.update()
        #expect(closeTo(camera.position, Vector3(0, 0, 3), tolerance: 0.001))

        camera.position.set(0, 0, 1)
        controls.minDistance = 4
        controls.maxDistance = 10
        controls.update()
        #expect(closeTo(camera.position, Vector3(0, 0, 4), tolerance: 0.001))
    }

    @Test("Reset restores initial state")
    func reset() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        camera.position.set(0, 0, 5)
        let controls = TrackballControls(camera, TestControlsHost())
        controls.staticMoving = true

        controls.handleWheel(
            ControlsWheelEvent(clientX: 400, clientY: 300, deltaY: -100)
        )
        controls.update()
        #expect(!closeTo(camera.position, Vector3(0, 0, 5)))

        controls.reset()
        #expect(closeTo(camera.position, Vector3(0, 0, 5), tolerance: 0.001))
        #expect(closeTo(controls.target, Vector3(), tolerance: 0.001))
        #expect(controls.state == -1)
    }

    @Test("Handle resize updates screen bounds")
    func handleResize() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        camera.position.set(0, 0, 5)
        let host = TestControlsHost(left: 10, top: 20, width: 1280, height: 720)
        let controls = TrackballControls(camera, host)
        #expect(controls.screen == ControlsRect(left: 10, top: 20, width: 1280, height: 720))

        host.bounds = ControlsRect(left: 0, top: 0, width: 640, height: 480)
        controls.handleResize()
        #expect(controls.screen == ControlsRect(left: 0, top: 0, width: 640, height: 480))
    }

    @Test("Dispose disconnects")
    func dispose() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        let controls = TrackballControls(camera, TestControlsHost())
        controls.dispose()
        #expect(controls.enabled)
        controls.enabled = false
        controls.dispose()
        #expect(!controls.enabled)
    }
}
