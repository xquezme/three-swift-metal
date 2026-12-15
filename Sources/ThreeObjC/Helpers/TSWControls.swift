import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWControlsHost)
@MainActor
public final class TSWControlsHost: NSObject, ControlsHost {
    @objc public var width: CGFloat
    @objc public var height: CGFloat
    @objc public var cursor: String = "auto"
    @objc public var pointerLocked: Bool = false
    public var pendingPointerCaptures = Set<Int>()

    @objc public init(width: CGFloat, height: CGFloat) {
        self.width = width
        self.height = height
        super.init()
    }

    public var bounds: ControlsRect {
        ControlsRect(left: 0, top: 0, width: CGFloat(width), height: CGFloat(height))
    }
    public func setCursor(_ cursor: String) { self.cursor = cursor }
    public func setPointerCapture(_ pointerId: Int) { pendingPointerCaptures.insert(pointerId) }
    public func releasePointerCapture(_ pointerId: Int) { pendingPointerCaptures.remove(pointerId) }
    public var isPointerLocked: Bool { pointerLocked }
    public func requestPointerLock(unadjustedMovement: Bool) { pointerLocked = true }
    public func exitPointerLock() { pointerLocked = false }
}

@objc(TSWOrbitControls)
@MainActor
public class TSWOrbitControls: NSObject {
    let orbit: OrbitControls
    public init(controls: OrbitControls) {
        self.orbit = controls
        super.init()
    }
    @objc(initWithObject:host:)
    public convenience init(object: TSWObject3D, host: TSWControlsHost?) {
        self.init(controls: OrbitControls(object.object, host))
    }
    @objc public var target: TSWVector3 {
        get { TSWVector3(value: orbit.target) }
        set { orbit.target.copy(newValue.value) }
    }
    @objc public var minDistance: CGFloat {
        get { orbit.minDistance }
        set { orbit.minDistance = newValue }
    }
    @objc public var maxDistance: CGFloat {
        get { orbit.maxDistance }
        set { orbit.maxDistance = newValue }
    }
    @objc public var enableDamping: Bool {
        get { orbit.enableDamping }
        set { orbit.enableDamping = newValue }
    }
    @objc public var dampingFactor: CGFloat {
        get { orbit.dampingFactor }
        set { orbit.dampingFactor = newValue }
    }
    @objc public var enableZoom: Bool {
        get { orbit.enableZoom }
        set { orbit.enableZoom = newValue }
    }
    @objc public var enableRotate: Bool {
        get { orbit.enableRotate }
        set { orbit.enableRotate = newValue }
    }
    @objc public var enablePan: Bool {
        get { orbit.enablePan }
        set { orbit.enablePan = newValue }
    }
    @objc public var autoRotate: Bool {
        get { orbit.autoRotate }
        set { orbit.autoRotate = newValue }
    }
    @objc public var autoRotateSpeed: CGFloat {
        get { orbit.autoRotateSpeed }
        set { orbit.autoRotateSpeed = newValue }
    }
    @objc public var minPolarAngle: CGFloat {
        get { orbit.minPolarAngle }
        set { orbit.minPolarAngle = newValue }
    }
    @objc public var maxPolarAngle: CGFloat {
        get { orbit.maxPolarAngle }
        set { orbit.maxPolarAngle = newValue }
    }
    @objc public var minAzimuthAngle: CGFloat {
        get { orbit.minAzimuthAngle }
        set { orbit.minAzimuthAngle = newValue }
    }
    @objc public var maxAzimuthAngle: CGFloat {
        get { orbit.maxAzimuthAngle }
        set { orbit.maxAzimuthAngle = newValue }
    }
    @objc public var zoomToCursor: Bool {
        get { orbit.zoomToCursor }
        set { orbit.zoomToCursor = newValue }
    }
    @objc public func update() -> Bool { orbit.update(deltaTime: nil) }
    @objc(updateDeltaTime:) public func update(deltaTime: CGFloat) -> Bool { orbit.update(deltaTime: deltaTime) }
    @objc public func reset() { orbit.reset() }
    @objc public func saveState() { orbit.saveState() }
    @objc public func getPolarAngle() -> CGFloat { orbit.getPolarAngle() }
    @objc public func getAzimuthalAngle() -> CGFloat { orbit.getAzimuthalAngle() }
    @objc public func getDistance() -> CGFloat { orbit.getDistance() }
    @objc(panDeltaX:deltaY:) public func pan(_ dx: CGFloat, _ dy: CGFloat) { orbit.pan(dx, dy) }
    @objc(pointerDownX:y:button:) public func pointerDown(x: CGFloat, y: CGFloat, button: Int) {
        orbit.handlePointerDown(ControlsPointerEvent(clientX: x, clientY: y, button: button, buttons: 1))
    }
    @objc(pointerMoveX:y:) public func pointerMove(x: CGFloat, y: CGFloat) {
        orbit.handlePointerMove(ControlsPointerEvent(clientX: x, clientY: y, buttons: 1))
    }
    @objc(pointerUpX:y:button:) public func pointerUp(x: CGFloat, y: CGFloat, button: Int) {
        orbit.handlePointerUp(ControlsPointerEvent(clientX: x, clientY: y, button: button))
    }
    @objc(wheelX:y:deltaY:) public func wheel(x: CGFloat, y: CGFloat, deltaY: CGFloat) {
        orbit.handleWheel(ControlsWheelEvent(clientX: x, clientY: y, deltaY: deltaY))
    }
    @objc(keyDownCode:) public func keyDown(code: String) {
        orbit.handleKeyDown(ControlsKeyEvent(key: code, code: code))
    }
    @objc(keyUpCode:) public func keyUp(code: String) {
        orbit.handleKeyUp(ControlsKeyEvent(key: code, code: code))
    }
}

