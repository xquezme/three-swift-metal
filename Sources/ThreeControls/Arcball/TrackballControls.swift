import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath
import ThreeObjects

/// Controls similar to `OrbitControls` that do not maintain a constant camera
/// up vector.
///
/// Orbiting over the north and south poles does not flip the camera to stay
/// right side up.
///
/// ```js
/// const controls = new TrackballControls( camera, renderer.domElement );
/// controls.update();
/// ```
///
/// ```swift
/// let controls = TrackballControls(camera, host)
/// controls.update()
/// ```
@MainActor
open class TrackballControls: Controls {
    private enum ControlState: Int {
        case none = -1
        case rotate = 0
        case zoom = 1
        case pan = 2
        case touchRotate = 3
        case touchZoomPan = 4
    }

    private let eps: CGFloat = 0.000001

    /// The properties of the screen, updated by `handleResize()`.
    public var screen: ControlsRect = ControlsRect()

    /// The rotation speed.
    public var rotateSpeed: CGFloat = 1.0

    /// The zoom speed.
    public var zoomSpeed: CGFloat = 1.2

    /// The pan speed.
    public var panSpeed: CGFloat = 0.3

    /// The roll speed used for multi-touch roll.
    public var rollSpeed: CGFloat = 1.0

    /// Whether rotation is disabled.
    public var noRotate: Bool = false

    /// Whether zooming is disabled.
    public var noZoom: Bool = false

    /// Whether panning is disabled.
    public var noPan: Bool = false

    /// Whether a two-finger twist gesture rolls the camera around its view axis.
    public var multiTouchRoll: Bool = false

    /// Whether damping is disabled.
    public var staticMoving: Bool = false

    /// The damping intensity used when `staticMoving` is false.
    public var dynamicDampingFactor: CGFloat = 0.2

    /// How far you can dolly in (perspective camera only).
    public var minDistance: CGFloat = 0

    /// How far you can dolly out (perspective camera only).
    public var maxDistance: CGFloat = .infinity

    /// How far you can zoom in (orthographic camera only).
    public var minZoom: CGFloat = 0

    /// How far you can zoom out (orthographic camera only).
    public var maxZoom: CGFloat = .infinity

    /// The key codes for rotate, zoom, and pan interaction modes.
    ///
    /// The first key selects rotation, the second zoom, and the third panning.
    /// This is the `keyCodes` representation of Three.js `keys` array.
    public var keyCodes: [String] = ["KeyA", "KeyS", "KeyD"]

    /// The focus point of the controls.
    public var target: Vector3 = Vector3()

    /// The keyboard interaction mode.
    public var keyState: Int = ControlState.none.rawValue

    /// The state saved by `reset()`.
    public var target0: Vector3 = Vector3()
    /// The position saved by `reset()`.
    public var position0: Vector3 = Vector3()
    /// The up vector saved by `reset()`.
    public var up0: Vector3 = Vector3()
    /// The zoom saved by `reset()`.
    public var zoom0: CGFloat = 1

    private var lastPosition: Vector3 = Vector3()
    private var lastUp: Vector3 = Vector3()
    private var lastZoom: CGFloat = 1
    private var touchZoomDistanceStart: CGFloat = 0
    private var touchZoomDistanceEnd: CGFloat = 0
    private var touchRollAngle: CGFloat = 0
    private var touchRollPointerIds: String = ""
    private var lastAngle: CGFloat = 0
    private var lastRollAngle: CGFloat = 0

    private var eye: Vector3 = Vector3()
    private var movePrev: Vector2 = Vector2()
    private var moveCurr: Vector2 = Vector2()
    private var lastAxis: Vector3 = Vector3()
    private var zoomStart: Vector2 = Vector2()
    private var zoomEnd: Vector2 = Vector2()
    private var panStart: Vector2 = Vector2()
    private var panEnd: Vector2 = Vector2()

    private var pointers: [ControlsPointerEvent] = []
    private var pointerPositions: [Int: Vector2] = [:]

    private var v2: Vector2 = Vector2()
    private var mouseChange: Vector2 = Vector2()
    private var objectUp: Vector3 = Vector3()
    private var panVector: Vector3 = Vector3()
    private var axis: Vector3 = Vector3()
    private var quaternion: Quaternion = Quaternion()
    private var eyeDirection: Vector3 = Vector3()
    private var objectUpDirection: Vector3 = Vector3()
    private var objectSidewaysDirection: Vector3 = Vector3()
    private var moveDirection: Vector3 = Vector3()

