import CoreGraphics
import Foundation
import Testing
import ThreeControls
import ThreeCore
import ThreeMath
import ThreeObjects

@MainActor
@Suite("MapControls")
struct MapControlsTests {
    @Test("Defaults")
    func defaults() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        camera.position.set(0, 0, 5)
        let controls = MapControls(camera, TestControlsHost())

        #expect(!controls.screenSpacePanning)
        #expect(controls.mouseButtons.LEFT == ControlsMouseAction.pan.rawValue)
        #expect(controls.mouseButtons.MIDDLE == ControlsMouseAction.dolly.rawValue)
        #expect(controls.mouseButtons.RIGHT == ControlsMouseAction.rotate.rawValue)
        #expect(controls.touches.ONE == ControlsTouchAction.pan.rawValue)
        #expect(controls.touches.TWO == ControlsTouchAction.dollyRotate.rawValue)
        #expect(closeTo(controls.getDistance(), 5))
    }

    @Test("Wheel zoom behaves like OrbitControls")
    func wheelZoom() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        camera.position.set(0, 0, 5)
        let controls = MapControls(camera, TestControlsHost())

        controls.handleWheel(
            ControlsWheelEvent(clientX: 400, clientY: 300, deltaY: -100)
        )
        #expect(closeTo(controls.getDistance(), 4.75, tolerance: 0.001))
    }

    @Test("Right drag rotates like OrbitControls")
    func rightDragRotates() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        camera.position.set(0, 0, 5)
        let controls = MapControls(camera, TestControlsHost())
        camera.updateMatrixWorld()

        controls.handlePointerDown(
            ControlsPointerEvent(pointerId: 1, clientX: 400, clientY: 300, button: 2)
        )
        controls.handlePointerMove(
            ControlsPointerEvent(pointerId: 1, clientX: 500, clientY: 300, button: -1)
        )
        controls.handlePointerUp(
            ControlsPointerEvent(pointerId: 1, clientX: 500, clientY: 300, button: 2)
        )

        #expect(closeTo(controls.getAzimuthalAngle(), -.pi / 3, tolerance: 0.001))
        #expect(closeTo(camera.position, Vector3(-4.330127, 0, 2.5), tolerance: 0.001))
    }

    @Test("Screen-space pan matches OrbitControls")
    func screenSpacePan() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        camera.position.set(0, 0, 5)
        let controls = MapControls(camera, TestControlsHost())
        controls.screenSpacePanning = true
        camera.updateMatrixWorld()

        controls.handlePointerDown(
            ControlsPointerEvent(pointerId: 1, clientX: 400, clientY: 300, button: 0)
        )
        controls.handlePointerMove(
            ControlsPointerEvent(pointerId: 1, clientX: 500, clientY: 300, button: -1)
        )
        controls.handlePointerUp(
            ControlsPointerEvent(pointerId: 1, clientX: 500, clientY: 300, button: 0)
        )

        let expectedPan = 2 * 100 * 5 * tan(25 * CGFloat.pi / 180) / 600
        #expect(closeTo(camera.position, Vector3(-expectedPan, 0, 5), tolerance: 0.001))
        #expect(closeTo(controls.target, Vector3(-expectedPan, 0, 0), tolerance: 0.001))
    }

    @Test("World-plane pan intersects the target plane")
    func worldPlanePan() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        camera.position.set(0, 0, 5)
        let controls = MapControls(camera, TestControlsHost())
        camera.updateMatrixWorld()

        controls.handlePointerDown(
            ControlsPointerEvent(pointerId: 1, clientX: 400, clientY: 300, button: 0)
        )
        controls.handlePointerMove(
            ControlsPointerEvent(pointerId: 1, clientX: 500, clientY: 300, button: -1)
        )
        controls.handlePointerUp(
            ControlsPointerEvent(pointerId: 1, clientX: 500, clientY: 300, button: 0)
        )

        let expectedX = -0.25 * 5 * tan(25 * CGFloat.pi / 180)
        #expect(closeTo(camera.position.x, expectedX, tolerance: 0.001))
        #expect(closeTo(camera.position.z, 5, tolerance: 0.001))
        #expect(closeTo(controls.target.x, expectedX, tolerance: 0.001))
        #expect(closeTo(controls.target.y, 0, tolerance: 0.001))
    }
}