@objc(TSWMapControls)
@MainActor
public final class TSWMapControls: TSWOrbitControls {
    @objc(initWithObject:host:)
    public init(object: TSWObject3D, host: TSWControlsHost?) {
        super.init(controls: MapControls(object.object, host))
    }
}

@objc(TSWObjectControls)
@MainActor
public class TSWObjectControls: NSObject {
    let controls: Controls
    init(controls: Controls) {
        self.controls = controls
        super.init()
    }
}

@objc(TSWArcballControls)
@MainActor
public final class TSWArcballControls: TSWObjectControls {
    private var arcball: ArcballControls { controls as! ArcballControls }
    @objc(initWithCamera:host:scene:)
    public init(camera: TSWPerspectiveCamera, host: TSWControlsHost?, scene: TSWScene?) {
        super.init(controls: ArcballControls(camera.camera, host, scene?.scene))
    }
    @objc public var enableAnimations: Bool {
        get { arcball.enableAnimations }
        set { arcball.enableAnimations = newValue }
    }
    @objc public var enableGrid: Bool {
        get { arcball.enableGrid }
        set { arcball.enableGrid = newValue }
    }
    @objc public var scaleFactor: CGFloat {
        get { arcball.scaleFactor }
        set { arcball.scaleFactor = newValue }
    }
    @objc public var target: TSWVector3 {
        get { TSWVector3(value: arcball.target) }
        set { arcball.target.copy(newValue.value) }
    }
    @objc public func update() { arcball.update() }
    @objc public func reset() { arcball.reset() }
    @objc public func dispose() { arcball.dispose() }
    @objc(pointerDownX:y:button:) public func pointerDown(x: CGFloat, y: CGFloat, button: Int) {
        arcball.handlePointerDown(ControlsPointerEvent(clientX: x, clientY: y, button: button, buttons: 1))
    }
    @objc(pointerMoveX:y:) public func pointerMove(x: CGFloat, y: CGFloat) {
        arcball.handlePointerMove(ControlsPointerEvent(clientX: x, clientY: y, buttons: 1))
    }
    @objc(pointerUpX:y:button:) public func pointerUp(x: CGFloat, y: CGFloat, button: Int) {
        arcball.handlePointerUp(ControlsPointerEvent(clientX: x, clientY: y, button: button))
    }
    @objc(wheelX:y:deltaY:) public func wheel(x: CGFloat, y: CGFloat, deltaY: CGFloat) {
        arcball.handleWheel(ControlsWheelEvent(clientX: x, clientY: y, deltaY: deltaY))
    }
}