    /// Creates a trackball controls instance.
    public init(_ object: Object3D, _ host: (any ControlsHost)? = nil) {
        super.init(object, host)
        state = ControlState.none.rawValue
        keyState = ControlState.none.rawValue
        mouseButtons = Controls.MouseButtons(
            LEFT: ControlsMouseAction.rotate.rawValue,
            MIDDLE: ControlsMouseAction.dolly.rawValue,
            RIGHT: ControlsMouseAction.pan.rawValue,
        )
        target0 = target.clone()
        position0 = object.position.clone()
        up0 = object.up.clone()
        zoom0 = cameraZoom
        handleResize()
        update()
    }

    open override func connect(_ element: AnyObject) {
        super.connect(element)
    }

    open override func disconnect() {}

    open override func dispose() {
        disconnect()
    }

    /// Updates the screen bounds from the host viewport.
    public func handleResize() {
        screen = controlsBounds
    }

    /// Updates the controls.
    open override func update(_ delta: CGFloat = 0) {
        eye.subVectors(object.position, target)
        if !noRotate {
            rotateCamera()
            if multiTouchRoll {
                rollCamera()
            }
        }
        if !noZoom {
            zoomCamera()
        }
        if !noPan {
            panCamera()
        }
        var newPosition = Vector3()
        newPosition.addVectors(target, eye)
        object.position = newPosition

        if isPerspectiveCamera {
            checkDistances()
            object.lookAt(target)
            let positionChanged = lastPosition.distanceToSquared(object.position) > eps
            let rollChanged = lastUp.distanceToSquared(object.up) > eps
            if positionChanged || rollChanged {
                dispatchEvent("change")
                lastPosition.copy(object.position)
                lastUp.copy(object.up)
            }
        } else if isOrthographicCamera {
            object.lookAt(target)
            let positionChanged = lastPosition.distanceToSquared(object.position) > eps
            let rollChanged = lastUp.distanceToSquared(object.up) > eps
            let zoomChanged = lastZoom != cameraZoom
            if positionChanged || rollChanged || zoomChanged {
                dispatchEvent("change")
                lastPosition.copy(object.position)
                lastUp.copy(object.up)
                lastZoom = cameraZoom
            }
        }
    }

    /// Resets the controls to their initial state.
    public func reset() {
        state = ControlState.none.rawValue
        keyState = ControlState.none.rawValue
        target.copy(target0)
        object.position.copy(position0)
        object.up.copy(up0)
        setCameraZoom(zoom0)
        updateCameraProjectionMatrix()
        eye.subVectors(object.position, target)
        object.lookAt(target)
        dispatchEvent("change")
        lastPosition.copy(object.position)
        lastUp.copy(object.up)
        lastZoom = cameraZoom
    }

    // MARK: - Public event handler adaptation

    /// Handles a pointer-down event.
    public func handlePointerDown(_ event: ControlsPointerEvent) {
        guard enabled else { return }
        if pointers.isEmpty {
            controlsHost?.setPointerCapture(event.pointerId)
        }
        addPointer(event)
        if event.pointerType == .touch {
            onTouchStart(event)
        } else {
            onMouseDown(event)
        }
    }

    /// Handles a pointer-move event.
    public func handlePointerMove(_ event: ControlsPointerEvent) {
        guard enabled else { return }
        if event.pointerType == .touch {
            onTouchMove(event)
        } else {
            onMouseMove(event)
        }
    }

    /// Handles a pointer-up event.
    public func handlePointerUp(_ event: ControlsPointerEvent) {
        guard enabled else { return }
        if event.pointerType == .touch {
            onTouchEnd(event)
        } else {
            onMouseUp()
        }
        removePointer(event)
        if pointers.isEmpty {
            controlsHost?.releasePointerCapture(event.pointerId)
        }
    }

    /// Handles a pointer-cancel event.
    public func handlePointerCancel(_ event: ControlsPointerEvent) {
        removePointer(event)
    }

    /// Handles a wheel event.
    public func handleWheel(_ event: ControlsWheelEvent) {
        guard enabled, !noZoom else { return }
        switch event.deltaMode {
        case .page:
            zoomStart.y -= event.deltaY * 0.025
        case .line:
            zoomStart.y -= event.deltaY * 0.01
        case .pixel:
            zoomStart.y -= event.deltaY * 0.00025
        }
        dispatchEvent("start")
        dispatchEvent("end")
    }

    /// Handles a key-down event.
    public func handleKeyDown(_ event: ControlsKeyEvent) {
        guard enabled else { return }
        if keyState != ControlState.none.rawValue {
            return
        } else if keyCode(0) == event.code && !noRotate {
            keyState = ControlState.rotate.rawValue
        } else if keyCode(1) == event.code && !noZoom {
            keyState = ControlState.zoom.rawValue
        } else if keyCode(2) == event.code && !noPan {
            keyState = ControlState.pan.rawValue
        }
    }

