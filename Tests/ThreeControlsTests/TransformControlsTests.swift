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
@Suite("TransformControls")
struct TransformControlsTests {
    private struct Setup {
        let scene: Scene
        let mesh: Mesh
        let camera: PerspectiveCamera
        let host: TestControlsHost
        let controls: TransformControls
    }

    private func makeSetup(
        cameraPosition: Vector3 = Vector3(0, 0, 5),
        meshPosition: Vector3 = Vector3(),
    ) -> Setup {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        camera.position.copy(cameraPosition)
        camera.lookAt(Vector3())
        camera.updateMatrixWorld(true)
        let scene = Scene()
        let mesh = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
        mesh.position.copy(meshPosition)
        scene.add(mesh)
        let host = TestControlsHost()
        let controls = TransformControls(camera, host)
        scene.add(controls.getHelper())
        controls.attach(mesh)
        scene.updateMatrixWorld(true)
        return Setup(scene: scene, mesh: mesh, camera: camera, host: host, controls: controls)
    }

    private func screenPoint(_ normalized: Vector2, host: TestControlsHost = TestControlsHost()) -> (CGFloat, CGFloat) {
        let x = CGFloat((CGFloat(normalized.x) + 1) / 2 * host.bounds.width + host.bounds.left)
        let y = CGFloat((1 - CGFloat(normalized.y)) / 2 * host.bounds.height + host.bounds.top)
        return (x, y)
    }

    private func pointer(
        _ normalized: Vector2,
        button: Int = -1,
        pointerId: Int = 1,
        host: TestControlsHost = TestControlsHost(),
    ) -> ControlsPointerEvent {
        let point = screenPoint(normalized, host: host)
        return ControlsPointerEvent(
            pointerId: pointerId,
            clientX: point.0,
            clientY: point.1,
            button: button,
        )
    }

    private func projectedNDC(_ worldPoint: Vector3, camera: PerspectiveCamera) -> Vector2 {
        var projected = worldPoint
        projected.project(camera)
        return Vector2(projected.x, projected.y)
    }

    private func projectedPointer(
        _ worldPoint: Vector3,
        camera: PerspectiveCamera,
        button: Int = -1,
        host: TestControlsHost,
    ) -> ControlsPointerEvent {
        var projected = worldPoint
        projected.project(camera)
        let point = screenPoint(Vector2(projected.x, projected.y), host: host)
        return ControlsPointerEvent(
            pointerId: 1,
            clientX: point.0,
            clientY: point.1,
            button: button,
        )
    }

    @Test("Defaults")
    func defaults() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        camera.position.set(0, 0, 5)
        let host = TestControlsHost()
        let controls = TransformControls(camera, host)

