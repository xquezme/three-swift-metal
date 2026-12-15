import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath
import ThreeObjects

/// Orbit controls allow the camera to orbit around a target.
///
/// Orbit controls perform orbiting, dollying (zooming), and panning. Unlike
/// `TrackballControls`, they maintain the camera's up direction.
///
/// - Orbit: Left mouse / touch: one-finger move.
/// - Zoom: Middle mouse, or mouse wheel / touch: two-finger spread or squish.
/// - Pan: Right mouse, or left mouse + ctrl/meta/shift, or arrow keys / touch:
///   two-finger move.
///
/// Dispatches `change` (and its `objectChange` alias), `start`, and `end`
/// events through `EventDispatcher`.
///
/// ```js
/// const controls = new OrbitControls( camera, renderer.domElement );
/// camera.position.set( 0, 20, 100 );
/// controls.update();
/// ```
///
/// ```swift
/// let controls = OrbitControls(camera, host)
/// camera.position.set(0, 20, 100)
/// controls.update()
/// ```
@MainActor
open class OrbitControls: Controls {
    private enum ControlState: Int {
        case none = -1
        case rotate = 0
        case dolly = 1
        case pan = 2
        case touchRotate = 3
        case touchPan = 4
        case touchDollyPan = 5
        case touchDollyRotate = 6
    }

    private let eps: CGFloat = 0.000001
    private let twoPI: CGFloat = 2 * .pi
    private let tiltLimit: CGFloat = cos(70 * MathUtils.DEG2RAD)

    /// The focus point of the controls, the object orbits around this.
    public var target: Vector3 = Vector3()

    /// The focus point of the `minTargetRadius` and `maxTargetRadius` limits.
    public var cursor: Vector3 = Vector3()

    /// How far you can dolly in (perspective camera only).
    public var minDistance: CGFloat = 0

    /// How far you can dolly out (perspective camera only).
    public var maxDistance: CGFloat = .infinity

    /// How far you can zoom in (orthographic camera only).
    public var minZoom: CGFloat = 0

    /// How far you can zoom out (orthographic camera only).
    public var maxZoom: CGFloat = .infinity

    /// How close you can get the target to the 3D cursor.
    public var minTargetRadius: CGFloat = 0

    /// How far you can move the target from the 3D cursor.
    public var maxTargetRadius: CGFloat = .infinity

    /// How far you can orbit vertically, lower limit, in radians.
    public var minPolarAngle: CGFloat = 0

    /// How far you can orbit vertically, upper limit, in radians.
    public var maxPolarAngle: CGFloat = .pi

    /// How far you can orbit horizontally, lower limit, in radians.
    public var minAzimuthAngle: CGFloat = -.infinity

    /// How far you can orbit horizontally, upper limit, in radians.
    public var maxAzimuthAngle: CGFloat = .infinity

    /// Whether damping (inertia) is enabled.
    public var enableDamping: Bool = false

    /// The damping inertia used when `enableDamping` is true.
    public var dampingFactor: CGFloat = 0.05

    /// Whether zooming (dollying) is enabled.
    public var enableZoom: Bool = true

    /// The speed of zooming and dollying.
    public var zoomSpeed: CGFloat = 1.0

    /// Whether horizontal and vertical rotation is enabled.
    public var enableRotate: Bool = true

    /// The speed of rotation.
    public var rotateSpeed: CGFloat = 1.0

    /// How fast the camera rotates when the keyboard is used.
    public var keyRotateSpeed: CGFloat = 1.0

    /// Whether camera panning is enabled.
    public var enablePan: Bool = true

    /// The speed of panning.
    public var panSpeed: CGFloat = 1.0

    /// Whether panning moves the camera in screen space.
    public var screenSpacePanning: Bool = true

    /// How fast the camera pans when the keyboard is used, in pixels per keypress.
    public var keyPanSpeed: CGFloat = 7.0

    /// Whether zooming targets the cursor position.
    public var zoomToCursor: Bool = false

    /// Whether the camera rotates around the target automatically.
    public var autoRotate: Bool = false

    /// How fast the camera rotates around the target when `autoRotate` is true.
    public var autoRotateSpeed: CGFloat = 2.0

    /// The visual representation of the cursor, either `"auto"` or `"grab"`.
    public var cursorStyle: String = "auto" {
        didSet {
            controlsHost?.setCursor(cursorStyle == "grab" ? "grab" : "auto")
        }
    }

