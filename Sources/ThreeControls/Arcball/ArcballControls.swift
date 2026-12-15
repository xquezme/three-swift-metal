import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// A mouse-button or wheel action used by `ArcballControls`.
///
/// `operation` is one of `"PAN"`, `"ROTATE"`, `"ZOOM"`, or `"FOV"`. `mouse` is
/// the button index as a string, or `"WHEEL"`. `key` is `"CTRL"`, `"SHIFT"`, or
/// `nil`.
@ThreeMemberwiseInit
public struct ArcballMouseAction: Sendable, Equatable {
    /// The operation performed by the action.
    public var operation: String
    /// The mouse button or `"WHEEL"`.
    public var mouse: String
    /// The keyboard modifier, or `nil`.
    @ThreeInit(default: nil)
    public var key: String?
}

/// Controls that transform the camera with a virtual trackball.
///
/// Arcball controls map pointer positions onto a virtual trackball surface:
/// dragging rotates the camera around the trackball center, right-dragging or
/// control-dragging pans, and the wheel zooms. Pointer positions, mouse
/// bindings, and camera state follow the Three.js add-on model.
///
/// Dispatches `start`, `change`, and `end` events through `EventDispatcher`.
///
/// ```js
/// const controls = new ArcballControls( camera, renderer.domElement, scene );
/// controls.addEventListener( 'change', function () {
/// 	renderer.render( scene, camera );
/// } );
/// ```
///
/// ```swift
/// let controls = ArcballControls(camera, host, scene)
/// controls.addEventListener("change") { _ in
///     renderer.render(scene, camera)
/// }
/// ```
@MainActor
open class ArcballControls: Controls {
    private enum TrackballState: Int {
        case idle
        case rotate
        case pan
        case scale
        case fov
        case focus
        case zrotate
        case touchMulti
        case animationFocus
        case animationRotate
    }

    private enum InputState {
        case none
        case oneFinger
        case oneFingerSwitched
        case twoFinger
        case multiFinger
        case cursor
    }

    private struct Transformation {
        var camera: Matrix4?
        var gizmos: Matrix4?
    }

    /// The scene rendered by the camera, used to display the trackball gizmos.
    public var scene: Scene?

    /// The focus point of the controls and center of the virtual trackball.
    public var target: Vector3 = Vector3()

    /// The size of the gizmo relative to the screen.
    public var radiusFactor: CGFloat = 0.67

    /// The mouse and wheel action assignments.
    public var mouseActions: [ArcballMouseAction] = []

    /// The duration of focus animations in milliseconds.
    public var focusAnimationTime: CGFloat = 500

    /// Whether the camera near and far planes are adjusted during zoom.
    public var adjustNearFar: Bool = false

    /// The scaling factor used when zooming.
    public var scaleFactor: CGFloat = 1.1

    /// The damping inertia used when animations are enabled.
    public var dampingFactor: CGFloat = 25

    /// The maximum angular velocity allowed at the start of a rotation animation.
    public var wMax: CGFloat = 20

    /// Whether rotation damping and focus animations are enabled.
    public var enableAnimations: Bool = true

    /// Whether a grid is shown during panning.
    public var enableGrid: Bool = false

    /// Whether zooming is centered on the cursor.
    public var cursorZoom: Bool = false

    /// The minimum field of view in degrees.
    public var minFov: CGFloat = 5

    /// The maximum field of view in degrees.
    public var maxFov: CGFloat = 90

    /// The speed of rotation.
    public var rotateSpeed: CGFloat = 1

    /// Whether camera panning is enabled.
    public var enablePan: Bool = true

    /// Whether camera rotation is enabled.
    public var enableRotate: Bool = true

    /// Whether camera zooming is enabled.
    public var enableZoom: Bool = true

    /// Whether trackball gizmos are enabled.
    public var enableGizmos: Bool = true

    /// Whether focusing on a double tap is enabled.
    public var enableFocus: Bool = true

    /// The minimum distance between the camera and the trackball center.
    public var minDistance: CGFloat = 0

    /// The maximum distance between the camera and the trackball center.
    public var maxDistance: CGFloat = .infinity

    /// The minimum orthographic zoom.
    public var minZoom: CGFloat = 0

    /// The maximum orthographic zoom.
    public var maxZoom: CGFloat = .infinity

    private static let sharedRaycaster = Raycaster()
    private let gizmos = Group()
    private let curvePoints = 128
    private let devPxRatio: CGFloat = 1
    private let switchSensibility: CGFloat = 32

    private var cameraMatrixState = Matrix4()
    private var cameraMatrixState0 = Matrix4()
    private var cameraProjectionState = Matrix4()
    private var gizmoMatrixState = Matrix4()
    private var gizmoMatrixState0 = Matrix4()
    private var fovState: CGFloat = 1
    private var fov0: CGFloat = 0
    private var upState = Vector3()
    private var up0 = Vector3()
    private var zoomState: CGFloat = 1
    private var zoom0: CGFloat = 1
    private var nearPos: CGFloat = 0
    private var nearPos0: CGFloat = 0
    private var initialNear: CGFloat = 0
    private var farPos: CGFloat = 0
    private var farPos0: CGFloat = 0
    private var initialFar: CGFloat = 0
    private var cameraMatrixStateTemp = Matrix4()
    private var gizmoMatrixStateTemp = Matrix4()
    private var target0 = Vector3()
    private var currentTarget = Vector3()
    private var tbRadius: CGFloat = 1

    private var translationMatrix = Matrix4()
    private var rotationMatrix = Matrix4()
    private var scaleMatrix = Matrix4()
    private var rotationAxis = Vector3()
    private var v2 = Vector2()
    private var v3_1 = Vector3()
    private var v3_2 = Vector3()
    private var m4_1 = Matrix4()
    private var m4_2 = Matrix4()
    private var quat = Quaternion()
    private var offset = Vector3()
    private var center = Vector2()
    private var currentCursorPosition = Vector3()
    private var startCursorPosition = Vector3()

    private var tbState: TrackballState = .idle
    private var input: InputState = .none
    private var button: Int = -1
    private var touchStart: [ControlsPointerEvent] = []
    private var touchCurrent: [ControlsPointerEvent] = []
    private var startFingerDistance: CGFloat = 0
    private var currentFingerDistance: CGFloat = 0
    private var startFingerRotation: CGFloat = 0
    private var currentFingerRotation: CGFloat = 0

    /// Creates arcball controls for the given camera.
    ///
    /// The optional host supplies viewport bounds and pointer capture. When a
    /// scene is provided, the trackball gizmos are added to it.
    public init(
        _ camera: Camera,
        _ host: (any ControlsHost)? = nil,
        _ scene: Scene? = nil,
    ) {
        self.scene = scene
        super.init(camera)
        initializeMouseActions()
        setCamera(camera)
        if let scene {
            scene.add(gizmos)
        }
        if let host {
            connect(host)
        }
    }

    private var arcballCamera: Camera {
        object as! Camera
    }

    /// Connects the controls to the given host element.
    open override func connect(_ element: AnyObject) {
        super.connect(element)
    }

    /// Disconnects the controls from their host element and resets input state.
    open override func disconnect() {
        touchStart.removeAll()
        touchCurrent.removeAll()
        input = .none
        button = -1
        tbState = .idle
    }