    /// Handles a key-up event.
    public func handleKeyUp(_ event: ControlsKeyEvent) {
        guard enabled else { return }
        keyState = ControlState.none.rawValue
    }

    /// Handles a context-menu event.
    public func handleContextMenu() {}

    private func keyCode(_ index: Int) -> String? {
        guard keyCodes.indices.contains(index) else { return nil }
        return keyCodes[index]
    }

    // MARK: - Camera updates

    private func panCamera() {
        mouseChange.copy(panEnd)
        mouseChange.sub(panStart)
        if mouseChange.lengthSq() != 0 {
            if let orthographic = orthographicCamera {
                let scaleX = (orthographic.right - orthographic.left) / orthographic.zoom / controlsClientWidth
                let scaleY = (orthographic.top - orthographic.bottom) / orthographic.zoom / controlsClientWidth
                mouseChange.x *= scaleX
                mouseChange.y *= scaleY
            }
            mouseChange.multiplyScalar(eye.length() * panSpeed)
            panVector.copy(eye)
            panVector.cross(object.up)
            panVector.setLength(mouseChange.x)
            objectUp.copy(object.up)
            objectUp.setLength(mouseChange.y)
            panVector.add(objectUp)
            object.position.add(panVector)
            target.add(panVector)
            if staticMoving {
                panStart.copy(panEnd)
            } else {
                mouseChange.subVectors(panEnd, panStart)
                mouseChange.multiplyScalar(dynamicDampingFactor)
                panStart.add(mouseChange)
            }
        }
    }

    private func rotateCamera() {
        moveDirection.set(moveCurr.x - movePrev.x, moveCurr.y - movePrev.y, 0)
        var angle = moveDirection.length()
        if angle != 0 {
            eye.copy(object.position)
            eye.sub(target)
            eyeDirection.copy(eye)
            eyeDirection.normalize()
            objectUpDirection.copy(object.up)
            objectUpDirection.normalize()
            objectSidewaysDirection.crossVectors(objectUpDirection, eyeDirection)
            objectSidewaysDirection.normalize()
            objectUpDirection.setLength(moveCurr.y - movePrev.y)
            objectSidewaysDirection.setLength(moveCurr.x - movePrev.x)
            moveDirection.copy(objectUpDirection)
            moveDirection.add(objectSidewaysDirection)
            axis.crossVectors(moveDirection, eye)
            axis.normalize()
            angle *= rotateSpeed
            quaternion.setFromAxisAngle(axis, angle)
            eye.applyQuaternion(quaternion)
            object.up.applyQuaternion(quaternion)
            lastAxis.copy(axis)
            lastAngle = angle
        } else if !staticMoving && lastAngle != 0 {
            lastAngle *= (1.0 - dynamicDampingFactor).squareRoot()
            eye.copy(object.position)
            eye.sub(target)
            quaternion.setFromAxisAngle(lastAxis, lastAngle)
            eye.applyQuaternion(quaternion)
            object.up.applyQuaternion(quaternion)
        }
        movePrev.copy(moveCurr)
    }

    private func rollCamera() {
        let angle = touchRollAngleNow()
        if angle != 0 {
            lastRollAngle = angle * rollSpeed
        } else if !staticMoving && lastRollAngle != 0 {
            lastRollAngle *= (1.0 - dynamicDampingFactor).squareRoot()
        } else {
            return
        }
        eyeDirection.copy(eye)
        eyeDirection.normalize()
        quaternion.setFromAxisAngle(eyeDirection, lastRollAngle)
        object.up.applyQuaternion(quaternion)
    }

    private func touchRollAngleNow() -> CGFloat {
        guard pointers.count >= 2 else {
            touchRollPointerIds = ""
            return 0
        }
        let first = pointers[0]
        let second = pointers[1]
        if first.pointerType != .touch || second.pointerType != .touch {
            touchRollPointerIds = ""
            return 0
        }
        let pointerIds = "\(first.pointerId),\(second.pointerId)"
        let positionFirst = pointerPositions[first.pointerId] ?? Vector2()
        let positionSecond = pointerPositions[second.pointerId] ?? Vector2()
        let rollAngle = atan2(
            positionSecond.y - positionFirst.y,
            positionSecond.x - positionFirst.x,
        )
        if pointerIds != touchRollPointerIds {
            touchRollPointerIds = pointerIds
            touchRollAngle = rollAngle
            return 0
        }
        var angle = rollAngle - touchRollAngle
        touchRollAngle = rollAngle
        if angle > .pi {
            angle -= 2 * .pi
        } else if angle < -.pi {
            angle += 2 * .pi
        }
        return angle
    }

