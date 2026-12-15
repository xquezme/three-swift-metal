import Foundation
import Testing
import ThreeControls
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("ArcballControls")
struct ArcballControlsTests {
    private struct Setup {
        let scene: Scene
        let camera: PerspectiveCamera
        let host: TestControlsHost
        let controls: ArcballControls
    }

    private func makeSetup() -> Setup {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        camera.position.set(0, 0, 5)
        camera.updateMatrixWorld(true)
        let scene = Scene()
        let host = TestControlsHost()
        let controls = ArcballControls(camera, host, scene)
        scene.updateMatrixWorld(true)
        return Setup(scene: scene, camera: camera, host: host, controls: controls)
    }

    @Test("Defaults")
    func defaults() {
        let setup = makeSetup()
        let controls = setup.controls

        #expect(controls.object === setup.camera)
        #expect(controls.domElement === setup.host)
        #expect(controls.scene === setup.scene)
        #expect(controls.target.equals(Vector3()))
        #expect(controls.radiusFactor == 0.67)
        #expect(controls.scaleFactor == 1.1)
        #expect(controls.dampingFactor == 25)
        #expect(controls.wMax == 20)
        #expect(controls.enableAnimations)
        #expect(!controls.enableGrid)
        #expect(!controls.cursorZoom)
        #expect(controls.minFov == 5)
        #expect(controls.maxFov == 90)
        #expect(controls.rotateSpeed == 1)
        #expect(controls.enablePan)
        #expect(controls.enableRotate)
        #expect(controls.enableZoom)
        #expect(controls.enableGizmos)
        #expect(controls.enableFocus)
        #expect(controls.minDistance == 0)
        #expect(controls.maxDistance == .infinity)
        #expect(controls.minZoom == 0)
        #expect(controls.maxZoom == .infinity)
        #expect(controls.focusAnimationTime == 500)
        #expect(!controls.adjustNearFar)
        #expect(controls.mouseActions.count == 7)
        #expect(controls.mouseActions.contains(ArcballMouseAction(operation: "ROTATE", mouse: "0")))
        #expect(controls.mouseActions.contains(ArcballMouseAction(operation: "PAN", mouse: "2")))
        #expect(controls.mouseActions.contains(ArcballMouseAction(operation: "PAN", mouse: "0", key: "CTRL")))
        #expect(controls.mouseActions.contains(ArcballMouseAction(operation: "ZOOM", mouse: "WHEEL")))
        #expect(controls.mouseActions.contains(ArcballMouseAction(operation: "FOV", mouse: "WHEEL", key: "SHIFT")))
        #expect(setup.scene.children.count == 1)
        #expect(setup.scene.children[0] is Group)
    }

    @Test("Pointer drag rotates around the target and fires events")
    func rotateDrag() {
        let setup = makeSetup()
        let controls = setup.controls
        controls.enableAnimations = false
        var events: [String] = []
        for name in ["start", "change", "end"] {
            controls.addEventListener(name) { _ in events.append(name) }
        }
        let initialPosition = setup.camera.position.clone()

        controls.handlePointerDown(
            ControlsPointerEvent(pointerId: 1, clientX: 500, clientY: 300, button: 0)
        )
        #expect(controls.state == -1)
        #expect(events.contains("start"))
        controls.handlePointerMove(
            ControlsPointerEvent(pointerId: 1, clientX: 500, clientY: 200, button: -1)
        )
        let rotatedPosition = setup.camera.position.clone()
        let rotation = setup.camera.quaternion.clone()
        controls.handlePointerUp(
            ControlsPointerEvent(pointerId: 1, clientX: 500, clientY: 200, button: 0)
        )

        #expect(events.contains("change"))
        #expect(events.contains("end"))
        #expect(!closeTo(rotatedPosition, initialPosition, tolerance: 0.01))
        #expect(closeTo(rotatedPosition.distanceTo(controls.target), 5, tolerance: 0.001))
        #expect(rotation.w < 0.999)
        #expect(events.filter { $0 == "start" }.count == 1)
        #expect(events.filter { $0 == "end" }.count == 1)
    }