    /// Disconnects the controls, removes the gizmos from the scene, and disposes
    /// their resources.
    open override func dispose() {
        disconnect()
        if let scene {
            scene.remove(gizmos)
        }
        for child in gizmos.children {
            if let line = child as? Line {
                line.geometry.dispose()
                line.material.dispose()
            }
        }
        gizmos.clear()
    }

    /// Sets the camera to be controlled and captures its initial state.
    public func setCamera(_ camera: Camera) {
        camera.lookAt(target)
        camera.updateMatrix()

        if let perspective = camera as? PerspectiveCamera {
            fov0 = perspective.fov
            fovState = perspective.fov
        }

        cameraMatrixState0.copy(camera.matrix)
        cameraMatrixState.copy(cameraMatrixState0)
        cameraProjectionState.copy(camera.projectionMatrix)
        if let perspective = camera as? PerspectiveCamera {
            zoom0 = perspective.zoom
        } else if let orthographic = camera as? OrthographicCamera {
            zoom0 = orthographic.zoom
        } else {
            zoom0 = 1
        }
        zoomState = zoom0

        let cameraNear: CGFloat
        let cameraFar: CGFloat
        if let perspective = camera as? PerspectiveCamera {
            cameraNear = perspective.near
            cameraFar = perspective.far
        } else if let orthographic = camera as? OrthographicCamera {
            cameraNear = orthographic.near
            cameraFar = orthographic.far
        } else {
            cameraNear = 0
            cameraFar = 0
        }

        initialNear = cameraNear
        nearPos0 = camera.position.distanceTo(target) - cameraNear
        nearPos = initialNear

        initialFar = cameraFar
        farPos0 = camera.position.distanceTo(target) - cameraFar
        farPos = initialFar

        up0.copy(camera.up)
        upState.copy(camera.up)

        object = camera
        updateCameraProjection()

        tbRadius = calculateTbRadius(camera)
        currentTarget.copy(target)
        makeGizmos(target, tbRadius)
    }

    /// Returns the raycaster used for interactions.
    public func getRaycaster() -> Raycaster {
        Self.sharedRaycaster
    }

    /// Sets the visibility of the trackball gizmos.
    public func setGizmosVisible(_ value: Bool) {
        gizmos.visible = value
        dispatchEvent("change")
    }

    /// Sets the trackball radius factor and updates the gizmo geometry.
    public func setTbRadius(_ value: CGFloat) {
        radiusFactor = value
        tbRadius = calculateTbRadius(arcballCamera)
        let geometry = makeCircleGeometry(tbRadius)
        for child in gizmos.children {
            if let line = child as? Line {
                line.geometry.dispose()
                line.geometry = geometry
            }
        }
        dispatchEvent("change")
    }

    /// Saves the current state of the controls for `reset()`.
    public func saveState() {
        arcballCamera.updateMatrix()
        gizmos.updateMatrix()
        target0.copy(target)
        cameraMatrixState0.copy(arcballCamera.matrix)
        gizmoMatrixState0.copy(gizmos.matrix)
        nearPos = nearPosition
        farPos = farPosition
        zoom0 = cameraZoom
        up0.copy(arcballCamera.up)
        if let perspective = arcballCamera as? PerspectiveCamera {
            fov0 = perspective.fov
        }
    }

    /// Resets the controls to the state saved by `saveState()` or the initial state.
    public func reset() {
        target.copy(target0)
        if let perspective = arcballCamera as? PerspectiveCamera { perspective.zoom = zoom0 }
        if let orthographic = arcballCamera as? OrthographicCamera { orthographic.zoom = zoom0 }
        if let perspective = arcballCamera as? PerspectiveCamera {
            perspective.fov = fov0
        }
        setNearFar(near: nearPos, far: farPos)
        cameraMatrixState.copy(cameraMatrixState0)
        var position = Vector3()
        var quaternion = Quaternion()
        var scale = Vector3()
        cameraMatrixState.decompose(&position, &quaternion, &scale)
        arcballCamera.position = position
        arcballCamera.quaternion = quaternion
        arcballCamera.scale = scale
        arcballCamera.up.copy(up0)
        arcballCamera.updateMatrix()
        updateCameraProjection()

        gizmoMatrixState.copy(gizmoMatrixState0)
        gizmoMatrixState.decompose(&position, &quaternion, &scale)
        gizmos.position = position
        gizmos.quaternion = quaternion
        gizmos.scale = scale
        gizmos.updateMatrix()

        tbRadius = calculateTbRadius(arcballCamera)
        makeGizmos(gizmos.position, tbRadius)
        target.copy(target0)
        currentTarget.copy(target)
        arcballCamera.lookAt(gizmos.position)
        arcballCamera.updateMatrix()

        tbState = .idle
        dispatchEvent("change")
    }

    /// Updates the controls, synchronizing the trackball center and camera.
    open override func update(_ delta: CGFloat = 0) {
        if !target.equals(currentTarget) {
            gizmos.position.copy(target)
            gizmos.updateMatrix()
            tbRadius = calculateTbRadius(arcballCamera)
            makeGizmos(target, tbRadius)
            currentTarget.copy(target)
        }

        if let orthographic = arcballCamera as? OrthographicCamera {
            if orthographic.zoom > maxZoom || orthographic.zoom < minZoom {
                let newZoom = max(minZoom, min(maxZoom, orthographic.zoom))
                let factor = newZoom / orthographic.zoom
                applyTransformMatrix(scale(factor, gizmos.position, true))
            }
        } else if let perspective = arcballCamera as? PerspectiveCamera {
            let distance = arcballCamera.position.distanceTo(gizmos.position)
            if distance > maxDistance + 0.000001 || distance < minDistance - 0.000001 {
                let newDistance = max(minDistance, min(maxDistance, distance))
                applyTransformMatrix(scale(newDistance / distance, gizmos.position, true))
                updateMatrixState()
            }
            if perspective.fov < minFov || perspective.fov > maxFov {
                perspective.fov = max(minFov, min(maxFov, perspective.fov))
                perspective.updateProjectionMatrix()
            }

            let oldRadius = tbRadius
            tbRadius = calculateTbRadius(arcballCamera)
            if oldRadius < tbRadius - 0.000001 || oldRadius > tbRadius + 0.000001 {
                let gizmoScale = (gizmos.scale.x + gizmos.scale.y + gizmos.scale.z) / 3
                let newRadius = tbRadius / gizmoScale
                let geometry = makeCircleGeometry(newRadius)
                for child in gizmos.children {
                    if let line = child as? Line {
                        line.geometry = geometry
                    }
                }
            }
        }

        arcballCamera.lookAt(gizmos.position)
    }

    /// Handles a pointer-down event.
    public func handlePointerDown(_ event: ControlsPointerEvent) {
        if event.pointerType == .touch {
            if input == .none {
                touchStart.append(event)
                touchCurrent.append(event)
                input = .oneFinger
                onSinglePanStart(event, operation: "ROTATE")
            } else if input == .oneFinger || input == .oneFingerSwitched {
                touchStart.append(event)
                touchCurrent.append(event)
                input = .twoFinger
                onRotateStart()
                onPinchStart()
                onDoublePanStart()
            } else if input == .twoFinger {
                touchStart.append(event)
                touchCurrent.append(event)
                input = .multiFinger
                onTriplePanStart(event)
            }
        } else if input == .none {
            let modifier = modifierKey(event)
            guard let operation = getOpFromAction(event.button, modifier) else { return }
            input = .cursor
            button = event.button
            (domElement as? any ControlsHost)?.setPointerCapture(event.pointerId)
            onSinglePanStart(event, operation: operation)
        }
    }