    private func zoomCamera() {
        if state == ControlState.touchZoomPan.rawValue {
            let factor = touchZoomDistanceStart / touchZoomDistanceEnd
            touchZoomDistanceStart = touchZoomDistanceEnd
            if isPerspectiveCamera {
                eye.multiplyScalar(factor)
            } else if let orthographic = orthographicCamera {
                orthographic.zoom = MathUtils.clamp(orthographic.zoom / factor, minZoom, maxZoom)
                if lastZoom != orthographic.zoom {
                    orthographic.updateProjectionMatrix()
                }
            }
        } else {
            let factor = 1.0 + (zoomEnd.y - zoomStart.y) * zoomSpeed
            if factor != 1.0 && factor > 0.0 {
                if isPerspectiveCamera {
                    eye.multiplyScalar(factor)
                } else if let orthographic = orthographicCamera {
                    orthographic.zoom = MathUtils.clamp(orthographic.zoom / factor, minZoom, maxZoom)
                    if lastZoom != orthographic.zoom {
                        orthographic.updateProjectionMatrix()
                    }
                }
            }
            if staticMoving {
                zoomStart.copy(zoomEnd)
            } else {
                zoomStart.y += (zoomEnd.y - zoomStart.y) * dynamicDampingFactor
            }
        }
    }

    private func mouseOnScreen(_ pageX: CGFloat, _ pageY: CGFloat) -> Vector2 {
        let left = CGFloat(screen.left)
        let top = CGFloat(screen.top)
        let width = CGFloat(screen.width)
        let height = CGFloat(screen.height)
        v2.set(
            (pageX - left) / width,
            (pageY - top) / height,
        )
        return v2
    }

    private func mouseOnCircle(_ pageX: CGFloat, _ pageY: CGFloat) -> Vector2 {
        let left = CGFloat(screen.left)
        let top = CGFloat(screen.top)
        let width = CGFloat(screen.width)
        let height = CGFloat(screen.height)
        v2.set(
            (pageX - width * 0.5 - left) / (width * 0.5),
            (height + 2 * (top - pageY)) / width,
        )
        return v2
    }

    private func checkDistances() {
        if !noZoom || !noPan {
            if eye.lengthSq() > maxDistance * maxDistance {
                eye.setLength(maxDistance)
                var position = Vector3()
                position.addVectors(target, eye)
                object.position = position
                zoomStart.copy(zoomEnd)
            }
            if eye.lengthSq() < minDistance * minDistance {
                eye.setLength(minDistance)
                var position = Vector3()
                position.addVectors(target, eye)
                object.position = position
                zoomStart.copy(zoomEnd)
            }
        }
    }

    // MARK: - Pointer tracking

    private func addPointer(_ event: ControlsPointerEvent) {
        pointers.append(event)
    }

    private func removePointer(_ event: ControlsPointerEvent) {
        pointerPositions.removeValue(forKey: event.pointerId)
        if let index = pointers.firstIndex(where: { $0.pointerId == event.pointerId }) {
            pointers.remove(at: index)
        }
    }

    private func trackPointer(_ event: ControlsPointerEvent) {
        var position = pointerPositions[event.pointerId] ?? Vector2()
        position.set(event.pageX, event.pageY)
        pointerPositions[event.pointerId] = position
    }

    private func secondPointerPosition(_ event: ControlsPointerEvent) -> Vector2 {
        guard pointers.count >= 2 else { return Vector2() }
        let pointer = event.pointerId == pointers[0].pointerId ? pointers[1] : pointers[0]
        return pointerPositions[pointer.pointerId] ?? Vector2()
    }

    // MARK: - Event state transitions

    private func onMouseDown(_ event: ControlsPointerEvent) {
        let mouseAction: Int
        switch event.button {
        case 0:
            mouseAction = mouseButtons.LEFT ?? -1
        case 1:
            mouseAction = mouseButtons.MIDDLE ?? -1
        case 2:
            mouseAction = mouseButtons.RIGHT ?? -1
        default:
            mouseAction = -1
        }

        switch mouseAction {
        case ControlsMouseAction.dolly.rawValue:
            state = ControlState.zoom.rawValue
        case ControlsMouseAction.rotate.rawValue:
            state = ControlState.rotate.rawValue
        case ControlsMouseAction.pan.rawValue:
            state = ControlState.pan.rawValue
        default:
            state = ControlState.none.rawValue
        }

        let activeState = keyState != ControlState.none.rawValue ? keyState : state
        if activeState == ControlState.rotate.rawValue && !noRotate {
            moveCurr.copy(mouseOnCircle(event.pageX, event.pageY))
            movePrev.copy(moveCurr)
        } else if activeState == ControlState.zoom.rawValue && !noZoom {
            zoomStart.copy(mouseOnScreen(event.pageX, event.pageY))
            zoomEnd.copy(zoomStart)
        } else if activeState == ControlState.pan.rawValue && !noPan {
            panStart.copy(mouseOnScreen(event.pageX, event.pageY))
            panEnd.copy(panStart)
        }
        dispatchEvent("start")
    }