@objc(TSWTransformControls)
@MainActor
public final class TSWTransformControls: NSObject {
    let controls: TransformControls
    @objc(initWithCamera:host:)
    public init(camera: TSWPerspectiveCamera, host: TSWControlsHost?) {
        controls = TransformControls(camera.camera, host)
        super.init()
    }
    @objc public var enabled: Bool {
        get { controls.enabled }
        set { controls.enabled = newValue }
    }
    @objc public var mode: String {
        get { controls.mode }
        set { controls.mode = newValue }
    }
    @objc public var space: String {
        get { controls.space }
        set { controls.space = newValue }
    }
    @objc public var size: CGFloat {
        get { controls.size }
        set { controls.size = newValue }
    }
    @objc public var translationSnap: CGFloat {
        get { controls.translationSnap ?? 0 }
        set { controls.translationSnap = newValue }
    }
    @objc public var rotationSnap: CGFloat {
        get { controls.rotationSnap ?? 0 }
        set { controls.rotationSnap = newValue }
    }
    @objc public var scaleSnap: CGFloat {
        get { controls.scaleSnap ?? 0 }
        set { controls.scaleSnap = newValue }
    }
    @objc public var dragging: Bool { controls.dragging }
    @objc(attach:) public func attach(_ object: TSWObject3D) { controls.attach(object.object) }
    @objc public func detach() { controls.detach() }
    @objc public func reset() { controls.reset() }
    @objc public func getHelper() -> TSWObject3D { TSWObject3D(object: controls.getHelper()) }
    @objc(pointerDownX:y:button:) public func pointerDown(x: CGFloat, y: CGFloat, button: Int) {
        controls.pointerDown(Vector2(x, y), button: button)
    }
    @objc(pointerMoveX:y:button:) public func pointerMove(x: CGFloat, y: CGFloat, button: Int) {
        controls.pointerMove(Vector2(x, y), button: button)
    }
    @objc(pointerUpButton:) public func pointerUp(button: Int) {
        controls.pointerUp(button: button)
    }
}

@objc(TSWPointerLockControls)
@MainActor
public final class TSWPointerLockControls: TSWObjectControls {
    private var pointerLock: PointerLockControls { controls as! PointerLockControls }
    @objc(initWithObject:host:)
    public init(object: TSWObject3D, host: TSWControlsHost?) {
        super.init(controls: PointerLockControls(object.object, host))
    }
    @objc public var isLocked: Bool { pointerLock.isLocked }
    @objc public var pointerSpeed: CGFloat {
        get { pointerLock.pointerSpeed }
        set { pointerLock.pointerSpeed = newValue }
    }
    @objc public var minPolarAngle: CGFloat {
        get { pointerLock.minPolarAngle }
        set { pointerLock.minPolarAngle = newValue }
    }
    @objc public var maxPolarAngle: CGFloat {
        get { pointerLock.maxPolarAngle }
        set { pointerLock.maxPolarAngle = newValue }
    }
    @objc public func lock() { pointerLock.lock() }
    @objc public func unlock() { pointerLock.unlock() }
    @objc public func getObject() -> TSWObject3D { TSWObject3D(object: pointerLock.object) }
    @objc public func moveForward(_ distance: CGFloat) { pointerLock.moveForward(distance) }
    @objc public func moveRight(_ distance: CGFloat) { pointerLock.moveRight(distance) }
}

@objc(TSWFlyControls)
@MainActor
public final class TSWFlyControls: TSWObjectControls {
    private var fly: FlyControls { controls as! FlyControls }
    @objc(initWithObject:host:)
    public init(object: TSWObject3D, host: TSWControlsHost?) {
        super.init(controls: FlyControls(object.object, host))
    }
    @objc public var movementSpeed: CGFloat {
        get { fly.movementSpeed }
        set { fly.movementSpeed = newValue }
    }
    @objc public var rollSpeed: CGFloat {
        get { fly.rollSpeed }
        set { fly.rollSpeed = newValue }
    }
    @objc public var dragToLook: Bool {
        get { fly.dragToLook }
        set { fly.dragToLook = newValue }
    }
    @objc public var autoForward: Bool {
        get { fly.autoForward }
        set { fly.autoForward = newValue }
    }
    @objc(updateDeltaTime:) public func update(_ delta: CGFloat) { fly.update(delta) }
    @objc(keyDownCode:) public func keyDown(code: String) {
        fly.handleKeyDown(ControlsKeyEvent(key: code, code: code))
    }
    @objc(keyUpCode:) public func keyUp(code: String) { fly.handleKeyUp(ControlsKeyEvent(key: code, code: code)) }
}