    /// Handles a pointer-move event.
    public func handlePointerMove(_ event: ControlsPointerEvent) {
        if event.pointerType == .touch && input != .cursor {
            switch input {
            case .oneFinger:
                updateTouchEvent(event)
                onSinglePanMove(event, state: .rotate)
            case .oneFingerSwitched:
                let movement = calculatePointersDistance(touchCurrent[0], event) * devPxRatio
                if movement >= switchSensibility {
                    input = .oneFinger
                    updateTouchEvent(event)
                    onSinglePanStart(event, operation: "ROTATE")
                }
            case .twoFinger:
                updateTouchEvent(event)
                onRotateMove()
                onPinchMove()
                onDoublePanMove()
            case .multiFinger:
                updateTouchEvent(event)
                onTriplePanMove(event)
            default:
                break
            }
        } else if event.pointerType != .touch && input == .cursor {
            let modifier = modifierKey(event)
            if let operation = getOpFromAction(button, modifier) {
                onSinglePanMove(event, state: stateForOperation(operation))
            }
        }
    }

    /// Handles a pointer-up event.
    public func handlePointerUp(_ event: ControlsPointerEvent) {
        if event.pointerType == .touch && input != .cursor {
            removeTouchPointer(event.pointerId)
            switch input {
            case .oneFinger, .oneFingerSwitched:
                input = .none
                onSinglePanEnd()
            case .twoFinger:
                let count = touchCurrent.count
                if count == 1 {
                    let remaining = touchCurrent[0]
                    onDoublePanEnd()
                    onPinchEnd()
                    onRotateEnd()
                    input = .oneFingerSwitched
                    onSinglePanStart(remaining, operation: "ROTATE")
                } else if count == 0 {
                    onDoublePanEnd()
                    onPinchEnd()
                    onRotateEnd()
                    input = .none
                }
            case .multiFinger:
                if touchCurrent.isEmpty {
                    input = .none
                    onTriplePanEnd()
                }
            default:
                break
            }
        } else if event.pointerType != .touch && input == .cursor {
            input = .none
            onSinglePanEnd()
            button = -1
            (domElement as? any ControlsHost)?.releasePointerCapture(event.pointerId)
        }
    }

    /// Handles a pointer-cancel event.
    public func handlePointerCancel(_ event: ControlsPointerEvent) {
        handlePointerCancel()
    }

    /// Handles a pointer-cancel event without event coordinates.
    public func handlePointerCancel() {
        touchStart.removeAll()
        touchCurrent.removeAll()
        input = .none
        button = -1
        tbState = .idle
    }

    /// Handles a wheel event.
    public func handleWheel(_ event: ControlsWheelEvent) {
        guard enabled, enableZoom else { return }
        let modifier = modifierKey(event.ctrlKey, event.metaKey, event.shiftKey)
        guard let operation = getOpFromAction("WHEEL", modifier) else { return }
        dispatchEvent("start")

        let notchDeltaY: CGFloat = 125
        var sgn = event.deltaY / notchDeltaY
        var size: CGFloat = 1

        switch operation {
        case "ZOOM":
            updateTbState(.scale, updateMatrices: true)
            if sgn > 0 {
                size = 1 / pow(scaleFactor, sgn)
            } else if sgn < 0 {
                size = pow(scaleFactor, -sgn)
            }
            if cursorZoom && enablePan {
                var scalePoint = unprojectOnTbPlane(
                    arcballCamera,
                    event.clientX,
                    event.clientY,
                )
                scalePoint.applyQuaternion(arcballCamera.quaternion)
                if arcballCamera is OrthographicCamera {
                    scalePoint.multiplyScalar(1 / cameraZoom)
                }
                scalePoint.add(gizmos.position)
                applyTransformMatrix(scale(size, scalePoint))
            } else {
                applyTransformMatrix(scale(size, gizmos.position))
            }
            updateTbState(.idle, updateMatrices: false)
            dispatchEvent("change")
            dispatchEvent("end")
        case "FOV":
            guard let perspective = arcballCamera as? PerspectiveCamera else { return }
            updateTbState(.fov, updateMatrices: true)
            if event.deltaX != 0 {
                sgn = event.deltaX / notchDeltaY
                size = 1
                if sgn > 0 {
                    size = 1 / pow(scaleFactor, sgn)
                } else if sgn < 0 {
                    size = pow(scaleFactor, -sgn)
                }
            }
            v3_1.setFromMatrixPosition(cameraMatrixState)
            let x = v3_1.distanceTo(gizmos.position)
            var xNew = x / size
            xNew = max(minDistance, min(maxDistance, xNew))
            let y = x * tan(MathUtils.DEG2RAD * fovState * 0.5)
            var newFov = MathUtils.RAD2DEG * (atan(y / xNew) * 2)
            newFov = max(minFov, min(maxFov, newFov))
            let newDistance = y / tan(MathUtils.DEG2RAD * (newFov / 2))
            size = x / newDistance
            setFov(newFov)
            applyTransformMatrix(scale(size, gizmos.position, false))
            updateTbState(.idle, updateMatrices: false)
            dispatchEvent("change")
            dispatchEvent("end")
            _ = perspective
        default:
            dispatchEvent("end")
        }
    }

    /// Handles a context-menu event.
    public func handleContextMenu() {}

    /// Recomputes the gizmo geometry for the current host size.
    public func handleResize() {
        let scale = (gizmos.scale.x + gizmos.scale.y + gizmos.scale.z) / 3
        tbRadius = calculateTbRadius(arcballCamera)
        let newRadius = tbRadius / scale
        let geometry = makeCircleGeometry(newRadius)
        for child in gizmos.children {
            if let line = child as? Line {
                line.geometry.dispose()
                line.geometry = geometry
            }
        }
        dispatchEvent("change")
    }

    // MARK: - Mouse actions

    /// Assigns an operation to a mouse button and optional modifier.
    @discardableResult
    public func setMouseAction(_ operation: String, mouse: Int, key: String? = nil) -> Bool {
        setMouseAction(operation, mouse: String(mouse), key: key)
    }

    /// Assigns an operation to a mouse binding or `"WHEEL"`.
    @discardableResult
    public func setMouseAction(_ operation: String, mouse: String, key: String? = nil) -> Bool {
        let operations = ["PAN", "ROTATE", "ZOOM", "FOV"]
        let mouseInputs = ["0", "1", "2", "WHEEL"]
        let keyInputs: [String?] = ["CTRL", "SHIFT", nil]
        guard operations.contains(operation), mouseInputs.contains(mouse), keyInputs.contains(key) else {
            return false
        }
        if mouse == "WHEEL" && operation != "ZOOM" && operation != "FOV" {
            return false
        }
        let action = ArcballMouseAction(operation: operation, mouse: mouse, key: key)
        if let index = mouseActions.firstIndex(where: { $0.mouse == mouse && $0.key == key }) {
            mouseActions[index] = action
        } else {
            mouseActions.append(action)
        }
        return true
    }

    /// Removes the mouse action assigned to a button and optional modifier.
    @discardableResult
    public func unsetMouseAction(mouse: Int, key: String? = nil) -> Bool {
        unsetMouseAction(mouse: String(mouse), key: key)
    }