    private func onMouseMove(_ event: ControlsPointerEvent) {
        let activeState = keyState != ControlState.none.rawValue ? keyState : state
        if activeState == ControlState.rotate.rawValue && !noRotate {
            moveCurr.copy(mouseOnCircle(event.pageX, event.pageY))
        } else if activeState == ControlState.zoom.rawValue && !noZoom {
            zoomEnd.copy(mouseOnScreen(event.pageX, event.pageY))
        } else if activeState == ControlState.pan.rawValue && !noPan {
            panEnd.copy(mouseOnScreen(event.pageX, event.pageY))
        }
    }

    private func onMouseUp() {
        state = ControlState.none.rawValue
        dispatchEvent("end")
    }

    private func onTouchStart(_ event: ControlsPointerEvent) {
        trackPointer(event)
        switch pointers.count {
        case 1:
            state = ControlState.touchRotate.rawValue
            moveCurr.copy(mouseOnCircle(pointers[0].pageX, pointers[0].pageY))
            movePrev.copy(moveCurr)
        default:
            guard pointers.count >= 2 else { break }
            state = ControlState.touchZoomPan.rawValue
            let dx = pointers[0].pageX - pointers[1].pageX
            let dy = pointers[0].pageY - pointers[1].pageY
            let distance = (dx * dx + dy * dy).squareRoot()
            touchZoomDistanceStart = distance
            touchZoomDistanceEnd = distance
            let x = (pointers[0].pageX + pointers[1].pageX) / 2
            let y = (pointers[0].pageY + pointers[1].pageY) / 2
            panStart.copy(mouseOnScreen(x, y))
            panEnd.copy(panStart)
        }
        dispatchEvent("start")
    }

    private func onTouchMove(_ event: ControlsPointerEvent) {
        trackPointer(event)
        switch pointers.count {
        case 1:
            moveCurr.copy(mouseOnCircle(event.pageX, event.pageY))
        default:
            let position = secondPointerPosition(event)
            let dx = event.pageX - position.x
            let dy = event.pageY - position.y
            touchZoomDistanceEnd = (dx * dx + dy * dy).squareRoot()
            let x = (event.pageX + position.x) / 2
            let y = (event.pageY + position.y) / 2
            panEnd.copy(mouseOnScreen(x, y))
        }
    }

    private func onTouchEnd(_ event: ControlsPointerEvent) {
        switch pointers.count {
        case 0:
            state = ControlState.none.rawValue
        case 1:
            state = ControlState.touchRotate.rawValue
            moveCurr.copy(mouseOnCircle(event.pageX, event.pageY))
            movePrev.copy(moveCurr)
        case 2:
            state = ControlState.touchZoomPan.rawValue
            if let pointer = pointers.first(where: { $0.pointerId != event.pointerId }) {
                let position = pointerPositions[pointer.pointerId] ?? Vector2()
                moveCurr.copy(mouseOnCircle(position.x, position.y))
                movePrev.copy(moveCurr)
            }
        default:
            break
        }
        dispatchEvent("end")
    }

    // MARK: - Camera helpers

    private var perspectiveCamera: PerspectiveCamera? {
        object as? PerspectiveCamera
    }

    private var orthographicCamera: OrthographicCamera? {
        object as? OrthographicCamera
    }

    private var isPerspectiveCamera: Bool {
        object is PerspectiveCamera
    }

    private var isOrthographicCamera: Bool {
        object is OrthographicCamera
    }

    private var cameraZoom: CGFloat {
        perspectiveCamera?.zoom ?? orthographicCamera?.zoom ?? 1
    }

    private func setCameraZoom(_ zoom: CGFloat) {
        if let perspective = perspectiveCamera {
            perspective.zoom = zoom
        } else if let orthographic = orthographicCamera {
            orthographic.zoom = zoom
        }
    }

    private func updateCameraProjectionMatrix() {
        if let perspective = perspectiveCamera {
            perspective.updateProjectionMatrix()
        } else if let orthographic = orthographicCamera {
            orthographic.updateProjectionMatrix()
        }
    }
}