    @Test("Right drag pans camera and target together")
    func panDrag() {
        let setup = makeSetup()
        let controls = setup.controls
        var offsetBefore = setup.camera.position.clone()
        offsetBefore.sub(controls.target)

        controls.handlePointerDown(
            ControlsPointerEvent(pointerId: 1, clientX: 450, clientY: 300, button: 2)
        )
        controls.handlePointerMove(
            ControlsPointerEvent(pointerId: 1, clientX: 550, clientY: 300, button: -1)
        )
        controls.handlePointerUp(
            ControlsPointerEvent(pointerId: 1, clientX: 550, clientY: 300, button: 2)
        )

        #expect(!closeTo(controls.target, Vector3(), tolerance: 0.001))
        #expect(!closeTo(setup.camera.position, Vector3(0, 0, 5), tolerance: 0.001))
        var offsetAfter = setup.camera.position.clone()
        offsetAfter.sub(controls.target)
        #expect(closeTo(offsetAfter, offsetBefore, tolerance: 0.001))
        #expect(closeTo(setup.camera.position.x, controls.target.x, tolerance: 0.001))
    }

    @Test("Control drag pans and respects enablePan")
    func controlPan() {
        let setup = makeSetup()
        let controls = setup.controls
        controls.enablePan = false
        controls.handlePointerDown(
            ControlsPointerEvent(pointerId: 1, clientX: 450, clientY: 300, button: 0, ctrlKey: true)
        )
        controls.handlePointerMove(
            ControlsPointerEvent(pointerId: 1, clientX: 550, clientY: 300, button: -1, ctrlKey: true)
        )
        controls.handlePointerUp(
            ControlsPointerEvent(pointerId: 1, clientX: 550, clientY: 300, button: 0, ctrlKey: true)
        )
        #expect(closeTo(controls.target, Vector3(), tolerance: 0.001))
        #expect(closeTo(setup.camera.position, Vector3(0, 0, 5), tolerance: 0.001))
    }

    @Test("Wheel zooms camera and respects limits")
    func wheelZoom() {
        let setup = makeSetup()
        let controls = setup.controls
        var events: [String] = []
        for name in ["start", "change", "end"] {
            controls.addEventListener(name) { _ in events.append(name) }
        }

        controls.handleWheel(ControlsWheelEvent(clientX: 400, clientY: 300, deltaY: -125))
        #expect(closeTo(setup.camera.position, Vector3(0, 0, 5 / 1.1), tolerance: 0.001))
        #expect(events.contains("start"))
        #expect(events.contains("change"))
        #expect(events.contains("end"))

        setup.camera.position.set(0, 0, 5)
        setup.camera.updateMatrixWorld(true)
        controls.setCamera(setup.camera)
        controls.minDistance = 4.5
        controls.handleWheel(ControlsWheelEvent(clientX: 400, clientY: 300, deltaY: -250))
        #expect(closeTo(setup.camera.position.z, 4.5, tolerance: 0.001))

        controls.maxDistance = 6
        setup.camera.position.set(0, 0, 5)
        setup.camera.updateMatrixWorld(true)
        controls.setCamera(setup.camera)
        controls.handleWheel(ControlsWheelEvent(clientX: 400, clientY: 300, deltaY: 250))
        #expect(closeTo(setup.camera.position.z, 6, tolerance: 0.001))
    }

    @Test("Single touch drag rotates")
    func touchRotate() {
        let setup = makeSetup()
        let controls = setup.controls
        controls.enableAnimations = false
        controls.handlePointerDown(
            ControlsPointerEvent(
                pointerId: 1,
                pointerType: .touch,
                clientX: 500,
                clientY: 300,
                button: 0,
            )
        )
        controls.handlePointerMove(
            ControlsPointerEvent(
                pointerId: 1,
                pointerType: .touch,
                clientX: 500,
                clientY: 220,
                button: -1,
            )
        )
        controls.handlePointerUp(
            ControlsPointerEvent(
                pointerId: 1,
                pointerType: .touch,
                clientX: 500,
                clientY: 220,
                button: 0,
            )
        )
        #expect(!closeTo(setup.camera.position, Vector3(0, 0, 5), tolerance: 0.01))
        #expect(closeTo(setup.camera.position.distanceTo(controls.target), 5, tolerance: 0.001))
    }