    /// Removes the mouse action assigned to a binding or `"WHEEL"`.
    @discardableResult
    public func unsetMouseAction(mouse: String, key: String? = nil) -> Bool {
        guard let index = mouseActions.firstIndex(where: { $0.mouse == mouse && $0.key == key }) else {
            return false
        }
        mouseActions.remove(at: index)
        return true
    }

    private func initializeMouseActions() {
        setMouseAction("PAN", mouse: 0, key: "CTRL")
        setMouseAction("PAN", mouse: 2)
        setMouseAction("ROTATE", mouse: 0)
        setMouseAction("ZOOM", mouse: "WHEEL")
        setMouseAction("ZOOM", mouse: 1)
        setMouseAction("FOV", mouse: "WHEEL", key: "SHIFT")
        setMouseAction("FOV", mouse: 1, key: "SHIFT")
    }

    private func getOpFromAction(_ mouse: Int, _ key: String?) -> String? {
        getOpFromAction(String(mouse), key)
    }

    private func getOpFromAction(_ mouse: String, _ key: String?) -> String? {
        if let action = mouseActions.first(where: { $0.mouse == mouse && $0.key == key }) {
            return action.operation
        }
        if key != nil, let action = mouseActions.first(where: { $0.mouse == mouse && $0.key == nil }) {
            return action.operation
        }
        return nil
    }

    private func stateForOperation(_ operation: String) -> TrackballState {
        switch operation {
        case "PAN": return .pan
        case "ROTATE": return .rotate
        case "ZOOM": return .scale
        case "FOV": return .fov
        default: return .idle
        }
    }

    private func modifierKey(_ event: ControlsPointerEvent) -> String? {
        modifierKey(event.ctrlKey, event.metaKey, event.shiftKey)
    }

    private func modifierKey(_ ctrlKey: Bool, _ metaKey: Bool, _ shiftKey: Bool) -> String? {
        if ctrlKey || metaKey { return "CTRL" }
        if shiftKey { return "SHIFT" }
        return nil
    }

    // MARK: - Interaction state machine

    private func onSinglePanStart(_ event: ControlsPointerEvent, operation: String) {
        guard enabled else { return }
        dispatchEvent("start")
        setCenter(event.clientX, event.clientY)

        switch operation {
        case "PAN":
            guard enablePan else { return }
            updateTbState(.pan, updateMatrices: true)
            startCursorPosition.copy(
                unprojectOnTbPlane(
                    arcballCamera,
                    center.x,
                    center.y,
                )
            )
        case "ROTATE":
            guard enableRotate else { return }
            updateTbState(.rotate, updateMatrices: true)
            startCursorPosition.copy(
                unprojectOnTbSurface(
                    arcballCamera,
                    center.x,
                    center.y,
                    tbRadius,
                )
            )
            activateGizmos(true)
            dispatchEvent("change")
        case "FOV":
            guard arcballCamera is PerspectiveCamera, enableZoom else { return }
            updateTbState(.fov, updateMatrices: true)
            startCursorPosition.y = getCursorNDC(center.x, center.y).y * 0.5
            currentCursorPosition.copy(startCursorPosition)
        case "ZOOM":
            guard enableZoom else { return }
            updateTbState(.scale, updateMatrices: true)
            startCursorPosition.y = getCursorNDC(center.x, center.y).y * 0.5
            currentCursorPosition.copy(startCursorPosition)
        default:
            break
        }
    }

    private func onSinglePanMove(_ event: ControlsPointerEvent, state opState: TrackballState) {
        guard enabled else { return }
        let restart = opState != tbState
        setCenter(event.clientX, event.clientY)

        switch opState {
        case .pan:
            guard enablePan else { return }
            if restart {
                dispatchEvent("end")
                dispatchEvent("start")
                updateTbState(.pan, updateMatrices: true)
                startCursorPosition.copy(
                    unprojectOnTbPlane(
                        arcballCamera,
                        center.x,
                        center.y,
                    )
                )
                activateGizmos(false)
            } else {
                currentCursorPosition.copy(
                    unprojectOnTbPlane(
                        arcballCamera,
                        center.x,
                        center.y,
                    )
                )
                applyTransformMatrix(pan(startCursorPosition, currentCursorPosition))
            }
        case .rotate:
            guard enableRotate else { return }
            if restart {
                dispatchEvent("end")
                dispatchEvent("start")
                updateTbState(.rotate, updateMatrices: true)
                startCursorPosition.copy(
                    unprojectOnTbSurface(
                        arcballCamera,
                        center.x,
                        center.y,
                        tbRadius,
                    )
                )
                activateGizmos(true)
            } else {
                currentCursorPosition.copy(
                    unprojectOnTbSurface(
                        arcballCamera,
                        center.x,
                        center.y,
                        tbRadius,
                    )
                )
                let distance = startCursorPosition.distanceTo(currentCursorPosition)
                let angle = startCursorPosition.angleTo(currentCursorPosition)
                let amount = max(distance / tbRadius, angle) * rotateSpeed
                applyTransformMatrix(
                    rotate(
                        calculateRotationAxis(startCursorPosition, currentCursorPosition),
                        amount,
                    )
                )
            }
        case .scale:
            guard enableZoom else { return }
            if restart {
                dispatchEvent("end")
                dispatchEvent("start")
                updateTbState(.scale, updateMatrices: true)
                startCursorPosition.y = getCursorNDC(center.x, center.y).y * 0.5
                currentCursorPosition.copy(startCursorPosition)
                activateGizmos(false)
            } else {
                currentCursorPosition.y = getCursorNDC(center.x, center.y).y * 0.5
                let movement = currentCursorPosition.y - startCursorPosition.y
                var size: CGFloat = 1
                if movement < 0 {
                    size = 1 / pow(scaleFactor, -movement * 8)
                } else if movement > 0 {
                    size = pow(scaleFactor, movement * 8)
                }
                v3_1.setFromMatrixPosition(gizmoMatrixState)
                applyTransformMatrix(scale(size, v3_1))
            }
        case .fov:
            guard enableZoom, arcballCamera is PerspectiveCamera else { return }
            if restart {
                dispatchEvent("end")
                dispatchEvent("start")
                updateTbState(.fov, updateMatrices: true)
                startCursorPosition.y = getCursorNDC(center.x, center.y).y * 0.5
                currentCursorPosition.copy(startCursorPosition)
                activateGizmos(false)
            } else {
                currentCursorPosition.y = getCursorNDC(center.x, center.y).y * 0.5
                let movement = currentCursorPosition.y - startCursorPosition.y
                var size: CGFloat = 1
                if movement < 0 {
                    size = 1 / pow(scaleFactor, -movement * 8)
                } else if movement > 0 {
                    size = pow(scaleFactor, movement * 8)
                }
                v3_1.setFromMatrixPosition(cameraMatrixState)
                let x = v3_1.distanceTo(gizmos.position)
                var xNew = x / size
                xNew = max(minDistance, min(maxDistance, xNew))
                let y = x * tan(MathUtils.DEG2RAD * fovState * 0.5)
                var newFov = MathUtils.RAD2DEG * (atan(y / xNew) * 2)
                newFov = max(minFov, min(maxFov, newFov))
                let newDistance = y / tan(MathUtils.DEG2RAD * (newFov / 2))
                size = x / newDistance
                setFov(newFov)
                v3_2.setFromMatrixPosition(gizmoMatrixState)
                applyTransformMatrix(scale(size, v3_2, false))
            }
        default:
            break
        }

        dispatchEvent("change")
    }