    /// The target position used by `saveState()` and `reset()`.
    public var target0: Vector3 = Vector3()

    /// The object position used by `saveState()` and `reset()`.
    public var position0: Vector3 = Vector3()

    /// The zoom used by `saveState()` and `reset()`.
    public var zoom0: CGFloat = 1

    private var domElementKeyEvents: AnyObject?

    private var lastPosition: Vector3 = Vector3()
    private var lastQuaternion: Quaternion = Quaternion()
    private var lastTargetPosition: Vector3 = Vector3()

    private var quat: Quaternion = Quaternion()
    private var quatInverse: Quaternion = Quaternion()

    private var spherical: Spherical = Spherical()
    private var sphericalDelta: Spherical = Spherical()

    private var scale: CGFloat = 1
    var panOffset: Vector3 = Vector3()

    private var rotateStart: Vector2 = Vector2()
    private var rotateEnd: Vector2 = Vector2()
    private var rotateDelta: Vector2 = Vector2()

    private var panStart: Vector2 = Vector2()
    private var panEnd: Vector2 = Vector2()
    private var panDelta: Vector2 = Vector2()

    private var dollyStart: Vector2 = Vector2()
    private var dollyEnd: Vector2 = Vector2()
    private var dollyDelta: Vector2 = Vector2()

    private var dollyDirection: Vector3 = Vector3()
    private var mouse: Vector2 = Vector2()
    private var performCursorZoom: Bool = false

    private var pointers: [Int] = []
    private var pointerPositions: [Int: Vector2] = [:]

    private var controlActive: Bool = false

    private var vector: Vector3 = Vector3()
    private var ray: Ray = Ray()
    private var plane: Plane = Plane()

    /// Creates an orbit controls instance.
    ///
    /// The optional host supplies viewport bounds, pointer capture, cursor
    /// updates, and key listener storage. Events are delivered through the
    /// explicit handler methods.
    public init(_ object: Object3D, _ host: (any ControlsHost)? = nil) {
        super.init(object, host)
        state = ControlState.none.rawValue
        keys = [
            "LEFT": "ArrowLeft",
            "UP": "ArrowUp",
            "RIGHT": "ArrowRight",
            "BOTTOM": "ArrowDown",
        ]
        mouseButtons = Controls.MouseButtons(
            LEFT: ControlsMouseAction.rotate.rawValue,
            MIDDLE: ControlsMouseAction.dolly.rawValue,
            RIGHT: ControlsMouseAction.pan.rawValue,
        )
        touches = Controls.TouchButtons(
            ONE: ControlsTouchAction.rotate.rawValue,
            TWO: ControlsTouchAction.dollyPan.rawValue,
        )
        target0 = target.clone()
        position0 = object.position.clone()
        zoom0 = cameraZoom
        var quat = Quaternion()
        quat.setFromUnitVectors(object.up, Vector3(0, 1, 0))
        self.quat = quat
        var inverse = quat.clone()
        inverse.invert()
        quatInverse = inverse
        if let host {
            connect(host)
        }
        update()
    }

    open override func connect(_ element: AnyObject) {
        super.connect(element)
        if cursorStyle == "grab" {
            controlsHost?.setCursor("grab")
        }
    }

    open override func disconnect() {
        state = ControlState.none.rawValue
        stopListenToKeyEvents()
        controlActive = false
        pointers.removeAll()
        pointerPositions.removeAll()
        controlsHost?.setCursor("auto")
    }

    open override func dispose() {
        disconnect()
    }

    /// Returns the current vertical rotation in radians.
    public func getPolarAngle() -> CGFloat {
        spherical.phi
    }

    /// Returns the current horizontal rotation in radians.
    public func getAzimuthalAngle() -> CGFloat {
        spherical.theta
    }

    /// Returns the distance from the camera to the target.
    public func getDistance() -> CGFloat {
        object.position.distanceTo(target)
    }

    /// Adds key handling for the given host element.
    public func listenToKeyEvents(_ domElement: AnyObject) {
        domElementKeyEvents = domElement
    }

    /// Removes key handling previously enabled with `listenToKeyEvents(_:)`.
    public func stopListenToKeyEvents() {
        domElementKeyEvents = nil
    }

    /// Saves the current state of the controls for `reset()`.
    public func saveState() {
        target0.copy(target)
        position0.copy(object.position)
        zoom0 = cameraZoom
    }