@objc(TSWFirstPersonControls)
@MainActor
public final class TSWFirstPersonControls: TSWObjectControls {
    private var firstPerson: FirstPersonControls { controls as! FirstPersonControls }
    @objc(initWithObject:host:)
    public init(object: TSWObject3D, host: TSWControlsHost?) {
        super.init(controls: FirstPersonControls(object.object, host))
    }
    @objc public var movementSpeed: CGFloat {
        get { firstPerson.movementSpeed }
        set { firstPerson.movementSpeed = newValue }
    }
    @objc public var lookSpeed: CGFloat {
        get { firstPerson.lookSpeed }
        set { firstPerson.lookSpeed = newValue }
    }
    @objc public var activeLook: Bool {
        get { firstPerson.activeLook }
        set { firstPerson.activeLook = newValue }
    }
    @objc public var constrainVertical: Bool {
        get { firstPerson.constrainVertical }
        set { firstPerson.constrainVertical = newValue }
    }
    @objc(updateDeltaTime:) public func update(_ delta: CGFloat) { firstPerson.update(delta) }
    @objc(keyDownCode:) public func keyDown(code: String) {
        firstPerson.handleKeyDown(ControlsKeyEvent(key: code, code: code))
    }
    @objc(keyUpCode:) public func keyUp(code: String) {
        firstPerson.handleKeyUp(ControlsKeyEvent(key: code, code: code))
    }
}

@objc(TSWTrackballControls)
@MainActor
public final class TSWTrackballControls: TSWObjectControls {
    private var trackball: TrackballControls { controls as! TrackballControls }
    @objc(initWithObject:host:)
    public init(object: TSWObject3D, host: TSWControlsHost?) {
        super.init(controls: TrackballControls(object.object, host))
    }
    @objc public var target: TSWVector3 {
        get { TSWVector3(value: trackball.target) }
        set { trackball.target.copy(newValue.value) }
    }
    @objc public var rotateSpeed: CGFloat {
        get { trackball.rotateSpeed }
        set { trackball.rotateSpeed = newValue }
    }
    @objc public var zoomSpeed: CGFloat {
        get { trackball.zoomSpeed }
        set { trackball.zoomSpeed = newValue }
    }
    @objc public var panSpeed: CGFloat {
        get { trackball.panSpeed }
        set { trackball.panSpeed = newValue }
    }
    @objc public var staticMoving: Bool {
        get { trackball.staticMoving }
        set { trackball.staticMoving = newValue }
    }
    @objc public var minDistance: CGFloat {
        get { trackball.minDistance }
        set { trackball.minDistance = newValue }
    }
    @objc public var maxDistance: CGFloat {
        get { trackball.maxDistance }
        set { trackball.maxDistance = newValue }
    }
    @objc public func update() { trackball.update() }
    @objc public func reset() { trackball.reset() }
    @objc(pointerDownX:y:button:) public func pointerDown(x: CGFloat, y: CGFloat, button: Int) {
        trackball.handlePointerDown(ControlsPointerEvent(clientX: x, clientY: y, button: button, buttons: 1))
    }
    @objc(pointerMoveX:y:) public func pointerMove(x: CGFloat, y: CGFloat) {
        trackball.handlePointerMove(ControlsPointerEvent(clientX: x, clientY: y, buttons: 1))
    }
    @objc(pointerUpX:y:button:) public func pointerUp(x: CGFloat, y: CGFloat, button: Int) {
        trackball.handlePointerUp(ControlsPointerEvent(clientX: x, clientY: y, button: button))
    }
    @objc(wheelX:y:deltaY:) public func wheel(x: CGFloat, y: CGFloat, deltaY: CGFloat) {
        trackball.handleWheel(ControlsWheelEvent(clientX: x, clientY: y, deltaY: deltaY))
    }
}

@objc(TSWDragControls)
@MainActor
public final class TSWDragControls: TSWObjectControls {
    private var drag: DragControls { controls as! DragControls }
    @objc(initWithObjects:camera:host:)
    public init(objects: [TSWObject3D], camera: TSWPerspectiveCamera, host: TSWControlsHost?) {
        super.init(controls: DragControls(objects.map(\.object), camera.camera, host))
    }
    @objc public var recursive: Bool {
        get { drag.recursive }
        set { drag.recursive = newValue }
    }
    @objc public var transformGroup: Bool {
        get { drag.transformGroup }
        set { drag.transformGroup = newValue }
    }
    @objc public var enabled: Bool {
        get { drag.enabled }
        set { drag.enabled = newValue }
    }
    @objc(pointerDownX:y:button:) public func pointerDown(x: CGFloat, y: CGFloat, button: Int) {
        drag.handlePointerDown(ControlsPointerEvent(clientX: x, clientY: y, button: button, buttons: 1))
    }
    @objc(pointerMoveX:y:) public func pointerMove(x: CGFloat, y: CGFloat) {
        drag.handlePointerMove(ControlsPointerEvent(clientX: x, clientY: y, buttons: 1))
    }
    @objc(pointerUpX:y:button:) public func pointerUp(x: CGFloat, y: CGFloat, button: Int) {
        drag.handlePointerUp(ControlsPointerEvent(clientX: x, clientY: y, button: button))
    }
}