    private func onSinglePanEnd() {
        if tbState == .rotate && enableRotate {
            tbState = .idle
            activateGizmos(false)
            dispatchEvent("change")
        } else if tbState == .pan || tbState == .idle || tbState == .scale || tbState == .fov {
            tbState = .idle
            activateGizmos(false)
            dispatchEvent("change")
        }
        dispatchEvent("end")
    }

    private func onRotateStart() {
        guard enabled, enableRotate, touchCurrent.count >= 2 else { return }
        dispatchEvent("start")
        tbState = .zrotate
        startFingerRotation =
            getAngle(touchCurrent[1], touchCurrent[0])
            + getAngle(touchStart[1], touchStart[0])
        currentFingerRotation = startFingerRotation
        arcballCamera.getWorldDirection(&rotationAxis)
    }

    private func onRotateMove() {
        guard enabled, enableRotate, touchCurrent.count >= 2 else { return }
        let x = (touchCurrent[0].clientX + touchCurrent[1].clientX) / 2
        let y = (touchCurrent[0].clientY + touchCurrent[1].clientY) / 2
        setCenter(x, y)
        if tbState != .zrotate {
            updateTbState(.zrotate, updateMatrices: true)
            startFingerRotation = currentFingerRotation
        }
        currentFingerRotation =
            getAngle(touchCurrent[1], touchCurrent[0])
            + getAngle(touchStart[1], touchStart[0])
        let amount = MathUtils.DEG2RAD * (startFingerRotation - currentFingerRotation)
        let rotationPoint = gizmos.position.clone()
        applyTransformMatrix(zRotate(rotationPoint, amount))
        dispatchEvent("change")
    }

    private func onRotateEnd() {
        tbState = .idle
        activateGizmos(false)
        dispatchEvent("end")
    }

    private func onPinchStart() {
        guard enabled, enableZoom, touchCurrent.count >= 2 else { return }
        dispatchEvent("start")
        updateTbState(.scale, updateMatrices: true)
        startFingerDistance = calculatePointersDistance(touchCurrent[0], touchCurrent[1])
        currentFingerDistance = startFingerDistance
        activateGizmos(false)
    }

    private func onPinchMove() {
        guard enabled, enableZoom, touchCurrent.count >= 2 else { return }
        let x = (touchCurrent[0].clientX + touchCurrent[1].clientX) / 2
        let y = (touchCurrent[0].clientY + touchCurrent[1].clientY) / 2
        setCenter(x, y)
        let minDistance = 12 * devPxRatio
        if tbState != .scale {
            startFingerDistance = currentFingerDistance
            updateTbState(.scale, updateMatrices: true)
        }
        currentFingerDistance = max(
            calculatePointersDistance(touchCurrent[0], touchCurrent[1]),
            minDistance,
        )
        let amount = currentFingerDistance / startFingerDistance
        var scalePoint = gizmos.position.clone()
        if enablePan {
            scalePoint = unprojectOnTbPlane(arcballCamera, center.x, center.y)
            scalePoint.applyQuaternion(arcballCamera.quaternion)
            if arcballCamera is OrthographicCamera {
                scalePoint.multiplyScalar(1 / cameraZoom)
            }
            scalePoint.add(gizmos.position)
        }
        applyTransformMatrix(scale(amount, scalePoint))
        dispatchEvent("change")
    }

    private func onPinchEnd() {
        tbState = .idle
        dispatchEvent("end")
    }

    private func onDoublePanStart() {
        guard enabled, enablePan, touchCurrent.count >= 2 else { return }
        dispatchEvent("start")
        updateTbState(.pan, updateMatrices: true)
        let x = (touchCurrent[0].clientX + touchCurrent[1].clientX) / 2
        let y = (touchCurrent[0].clientY + touchCurrent[1].clientY) / 2
        setCenter(x, y)
        startCursorPosition.copy(
            unprojectOnTbPlane(
                arcballCamera,
                center.x,
                center.y,
                initialDistance: true,
            )
        )
        currentCursorPosition.copy(startCursorPosition)
        activateGizmos(false)
    }

    private func onDoublePanMove() {
        guard enabled, enablePan, touchCurrent.count >= 2 else { return }
        let x = (touchCurrent[0].clientX + touchCurrent[1].clientX) / 2
        let y = (touchCurrent[0].clientY + touchCurrent[1].clientY) / 2
        setCenter(x, y)
        if tbState != .pan {
            updateTbState(.pan, updateMatrices: true)
            startCursorPosition.copy(currentCursorPosition)
        }
        currentCursorPosition.copy(
            unprojectOnTbPlane(
                arcballCamera,
                center.x,
                center.y,
                initialDistance: true,
            )
        )
        applyTransformMatrix(pan(startCursorPosition, currentCursorPosition, adjust: true))
        dispatchEvent("change")
    }

    private func onDoublePanEnd() {
        tbState = .idle
        dispatchEvent("end")
    }

    private func onTriplePanStart(_ event: ControlsPointerEvent) {
        guard enabled, enableZoom else { return }
        dispatchEvent("start")
        updateTbState(.scale, updateMatrices: true)
        let count = touchCurrent.count
        guard count > 0 else { return }
        var clientX: CGFloat = 0
        var clientY: CGFloat = 0
        for touch in touchCurrent {
            clientX += touch.clientX
            clientY += touch.clientY
        }
        setCenter(clientX / CGFloat(count), clientY / CGFloat(count))
        startCursorPosition.y = getCursorNDC(center.x, center.y).y * 0.5
        currentCursorPosition.copy(startCursorPosition)
    }

    private func onTriplePanMove(_ event: ControlsPointerEvent) {
        guard enabled, enableZoom else { return }
        let count = touchCurrent.count
        guard count > 0 else { return }
        var clientX: CGFloat = 0
        var clientY: CGFloat = 0
        for touch in touchCurrent {
            clientX += touch.clientX
            clientY += touch.clientY
        }
        setCenter(clientX / CGFloat(count), clientY / CGFloat(count))
        currentCursorPosition.y = getCursorNDC(center.x, center.y).y * 0.5
        let movement = currentCursorPosition.y - startCursorPosition.y
        var size: CGFloat = 1
        if movement < 0 {
            size = 1 / pow(scaleFactor, -movement * 8)
        } else if movement > 0 {
            size = pow(scaleFactor, movement * 8)
        }
        v3_1.setFromMatrixPosition(cameraMatrixState)
        let x = v3_1.distanceTo(gizmos.position)
        var xNew = x / size
        xNew = max(minDistance, min(maxDistance, xNew))
        let y = x * tan(MathUtils.DEG2RAD * fovState * 0.5)
        var newFov = MathUtils.RAD2DEG * (atan(y / xNew) * 2)
        newFov = max(minFov, min(maxFov, newFov))
        let newDistance = y / tan(MathUtils.DEG2RAD * (newFov / 2))
        size = x / newDistance
        v3_2.setFromMatrixPosition(gizmoMatrixState)
        setFov(newFov)
        applyTransformMatrix(scale(size, v3_2, false))
        offset.copy(gizmos.position)
        offset.sub(arcballCamera.position)
        offset.normalize()
        offset.multiplyScalar(newDistance / x)
        m4_1.makeTranslation(offset.x, offset.y, offset.z)
        dispatchEvent("change")
    }