    /// Resets the controls to the state saved by `saveState()` or the initial state.
    public func reset() {
        target.copy(target0)
        object.position.copy(position0)
        setCameraZoom(zoom0)
        updateCameraProjectionMatrix()
        dispatchChange()
        update()
        state = ControlState.none.rawValue
    }

    /// Programmatically pans the camera by pixel deltas.
    public func pan(_ deltaX: CGFloat, _ deltaY: CGFloat) {
        panBy(deltaX, deltaY)
        update()
    }

    /// Programmatically dollies in by the given scale factor.
    public func dollyIn(_ dollyScale: CGFloat) {
        dollyInBy(dollyScale)
        update()
    }

    /// Programmatically dollies out by the given scale factor.
    public func dollyOut(_ dollyScale: CGFloat) {
        dollyOutBy(dollyScale)
        update()
    }

    /// Programmatically rotates the camera left around the vertical axis.
    public func rotateLeft(_ angle: CGFloat) {
        rotateLeftBy(angle)
        update()
    }

    /// Programmatically rotates the camera up around the horizontal axis.
    public func rotateUp(_ angle: CGFloat) {
        rotateUpBy(angle)
        update()
    }

    /// Updates the controls for a simulation step.
    ///
    /// Passing `0` (including the no-argument call) uses the per-frame
    /// auto-rotation increment; pass `deltaTime` explicitly for frame-rate
    /// independent auto-rotation.
    open override func update(_ delta: CGFloat = 0) {
        _ = updateInternal(delta == 0 ? nil : delta)
    }

    /// Updates the controls with an explicit delta time in seconds.
    @discardableResult
    public func update(deltaTime: CGFloat?) -> Bool {
        updateInternal(deltaTime)
    }

    // MARK: - Public event handler adaptation