    @Test("Reset restores camera and target and dispose removes gizmos")
    func resetAndDispose() {
        let setup = makeSetup()
        let controls = setup.controls
        controls.handleWheel(ControlsWheelEvent(clientX: 400, clientY: 300, deltaY: -250))
        controls.handlePointerDown(
            ControlsPointerEvent(pointerId: 1, clientX: 450, clientY: 300, button: 2)
        )
        controls.handlePointerMove(
            ControlsPointerEvent(pointerId: 1, clientX: 500, clientY: 320, button: -1)
        )
        controls.handlePointerUp(
            ControlsPointerEvent(pointerId: 1, clientX: 500, clientY: 320, button: 2)
        )
        #expect(!closeTo(setup.camera.position, Vector3(0, 0, 5), tolerance: 0.001))

        controls.reset()
        #expect(closeTo(setup.camera.position, Vector3(0, 0, 5), tolerance: 0.001))
        #expect(closeTo(setup.camera.quaternion.x, 0, tolerance: 0.001))
        #expect(closeTo(setup.camera.quaternion.y, 0, tolerance: 0.001))
        #expect(closeTo(setup.camera.quaternion.z, 0, tolerance: 0.001))
        #expect(closeTo(setup.camera.quaternion.w, 1, tolerance: 0.001))
        #expect(closeTo(controls.target, Vector3(), tolerance: 0.001))

        var disposed = 0
        for child in setup.scene.children {
            child.traverse { object in
                if let line = object as? Line {
                    line.geometry.addEventListener("dispose") { _ in disposed += 1 }
                    line.material.addEventListener("dispose") { _ in disposed += 1 }
                }
            }
        }
        controls.dispose()
        #expect(disposed > 0)
        #expect(setup.scene.children.isEmpty)
    }

    @Test("Save state restores a captured pose")
    func saveState() {
        let setup = makeSetup()
        let controls = setup.controls
        setup.camera.position.set(1, 2, 5)
        setup.camera.lookAt(Vector3())
        setup.camera.updateMatrixWorld(true)
        controls.setCamera(setup.camera)
        controls.saveState()

        controls.handleWheel(ControlsWheelEvent(clientX: 400, clientY: 300, deltaY: -250))
        #expect(!closeTo(setup.camera.position, Vector3(1, 2, 5), tolerance: 0.01))
        controls.reset()
        #expect(closeTo(setup.camera.position, Vector3(1, 2, 5), tolerance: 0.001))
    }

    @Test("Mouse actions can be changed and removed")
    func mouseActions() {
        let setup = makeSetup()
        let controls = setup.controls
        #expect(controls.setMouseAction("PAN", mouse: 1))
        #expect(controls.mouseActions.contains(ArcballMouseAction(operation: "PAN", mouse: "1")))
        #expect(!controls.setMouseAction("RANDOM", mouse: 1))
        #expect(!controls.setMouseAction("PAN", mouse: "WHEEL"))
        #expect(controls.unsetMouseAction(mouse: 1))
        #expect(!controls.mouseActions.contains(ArcballMouseAction(operation: "PAN", mouse: "1")))
        #expect(!controls.unsetMouseAction(mouse: 1))
    }

    @Test("Handle resize and gizmo visibility")
    func resizeAndGizmos() {
        let setup = makeSetup()
        let controls = setup.controls
        var changeCount = 0
        controls.addEventListener("change") { _ in changeCount += 1 }
        controls.handleResize()
        #expect(changeCount == 1)
        controls.setTbRadius(0.5)
        #expect(controls.radiusFactor == 0.5)
        #expect(changeCount == 2)
        controls.setGizmosVisible(false)
        #expect(setup.scene.children[0].visible == false)
        #expect(changeCount == 3)
        #expect(controls.getRaycaster() === controls.getRaycaster())
    }
}