    private func onTriplePanEnd() {
        tbState = .idle
        dispatchEvent("end")
    }

    // MARK: - Pointer helpers

    private func setCenter(_ clientX: CGFloat, _ clientY: CGFloat) {
        center.x = clientX
        center.y = clientY
    }

    private func updateTouchEvent(_ event: ControlsPointerEvent) {
        if let index = touchCurrent.firstIndex(where: { $0.pointerId == event.pointerId }) {
            touchCurrent[index] = event
        }
    }

    private func removeTouchPointer(_ pointerId: Int) {
        if let index = touchCurrent.firstIndex(where: { $0.pointerId == pointerId }) {
            touchCurrent.remove(at: index)
        }
        if let index = touchStart.firstIndex(where: { $0.pointerId == pointerId }) {
            touchStart.remove(at: index)
        }
    }

    private func getAngle(_ p1: ControlsPointerEvent, _ p2: ControlsPointerEvent) -> CGFloat {
        atan2(p2.clientY - p1.clientY, p2.clientX - p1.clientX) * 180 / .pi
    }

    private func calculatePointersDistance(
        _ p0: ControlsPointerEvent,
        _ p1: ControlsPointerEvent,
    ) -> CGFloat {
        let dx = p1.clientX - p0.clientX
        let dy = p1.clientY - p0.clientY
        return (dx * dx + dy * dy).squareRoot()
    }

    // MARK: - Cursor projection

    private func canvasBounds() -> ControlsRect {
        (domElement as? any ControlsHost)?.bounds ?? defaultControlsViewport
    }

    private func getCursorNDC(_ cursorX: CGFloat, _ cursorY: CGFloat) -> Vector2 {
        let rect = canvasBounds()
        let left = CGFloat(rect.left)
        let top = CGFloat(rect.top)
        let width = CGFloat(rect.width)
        let height = CGFloat(rect.height)
        v2.x = ((cursorX - left) / width) * 2 - 1
        v2.y = ((top + height - cursorY) / height) * 2 - 1
        return v2.clone()
    }

    private func getCursorPosition(_ cursorX: CGFloat, _ cursorY: CGFloat) -> Vector2 {
        var ndc = getCursorNDC(cursorX, cursorY)
        if let orthographic = arcballCamera as? OrthographicCamera {
            ndc.x *= (orthographic.right - orthographic.left) * 0.5
            ndc.y *= (orthographic.top - orthographic.bottom) * 0.5
        }
        return ndc
    }

    private func unprojectOnTbSurface(
        _ camera: Camera,
        _ cursorX: CGFloat,
        _ cursorY: CGFloat,
        _ radius: CGFloat,
    ) -> Vector3 {
        if camera is OrthographicCamera {
            let cursorPosition = getCursorPosition(cursorX, cursorY)
            var result = Vector3(cursorPosition.x, cursorPosition.y, 0)
            let x2 = cursorPosition.x * cursorPosition.x
            let y2 = cursorPosition.y * cursorPosition.y
            let r2 = radius * radius
            if x2 + y2 <= r2 * 0.5 {
                result.z = (r2 - (x2 + y2)).squareRoot()
            } else {
                result.z = (r2 * 0.5) / (x2 + y2).squareRoot()
            }
            return result
        }

        let ndc = getCursorNDC(cursorX, cursorY)
        var point = Vector3(ndc.x, ndc.y, -1)
        point.applyMatrix4(camera.projectionMatrixInverse)
        var rayDir = point.clone()
        rayDir.normalize()

        let distance = camera.position.distanceTo(gizmos.position)
        let radius2 = radius * radius
        let h = point.z
        let l = (point.x * point.x + point.y * point.y).squareRoot()
        if l == 0 {
            return Vector3(point.x, point.y, radius)
        }
        let m = h / l
        let q = distance
        var a = m * m + 1
        let b = 2 * m * q
        let c = q * q - radius2
        let delta = b * b - 4 * a * c
        if delta >= 0 {
            let hit = Vector2(
                (-b - delta.squareRoot()) / (2 * a),
                m * (-b - delta.squareRoot()) / (2 * a) + q,
            )
            let angle = hit.angle() * MathUtils.RAD2DEG
            if angle >= 45 {
                let rayLength = (hit.x * hit.x + (distance - hit.y) * (distance - hit.y)).squareRoot()
                rayDir.multiplyScalar(rayLength)
                rayDir.z += distance
                return rayDir
            }
        }
        a = m
        let hyperbolaB = q
        let hyperbolaC = -radius2 * 0.5
        let hyperbolaDelta = max(0, hyperbolaB * hyperbolaB - 4 * a * hyperbolaC)
        let x = (-hyperbolaB - hyperbolaDelta.squareRoot()) / (2 * a)
        let y = m * x + q
        let rayLength = (x * x + (distance - y) * (distance - y)).squareRoot()
        rayDir.multiplyScalar(rayLength)
        rayDir.z += distance
        return rayDir
    }

    private func unprojectOnTbPlane(
        _ camera: Camera,
        _ cursorX: CGFloat,
        _ cursorY: CGFloat,
        initialDistance: Bool = false,
    ) -> Vector3 {
        if camera is OrthographicCamera {
            let cursorPosition = getCursorPosition(cursorX, cursorY)
            return Vector3(cursorPosition.x, cursorPosition.y, 0)
        }

        let ndc = getCursorNDC(cursorX, cursorY)
        var point = Vector3(ndc.x, ndc.y, -1)
        point.applyMatrix4(camera.projectionMatrixInverse)
        var rayDir = point.clone()
        rayDir.normalize()

        let h = point.z
        let l = (point.x * point.x + point.y * point.y).squareRoot()
        if l == 0 {
            return Vector3()
        }

        let distance: CGFloat
        if initialDistance {
            var cameraPoint = Vector3()
            cameraPoint.setFromMatrixPosition(cameraMatrixState0)
            var gizmoPoint = Vector3()
            gizmoPoint.setFromMatrixPosition(gizmoMatrixState0)
            distance = cameraPoint.distanceTo(gizmoPoint)
        } else {
            distance = camera.position.distanceTo(gizmos.position)
        }
        let m = h / l
        if m == 0 {
            return Vector3()
        }
        let x = -distance / m
        let rayLength = (distance * distance + x * x).squareRoot()
        rayDir.multiplyScalar(rayLength)
        rayDir.z = 0
        return rayDir
    }

    // MARK: - Transform math

    private func calculateRotationAxis(_ vec1: Vector3, _ vec2: Vector3) -> Vector3 {
        rotationMatrix.extractRotation(cameraMatrixState)
        quat.setFromRotationMatrix(rotationMatrix)
        var axis = Vector3()
        axis.crossVectors(vec1, vec2)
        axis.applyQuaternion(quat)
        axis.normalize()
        return axis.clone()
    }

    private func calculateTbRadius(_ camera: Camera) -> CGFloat {
        let distance = camera.position.distanceTo(gizmos.position)
        if let perspective = camera as? PerspectiveCamera {
            let halfFovV = MathUtils.DEG2RAD * perspective.fov * 0.5
            let halfFovH = atan(perspective.aspect * tan(halfFovV))
            return tan(min(halfFovV, halfFovH)) * distance * radiusFactor
        } else if let orthographic = camera as? OrthographicCamera {
            return min(orthographic.top, orthographic.right) * radiusFactor
        }
        return 1
    }

