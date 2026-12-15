import CoreGraphics
import Foundation
import Testing
import ThreeControls
import ThreeCore
import ThreeMath
import ThreeObjects

@MainActor
@Suite("OrbitControls")
struct OrbitControlsTests {
    @Test("Defaults")
    func defaults() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        camera.position.set(0, 0, 5)
        let host = TestControlsHost()
        let controls = OrbitControls(camera, host)

        #expect(controls.object === camera)
        #expect(controls.domElement === host)
        #expect(controls.enabled)
        #expect(controls.state == -1)
        #expect(controls.target.equals(Vector3()))
        #expect(controls.cursor.equals(Vector3()))
        #expect(controls.minDistance == 0)
        #expect(controls.maxDistance == .infinity)
        #expect(controls.minZoom == 0)
        #expect(controls.maxZoom == .infinity)
        #expect(controls.minTargetRadius == 0)
        #expect(controls.maxTargetRadius == .infinity)
        #expect(controls.minPolarAngle == 0)
        #expect(closeTo(controls.maxPolarAngle, .pi))
        #expect(controls.minAzimuthAngle == -.infinity)
        #expect(controls.maxAzimuthAngle == .infinity)
        #expect(!controls.enableDamping)
        #expect(closeTo(controls.dampingFactor, 0.05))
        #expect(controls.enableZoom)
        #expect(controls.zoomSpeed == 1)
        #expect(controls.enableRotate)
        #expect(controls.rotateSpeed == 1)
        #expect(controls.keyRotateSpeed == 1)
        #expect(controls.enablePan)
        #expect(controls.panSpeed == 1)
        #expect(controls.screenSpacePanning)
        #expect(controls.keyPanSpeed == 7)
        #expect(!controls.zoomToCursor)
        #expect(!controls.autoRotate)
        #expect(controls.autoRotateSpeed == 2)
        #expect(controls.cursorStyle == "auto")
        #expect(controls.keys["LEFT"] as? String == "ArrowLeft")
        #expect(controls.keys["UP"] as? String == "ArrowUp")
        #expect(controls.keys["RIGHT"] as? String == "ArrowRight")
        #expect(controls.keys["BOTTOM"] as? String == "ArrowDown")
        #expect(controls.mouseButtons.LEFT == ControlsMouseAction.rotate.rawValue)
        #expect(controls.mouseButtons.MIDDLE == ControlsMouseAction.dolly.rawValue)
        #expect(controls.mouseButtons.RIGHT == ControlsMouseAction.pan.rawValue)
        #expect(controls.touches.ONE == ControlsTouchAction.rotate.rawValue)
        #expect(controls.touches.TWO == ControlsTouchAction.dollyPan.rawValue)
        #expect(closeTo(controls.getDistance(), 5))
        #expect(closeTo(controls.getPolarAngle(), .pi / 2))
        #expect(closeTo(controls.getAzimuthalAngle(), 0))
        #expect(closeTo(camera.position, Vector3(0, 0, 5)))
    }

    @Test("Rotate with pointer drag")
    func rotate() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        camera.position.set(0, 0, 5)
        let host = TestControlsHost()
        let controls = OrbitControls(camera, host)
        camera.updateMatrixWorld()

        var changeCount = 0
        var objectChangeCount = 0
        var startCount = 0
        var endCount = 0
        controls.addEventListener("change") { _ in changeCount += 1 }
        controls.addEventListener("objectChange") { _ in objectChangeCount += 1 }
        controls.addEventListener("start") { _ in startCount += 1 }
        controls.addEventListener("end") { _ in endCount += 1 }

        controls.handlePointerDown(
            ControlsPointerEvent(pointerId: 1, clientX: 400, clientY: 300, button: 0)
        )
        #expect(controls.state == 0)
        #expect(startCount == 1)
        #expect(host.capturedPointers == [1])

        controls.handlePointerMove(
            ControlsPointerEvent(pointerId: 1, clientX: 500, clientY: 300, button: -1)
        )
        controls.handlePointerUp(
            ControlsPointerEvent(pointerId: 1, clientX: 500, clientY: 300, button: 0)
        )

        #expect(closeTo(controls.getAzimuthalAngle(), -.pi / 3))
        #expect(closeTo(controls.getPolarAngle(), .pi / 2))
        #expect(closeTo(camera.position, Vector3(-4.330127, 0, 2.5), tolerance: 0.001))
        #expect(closeTo(controls.getDistance(), 5, tolerance: 0.001))
        #expect(changeCount == 1)
        #expect(objectChangeCount == 1)
        #expect(endCount == 1)
        #expect(controls.state == -1)
        #expect(host.releasedPointers == [1])
    }

    @Test("Wheel zoom and distance limits")
    func wheelZoom() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        camera.position.set(0, 0, 5)
        let host = TestControlsHost()
        let controls = OrbitControls(camera, host)

        var startCount = 0
        var endCount = 0
        controls.addEventListener("start") { _ in startCount += 1 }
        controls.addEventListener("end") { _ in endCount += 1 }

        controls.handleWheel(
            ControlsWheelEvent(clientX: 400, clientY: 300, deltaY: -100)
        )
        #expect(closeTo(controls.getDistance(), 4.75, tolerance: 0.001))
        #expect(closeTo(camera.position, Vector3(0, 0, 4.75), tolerance: 0.001))
        #expect(startCount == 1)
        #expect(endCount == 1)

        controls.handleWheel(
            ControlsWheelEvent(clientX: 400, clientY: 300, deltaY: 100)
        )
        #expect(closeTo(controls.getDistance(), 5, tolerance: 0.001))

        controls.minDistance = 2
        controls.maxDistance = 3
        controls.handleWheel(
            ControlsWheelEvent(clientX: 400, clientY: 300, deltaY: -10000)
        )
        #expect(closeTo(controls.getDistance(), 2, tolerance: 0.001))
        controls.handleWheel(
            ControlsWheelEvent(clientX: 400, clientY: 300, deltaY: 10000)
        )
        #expect(closeTo(controls.getDistance(), 3, tolerance: 0.001))
    }

    @Test("Wheel zoom modes and limits")
    func wheelZoomModes() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        camera.position.set(0, 0, 5)
        let host = TestControlsHost()
        let controls = OrbitControls(camera, host)

        controls.handleWheel(
            ControlsWheelEvent(clientX: 400, clientY: 300, deltaY: -1, deltaMode: .line)
        )
        // A line delta is scaled by 16, giving 0.95^(0.16).
        #expect(closeTo(controls.getDistance(), 5 * pow(0.95, 0.16), tolerance: 0.001))

        controls.handleWheel(
            ControlsWheelEvent(clientX: 400, clientY: 300, deltaY: -1, deltaMode: .page)
        )
        #expect(controls.getDistance() < 5)

        let orthographic = OrthographicCamera(-1, 1, 1, -1, 0.1, 1000)
        orthographic.position.set(0, 0, 5)
        let orthoControls = OrbitControls(orthographic, TestControlsHost())
        orthoControls.minZoom = 0.98
        orthoControls.maxZoom = 1.02
        orthoControls.handleWheel(
            ControlsWheelEvent(clientX: 400, clientY: 300, deltaY: -100)
        )
        #expect(closeTo(orthographic.zoom, 1.02, tolerance: 0.0001))
        orthoControls.handleWheel(
            ControlsWheelEvent(clientX: 400, clientY: 300, deltaY: 100)
        )
        #expect(closeTo(orthographic.zoom, 0.98, tolerance: 0.0001))
    }

    @Test("Pan with right mouse drag")
    func pan() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        camera.position.set(0, 0, 5)
        let host = TestControlsHost()
        let controls = OrbitControls(camera, host)
        camera.updateMatrixWorld()

        controls.handlePointerDown(
            ControlsPointerEvent(pointerId: 1, clientX: 400, clientY: 300, button: 2)
        )
        #expect(controls.state == 2)
        controls.handlePointerMove(
            ControlsPointerEvent(pointerId: 1, clientX: 500, clientY: 300, button: -1)
        )
        controls.handlePointerUp(
            ControlsPointerEvent(pointerId: 1, clientX: 500, clientY: 300, button: 2)
        )

        let expectedPan = 2 * 100 * 5 * tan(25 * CGFloat.pi / 180) / 600
        #expect(closeTo(camera.position, Vector3(-expectedPan, 0, 5), tolerance: 0.001))
        #expect(closeTo(controls.target, Vector3(-expectedPan, 0, 0), tolerance: 0.001))
        #expect(controls.state == -1)
    }

    @Test("Damping applies in update")
    func damping() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        camera.position.set(0, 0, 5)
        let host = TestControlsHost()
        let controls = OrbitControls(camera, host)
        camera.updateMatrixWorld()
        controls.enableDamping = true
        controls.dampingFactor = 0.05

        controls.handlePointerDown(
            ControlsPointerEvent(pointerId: 1, clientX: 400, clientY: 300, button: 0)
        )
        controls.handlePointerMove(
            ControlsPointerEvent(pointerId: 1, clientX: 500, clientY: 300, button: -1)
        )
        controls.handlePointerUp(
            ControlsPointerEvent(pointerId: 1, clientX: 500, clientY: 300, button: 0)
        )

        let angle = CGFloat.pi / 3
        #expect(closeTo(controls.getAzimuthalAngle(), -angle * 0.05, tolerance: 0.0005))

        controls.update()
        let second = -angle * 0.05 - angle * 0.95 * 0.05
        #expect(closeTo(controls.getAzimuthalAngle(), second, tolerance: 0.0005))

        controls.update()
        let third = second - angle * 0.95 * 0.95 * 0.05
        #expect(closeTo(controls.getAzimuthalAngle(), third, tolerance: 0.0005))
    }

    @Test("Polar and azimuth limits clamp")
    func angleLimits() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        camera.position.set(0, 0, 5)
        let controls = OrbitControls(camera, TestControlsHost())

        controls.minPolarAngle = .pi / 4
        controls.maxPolarAngle = 3 * .pi / 4
        controls.rotateUp(10)
        #expect(closeTo(controls.getPolarAngle(), .pi / 4, tolerance: 0.001))

        controls.minAzimuthAngle = -.pi / 4
        controls.maxAzimuthAngle = .pi / 4
        controls.rotateLeft(10)
        #expect(closeTo(controls.getAzimuthalAngle(), -.pi / 4, tolerance: 0.001))
        #expect(closeTo(controls.getPolarAngle(), .pi / 4, tolerance: 0.001))
    }

    @Test("Auto rotate")
    func autoRotate() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        camera.position.set(0, 0, 5)
        let controls = OrbitControls(camera, TestControlsHost())
        controls.autoRotate = true
        controls.autoRotateSpeed = 2

        controls.update()
        let perFrame = 2 * CGFloat.pi / 60 / 60 * 2
        #expect(closeTo(controls.getAzimuthalAngle(), -perFrame, tolerance: 0.0001))

        controls.update(1.0)
        let perSecond = 2 * CGFloat.pi / 60 * 2
        #expect(closeTo(controls.getAzimuthalAngle(), -perFrame - perSecond, tolerance: 0.001))
    }

    @Test("Save state and reset")
    func saveStateAndReset() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        camera.position.set(0, 0, 5)
        let controls = OrbitControls(camera, TestControlsHost())

        controls.rotateLeft(0.5)
        #expect(!closeTo(camera.position, Vector3(0, 0, 5)))
        controls.reset()
        #expect(closeTo(camera.position, Vector3(0, 0, 5), tolerance: 0.001))
        #expect(closeTo(controls.target, Vector3(), tolerance: 0.001))
        #expect(closeTo(controls.getAzimuthalAngle(), 0, tolerance: 0.001))

        controls.target.set(1, 2, 3)
        camera.zoom = 2
        controls.update()
        controls.saveState()
        let savedPosition = camera.position.clone()
        let savedTarget = controls.target.clone()
        #expect(closeTo(controls.position0, savedPosition))
        #expect(closeTo(controls.target0, savedTarget))
        #expect(controls.zoom0 == 2)

        controls.rotateLeft(0.4)
        controls.target.set(4, 5, 6)
        camera.zoom = 3
        controls.reset()
        #expect(closeTo(controls.target, savedTarget, tolerance: 0.001))
        #expect(closeTo(camera.position, savedPosition, tolerance: 0.001))
        #expect(closeTo(camera.zoom, 2))
        #expect(controls.state == -1)
    }

    @Test("Connect, disconnect, dispose, and cursor style")
    func lifecycle() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        camera.position.set(0, 0, 5)
        let host = TestControlsHost()
        let secondHost = TestControlsHost()
        let controls = OrbitControls(camera, host)

        controls.cursorStyle = "grab"
        #expect(host.cursor == "grab")
        controls.handlePointerDown(
            ControlsPointerEvent(pointerId: 1, clientX: 400, clientY: 300, button: 0)
        )
        #expect(host.cursor == "grabbing")
        #expect(controls.state == 0)

        controls.connect(secondHost)
        #expect(controls.state == -1)
        #expect(secondHost.cursor == "grab")
        #expect(controls.domElement === secondHost)

        controls.disconnect()
        #expect(controls.state == -1)
        #expect(secondHost.cursor == "auto")
        controls.dispose()
        #expect(controls.state == -1)
    }

    @Test("Key panning listens and stops")
    func keyPanning() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        camera.position.set(0, 0, 5)
        let host = TestControlsHost()
        let controls = OrbitControls(camera, host)
        camera.updateMatrixWorld()

        controls.listenToKeyEvents(host)
        controls.handleKeyDown(ControlsKeyEvent(key: "ArrowUp", code: "ArrowUp"))
        let expectedPan = 2 * controls.keyPanSpeed * 5 * tan(25 * CGFloat.pi / 180) / 600
        #expect(closeTo(camera.position.y, expectedPan, tolerance: 0.001))
        #expect(closeTo(controls.target.y, expectedPan, tolerance: 0.001))

        let position = camera.position.clone()
        controls.stopListenToKeyEvents()
        controls.handleKeyDown(ControlsKeyEvent(key: "ArrowUp", code: "ArrowUp"))
        #expect(closeTo(camera.position, position, tolerance: 0.0001))

        controls.listenToKeyEvents(host)
        let polarBefore = controls.getPolarAngle()
        controls.handleKeyDown(
            ControlsKeyEvent(key: "ArrowUp", code: "ArrowUp", ctrlKey: true)
        )
        #expect(controls.getPolarAngle() < polarBefore)
        controls.stopListenToKeyEvents()
    }

    @Test("Touch rotate")
    func touchRotate() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        camera.position.set(0, 0, 5)
        let controls = OrbitControls(camera, TestControlsHost())

        controls.handlePointerDown(
            ControlsPointerEvent(
                pointerId: 1,
                pointerType: .touch,
                clientX: 400,
                clientY: 300,
                button: 0,
            )
        )
        #expect(controls.state == 3)
        controls.handlePointerMove(
            ControlsPointerEvent(
                pointerId: 1,
                pointerType: .touch,
                clientX: 500,
                clientY: 300,
                button: -1,
            )
        )
        controls.handlePointerUp(
            ControlsPointerEvent(
                pointerId: 1,
                pointerType: .touch,
                clientX: 500,
                clientY: 300,
                button: 0,
            )
        )
        #expect(closeTo(controls.getAzimuthalAngle(), -.pi / 3, tolerance: 0.001))
        #expect(controls.state == -1)
    }

    @Test("Public programmatic helpers")
    func programmaticHelpers() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        camera.position.set(0, 0, 5)
        let controls = OrbitControls(camera, TestControlsHost())

        controls.pan(100, 0)
        #expect(controls.target.x < 0)
        controls.dollyIn(0.5)
        #expect(controls.getDistance() < 5)
        controls.dollyOut(0.5)
        controls.rotateLeft(0.25)
        #expect(controls.getAzimuthalAngle() < 0)
        controls.rotateUp(0.1)
        #expect(controls.getPolarAngle() < .pi / 2)
    }
}