        #expect(controls.camera === camera)
        #expect(controls.object == nil)
        #expect(controls.domElement === host)
        #expect(controls.enabled)
        #expect(controls.axis == nil)
        #expect(controls.mode == "translate")
        #expect(controls.getMode() == "translate")
        #expect(controls.space == "world")
        #expect(controls.size == 1)
        #expect(controls.dragging == false)
        #expect(controls.translationSnap == nil)
        #expect(controls.rotationSnap == nil)
        #expect(controls.scaleSnap == nil)
        #expect(controls.showX)
        #expect(controls.showY)
        #expect(controls.showZ)
        #expect(controls.showXY)
        #expect(controls.showYZ)
        #expect(controls.showXZ)
        #expect(controls.showXYZE)
        #expect(controls.showE)
        #expect(controls.minX == -.infinity)
        #expect(controls.maxX == .infinity)
        #expect(controls.minY == -.infinity)
        #expect(controls.maxY == .infinity)
        #expect(controls.minZ == -.infinity)
        #expect(controls.maxZ == .infinity)
        #expect(controls.viewport == nil)
        #expect(controls.getHelper().visible == false)
        #expect(controls.getHelper().parent == nil)
    }

    @Test("Attach and detach")
    func attachDetach() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        let mesh = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
        let scene = Scene()
        scene.add(mesh)
        let controls = TransformControls(camera, TestControlsHost())
        scene.add(controls.getHelper())

        var events: [String] = []
        controls.addEventListener("object-changed") { events.append($0.type) }
        controls.addEventListener("axis-changed") { events.append($0.type) }
        controls.addEventListener("change") { events.append($0.type) }

        let returned = controls.attach(mesh)
        #expect(returned === controls)
        #expect(controls.object === mesh)
        #expect(controls.getHelper().visible)
        #expect(events.contains("object-changed"))
        #expect(events.contains("change"))

        controls.axis = "X"
        let detached = controls.detach()
        #expect(detached === controls)
        #expect(controls.object == nil)
        #expect(controls.axis == nil)
        #expect(controls.getHelper().visible == false)
        #expect(events.contains("axis-changed"))
    }

    @Test("Property setters dispatch change events")
    func propertyChanges() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        let controls = TransformControls(camera, TestControlsHost())
        var changed: [String] = []
        controls.addEventListener("change") { _ in changed.append("change") }
        for name in [
            "mode-changed",
            "space-changed",
            "size-changed",
            "translationSnap-changed",
            "rotationSnap-changed",
            "scaleSnap-changed",
            "showX-changed",
            "minX-changed",
            "maxX-changed",
        ] {
            controls.addEventListener(name) { _ in changed.append(name) }
        }

        controls.setMode("rotate")
        controls.setSpace("local")
        controls.setSize(2)
        controls.setTranslationSnap(0.5)
        controls.setRotationSnap(0.25)
        controls.setScaleSnap(0.1)
        controls.showX = false
        controls.minX = -2
        controls.maxX = 2
        controls.setMode("scale")

        #expect(controls.mode == "scale")
        #expect(controls.space == "local")
        #expect(controls.size == 2)
        #expect(controls.translationSnap == 0.5)
        #expect(controls.rotationSnap == 0.25)
        #expect(controls.scaleSnap == 0.1)
        #expect(controls.showX == false)
        #expect(controls.minX == -2)
        #expect(controls.maxX == 2)
        #expect(changed.contains("mode-changed"))
        #expect(changed.contains("space-changed"))
        #expect(changed.contains("size-changed"))
        #expect(changed.contains("translationSnap-changed"))
        #expect(changed.contains("rotationSnap-changed"))
        #expect(changed.contains("scaleSnap-changed"))
        #expect(changed.contains("showX-changed"))
        #expect(changed.contains("minX-changed"))
        #expect(changed.contains("maxX-changed"))
        #expect(changed.filter { $0 == "change" }.count == 10)
    }

    @Test("Gizmo helper and visibility flags")
    func helperAndShowFlags() {
        let setup = makeSetup()
        let helper = setup.controls.getHelper()
        #expect(helper.visible)
        #expect(helper.children.count == 2)

        var namedHandles: [Object3D] = []
        helper.traverse { object in
            if ["X", "Y", "Z", "XY", "YZ", "XZ", "XYZ"].contains(object.name) {
                namedHandles.append(object)
            }
        }
        #expect(namedHandles.count > 10)

        helper.updateMatrixWorld(true)
        let visibleX = namedHandles.filter { $0.name == "X" && $0.visible && $0.parent?.visible == true }
        #expect(!visibleX.isEmpty)

        setup.controls.showX = false
        helper.updateMatrixWorld(true)
        let visibleXAfter = namedHandles.filter { $0.name == "X" && $0.visible && $0.parent?.visible == true }
        #expect(visibleXAfter.isEmpty)

        setup.controls.showY = false
        setup.controls.showZ = false
        setup.controls.showXY = false
        setup.controls.showYZ = false
        setup.controls.showXZ = false
        helper.updateMatrixWorld(true)
        let visiblePlanes = namedHandles.filter {
            ["XY", "YZ", "XZ"].contains($0.name) && $0.visible && $0.parent?.visible == true
        }
        #expect(visiblePlanes.isEmpty)

        setup.controls.setMode("rotate")
        setup.controls.showX = true
        setup.controls.showY = true
        setup.controls.showZ = true
        helper.updateMatrixWorld(true)
        var rotateNames: [String] = []
        helper.traverse { object in
            if ["XYZE", "E"].contains(object.name) {
                rotateNames.append(object.name)
            }
        }
        #expect(rotateNames.contains("E"))
        #expect(rotateNames.contains("XYZE"))
    }

    @Test("Pointer hover picks translation axes")
    func hoverAxes() {
        let setup = makeSetup()
        let controls = setup.controls
        let host = setup.host

        let xPoint = Vector2(0.4 / (5 * tan(25 * CGFloat.pi / 180)), 0)
        controls.pointerHover(xPoint)
        #expect(controls.axis == "X")

        let yPoint = Vector2(0, 0.4 / (5 * tan(25 * CGFloat.pi / 180)))
        controls.pointerHover(yPoint)
        #expect(controls.axis == "Y")

        // The Z axis faces the camera and is hidden; the center picks the XYZ handle.
        controls.pointerHover(Vector2(0, 0))
        #expect(controls.axis == "XYZ")

        let outside = Vector2(-0.8, -0.8)
        controls.pointerHover(outside)
        #expect(controls.axis == nil)

        // Tilt the camera to select the Z axis handle.
        let tilted = makeSetup(cameraPosition: Vector3(4, 3, 5))
        let zPointer = projectedPointer(Vector3(0, 0, 0.35), camera: tilted.camera, host: tilted.host)
        tilted.controls.handlePointerMove(zPointer)
        #expect(tilted.controls.axis == "Z")

        // Also drive the same selection through the pointer event handlers.
        controls.pointerHover(nil)
        let xEvent = pointer(xPoint, button: 0, host: host)
        controls.handlePointerDown(xEvent)
        #expect(controls.axis == "X")
        #expect(controls.dragging)
        controls.handlePointerUp(pointer(xPoint, button: 0, host: host))
        #expect(!controls.dragging)
    }

    @Test("Translate drag along X axis moves the mesh and fires events")
    func translateX() {
        let setup = makeSetup()
        let controls = setup.controls
        let host = setup.host
        let mesh = setup.mesh
        var events: [String] = []
        for name in ["mouseDown", "mouseUp", "change", "objectChange", "dragging-changed"] {
            controls.addEventListener(name) { _ in events.append(name) }
        }

        let startNdc = Vector2(0.4 / (5 * tan(25 * CGFloat.pi / 180)), 0)
        let endNdc = Vector2(0.6 / (5 * tan(25 * CGFloat.pi / 180)), 0)
        controls.handlePointerDown(pointer(startNdc, button: 0, host: host))
        #expect(controls.axis == "X")
        #expect(controls.dragging)
        #expect(events.contains("mouseDown"))
        #expect(events.contains("dragging-changed"))

        controls.handlePointerMove(pointer(endNdc, button: -1, host: host))
        let expectedX: CGFloat = 0.2
        #expect(closeTo(mesh.position.x, expectedX, tolerance: 0.001))
        #expect(closeTo(mesh.position.y, 0, tolerance: 0.001))
        #expect(closeTo(mesh.position.z, 0, tolerance: 0.001))
        #expect(events.contains("objectChange"))

        controls.handlePointerUp(pointer(endNdc, button: 0, host: host))
        #expect(!controls.dragging)
        #expect(controls.axis == nil)
        #expect(events.contains("mouseUp"))
        #expect(host.capturedPointers == [1])
        #expect(host.releasedPointers == [1])
    }

    @Test("Translate drag along Y and Z axes")
    func translateYZ() {
        let setup = makeSetup()
        let controls = setup.controls
        let host = setup.host
        let mesh = setup.mesh
        let base: CGFloat = 2.331

        let yStart = Vector2(0, 0.4 / base)
        let yEnd = Vector2(0, 0.6 / base)
        controls.handlePointerDown(pointer(yStart, button: 0, host: host))
        #expect(controls.axis == "Y")
        controls.handlePointerMove(pointer(yEnd, button: -1, host: host))
        #expect(closeTo(mesh.position.x, 0, tolerance: 0.001))
        #expect(closeTo(mesh.position.y, 0.2, tolerance: 0.001))
        #expect(closeTo(mesh.position.z, 0, tolerance: 0.001))
        controls.handlePointerUp(pointer(yEnd, button: 0, host: host))

        let tilted = makeSetup(cameraPosition: Vector3(4, 3, 5))
        tilted.controls.handlePointerDown(
            projectedPointer(Vector3(0, 0, 0.3), camera: tilted.camera, button: 0, host: tilted.host)
        )
        #expect(tilted.controls.axis == "Z")
        tilted.controls.handlePointerMove(
            projectedPointer(Vector3(0, 0, 0.55), camera: tilted.camera, button: -1, host: tilted.host)
        )
        #expect(closeTo(tilted.mesh.position.x, 0, tolerance: 0.001))
        #expect(closeTo(tilted.mesh.position.y, 0, tolerance: 0.001))
        #expect(closeTo(tilted.mesh.position.z, 0.25, tolerance: 0.002))
        tilted.controls.handlePointerUp(
            projectedPointer(Vector3(0, 0, 0.55), camera: tilted.camera, button: 0, host: tilted.host)
        )
    }

    @Test("Translation snapping and limits")
    func translationSnapAndLimits() {
        let setup = makeSetup()
        let controls = setup.controls
        let host = setup.host
        let mesh = setup.mesh
        controls.translationSnap = 0.5
        controls.maxX = 0.3

        let base: CGFloat = 2.331
        let start = Vector2(0.4 / base, 0)
        let end = Vector2(0.95 / base, 0)
        controls.handlePointerDown(pointer(start, button: 0, host: host))
        #expect(controls.axis == "X")
        controls.handlePointerMove(pointer(end, button: -1, host: host))
        #expect(closeTo(mesh.position.x, 0.3, tolerance: 0.001))
        controls.handlePointerUp(pointer(end, button: 0, host: host))

        controls.maxX = .infinity
        mesh.position.set(0, 0, 0)
        controls.translationSnap = 0.25
        controls.handlePointerDown(pointer(start, button: 0, host: host))
        controls.handlePointerMove(pointer(Vector2(0.65 / base, 0), button: -1, host: host))
        #expect(closeTo(mesh.position.x, 0.25, tolerance: 0.001))
        controls.handlePointerUp(pointer(Vector2(0.65 / base, 0), button: 0, host: host))
    }

    @Test("Scale drag along X, Y, and Z axes")
    func scaleDrag() {
        let setup = makeSetup()
        let controls = setup.controls
        let host = setup.host
        let mesh = setup.mesh
        controls.setMode("scale")

        let base: CGFloat = 2.331
        let start = Vector2(0.4 / base, 0)
        let end = Vector2(0.6 / base, 0)
        controls.handlePointerDown(pointer(start, button: 0, host: host))
        #expect(controls.axis == "X")
        controls.handlePointerMove(pointer(end, button: -1, host: host))
        #expect(closeTo(mesh.scale.x, 1.5, tolerance: 0.01))
        #expect(closeTo(mesh.scale.y, 1, tolerance: 0.001))
        #expect(closeTo(mesh.scale.z, 1, tolerance: 0.001))
        controls.handlePointerUp(pointer(end, button: 0, host: host))

        mesh.scale.set(1, 1, 1)
        let yStart = Vector2(0, 0.4 / base)
        let yEnd = Vector2(0, 0.6 / base)
        controls.handlePointerDown(pointer(yStart, button: 0, host: host))
        #expect(controls.axis == "Y")
        controls.handlePointerMove(pointer(yEnd, button: -1, host: host))
        #expect(closeTo(mesh.scale.x, 1, tolerance: 0.001))
        #expect(closeTo(mesh.scale.y, 1.5, tolerance: 0.01))
        #expect(closeTo(mesh.scale.z, 1, tolerance: 0.001))
        controls.handlePointerUp(pointer(yEnd, button: 0, host: host))

        let tilted = makeSetup(cameraPosition: Vector3(4, 3, 5))
        tilted.controls.setMode("scale")
        tilted.controls.handlePointerDown(
            projectedPointer(Vector3(0, 0, 0.4), camera: tilted.camera, button: 0, host: tilted.host)
        )
        #expect(tilted.controls.axis == "Z")
        tilted.controls.handlePointerMove(
            projectedPointer(Vector3(0, 0, 0.6), camera: tilted.camera, button: -1, host: tilted.host)
        )
        #expect(closeTo(tilted.mesh.scale.x, 1, tolerance: 0.001))
        #expect(closeTo(tilted.mesh.scale.y, 1, tolerance: 0.001))
        #expect(closeTo(tilted.mesh.scale.z, 1.5, tolerance: 0.02))
        tilted.controls.handlePointerUp(
            projectedPointer(Vector3(0, 0, 0.6), camera: tilted.camera, button: 0, host: tilted.host)
        )

        mesh.scale.set(1, 1, 1)
        controls.scaleSnap = 0.25
        controls.handlePointerDown(pointer(start, button: 0, host: host))
        controls.handlePointerMove(pointer(Vector2(0.52 / base, 0), button: -1, host: host))
        #expect(closeTo(mesh.scale.x, 1.25, tolerance: 0.001))
        controls.handlePointerUp(pointer(Vector2(0.52 / base, 0), button: 0, host: host))
    }

    @Test("Rotate drag around Y axis rotates the mesh")
    func rotateY() {
        let setup = makeSetup()
        let controls = setup.controls
        let host = setup.host
        let mesh = setup.mesh
        controls.setMode("rotate")

        // Ring point on the Y rotation handle.
        let ring = Vector2(0.182, 0)
        controls.handlePointerDown(pointer(ring, button: 0, host: host))
        #expect(controls.axis == "Y")
        controls.handlePointerMove(pointer(Vector2(0.282, 0), button: -1, host: host))
        #expect(!closeTo(mesh.quaternion.y, 0, tolerance: 0.01))
        #expect(closeTo(mesh.quaternion.x, 0, tolerance: 0.001))
        #expect(closeTo(mesh.quaternion.z, 0, tolerance: 0.001))
        #expect(closeTo(mesh.position, Vector3(), tolerance: 0.001))
        controls.handlePointerUp(pointer(Vector2(0.282, 0), button: 0, host: host))
    }

    @Test("Rotate drag around X and Z axes")
    func rotateXZ() {
        let setup = makeSetup()
        let controls = setup.controls
        let host = setup.host
        let mesh = setup.mesh
        controls.setMode("rotate")

        controls.axis = "X"
        controls.pointerDown(Vector2(0, 0), button: 0)
        controls.pointerMove(Vector2(0, -0.1), button: -1)
        controls.pointerUp(button: 0)
        #expect(!closeTo(mesh.quaternion.x, 0, tolerance: 0.01))
        #expect(closeTo(mesh.quaternion.y, 0, tolerance: 0.001))
        #expect(closeTo(mesh.quaternion.z, 0, tolerance: 0.001))

        mesh.quaternion = Quaternion()
        controls.axis = "Z"
        controls.pointerDown(Vector2(0.1, 0.1), button: 0)
        controls.pointerMove(Vector2(0.2, 0.1), button: -1)
        controls.pointerUp(button: 0)
        #expect(!closeTo(mesh.quaternion.z, 0, tolerance: 0.01))
        #expect(closeTo(mesh.quaternion.x, 0, tolerance: 0.01))
        #expect(closeTo(mesh.quaternion.y, 0, tolerance: 0.01))

        // The handled pointer path also selects and applies the X ring.
        mesh.quaternion = Quaternion()
        let xRing = Vector2(0, 0.182)
        controls.handlePointerDown(pointer(xRing, button: 0, host: host))
        #expect(controls.axis == "X")
        controls.handlePointerMove(pointer(Vector2(0, 0.282), button: -1, host: host))
        #expect(!closeTo(mesh.quaternion.x, 0, tolerance: 0.01))
        controls.handlePointerUp(pointer(Vector2(0, 0.282), button: 0, host: host))
    }

    @Test("Rotation snapping snaps the quaternion angle")
    func rotationSnap() {
        let setup = makeSetup()
        let controls = setup.controls
        let mesh = setup.mesh
        controls.setMode("rotate")
        controls.rotationSnap = CGFloat.pi / 4
        controls.axis = "Y"
        controls.pointerDown(Vector2(0, 0), button: 0)
        controls.pointerMove(Vector2(0.1, 0), button: -1)
        controls.pointerUp(button: 0)
        // 0.1 * 4 rad = 0.4 rad snaps to pi/4.
        let expectedHalfAngle = CGFloat.pi / 8
        #expect(closeTo(mesh.quaternion.y, sin(expectedHalfAngle), tolerance: 0.001))
        #expect(closeTo(mesh.quaternion.w, cos(expectedHalfAngle), tolerance: 0.001))
    }

    @Test("Local space translation follows the object's rotation")
    func localTranslation() {
        let setup = makeSetup()
        let controls = setup.controls
        let mesh = setup.mesh
        controls.space = "local"
        mesh.quaternion.setFromAxisAngle(Vector3(0, 1, 0), .pi / 4)
        sceneUpdate(mesh)

        var localX = Vector3(1, 0, 0)
        localX.applyQuaternion(mesh.quaternion)
        var startWorld = localX.clone()
        startWorld.multiplyScalar(0.3)
        var endWorld = localX.clone()
        endWorld.multiplyScalar(0.55)
        controls.axis = "X"
        controls.pointerDown(
            projectedNDC(startWorld, camera: setup.camera),
            button: 0,
        )
        #expect(controls.axis == "X")
        controls.pointerMove(
            projectedNDC(endWorld, camera: setup.camera),
            button: -1,
        )
        var expected = localX.clone()
        expected.multiplyScalar(0.25)
        #expect(closeTo(mesh.position, expected, tolerance: 0.002))
        controls.pointerUp(button: 0)
    }

    private func sceneUpdate(_ object: Object3D) {
        object.updateMatrixWorld(true)
    }

    @Test("Active axis is highlighted with the active color")
    func axisHighlight() {
        let setup = makeSetup()
        let controls = setup.controls
        controls.axis = "X"
        let helper = controls.getHelper()
        helper.updateMatrixWorld(true)
        var highlighted = false
        helper.traverse { object in
            if object.name == "X", let mesh = object as? Mesh,
                let material = mesh.material as? MeshBasicMaterial,
                material.color.getHex() == 0xffff00
            {
                highlighted = true
            }
        }
        #expect(highlighted)
    }

    @Test("Reset restores transform while dragging")
    func reset() {
        let setup = makeSetup()
        let controls = setup.controls
        let host = setup.host
        let mesh = setup.mesh
        let base: CGFloat = 2.331
        let start = Vector2(0.4 / base, 0)
        let end = Vector2(0.6 / base, 0)

        controls.handlePointerDown(pointer(start, button: 0, host: host))
        controls.handlePointerMove(pointer(end, button: -1, host: host))
        #expect(mesh.position.x > 0.1)
        controls.reset()
        #expect(closeTo(mesh.position, Vector3(), tolerance: 0.001))
        controls.handlePointerUp(pointer(end, button: 0, host: host))

        controls.enabled = false
        #expect(closeTo(mesh.position, Vector3(), tolerance: 0.001))
    }

    @Test("Detach clears axis and ignores pointer input")
    func detachedPointer() {
        let setup = makeSetup()
        let controls = setup.controls
        let host = setup.host
        controls.detach()
        let event = pointer(Vector2(0, 0), button: 0, host: host)
        controls.handlePointerDown(event)
        #expect(!controls.dragging)
        #expect(controls.axis == nil)
    }

    @Test("Dispose disconnects and disposes helper resources")
    func dispose() {
        let setup = makeSetup()
        let controls = setup.controls
        var disposed = 0
        controls.getHelper().traverse { object in
            if let mesh = object as? Mesh {
                mesh.geometry.addEventListener("dispose") { _ in disposed += 1 }
                mesh.material.addEventListener("dispose") { _ in disposed += 1 }
            }
        }
        controls.dispose()
        #expect(disposed > 0)
    }
}