    private func pan(_ p0: Vector3, _ p1: Vector3, adjust: Bool = false) -> Transformation {
        var movement = p0.clone()
        movement.sub(p1)
        if arcballCamera is OrthographicCamera {
            movement.multiplyScalar(1 / cameraZoom)
        } else if arcballCamera is PerspectiveCamera && adjust {
            v3_1.setFromMatrixPosition(cameraMatrixState0)
            v3_2.setFromMatrixPosition(gizmoMatrixState0)
            let distanceFactor =
                v3_1.distanceTo(v3_2)
                / arcballCamera.position.distanceTo(gizmos.position)
            if distanceFactor != 0 {
                movement.multiplyScalar(1 / distanceFactor)
            }
        }
        v3_1.set(movement.x, movement.y, 0)
        v3_1.applyQuaternion(arcballCamera.quaternion)
        m4_1.makeTranslation(v3_1.x, v3_1.y, v3_1.z)
        var transformation = Transformation()
        transformation.camera = m4_1
        transformation.gizmos = m4_1
        return transformation
    }

    private func rotate(_ axis: Vector3, _ angle: CGFloat) -> Transformation {
        let point = gizmos.position
        translationMatrix.makeTranslation(-point.x, -point.y, -point.z)
        rotationMatrix.makeRotationAxis(axis, -angle)
        m4_1.makeTranslation(point.x, point.y, point.z)
        m4_1.multiply(rotationMatrix)
        m4_1.multiply(translationMatrix)
        var transformation = Transformation()
        transformation.camera = m4_1
        return transformation
    }

    private func zRotate(_ point: Vector3, _ angle: CGFloat) -> Transformation {
        rotationMatrix.makeRotationAxis(rotationAxis, angle)
        translationMatrix.makeTranslation(-point.x, -point.y, -point.z)
        m4_1.makeTranslation(point.x, point.y, point.z)
        m4_1.multiply(rotationMatrix)
        m4_1.multiply(translationMatrix)

        v3_1.setFromMatrixPosition(gizmoMatrixState)
        v3_1.sub(point)
        v3_2.copy(v3_1)
        v3_2.applyAxisAngle(rotationAxis, angle)
        v3_2.sub(v3_1)
        m4_2.makeTranslation(v3_2.x, v3_2.y, v3_2.z)
        var transformation = Transformation()
        transformation.camera = m4_1
        transformation.gizmos = m4_2
        return transformation
    }

    private func scale(
        _ size: CGFloat,
        _ point: Vector3,
        _ scaleGizmos: Bool = true,
    ) -> Transformation {
        var scalePointTemp = point.clone()
        var sizeInverse = 1 / size
        var transformation = Transformation()

        if let orthographic = arcballCamera as? OrthographicCamera {
            orthographic.zoom = zoomState
            orthographic.zoom *= size
            if orthographic.zoom > maxZoom {
                orthographic.zoom = maxZoom
                sizeInverse = zoomState / maxZoom
            } else if orthographic.zoom < minZoom {
                orthographic.zoom = minZoom
                sizeInverse = zoomState / minZoom
            }
            orthographic.updateProjectionMatrix()

            v3_1.setFromMatrixPosition(gizmoMatrixState)
            scaleMatrix.makeScale(sizeInverse, sizeInverse, sizeInverse)
            translationMatrix.makeTranslation(-v3_1.x, -v3_1.y, -v3_1.z)
            m4_2.makeTranslation(v3_1.x, v3_1.y, v3_1.z)
            m4_2.multiply(scaleMatrix)
            m4_2.multiply(translationMatrix)

            scalePointTemp.sub(v3_1)
            var amount = scalePointTemp.clone()
            amount.multiplyScalar(sizeInverse)
            scalePointTemp.sub(amount)
            m4_1.makeTranslation(scalePointTemp.x, scalePointTemp.y, scalePointTemp.z)
            m4_2.premultiply(m4_1)
            transformation.camera = m4_1
            transformation.gizmos = m4_2
            return transformation
        }

        if let perspective = arcballCamera as? PerspectiveCamera {
            v3_1.setFromMatrixPosition(cameraMatrixState)
            v3_2.setFromMatrixPosition(gizmoMatrixState)

            var distance = v3_1.distanceTo(scalePointTemp)
            var amount = distance - (distance * sizeInverse)
            let newDistance = distance - amount
            if newDistance < minDistance {
                sizeInverse = minDistance / distance
                amount = distance - (distance * sizeInverse)
            } else if newDistance > maxDistance {
                sizeInverse = maxDistance / distance
                amount = distance - (distance * sizeInverse)
            }

            offset.copy(scalePointTemp)
            offset.sub(v3_1)
            offset.normalize()
            offset.multiplyScalar(amount)
            m4_1.makeTranslation(offset.x, offset.y, offset.z)

            if scaleGizmos {
                let position = v3_2
                distance = position.distanceTo(scalePointTemp)
                amount = distance - (distance * sizeInverse)
                offset.copy(scalePointTemp)
                offset.sub(v3_2)
                offset.normalize()
                offset.multiplyScalar(amount)
                translationMatrix.makeTranslation(position.x, position.y, position.z)
                scaleMatrix.makeScale(sizeInverse, sizeInverse, sizeInverse)
                m4_2.makeTranslation(offset.x, offset.y, offset.z)
                m4_2.multiply(translationMatrix)
                m4_2.multiply(scaleMatrix)
                translationMatrix.makeTranslation(-position.x, -position.y, -position.z)
                m4_2.multiply(translationMatrix)
                transformation.camera = m4_1
                transformation.gizmos = m4_2
            } else {
                transformation.camera = m4_1
            }
            _ = perspective
        }

        return transformation
    }

    private func focus(_ point: Vector3, _ size: CGFloat, _ amount: CGFloat = 1) {
        offset.copy(point)
        offset.sub(gizmos.position)
        offset.multiplyScalar(amount)
        translationMatrix.makeTranslation(offset.x, offset.y, offset.z)

        gizmoMatrixStateTemp.copy(gizmoMatrixState)
        gizmoMatrixState.premultiply(translationMatrix)
        var position = Vector3()
        var quaternion = Quaternion()
        var scaleValue = Vector3()
        gizmoMatrixState.decompose(&position, &quaternion, &scaleValue)
        gizmos.position = position
        gizmos.quaternion = quaternion
        gizmos.scale = scaleValue

        cameraMatrixStateTemp.copy(cameraMatrixState)
        cameraMatrixState.premultiply(translationMatrix)
        cameraMatrixState.decompose(&position, &quaternion, &scaleValue)
        arcballCamera.position = position
        arcballCamera.quaternion = quaternion
        arcballCamera.scale = scaleValue

        if enableZoom {
            applyTransformMatrix(scale(size, gizmos.position))
        }

        gizmoMatrixState.copy(gizmoMatrixStateTemp)
        cameraMatrixState.copy(cameraMatrixStateTemp)
    }

    private func setFov(_ value: CGFloat) {
        guard let perspective = arcballCamera as? PerspectiveCamera else { return }
        perspective.fov = max(minFov, min(maxFov, value))
        perspective.updateProjectionMatrix()
    }