    /// Handles a pointer-down event.
    public func handlePointerDown(_ event: ControlsPointerEvent) {
        guard enabled else { return }
        if pointers.isEmpty {
            controlsHost?.setPointerCapture(event.pointerId)
        }
        if isTrackingPointer(event) { return }
        addPointer(event)
        if event.pointerType == .touch {
            onTouchStart(event)
        } else {
            onMouseDown(event)
        }
        if cursorStyle == "grab" {
            controlsHost?.setCursor("grabbing")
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

    /// Handles a pointer-up or pointer-cancel event.
    public func handlePointerUp(_ event: ControlsPointerEvent) {
        removePointer(event)
        switch pointers.count {
        case 0:
            controlsHost?.releasePointerCapture(event.pointerId)
            dispatchEvent("end")
            state = ControlState.none.rawValue
            if cursorStyle == "grab" {
                controlsHost?.setCursor("grab")
            }
        case 1:
            let pointerId = pointers[0]
            let position = pointerPositions[pointerId] ?? Vector2()
            let placeholder = ControlsPointerEvent(
                pointerId: pointerId,
                pointerType: .touch,
                clientX: position.x,
                clientY: position.y,
                pageX: position.x,
                pageY: position.y,
            )
            onTouchStart(placeholder)
        default:
            break
        }
    }

    /// Handles a pointer-cancel event.
    public func handlePointerCancel(_ event: ControlsPointerEvent) {
        handlePointerUp(event)
    }

    /// Handles a wheel event.
    public func handleWheel(_ event: ControlsWheelEvent) {
        guard enabled, enableZoom, state == ControlState.none.rawValue else { return }
        dispatchEvent("start")
        handleMouseWheel(customWheelEvent(event))
        dispatchEvent("end")
    }

    /// Handles a key-down event.
    ///
    /// Key panning is active after `listenToKeyEvents(_:)` has been called and
    /// is stopped by `stopListenToKeyEvents()`.
    public func handleKeyDown(_ event: ControlsKeyEvent) {
        if event.key == "Control" {
            controlActive = true
        }
        guard enabled, domElementKeyEvents != nil else { return }
        handleKeyDownEvent(event)
    }

    /// Handles a key-up event.
    public func handleKeyUp(_ event: ControlsKeyEvent) {
        if event.key == "Control" {
            controlActive = false
        }
    }

    /// Handles a context-menu event.
    public func handleContextMenu() {}

    // MARK: - Update

    @discardableResult
    private func updateInternal(_ deltaTime: CGFloat?) -> Bool {
        vector.copy(object.position)
        vector.sub(target)
        vector.applyQuaternion(quat)
        spherical.setFromVector3(vector)

        if autoRotate && state == ControlState.none.rawValue {
            rotateLeftBy(autoRotationAngle(deltaTime))
        }

        if enableDamping {
            spherical.theta += sphericalDelta.theta * dampingFactor
            spherical.phi += sphericalDelta.phi * dampingFactor
        } else {
            spherical.theta += sphericalDelta.theta
            spherical.phi += sphericalDelta.phi
        }

        var minAzimuth = minAzimuthAngle
        var maxAzimuth = maxAzimuthAngle

        if minAzimuth.isFinite && maxAzimuth.isFinite {
            if minAzimuth < -CGFloat.pi {
                minAzimuth += twoPI
            } else if minAzimuth > CGFloat.pi {
                minAzimuth -= twoPI
            }
            if maxAzimuth < -CGFloat.pi {
                maxAzimuth += twoPI
            } else if maxAzimuth > CGFloat.pi {
                maxAzimuth -= twoPI
            }
            if minAzimuth <= maxAzimuth {
                spherical.theta = Swift.max(minAzimuth, Swift.min(maxAzimuth, spherical.theta))
            } else {
                spherical.theta =
                    spherical.theta > (minAzimuth + maxAzimuth) / 2
                    ? Swift.max(minAzimuth, spherical.theta)
                    : Swift.min(maxAzimuth, spherical.theta)
            }
        }

        spherical.phi = Swift.max(minPolarAngle, Swift.min(maxPolarAngle, spherical.phi))
        spherical.makeSafe()

        if enableDamping {
            target.addScaledVector(panOffset, dampingFactor)
        } else {
            target.add(panOffset)
        }

        target.sub(cursor)
        target.clampLength(minTargetRadius, maxTargetRadius)
        target.add(cursor)

        var zoomChanged = false
        if (zoomToCursor && performCursorZoom) || isOrthographicCamera {
            spherical.radius = clampedDistance(spherical.radius)
        } else {
            let prevRadius = spherical.radius
            spherical.radius = clampedDistance(spherical.radius * scale)
            zoomChanged = prevRadius != spherical.radius
        }

        vector.setFromSpherical(spherical)
        vector.applyQuaternion(quatInverse)
        var newPosition = target
        newPosition.add(vector)
        object.position = newPosition
        object.lookAt(target)

        if enableDamping {
            sphericalDelta.theta *= (1 - dampingFactor)
            sphericalDelta.phi *= (1 - dampingFactor)
            panOffset.multiplyScalar(1 - dampingFactor)
        } else {
            sphericalDelta.set(0, 0, 0)
            panOffset.set(0, 0, 0)
        }

        if zoomToCursor && performCursorZoom {
            var newRadius: CGFloat?
            if let perspective = perspectiveCamera {
                let prevRadius = vector.length()
                let clamped = clampedDistance(prevRadius * scale)
                newRadius = clamped
                let radiusDelta = prevRadius - clamped
                object.position.addScaledVector(dollyDirection, radiusDelta)
                object.updateMatrixWorld()
                zoomChanged = radiusDelta != 0
                _ = perspective
            } else if let orthographic = orthographicCamera {
                var mouseBefore = Vector3(mouse.x, mouse.y, 0)
                mouseBefore.unproject(orthographic)
                let prevZoom = orthographic.zoom
                orthographic.zoom = Swift.max(
                    minZoom,
                    Swift.min(maxZoom, orthographic.zoom / scale),
                )
                orthographic.updateProjectionMatrix()
                zoomChanged = prevZoom != orthographic.zoom
                var mouseAfter = Vector3(mouse.x, mouse.y, 0)
                mouseAfter.unproject(orthographic)
                object.position.sub(mouseAfter)
                object.position.add(mouseBefore)
                object.updateMatrixWorld()
                newRadius = vector.length()
            } else {
                zoomToCursor = false
            }

            if let newRadius {
                if screenSpacePanning {
                    target.set(0, 0, -1)
                    target.transformDirection(object.matrix)
                    target.multiplyScalar(newRadius)
                    target.add(object.position)
                } else {
                    ray.origin.copy(object.position)
                    ray.direction.set(0, 0, -1)
                    ray.direction.transformDirection(object.matrix)
                    if abs(object.up.dot(ray.direction)) < tiltLimit {
                        object.lookAt(target)
                    } else {
                        plane.setFromNormalAndCoplanarPoint(object.up, target)
                        var hit = Vector3()
                        if ray.intersectPlane(plane, &hit) != nil {
                            target.copy(hit)
                        }
                    }
                }
            }
        } else if let orthographic = orthographicCamera {
            let prevZoom = orthographic.zoom
            orthographic.zoom = Swift.max(minZoom, Swift.min(maxZoom, orthographic.zoom / scale))
            if prevZoom != orthographic.zoom {
                orthographic.updateProjectionMatrix()
                zoomChanged = true
            }
        }

        scale = 1
        performCursorZoom = false

        if zoomChanged || lastPosition.distanceToSquared(object.position) > eps
            || 8 * (1 - lastQuaternion.dot(object.quaternion)) > eps
            || lastTargetPosition.distanceToSquared(target) > eps
        {
            dispatchChange()
            lastPosition.copy(object.position)
            lastQuaternion.copy(object.quaternion)
            lastTargetPosition.copy(target)
            return true
        }
        return false
    }

    private func dispatchChange() {
        dispatchEvent("change")
        dispatchEvent("objectChange")
    }

    private func autoRotationAngle(_ deltaTime: CGFloat?) -> CGFloat {
        if let deltaTime {
            return (twoPI / 60 * autoRotateSpeed) * deltaTime
        }
        return twoPI / 60 / 60 * autoRotateSpeed
    }

    private func zoomScale(_ delta: CGFloat) -> CGFloat {
        let normalizedDelta = abs(delta * 0.01)
        return pow(0.95, zoomSpeed * normalizedDelta)
    }

    private func rotateLeftBy(_ angle: CGFloat) {
        sphericalDelta.theta -= angle
    }

    private func rotateUpBy(_ angle: CGFloat) {
        sphericalDelta.phi -= angle
    }

    private func panLeft(_ distance: CGFloat, _ objectMatrix: Matrix4) {
        vector.setFromMatrixColumn(objectMatrix, 0)
        vector.multiplyScalar(-distance)
        panOffset.add(vector)
    }

    private func panUp(_ distance: CGFloat, _ objectMatrix: Matrix4) {
        if screenSpacePanning {
            vector.setFromMatrixColumn(objectMatrix, 1)
        } else {
            vector.setFromMatrixColumn(objectMatrix, 0)
            vector.crossVectors(object.up, vector)
        }
        vector.multiplyScalar(distance)
        panOffset.add(vector)
    }

    func panBy(_ deltaX: CGFloat, _ deltaY: CGFloat) {
        if let perspective = perspectiveCamera {
            vector.copy(object.position)
            vector.sub(target)
            var targetDistance = vector.length()
            targetDistance *= tan((perspective.fov / 2) * .pi / 180.0)
            panLeft(2 * deltaX * targetDistance / controlsClientHeight, object.matrix)
            panUp(2 * deltaY * targetDistance / controlsClientHeight, object.matrix)
        } else if let orthographic = orthographicCamera {
            panLeft(
                deltaX * (orthographic.right - orthographic.left) / orthographic.zoom / controlsClientWidth,
                object.matrix,
            )
            panUp(
                deltaY * (orthographic.top - orthographic.bottom) / orthographic.zoom / controlsClientHeight,
                object.matrix,
            )
        } else {
            enablePan = false
        }
    }

    private func dollyOutBy(_ dollyScale: CGFloat) {
        if isPerspectiveCamera || isOrthographicCamera {
            scale /= dollyScale
        } else {
            enableZoom = false
        }
    }

    private func dollyInBy(_ dollyScale: CGFloat) {
        if isPerspectiveCamera || isOrthographicCamera {
            scale *= dollyScale
        } else {
            enableZoom = false
        }
    }

    private func updateZoomParameters(_ x: CGFloat, _ y: CGFloat) {
        guard zoomToCursor else { return }
        performCursorZoom = true
        let rect = controlsBounds
        let dx = x - CGFloat(rect.left)
        let dy = y - CGFloat(rect.top)
        let w = CGFloat(rect.width)
        let h = CGFloat(rect.height)
        mouse.x = (dx / w) * 2 - 1
        mouse.y = -(dy / h) * 2 + 1
        if let camera = object as? Camera {
            dollyDirection.set(mouse.x, mouse.y, 1)
            dollyDirection.unproject(camera)
            dollyDirection.sub(object.position)
            dollyDirection.normalize()
        }
    }

    private func clampedDistance(_ distance: CGFloat) -> CGFloat {
        Swift.max(minDistance, Swift.min(maxDistance, distance))
    }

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

    // MARK: - Mouse handlers

    private func handleMouseDownRotate(_ event: ControlsPointerEvent) {
        rotateStart.set(event.clientX, event.clientY)
    }

    private func handleMouseDownDolly(_ event: ControlsPointerEvent) {
        updateZoomParameters(event.clientX, event.clientY)
        dollyStart.set(event.clientX, event.clientY)
    }

    func handleMouseDownPan(_ event: ControlsPointerEvent) {
        panStart.set(event.clientX, event.clientY)
    }

    private func handleMouseMoveRotate(_ event: ControlsPointerEvent) {
        rotateEnd.set(event.clientX, event.clientY)
        rotateDelta.subVectors(rotateEnd, rotateStart)
        rotateDelta.multiplyScalar(rotateSpeed)
        rotateLeftBy(twoPI * rotateDelta.x / controlsClientHeight)
        rotateUpBy(twoPI * rotateDelta.y / controlsClientHeight)
        rotateStart.copy(rotateEnd)
        update()
    }

    private func handleMouseMoveDolly(_ event: ControlsPointerEvent) {
        dollyEnd.set(event.clientX, event.clientY)
        dollyDelta.subVectors(dollyEnd, dollyStart)
        if dollyDelta.y > 0 {
            dollyOutBy(zoomScale(dollyDelta.y))
        } else if dollyDelta.y < 0 {
            dollyInBy(zoomScale(dollyDelta.y))
        }
        dollyStart.copy(dollyEnd)
        if zoomToCursor {
            performCursorZoom = true
            if let camera = object as? Camera {
                dollyDirection.set(mouse.x, mouse.y, 1)
                dollyDirection.unproject(camera)
                dollyDirection.sub(object.position)
                dollyDirection.normalize()
            }
        }
        update()
    }

    func handleMouseMovePan(_ event: ControlsPointerEvent) {
        panEnd.set(event.clientX, event.clientY)
        panDelta.subVectors(panEnd, panStart)
        panDelta.multiplyScalar(panSpeed)
        panBy(panDelta.x, panDelta.y)
        panStart.copy(panEnd)
        update()
    }

    private func handleMouseWheel(_ event: ControlsWheelEvent) {
        updateZoomParameters(event.clientX, event.clientY)
        if event.deltaY < 0 {
            dollyInBy(zoomScale(event.deltaY))
        } else if event.deltaY > 0 {
            dollyOutBy(zoomScale(event.deltaY))
        }
        update()
    }

    private func handleKeyDownEvent(_ event: ControlsKeyEvent) {
        let leftKey = keys["LEFT"] as? String ?? "ArrowLeft"
        let upKey = keys["UP"] as? String ?? "ArrowUp"
        let rightKey = keys["RIGHT"] as? String ?? "ArrowRight"
        let bottomKey = keys["BOTTOM"] as? String ?? "ArrowDown"
        let modifier = event.ctrlKey || event.metaKey || event.shiftKey
        var needsUpdate = false

        if event.code == upKey {
            if modifier {
                if enableRotate {
                    rotateUpBy(twoPI * keyRotateSpeed / controlsClientHeight)
                }
            } else if enablePan {
                panBy(0, keyPanSpeed)
            }
            needsUpdate = true
        } else if event.code == bottomKey {
            if modifier {
                if enableRotate {
                    rotateUpBy(-twoPI * keyRotateSpeed / controlsClientHeight)
                }
            } else if enablePan {
                panBy(0, -keyPanSpeed)
            }
            needsUpdate = true
        } else if event.code == leftKey {
            if modifier {
                if enableRotate {
                    rotateLeftBy(twoPI * keyRotateSpeed / controlsClientHeight)
                }
            } else if enablePan {
                panBy(keyPanSpeed, 0)
            }
            needsUpdate = true
        } else if event.code == rightKey {
            if modifier {
                if enableRotate {
                    rotateLeftBy(-twoPI * keyRotateSpeed / controlsClientHeight)
                }
            } else if enablePan {
                panBy(-keyPanSpeed, 0)
            }
            needsUpdate = true
        }

        if needsUpdate {
            update()
        }
    }

    // MARK: - Touch handlers

    private func handleTouchStartRotate(_ event: ControlsPointerEvent) {
        if pointers.count == 1 {
            rotateStart.set(event.pageX, event.pageY)
        } else {
            let position = secondPointerPosition(event)
            let x = 0.5 * (event.pageX + position.x)
            let y = 0.5 * (event.pageY + position.y)
            rotateStart.set(x, y)
        }
    }

    private func handleTouchStartPan(_ event: ControlsPointerEvent) {
        if pointers.count == 1 {
            panStart.set(event.pageX, event.pageY)
        } else {
            let position = secondPointerPosition(event)
            let x = 0.5 * (event.pageX + position.x)
            let y = 0.5 * (event.pageY + position.y)
            panStart.set(x, y)
        }
    }

    private func handleTouchStartDolly(_ event: ControlsPointerEvent) {
        let position = secondPointerPosition(event)
        let dx = event.pageX - position.x
        let dy = event.pageY - position.y
        let distance = (dx * dx + dy * dy).squareRoot()
        dollyStart.set(0, distance)
    }

    private func handleTouchStartDollyPan(_ event: ControlsPointerEvent) {
        if enableZoom { handleTouchStartDolly(event) }
        if enablePan { handleTouchStartPan(event) }
    }

    private func handleTouchStartDollyRotate(_ event: ControlsPointerEvent) {
        if enableZoom { handleTouchStartDolly(event) }
        if enableRotate { handleTouchStartRotate(event) }
    }

    private func handleTouchMoveRotate(_ event: ControlsPointerEvent) {
        if pointers.count == 1 {
            rotateEnd.set(event.pageX, event.pageY)
        } else {
            let position = secondPointerPosition(event)
            let x = 0.5 * (event.pageX + position.x)
            let y = 0.5 * (event.pageY + position.y)
            rotateEnd.set(x, y)
        }
        rotateDelta.subVectors(rotateEnd, rotateStart)
        rotateDelta.multiplyScalar(rotateSpeed)
        rotateLeftBy(twoPI * rotateDelta.x / controlsClientHeight)
        rotateUpBy(twoPI * rotateDelta.y / controlsClientHeight)
        rotateStart.copy(rotateEnd)
    }

    private func handleTouchMovePan(_ event: ControlsPointerEvent) {
        if pointers.count == 1 {
            panEnd.set(event.pageX, event.pageY)
        } else {
            let position = secondPointerPosition(event)
            let x = 0.5 * (event.pageX + position.x)
            let y = 0.5 * (event.pageY + position.y)
            panEnd.set(x, y)
        }
        panDelta.subVectors(panEnd, panStart)
        panDelta.multiplyScalar(panSpeed)
        panBy(panDelta.x, panDelta.y)
        panStart.copy(panEnd)
    }

    private func handleTouchMoveDolly(_ event: ControlsPointerEvent) {
        let position = secondPointerPosition(event)
        let dx = event.pageX - position.x
        let dy = event.pageY - position.y
        let distance = (dx * dx + dy * dy).squareRoot()
        dollyEnd.set(0, distance)
        dollyDelta.y = pow(dollyEnd.y / dollyStart.y, zoomSpeed)
        dollyOutBy(dollyDelta.y)
        dollyStart.copy(dollyEnd)
        let centerX = (event.pageX + position.x) * 0.5
        let centerY = (event.pageY + position.y) * 0.5
        updateZoomParameters(centerX, centerY)
    }

    private func handleTouchMoveDollyPan(_ event: ControlsPointerEvent) {
        if enableZoom { handleTouchMoveDolly(event) }
        if enablePan { handleTouchMovePan(event) }
    }

    private func handleTouchMoveDollyRotate(_ event: ControlsPointerEvent) {
        if enableZoom { handleTouchMoveDolly(event) }
        if enableRotate { handleTouchMoveRotate(event) }
    }

    // MARK: - Pointer tracking

    private func addPointer(_ event: ControlsPointerEvent) {
        pointers.append(event.pointerId)
    }

    private func removePointer(_ event: ControlsPointerEvent) {
        pointerPositions.removeValue(forKey: event.pointerId)
        if let index = pointers.firstIndex(of: event.pointerId) {
            pointers.remove(at: index)
        }
    }

    private func isTrackingPointer(_ event: ControlsPointerEvent) -> Bool {
        pointers.contains(event.pointerId)
    }

    private func trackPointer(_ event: ControlsPointerEvent) {
        var position = pointerPositions[event.pointerId] ?? Vector2()
        position.set(event.pageX, event.pageY)
        pointerPositions[event.pointerId] = position
    }

    private func secondPointerPosition(_ event: ControlsPointerEvent) -> Vector2 {
        guard pointers.count >= 2 else { return Vector2() }
        let pointerId = event.pointerId == pointers[0] ? pointers[1] : pointers[0]
        return pointerPositions[pointerId] ?? Vector2()
    }

    private func customWheelEvent(_ event: ControlsWheelEvent) -> ControlsWheelEvent {
        var result = ControlsWheelEvent(
            clientX: event.clientX,
            clientY: event.clientY,
            deltaX: event.deltaX,
            deltaY: event.deltaY,
            deltaMode: event.deltaMode,
            ctrlKey: event.ctrlKey,
            metaKey: event.metaKey,
            shiftKey: event.shiftKey,
            altKey: event.altKey,
        )
        switch event.deltaMode {
        case .line:
            result.deltaY *= 16
        case .page:
            result.deltaY *= 100
        case .pixel:
            break
        }
        if event.ctrlKey && !controlActive {
            result.deltaY *= 10
        }
        return result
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
            if !enableZoom { return }
            handleMouseDownDolly(event)
            state = ControlState.dolly.rawValue
        case ControlsMouseAction.rotate.rawValue:
            if event.ctrlKey || event.metaKey || event.shiftKey {
                if !enablePan { return }
                handleMouseDownPan(event)
                state = ControlState.pan.rawValue
            } else {
                if !enableRotate { return }
                handleMouseDownRotate(event)
                state = ControlState.rotate.rawValue
            }
        case ControlsMouseAction.pan.rawValue:
            if event.ctrlKey || event.metaKey || event.shiftKey {
                if !enableRotate { return }
                handleMouseDownRotate(event)
                state = ControlState.rotate.rawValue
            } else {
                if !enablePan { return }
                handleMouseDownPan(event)
                state = ControlState.pan.rawValue
            }
        default:
            state = ControlState.none.rawValue
        }

        if state != ControlState.none.rawValue {
            dispatchEvent("start")
        }
    }

    private func onMouseMove(_ event: ControlsPointerEvent) {
        switch state {
        case ControlState.rotate.rawValue:
            if !enableRotate { return }
            handleMouseMoveRotate(event)
        case ControlState.dolly.rawValue:
            if !enableZoom { return }
            handleMouseMoveDolly(event)
        case ControlState.pan.rawValue:
            if !enablePan { return }
            handleMouseMovePan(event)
        default:
            break
        }
    }

    private func onTouchStart(_ event: ControlsPointerEvent) {
        trackPointer(event)
        switch pointers.count {
        case 1:
            switch touches.ONE ?? -1 {
            case ControlsTouchAction.rotate.rawValue:
                if !enableRotate {
                    state = ControlState.none.rawValue
                    break
                }
                handleTouchStartRotate(event)
                state = ControlState.touchRotate.rawValue
            case ControlsTouchAction.pan.rawValue:
                if !enablePan {
                    state = ControlState.none.rawValue
                    break
                }
                handleTouchStartPan(event)
                state = ControlState.touchPan.rawValue
            default:
                state = ControlState.none.rawValue
            }
        case 2:
            switch touches.TWO ?? -1 {
            case ControlsTouchAction.dollyPan.rawValue:
                if !enableZoom && !enablePan { return }
                handleTouchStartDollyPan(event)
                state = ControlState.touchDollyPan.rawValue
            case ControlsTouchAction.dollyRotate.rawValue:
                if !enableZoom && !enableRotate { return }
                handleTouchStartDollyRotate(event)
                state = ControlState.touchDollyRotate.rawValue
            default:
                state = ControlState.none.rawValue
            }
        default:
            state = ControlState.none.rawValue
        }

        if state != ControlState.none.rawValue {
            dispatchEvent("start")
        }
    }

    private func onTouchMove(_ event: ControlsPointerEvent) {
        trackPointer(event)
        switch state {
        case ControlState.touchRotate.rawValue:
            if !enableRotate { return }
            handleTouchMoveRotate(event)
            update()
        case ControlState.touchPan.rawValue:
            if !enablePan { return }
            handleTouchMovePan(event)
            update()
        case ControlState.touchDollyPan.rawValue:
            if !enableZoom && !enablePan { return }
            handleTouchMoveDollyPan(event)
            update()
        case ControlState.touchDollyRotate.rawValue:
            if !enableZoom && !enableRotate { return }
            handleTouchMoveDollyRotate(event)
            update()
        default:
            state = ControlState.none.rawValue
        }
    }
}