    private func updateMatrixState() {
        cameraMatrixState.copy(arcballCamera.matrix)
        gizmoMatrixState.copy(gizmos.matrix)
        if let orthographic = arcballCamera as? OrthographicCamera {
            cameraProjectionState.copy(orthographic.projectionMatrix)
            orthographic.updateProjectionMatrix()
            zoomState = orthographic.zoom
        } else if let perspective = arcballCamera as? PerspectiveCamera {
            fovState = perspective.fov
        }
    }

    private func updateTbState(_ newState: TrackballState, updateMatrices: Bool) {
        tbState = newState
        if updateMatrices {
            updateMatrixState()
        }
    }

    private func applyTransformMatrix(_ transformation: Transformation) {
        if let cameraTransform = transformation.camera {
            var matrix = cameraMatrixState.clone()
            matrix.premultiply(cameraTransform)
            var position = Vector3()
            var quaternion = Quaternion()
            var scaleValue = Vector3()
            matrix.decompose(&position, &quaternion, &scaleValue)
            arcballCamera.position = position
            arcballCamera.quaternion = quaternion
            arcballCamera.scale = scaleValue
            arcballCamera.updateMatrix()

            if tbState == .rotate || tbState == .zrotate || tbState == .animationRotate {
                var up = upState.clone()
                up.applyQuaternion(arcballCamera.quaternion)
                arcballCamera.up.copy(up)
            }
        }

        if let gizmoTransform = transformation.gizmos {
            var matrix = gizmoMatrixState.clone()
            matrix.premultiply(gizmoTransform)
            var position = Vector3()
            var quaternion = Quaternion()
            var scaleValue = Vector3()
            matrix.decompose(&position, &quaternion, &scaleValue)
            gizmos.position = position
            gizmos.quaternion = quaternion
            gizmos.scale = scaleValue
            gizmos.updateMatrix()
            target.copy(gizmos.position)
            currentTarget.copy(target)
        }

        if tbState == .scale || tbState == .focus || tbState == .animationFocus {
            tbRadius = calculateTbRadius(arcballCamera)
            if adjustNearFar {
                // Near and far adjustment is only approximated by retaining the
                // initial values when the camera is not a perspective camera.
                if !(arcballCamera is PerspectiveCamera) {
                    restoreNearFar()
                }
            } else {
                restoreNearFar()
            }
        }
    }

    private func restoreNearFar() {
        let camera = arcballCamera
        let currentNear: CGFloat
        let currentFar: CGFloat
        if let perspective = camera as? PerspectiveCamera {
            currentNear = perspective.near
            currentFar = perspective.far
        } else if let orthographic = camera as? OrthographicCamera {
            currentNear = orthographic.near
            currentFar = orthographic.far
        } else {
            return
        }
        var updated = false
        if currentNear != initialNear {
            setNearFar(near: initialNear, far: currentFar)
            updated = true
        }
        if currentFar != initialFar {
            setNearFar(near: initialNear, far: initialFar)
            updated = true
        }
        if updated {
            updateCameraProjection()
        }
    }

    private var nearPosition: CGFloat {
        if let perspective = arcballCamera as? PerspectiveCamera { return perspective.near }
        if let orthographic = arcballCamera as? OrthographicCamera { return orthographic.near }
        return 0
    }

    private var farPosition: CGFloat {
        if let perspective = arcballCamera as? PerspectiveCamera { return perspective.far }
        if let orthographic = arcballCamera as? OrthographicCamera { return orthographic.far }
        return 0
    }

    private var cameraZoom: CGFloat {
        if let perspective = arcballCamera as? PerspectiveCamera { return perspective.zoom }
        if let orthographic = arcballCamera as? OrthographicCamera { return orthographic.zoom }
        return 1
    }

    private func setNearFar(near: CGFloat, far: CGFloat) {
        if let perspective = arcballCamera as? PerspectiveCamera {
            perspective.near = near
            perspective.far = far
        } else if let orthographic = arcballCamera as? OrthographicCamera {
            orthographic.near = near
            orthographic.far = far
        }
    }

    private func updateCameraProjection() {
        if let perspective = arcballCamera as? PerspectiveCamera {
            perspective.updateProjectionMatrix()
        } else if let orthographic = arcballCamera as? OrthographicCamera {
            orthographic.updateProjectionMatrix()
        }
    }

    // MARK: - Gizmos

    private func makeCircleGeometry(_ radius: CGFloat) -> BufferGeometry {
        var positions: [CGFloat] = []
        positions.reserveCapacity((curvePoints + 1) * 3)
        for index in 0...curvePoints {
            let angle = CGFloat(index) / CGFloat(curvePoints) * 2 * .pi
            positions.append(cos(angle) * radius)
            positions.append(sin(angle) * radius)
            positions.append(0)
        }
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute(positions, 3))
        return geometry
    }

    private func makeGizmoMaterial(_ color: Int, _ opacity: CGFloat) -> LineBasicMaterial {
        let material = LineBasicMaterial()
        material.color.setHex(color)
        material.fog = false
        material.transparent = true
        material.opacity = opacity
        return material
    }

    private func makeGizmos(_ tbCenter: Vector3, _ radius: CGFloat) {
        let geometry = makeCircleGeometry(radius)
        let materialX = makeGizmoMaterial(0xff8080, 0.6)
        let materialY = makeGizmoMaterial(0x80ff80, 0.6)
        let materialZ = makeGizmoMaterial(0x8080ff, 0.6)

        let gizmoX = Line(geometry, materialX)
        let gizmoY = Line(geometry, materialY)
        let gizmoZ = Line(geometry, materialZ)
        gizmoX.rotation = Euler(0, .pi * 0.5, 0)
        gizmoY.rotation = Euler(.pi * 0.5, 0, 0)

        gizmoMatrixState0.identity()
        gizmoMatrixState0.setPosition(tbCenter)
        gizmoMatrixState.copy(gizmoMatrixState0)

        if cameraZoom != 1 {
            let size = 1 / cameraZoom
            scaleMatrix.makeScale(size, size, size)
            translationMatrix.makeTranslation(-tbCenter.x, -tbCenter.y, -tbCenter.z)
            gizmoMatrixState.premultiply(translationMatrix)
            gizmoMatrixState.premultiply(scaleMatrix)
            translationMatrix.makeTranslation(tbCenter.x, tbCenter.y, tbCenter.z)
            gizmoMatrixState.premultiply(translationMatrix)
        }

        var position = Vector3()
        var quaternion = Quaternion()
        var scaleValue = Vector3()
        gizmoMatrixState.decompose(&position, &quaternion, &scaleValue)
        gizmos.position = position
        gizmos.quaternion = quaternion
        gizmos.scale = scaleValue
        gizmos.updateMatrix()

        for child in gizmos.children {
            if let line = child as? Line {
                line.geometry.dispose()
                line.material.dispose()
            }
        }
        gizmos.clear()
        gizmos.add(gizmoX)
        gizmos.add(gizmoY)
        gizmos.add(gizmoZ)
    }

    private func activateGizmos(_ isActive: Bool) {
        let opacity: CGFloat = isActive ? 1 : 0.6
        for child in gizmos.children {
            if let line = child as? Line, let material = line.material as? LineBasicMaterial {
                material.opacity = opacity
            }
        }
    }
}
