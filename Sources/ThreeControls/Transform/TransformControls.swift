import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

private let transformUnitX = Vector3(1, 0, 0)
private let transformUnitY = Vector3(0, 1, 0)
private let transformUnitZ = Vector3(0, 0, 1)

private func transformRound(_ value: CGFloat) -> CGFloat {
    floor(value + 0.5)
}

/// Controls for transforming objects in 3D space with an interactive gizmo.
///
/// Transform controls adapt the interaction model of DCC tools such as
/// Blender. Unlike the camera controls, `TransformControls` is not intended to
/// transform the scene's camera. The attached object is expected to be part of
/// the scene graph.
///
/// Add `getHelper()` to the scene to display the gizmo. The helper is a scene
/// object whose matrices are updated while dragging.
///
/// Dispatches `change`, `mouseDown`, `mouseUp`, `objectChange`, and
/// `dragging-changed` events through `EventDispatcher`.
///
/// ```js
/// const controls = new TransformControls( camera, renderer.domElement );
/// controls.addEventListener( 'change', function () {
/// 	renderer.render( scene, camera );
/// } );
/// scene.add( controls.getHelper() );
/// controls.attach( mesh );
/// ```
///
/// ```swift
/// let controls = TransformControls(camera, host)
/// controls.addEventListener("change") { _ in
///     renderer.render(scene, camera)
/// }
/// scene.add(controls.getHelper())
/// controls.attach(mesh)
/// ```
@MainActor
open class TransformControls: EventDispatcher {
    private static let sharedRaycaster = Raycaster()

    private var _camera: Camera
    private var _object: Object3D?
    private var _enabled: Bool = true
    private var _axis: String?
    private var _mode: String = "translate"
    private var _translationSnap: CGFloat?
    private var _rotationSnap: CGFloat?
    private var _scaleSnap: CGFloat?
    private var _space: String = "world"
    private var _size: CGFloat = 1
    private var _dragging: Bool = false
    private var _showX: Bool = true
    private var _showY: Bool = true
    private var _showZ: Bool = true
    private var _showXY: Bool = true
    private var _showYZ: Bool = true
    private var _showXZ: Bool = true
    private var _showXYZE: Bool = true
    private var _showE: Bool = true
    private var _minX: CGFloat = -.infinity
    private var _maxX: CGFloat = .infinity
    private var _minY: CGFloat = -.infinity
    private var _maxY: CGFloat = .infinity
    private var _minZ: CGFloat = -.infinity
    private var _maxZ: CGFloat = .infinity

    /// The camera of the rendered scene.
    public var camera: Camera {
        get { _camera }
        set {
            guard _camera !== newValue else { return }
            _camera = newValue
            dispatchPropertyChange("camera", newValue)
        }
    }

    /// The 3D object currently attached to the controls.
    public var object: Object3D? {
        get { _object }
        set {
            guard _object !== newValue else { return }
            _object = newValue
            dispatchPropertyChange("object", newValue as Any)
        }
    }

    /// Whether the controls respond to user input.
    public var enabled: Bool {
        get { _enabled }
        set {
            guard _enabled != newValue else { return }
            _enabled = newValue
            dispatchPropertyChange("enabled", newValue)
        }
    }

    /// The current transformation axis: `"X"`, `"Y"`, `"Z"`, `"XY"`, `"YZ"`,
    /// `"XZ"`, `"XYZ"`, `"E"`, or `"XYZE"`.
    public var axis: String? {
        get { _axis }
        set {
            guard _axis != newValue else { return }
            _axis = newValue
            dispatchPropertyChange("axis", newValue as Any)
        }
    }

    /// The current transformation mode: `"translate"`, `"rotate"`, or `"scale"`.
    public var mode: String {
        get { _mode }
        set {
            guard _mode != newValue else { return }
            _mode = newValue
            dispatchPropertyChange("mode", newValue)
        }
    }

    /// The translation step in world units, or `nil` for continuous translation.
    public var translationSnap: CGFloat? {
        get { _translationSnap }
        set {
            guard _translationSnap != newValue else { return }
            _translationSnap = newValue
            dispatchPropertyChange("translationSnap", newValue as Any)
        }
    }

    /// The rotation step in radians, or `nil` for continuous rotation.
    public var rotationSnap: CGFloat? {
        get { _rotationSnap }
        set {
            guard _rotationSnap != newValue else { return }
            _rotationSnap = newValue
            dispatchPropertyChange("rotationSnap", newValue as Any)
        }
    }

    /// The scale step, or `nil` for continuous scaling.
    public var scaleSnap: CGFloat? {
        get { _scaleSnap }
        set {
            guard _scaleSnap != newValue else { return }
            _scaleSnap = newValue
            dispatchPropertyChange("scaleSnap", newValue as Any)
        }
    }

    /// The coordinate space used for transformations: `"world"` or `"local"`.
    public var space: String {
        get { _space }
        set {
            guard _space != newValue else { return }
            _space = newValue
            dispatchPropertyChange("space", newValue)
        }
    }

    /// The size of the gizmo relative to its default size.
    public var size: CGFloat {
        get { _size }
        set {
            guard _size != newValue else { return }
            _size = newValue
            dispatchPropertyChange("size", newValue)
        }
    }

    /// The viewport rectangle in logical pixels with a lower-left origin, or
    /// `nil` when the full host bounds are used.
    public var viewport: Vector4?

    /// Whether a drag interaction is currently active.
    public var dragging: Bool { _dragging }

    /// Whether the X-axis helper is visible.
    public var showX: Bool {
        get { _showX }
        set {
            guard _showX != newValue else { return }
            _showX = newValue
            dispatchPropertyChange("showX", newValue)
        }
    }

    /// Whether the Y-axis helper is visible.
    public var showY: Bool {
        get { _showY }
        set {
            guard _showY != newValue else { return }
            _showY = newValue
            dispatchPropertyChange("showY", newValue)
        }
    }

    /// Whether the Z-axis helper is visible.
    public var showZ: Bool {
        get { _showZ }
        set {
            guard _showZ != newValue else { return }
            _showZ = newValue
            dispatchPropertyChange("showZ", newValue)
        }
    }

    /// Whether the XY-plane helper is visible.
    public var showXY: Bool {
        get { _showXY }
        set {
            guard _showXY != newValue else { return }
            _showXY = newValue
            dispatchPropertyChange("showXY", newValue)
        }
    }

    /// Whether the YZ-plane helper is visible.
    public var showYZ: Bool {
        get { _showYZ }
        set {
            guard _showYZ != newValue else { return }
            _showYZ = newValue
            dispatchPropertyChange("showYZ", newValue)
        }
    }

    /// Whether the XZ-plane helper is visible.
    public var showXZ: Bool {
        get { _showXZ }
        set {
            guard _showXZ != newValue else { return }
            _showXZ = newValue
            dispatchPropertyChange("showXZ", newValue)
        }
    }

    /// Whether the XYZE rotation helper is visible.
    public var showXYZE: Bool {
        get { _showXYZE }
        set {
            guard _showXYZE != newValue else { return }
            _showXYZE = newValue
            dispatchPropertyChange("showXYZE", newValue)
        }
    }

    /// Whether the E rotation helper is visible.
    public var showE: Bool {
        get { _showE }
        set {
            guard _showE != newValue else { return }
            _showE = newValue
            dispatchPropertyChange("showE", newValue)
        }
    }

    /// The minimum allowed X position during translation.
    public var minX: CGFloat {
        get { _minX }
        set {
            guard _minX != newValue else { return }
            _minX = newValue
            dispatchPropertyChange("minX", newValue)
        }
    }

    /// The maximum allowed X position during translation.
    public var maxX: CGFloat {
        get { _maxX }
        set {
            guard _maxX != newValue else { return }
            _maxX = newValue
            dispatchPropertyChange("maxX", newValue)
        }
    }

    /// The minimum allowed Y position during translation.
    public var minY: CGFloat {
        get { _minY }
        set {
            guard _minY != newValue else { return }
            _minY = newValue
            dispatchPropertyChange("minY", newValue)
        }
    }

    /// The maximum allowed Y position during translation.
    public var maxY: CGFloat {
        get { _maxY }
        set {
            guard _maxY != newValue else { return }
            _maxY = newValue
            dispatchPropertyChange("maxY", newValue)
        }
    }

    /// The minimum allowed Z position during translation.
    public var minZ: CGFloat {
        get { _minZ }
        set {
            guard _minZ != newValue else { return }
            _minZ = newValue
            dispatchPropertyChange("minZ", newValue)
        }
    }

    /// The maximum allowed Z position during translation.
    public var maxZ: CGFloat {
        get { _maxZ }
        set {
            guard _maxZ != newValue else { return }
            _maxZ = newValue
            dispatchPropertyChange("maxZ", newValue)
        }
    }

    /// The platform element used for event handling and pointer capture.
    public var domElement: AnyObject?

    var root: TransformControlsRoot!
    var gizmoControl: TransformControlsGizmo!
    var planeControl: TransformControlsPlane!

    var worldPosition = Vector3()
    var worldPositionStart = Vector3()
    var worldQuaternion = Quaternion()
    var worldQuaternionStart = Quaternion()
    var cameraPosition = Vector3()
    var cameraQuaternion = Quaternion()
    var pointStart = Vector3()
    var pointEnd = Vector3()
    var rotationAxis = Vector3()
    var rotationAngle: CGFloat = 0
    var eye = Vector3()

    var offset = Vector3()
    var startNorm = Vector3()
    var endNorm = Vector3()
    var cameraScale = Vector3(1, 1, 1)

    var parentPosition = Vector3()
    var parentQuaternion = Quaternion()
    var parentQuaternionInv = Quaternion()
    var parentScale = Vector3(1, 1, 1)

    var worldScaleStart = Vector3(1, 1, 1)
    var worldQuaternionInv = Quaternion()
    var worldScale = Vector3(1, 1, 1)

    var positionStart = Vector3()
    var quaternionStart = Quaternion()
    var scaleStart = Vector3(1, 1, 1)

    /// Creates a transform controls instance for the given camera.
    ///
    /// The optional host supplies viewport bounds, pointer capture, and
    /// pointer lock state. Input events are delivered through the explicit
    /// handler methods.
    public init(_ camera: Camera, _ host: (any ControlsHost)? = nil) {
        _camera = camera
        super.init()

        let root = TransformControlsRoot(controls: self)
        let gizmo = TransformControlsGizmo(controls: self)
        let plane = TransformControlsPlane(controls: self)
        root.add(gizmo)
        root.add(plane)
        self.root = root
        gizmoControl = gizmo
        planeControl = plane

        if let host {
            connect(host)
        }
    }

    /// Returns the visual representation of the controls. Add the helper to
    /// the scene to display and interact with the gizmo.
    public func getHelper() -> Object3D {
        root
    }

    /// Connects the controls to the given host element.
    open func connect(_ element: AnyObject) {
        if domElement != nil {
            disconnect()
        }
        domElement = element
    }

    /// Disconnects the controls from their host element.
    open func disconnect() {}

    /// Disconnects the controls and releases the helper's geometry and
    /// material resources.
    open func dispose() {
        disconnect()
        root.dispose()
    }

    /// Attaches the given object to the controls and shows the gizmo.
    @discardableResult
    public func attach(_ object: Object3D) -> Self {
        self.object = object
        root.visible = true
        return self
    }

    /// Removes the current object from the controls and hides the gizmo.
    @discardableResult
    public func detach() -> Self {
        object = nil
        axis = nil
        root.visible = false
        return self
    }

    /// Restores the attached object's transform to the state captured when the
    /// current drag began.
    public func reset() {
        guard enabled, dragging, let target = object else { return }
        target.position.copy(positionStart)
        target.quaternion.copy(quaternionStart)
        target.scale.copy(scaleStart)
        dispatchEvent("change")
        dispatchEvent("objectChange")
        pointStart.copy(pointEnd)
    }

    /// Returns the raycaster used for gizmo interaction.
    public func getRaycaster() -> Raycaster {
        Self.sharedRaycaster
    }

    /// Returns the current transformation mode.
    public func getMode() -> String {
        mode
    }

    /// Sets the transformation mode.
    public func setMode(_ mode: String) {
        self.mode = mode
    }

    /// Sets the translation snap step, or `nil` to disable snapping.
    public func setTranslationSnap(_ translationSnap: CGFloat?) {
        self.translationSnap = translationSnap
    }

    /// Sets the rotation snap step in radians, or `nil` to disable snapping.
    public func setRotationSnap(_ rotationSnap: CGFloat?) {
        self.rotationSnap = rotationSnap
    }

    /// Sets the scale snap step, or `nil` to disable snapping.
    public func setScaleSnap(_ scaleSnap: CGFloat?) {
        self.scaleSnap = scaleSnap
    }

    /// Sets the size of the gizmo.
    public func setSize(_ size: CGFloat) {
        self.size = size
    }

    /// Sets the coordinate space used for transformations.
    public func setSpace(_ space: String) {
        self.space = space
    }

    /// Sets the axis colors and the active highlight color of the gizmo.
    public func setColors(
        _ xAxis: any MaterialColorConvertible,
        _ yAxis: any MaterialColorConvertible,
        _ zAxis: any MaterialColorConvertible,
        _ active: any MaterialColorConvertible,
    ) {
        gizmoControl.setColors(
            xAxis: xAxis.materialColor,
            yAxis: yAxis.materialColor,
            zAxis: zAxis.materialColor,
            active: active.materialColor,
        )
    }

    // MARK: - Pointer event handlers

    /// Handles a pointer-down event.
    public func handlePointerDown(_ event: ControlsPointerEvent) {
        guard enabled else { return }
        let host = domElement as? any ControlsHost
        host?.setPointerCapture(event.pointerId)
        let pointer = normalizedPointer(event)
        pointerHover(pointer)
        pointerDown(pointer, button: event.button)
    }

    /// Handles a pointer-move event.
    public func handlePointerMove(_ event: ControlsPointerEvent) {
        guard enabled else { return }
        let pointer = normalizedPointer(event)
        if dragging {
            pointerMove(pointer, button: event.button)
        } else if event.pointerType != .touch {
            pointerHover(pointer)
        }
    }

    /// Handles a pointer-up event.
    public func handlePointerUp(_ event: ControlsPointerEvent) {
        guard enabled else { return }
        let host = domElement as? any ControlsHost
        host?.releasePointerCapture(event.pointerId)
        pointerUp(button: event.button)
    }

    /// Handles a pointer-cancel event.
    public func handlePointerCancel(_ event: ControlsPointerEvent) {
        handlePointerUp(event)
    }

    /// Updates the highlighted axis from the given normalized device pointer.
    public func pointerHover(_ pointer: Vector2?) {
        guard object != nil, !dragging else { return }
        root.updateMatrixWorld(true)
        if let pointer, let rayCamera = camera as? any RaycasterCamera {
            Self.sharedRaycaster.setFromCamera(pointer, rayCamera)
        }
        guard let picker = gizmoControl.picker[mode] else {
            axis = nil
            return
        }
        let intersection = intersectObjectWithRay(
            picker,
            Self.sharedRaycaster,
            includeInvisible: false,
        )
        axis = (intersection?.object as? Object3D)?.name
    }

    /// Begins a drag when an axis is selected.
    public func pointerDown(_ pointer: Vector2?, button: Int = 0) {
        guard let target = object, !dragging, button == 0 else { return }
        root.updateMatrixWorld(true)
        if axis != nil {
            if let pointer, let rayCamera = camera as? any RaycasterCamera {
                Self.sharedRaycaster.setFromCamera(pointer, rayCamera)
            }
            if let planeIntersect = intersectObjectWithRay(
                planeControl,
                Self.sharedRaycaster,
                includeInvisible: true,
            ) {
                if let parent = target.parent {
                    parent.updateWorldMatrix(true, false)
                }
                target.updateWorldMatrix(true, true)
                positionStart.copy(target.position)
                quaternionStart.copy(target.quaternion)
                scaleStart.copy(target.scale)
                target.matrixWorld.decompose(
                    &worldPositionStart,
                    &worldQuaternionStart,
                    &worldScaleStart,
                )
                pointStart.copy(planeIntersect.point)
                pointStart.sub(worldPositionStart)
            }
            setDragging(true)
            dispatchEvent("mouseDown", ["mode": mode])
        }
    }

    /// Applies an active drag transform from the given normalized pointer.
    public func pointerMove(_ pointer: Vector2?, button: Int = -1) {
        guard let target = object, let axis, dragging, button == -1 else { return }
        var space = self.space
        if mode == "scale" {
            space = "local"
        } else if axis == "E" || axis == "XYZE" || axis == "XYZ" {
            space = "world"
        }

        root.updateMatrixWorld(true)
        if let pointer, let rayCamera = camera as? any RaycasterCamera {
            Self.sharedRaycaster.setFromCamera(pointer, rayCamera)
        }
        guard
            let planeIntersect = intersectObjectWithRay(
                planeControl,
                Self.sharedRaycaster,
                includeInvisible: true,
            )
        else { return }

        pointEnd.copy(planeIntersect.point)
        pointEnd.sub(worldPositionStart)

        switch mode {
        case "translate":
            applyTranslation(target, axis: axis, space: space)
        case "scale":
            applyScale(target, axis: axis)
        case "rotate":
            applyRotation(target, axis: axis, space: space)
        default:
            break
        }

        dispatchEvent("change")
        dispatchEvent("objectChange")
    }

    /// Ends the current drag interaction.
    public func pointerUp(button: Int = 0) {
        guard button == 0 else { return }
        if dragging, axis != nil {
            dispatchEvent("mouseUp", ["mode": mode])
        }
        setDragging(false)
        axis = nil
    }

    // MARK: - World state

    func updateWorldState() {
        if let target = object {
            target.updateWorldMatrix(true, false)
            if let parent = target.parent {
                parent.matrixWorld.decompose(&parentPosition, &parentQuaternion, &parentScale)
            } else {
                parentPosition.set(0, 0, 0)
                parentQuaternion.identity()
                parentScale.set(1, 1, 1)
            }
            target.matrixWorld.decompose(&worldPosition, &worldQuaternion, &worldScale)
            parentQuaternionInv.copy(parentQuaternion)
            parentQuaternionInv.invert()
            worldQuaternionInv.copy(worldQuaternion)
            worldQuaternionInv.invert()
        }

        camera.updateWorldMatrix(true, false)
        camera.matrixWorld.decompose(&cameraPosition, &cameraQuaternion, &cameraScale)

        if camera is OrthographicCamera {
            camera.getWorldDirection(&eye)
            eye.negate()
        } else {
            eye.copy(cameraPosition)
            eye.sub(worldPosition)
            eye.normalize()
        }
    }

    // MARK: - Transformation math

    private func applyTranslation(_ target: Object3D, axis: String, space: String) {
        offset.copy(pointEnd)
        offset.sub(pointStart)
        if space == "local" && axis != "XYZ" {
            offset.applyQuaternion(worldQuaternionInv)
        }
        if !axis.contains("X") { offset.x = 0 }
        if !axis.contains("Y") { offset.y = 0 }
        if !axis.contains("Z") { offset.z = 0 }

        if space == "local" && axis != "XYZ" {
            offset.applyQuaternion(quaternionStart)
            offset.divide(parentScale)
        } else {
            offset.applyQuaternion(parentQuaternionInv)
            offset.divide(parentScale)
        }
        target.position.copy(offset)
        target.position.add(positionStart)

        if let snap = translationSnap, snap != 0 {
            if space == "local" {
                var localPosition = target.position
                var inverseStart = quaternionStart.clone()
                inverseStart.invert()
                localPosition.applyQuaternion(inverseStart)
                if axis.contains("X") {
                    localPosition.x = transformRound(localPosition.x / snap) * snap
                }
                if axis.contains("Y") {
                    localPosition.y = transformRound(localPosition.y / snap) * snap
                }
                if axis.contains("Z") {
                    localPosition.z = transformRound(localPosition.z / snap) * snap
                }
                localPosition.applyQuaternion(quaternionStart)
                target.position = localPosition
            }
            if space == "world" {
                var worldPoint = target.getWorldPosition()
                if axis.contains("X") {
                    worldPoint.x = transformRound(worldPoint.x / snap) * snap
                }
                if axis.contains("Y") {
                    worldPoint.y = transformRound(worldPoint.y / snap) * snap
                }
                if axis.contains("Z") {
                    worldPoint.z = transformRound(worldPoint.z / snap) * snap
                }
                if let parent = target.parent {
                    target.position.copy(parent.worldToLocal(&worldPoint))
                } else {
                    target.position.copy(worldPoint)
                }
            }
        }

        target.position.x = max(minX, min(maxX, target.position.x))
        target.position.y = max(minY, min(maxY, target.position.y))
        target.position.z = max(minZ, min(maxZ, target.position.z))
    }

    private func applyScale(_ target: Object3D, axis: String) {
        var scaleFactor: Vector3
        if axis.contains("XYZ") {
            var factor = pointEnd.length() / pointStart.length()
            if pointEnd.dot(pointStart) < 0 {
                factor *= -1
            }
            scaleFactor = Vector3(factor, factor, factor)
        } else {
            var start = pointStart.clone()
            var end = pointEnd.clone()
            start.applyQuaternion(worldQuaternionInv)
            end.applyQuaternion(worldQuaternionInv)
            end.divide(start)
            if !axis.contains("X") { end.x = 1 }
            if !axis.contains("Y") { end.y = 1 }
            if !axis.contains("Z") { end.z = 1 }
            scaleFactor = end
        }

        target.scale.copy(scaleStart)
        target.scale.multiply(scaleFactor)

        if let snap = scaleSnap, snap != 0 {
            if axis.contains("X") {
                target.scale.x = snappedScale(target.scale.x, snap)
            }
            if axis.contains("Y") {
                target.scale.y = snappedScale(target.scale.y, snap)
            }
            if axis.contains("Z") {
                target.scale.z = snappedScale(target.scale.z, snap)
            }
        }
    }

    private func snappedScale(_ value: CGFloat, _ snap: CGFloat) -> CGFloat {
        let rounded = transformRound(value / snap) * snap
        return rounded == 0 ? snap : rounded
    }

    private func applyRotation(_ target: Object3D, axis: String, space: String) {
        offset.copy(pointEnd)
        offset.sub(pointStart)
        var cameraWorldPosition = Vector3()
        cameraWorldPosition.setFromMatrixPosition(camera.matrixWorld)
        let rotationSpeed = 20 / worldPosition.distanceTo(cameraWorldPosition)

        var inPlaneRotation = false
        var tempVector = Vector3()

        if axis == "XYZE" {
            rotationAxis.copy(offset)
            rotationAxis.cross(eye)
            rotationAxis.normalize()
            tempVector.copy(rotationAxis)
            tempVector.cross(eye)
            rotationAngle = offset.dot(tempVector) * rotationSpeed
        } else if axis == "X" || axis == "Y" || axis == "Z" {
            rotationAxis.copy(unitVector(for: axis))
            tempVector.copy(unitVector(for: axis))
            if space == "local" {
                tempVector.applyQuaternion(worldQuaternion)
            }
            tempVector.cross(eye)
            if tempVector.length() == 0 {
                inPlaneRotation = true
            } else {
                tempVector.normalize()
                rotationAngle = offset.dot(tempVector) * rotationSpeed
            }
        }

        if axis == "E" || inPlaneRotation {
            rotationAxis.copy(eye)
            rotationAngle = pointEnd.angleTo(pointStart)
            startNorm.copy(pointStart)
            startNorm.normalize()
            endNorm.copy(pointEnd)
            endNorm.normalize()
            var cross = Vector3()
            cross.copy(endNorm)
            cross.cross(startNorm)
            rotationAngle *= (cross.dot(eye) < 0 ? 1 : -1)
        }

        if let snap = rotationSnap, snap != 0 {
            rotationAngle = transformRound(rotationAngle / snap) * snap
        }

        if space == "local" && axis != "E" && axis != "XYZE" {
            var rotation = quaternionStart.clone()
            var delta = Quaternion()
            delta.setFromAxisAngle(rotationAxis, rotationAngle)
            rotation.multiply(delta)
            rotation.normalize()
            target.quaternion = rotation
        } else {
            rotationAxis.applyQuaternion(parentQuaternionInv)
            var delta = Quaternion()
            delta.setFromAxisAngle(rotationAxis, rotationAngle)
            delta.multiply(quaternionStart)
            delta.normalize()
            target.quaternion = delta
        }
    }

    private func unitVector(for axis: String) -> Vector3 {
        switch axis {
        case "X": return transformUnitX
        case "Y": return transformUnitY
        default: return transformUnitZ
        }
    }

    // MARK: - Helpers

    private func normalizedPointer(_ event: ControlsPointerEvent) -> Vector2 {
        let host = domElement as? any ControlsHost
        if host?.isPointerLocked == true {
            return Vector2(0, 0)
        }
        let rect = host?.bounds ?? defaultControlsViewport
        let rectLeft = CGFloat(rect.left)
        let rectTop = CGFloat(rect.top)
        let rectWidth = CGFloat(rect.width)
        let rectHeight = CGFloat(rect.height)
        let originX: CGFloat
        let originY: CGFloat
        let regionWidth: CGFloat
        let regionHeight: CGFloat
        if let viewport {
            originX = viewport.x
            originY = rectHeight - viewport.y - viewport.w
            regionWidth = viewport.z
            regionHeight = viewport.w
        } else {
            originX = 0
            originY = 0
            regionWidth = rectWidth
            regionHeight = rectHeight
        }
        return Vector2(
            (event.clientX - rectLeft - originX) / regionWidth * 2 - 1,
            -(event.clientY - rectTop - originY) / regionHeight * 2 + 1,
        )
    }

    private func intersectObjectWithRay(
        _ object: Object3D,
        _ raycaster: Raycaster,
        includeInvisible: Bool,
    ) -> Raycaster.Intersection? {
        let intersections = raycaster.intersectObject(object, recursive: true)
        for intersection in intersections {
            if let hitObject = intersection.object, hitObject.visible || includeInvisible {
                return intersection
            }
        }
        return nil
    }

    private func setDragging(_ value: Bool) {
        guard _dragging != value else { return }
        _dragging = value
        dispatchPropertyChange("dragging", value)
    }

    private func dispatchPropertyChange(_ name: String, _ value: Any) {
        dispatchEvent("\(name)-changed", ["value": value])
        dispatchEvent("change")
    }
}

// MARK: - Gizmo scene objects

@MainActor
final class TransformControlsRoot: Object3D {
    weak var controls: TransformControls?

    required init() {
        super.init()
        type = "TransformControlsRoot"
        visible = false
    }

    convenience init(controls: TransformControls) {
        self.init()
        self.controls = controls
    }

    override func updateMatrixWorld(_ force: Bool = false) {
        if let controls {
            controls.updateWorldState()
        }

        if let parent {
            parent.updateWorldMatrix(true, false)
            var inverse = Matrix4()
            inverse.copy(parent.matrixWorld)
            inverse.invert()
            inverse.decompose(&position, &quaternion, &scale)
        }

        super.updateMatrixWorld(force)
    }

    override func dispose() {
        super.dispose()
        traverse { child in
            if let mesh = child as? Mesh {
                mesh.geometry.dispose()
                mesh.material.dispose()
            } else if let line = child as? Line {
                line.geometry.dispose()
                line.material.dispose()
            }
        }
    }
}

@MainActor
final class TransformControlsGizmo: Object3D {
    struct MaterialLibrary {
        let xAxis: MeshBasicMaterial
        let yAxis: MeshBasicMaterial
        let zAxis: MeshBasicMaterial
        let active: MeshBasicMaterial
        let xAxisTransparent: MeshBasicMaterial
        let yAxisTransparent: MeshBasicMaterial
        let zAxisTransparent: MeshBasicMaterial
        let activeTransparent: MeshBasicMaterial
    }

    struct MaterialState {
        var color: Color
        var opacity: CGFloat
    }

    struct Entry {
        let geometry: BufferGeometry
        let material: Material
        var position: Vector3?
        var rotation: Euler?
        var scale: Vector3?
        var tag: String?
        var isLine: Bool = false
    }

    weak var controls: TransformControls?
    var materialLib: MaterialLibrary!
    var materialStates: [ObjectIdentifier: MaterialState] = [:]
    var gizmo: [String: Object3D] = [:]
    var picker: [String: Object3D] = [:]
    var helper: [String: Object3D] = [:]

    required init() {
        super.init()
        type = "TransformControlsGizmo"
    }

    convenience init(controls: TransformControls) {
        self.init()
        self.controls = controls
        configure()
    }

    private func configure() {
        let matInvisible = Self.meshMaterial(opacity: 0.15)
        let matHelper = Self.lineMaterial(opacity: 0.5)
        let matRed = Self.meshMaterial(color: 0xff0000)
        let matGreen = Self.meshMaterial(color: 0x00ff00)
        let matBlue = Self.meshMaterial(color: 0x0000ff)
        let matRedTransparent = Self.meshMaterial(color: 0xff0000, opacity: 0.5)
        let matGreenTransparent = Self.meshMaterial(color: 0x00ff00, opacity: 0.5)
        let matBlueTransparent = Self.meshMaterial(color: 0x0000ff, opacity: 0.5)
        let matWhiteTransparent = Self.meshMaterial(opacity: 0.25)
        let matYellowTransparent = Self.meshMaterial(color: 0xffff00, opacity: 0.25)
        let matYellow = Self.meshMaterial(color: 0xffff00)
        let matGray = Self.meshMaterial(color: 0x787878)

        materialLib = MaterialLibrary(
            xAxis: matRed,
            yAxis: matGreen,
            zAxis: matBlue,
            active: matYellow,
            xAxisTransparent: matRedTransparent,
            yAxisTransparent: matGreenTransparent,
            zAxisTransparent: matBlueTransparent,
            activeTransparent: matYellowTransparent,
        )

        for material in [
            matInvisible,
            matRed,
            matGreen,
            matBlue,
            matRedTransparent,
            matGreenTransparent,
            matBlueTransparent,
            matWhiteTransparent,
            matYellowTransparent,
            matYellow,
            matGray,
        ] {
            materialStates[ObjectIdentifier(material)] = MaterialState(
                color: material.color,
                opacity: material.opacity,
            )
        }
        _ = matHelper

        let arrowGeometry = CylinderGeometry(0, 0.04, 0.1, 12).translate(0, 0.05, 0) as BufferGeometry
        let scaleHandleGeometry = BoxGeometry(0.08, 0.08, 0.08).translate(0, 0.04, 0) as BufferGeometry
        let lineGeometry = BufferGeometry().setAttribute(
            "position",
            Float32BufferAttribute([0, 0, 0, 1, 0, 0], 3),
        )
        let lineGeometry2 = CylinderGeometry(0.0075, 0.0075, 0.5, 3).translate(0, 0.25, 0) as BufferGeometry

        func circleGeometry(_ radius: CGFloat, _ arc: CGFloat) -> BufferGeometry {
            let geometry = TorusGeometry(radius, 0.0075, 3, 64, arc * .pi * 2)
            geometry.rotateY(.pi / 2)
            geometry.rotateX(.pi / 2)
            return geometry
        }

        let translateHelperGeometry = BufferGeometry().setAttribute(
            "position",
            Float32BufferAttribute([0, 0, 0, 1, 1, 1], 3),
        )

        let pickerCone = CylinderGeometry(0.2, 0, 0.6, 4) as BufferGeometry

        func mesh(
            _ geometry: BufferGeometry,
            _ material: Material,
            _ position: Vector3? = nil,
            _ rotation: Euler? = nil,
            _ scale: Vector3? = nil,
            _ tag: String? = nil,
        ) -> Entry {
            Entry(
                geometry: geometry,
                material: material,
                position: position,
                rotation: rotation,
                scale: scale,
                tag: tag,
            )
        }

        func line(
            _ geometry: BufferGeometry,
            _ material: Material,
            _ position: Vector3? = nil,
            _ rotation: Euler? = nil,
            _ scale: Vector3? = nil,
            _ tag: String? = nil,
        ) -> Entry {
            Entry(
                geometry: geometry,
                material: material,
                position: position,
                rotation: rotation,
                scale: scale,
                tag: tag,
                isLine: true,
            )
        }

        let rotateX90 = Euler(.pi / 2, 0, 0)
        let rotateY90 = Euler(0, .pi / 2, 0)
        let rotateZ90 = Euler(0, 0, .pi / 2)
        let rotateZNeg90 = Euler(0, 0, -.pi / 2)
        let rotateXNeg90 = Euler(-.pi / 2, 0, 0)
        let rotatePI = Euler(.pi, 0, 0)

        let gizmoTranslate: [(String, [Entry])] = [
            (
                "X",
                [
                    mesh(arrowGeometry, matRed, Vector3(0.5, 0, 0), rotateZNeg90),
                    mesh(arrowGeometry, matRed, Vector3(-0.5, 0, 0), rotateZ90),
                    mesh(lineGeometry2, matRed, nil, rotateZNeg90),
                ],
            ),
            (
                "Y",
                [
                    mesh(arrowGeometry, matGreen, Vector3(0, 0.5, 0)),
                    mesh(arrowGeometry, matGreen, Vector3(0, -0.5, 0), rotatePI),
                    mesh(lineGeometry2, matGreen),
                ],
            ),
            (
                "Z",
                [
                    mesh(arrowGeometry, matBlue, Vector3(0, 0, 0.5), rotateX90),
                    mesh(arrowGeometry, matBlue, Vector3(0, 0, -0.5), rotateXNeg90),
                    mesh(lineGeometry2, matBlue, nil, rotateX90),
                ],
            ),
            (
                "XYZ",
                [
                    mesh(OctahedronGeometry(0.1, 0), matWhiteTransparent)
                ],
            ),
            (
                "XY",
                [
                    mesh(BoxGeometry(0.15, 0.15, 0.01), matBlueTransparent, Vector3(0.15, 0.15, 0))
                ],
            ),
            (
                "YZ",
                [
                    mesh(BoxGeometry(0.15, 0.15, 0.01), matRedTransparent, Vector3(0, 0.15, 0.15), rotateY90)
                ],
            ),
            (
                "XZ",
                [
                    mesh(BoxGeometry(0.15, 0.15, 0.01), matGreenTransparent, Vector3(0.15, 0, 0.15), rotateXNeg90)
                ],
            ),
        ]

        let pickerTranslate: [(String, [Entry])] = [
            (
                "X",
                [
                    mesh(pickerCone, matInvisible, Vector3(0.3, 0, 0), rotateZNeg90),
                    mesh(pickerCone, matInvisible, Vector3(-0.3, 0, 0), rotateZ90),
                ],
            ),
            (
                "Y",
                [
                    mesh(pickerCone, matInvisible, Vector3(0, 0.3, 0)),
                    mesh(pickerCone, matInvisible, Vector3(0, -0.3, 0), Euler(0, 0, .pi)),
                ],
            ),
            (
                "Z",
                [
                    mesh(pickerCone, matInvisible, Vector3(0, 0, 0.3), rotateX90),
                    mesh(pickerCone, matInvisible, Vector3(0, 0, -0.3), rotateXNeg90),
                ],
            ),
            (
                "XYZ",
                [
                    mesh(OctahedronGeometry(0.2, 0), matInvisible)
                ],
            ),
            (
                "XY",
                [
                    mesh(BoxGeometry(0.2, 0.2, 0.01), matInvisible, Vector3(0.15, 0.15, 0))
                ],
            ),
            (
                "YZ",
                [
                    mesh(BoxGeometry(0.2, 0.2, 0.01), matInvisible, Vector3(0, 0.15, 0.15), rotateY90)
                ],
            ),
            (
                "XZ",
                [
                    mesh(BoxGeometry(0.2, 0.2, 0.01), matInvisible, Vector3(0.15, 0, 0.15), rotateXNeg90)
                ],
            ),
        ]

        let helperTranslate: [(String, [Entry])] = [
            (
                "START",
                [
                    mesh(OctahedronGeometry(0.01, 2), matHelper, nil, nil, nil, "helper")
                ],
            ),
            (
                "END",
                [
                    mesh(OctahedronGeometry(0.01, 2), matHelper, nil, nil, nil, "helper")
                ],
            ),
            (
                "DELTA",
                [
                    line(translateHelperGeometry, matHelper, nil, nil, nil, "helper")
                ],
            ),
            (
                "X",
                [
                    line(lineGeometry, matHelper, Vector3(-1e3, 0, 0), nil, Vector3(1e6, 1, 1), "helper")
                ],
            ),
            (
                "Y",
                [
                    line(
                        lineGeometry,
                        matHelper,
                        Vector3(0, -1e3, 0),
                        rotateZ90,
                        Vector3(1e6, 1, 1),
                        "helper",
                    )
                ],
            ),
            (
                "Z",
                [
                    line(
                        lineGeometry,
                        matHelper,
                        Vector3(0, 0, -1e3),
                        Euler(0, -.pi / 2, 0),
                        Vector3(1e6, 1, 1),
                        "helper",
                    )
                ],
            ),
        ]

        let gizmoRotate: [(String, [Entry])] = [
            (
                "XYZE",
                [
                    mesh(circleGeometry(0.5, 1), matGray, nil, rotateY90)
                ],
            ),
            (
                "X",
                [
                    mesh(circleGeometry(0.5, 0.5), matRed)
                ],
            ),
            (
                "Y",
                [
                    mesh(circleGeometry(0.5, 0.5), matGreen, nil, rotateZNeg90)
                ],
            ),
            (
                "Z",
                [
                    mesh(circleGeometry(0.5, 0.5), matBlue, nil, rotateY90)
                ],
            ),
            (
                "E",
                [
                    mesh(circleGeometry(0.75, 1), matYellowTransparent, nil, rotateY90)
                ],
            ),
        ]

        let helperRotate: [(String, [Entry])] = [
            (
                "AXIS",
                [
                    line(lineGeometry, matHelper, Vector3(-1e3, 0, 0), nil, Vector3(1e6, 1, 1), "helper")
                ],
            )
        ]

        let pickerRotate: [(String, [Entry])] = [
            (
                "XYZE",
                [
                    mesh(SphereGeometry(0.25, 10, 8), matInvisible)
                ],
            ),
            (
                "X",
                [
                    mesh(
                        TorusGeometry(0.5, 0.1, 4, 24),
                        matInvisible,
                        nil,
                        Euler(0, -.pi / 2, -.pi / 2),
                    )
                ],
            ),
            (
                "Y",
                [
                    mesh(TorusGeometry(0.5, 0.1, 4, 24), matInvisible, nil, rotateX90)
                ],
            ),
            (
                "Z",
                [
                    mesh(TorusGeometry(0.5, 0.1, 4, 24), matInvisible, nil, rotateZNeg90)
                ],
            ),
            (
                "E",
                [
                    mesh(TorusGeometry(0.75, 0.1, 2, 24), matInvisible)
                ],
            ),
        ]

        let gizmoScale: [(String, [Entry])] = [
            (
                "X",
                [
                    mesh(scaleHandleGeometry, matRed, Vector3(0.5, 0, 0), rotateZNeg90),
                    mesh(lineGeometry2, matRed, nil, rotateZNeg90),
                    mesh(scaleHandleGeometry, matRed, Vector3(-0.5, 0, 0), rotateZ90),
                ],
            ),
            (
                "Y",
                [
                    mesh(scaleHandleGeometry, matGreen, Vector3(0, 0.5, 0)),
                    mesh(lineGeometry2, matGreen),
                    mesh(scaleHandleGeometry, matGreen, Vector3(0, -0.5, 0), Euler(0, 0, .pi)),
                ],
            ),
            (
                "Z",
                [
                    mesh(scaleHandleGeometry, matBlue, Vector3(0, 0, 0.5), rotateX90),
                    mesh(lineGeometry2, matBlue, nil, rotateX90),
                    mesh(scaleHandleGeometry, matBlue, Vector3(0, 0, -0.5), rotateXNeg90),
                ],
            ),
            (
                "XY",
                [
                    mesh(BoxGeometry(0.15, 0.15, 0.01), matBlueTransparent, Vector3(0.15, 0.15, 0))
                ],
            ),
            (
                "YZ",
                [
                    mesh(BoxGeometry(0.15, 0.15, 0.01), matRedTransparent, Vector3(0, 0.15, 0.15), rotateY90)
                ],
            ),
            (
                "XZ",
                [
                    mesh(BoxGeometry(0.15, 0.15, 0.01), matGreenTransparent, Vector3(0.15, 0, 0.15), rotateXNeg90)
                ],
            ),
            (
                "XYZ",
                [
                    mesh(BoxGeometry(0.1, 0.1, 0.1), matWhiteTransparent)
                ],
            ),
        ]

        let pickerScale: [(String, [Entry])] = [
            (
                "X",
                [
                    mesh(pickerCone, matInvisible, Vector3(0.3, 0, 0), rotateZNeg90),
                    mesh(pickerCone, matInvisible, Vector3(-0.3, 0, 0), rotateZ90),
                ],
            ),
            (
                "Y",
                [
                    mesh(pickerCone, matInvisible, Vector3(0, 0.3, 0)),
                    mesh(pickerCone, matInvisible, Vector3(0, -0.3, 0), Euler(0, 0, .pi)),
                ],
            ),
            (
                "Z",
                [
                    mesh(pickerCone, matInvisible, Vector3(0, 0, 0.3), rotateX90),
                    mesh(pickerCone, matInvisible, Vector3(0, 0, -0.3), rotateXNeg90),
                ],
            ),
            (
                "XY",
                [
                    mesh(BoxGeometry(0.2, 0.2, 0.01), matInvisible, Vector3(0.15, 0.15, 0))
                ],
            ),
            (
                "YZ",
                [
                    mesh(BoxGeometry(0.2, 0.2, 0.01), matInvisible, Vector3(0, 0.15, 0.15), rotateY90)
                ],
            ),
            (
                "XZ",
                [
                    mesh(BoxGeometry(0.2, 0.2, 0.01), matInvisible, Vector3(0.15, 0, 0.15), rotateXNeg90)
                ],
            ),
            (
                "XYZ",
                [
                    mesh(BoxGeometry(0.2, 0.2, 0.2), matInvisible)
                ],
            ),
        ]

        let helperScale: [(String, [Entry])] = [
            (
                "X",
                [
                    line(lineGeometry, matHelper, Vector3(-1e3, 0, 0), nil, Vector3(1e6, 1, 1), "helper")
                ],
            ),
            (
                "Y",
                [
                    line(
                        lineGeometry,
                        matHelper,
                        Vector3(0, -1e3, 0),
                        rotateZ90,
                        Vector3(1e6, 1, 1),
                        "helper",
                    )
                ],
            ),
            (
                "Z",
                [
                    line(
                        lineGeometry,
                        matHelper,
                        Vector3(0, 0, -1e3),
                        Euler(0, -.pi / 2, 0),
                        Vector3(1e6, 1, 1),
                        "helper",
                    )
                ],
            ),
        ]

        gizmo["translate"] = setupGizmo(gizmoTranslate)
        gizmo["rotate"] = setupGizmo(gizmoRotate)
        gizmo["scale"] = setupGizmo(gizmoScale)
        picker["translate"] = setupGizmo(pickerTranslate)
        picker["rotate"] = setupGizmo(pickerRotate)
        picker["scale"] = setupGizmo(pickerScale)
        helper["translate"] = setupGizmo(helperTranslate)
        helper["rotate"] = setupGizmo(helperRotate)
        helper["scale"] = setupGizmo(helperScale)

        for key in ["translate", "rotate", "scale"] {
            add(gizmo[key]!)
            add(picker[key]!)
            add(helper[key]!)
            picker[key]?.visible = false
        }
    }

    private static func meshMaterial(color: Int? = nil, opacity: CGFloat = 1) -> MeshBasicMaterial {
        let material = MeshBasicMaterial()
        material.depthTest = false
        material.depthWrite = false
        material.fog = false
        material.toneMapped = false
        material.transparent = true
        material.opacity = opacity
        if let color {
            material.color.setHex(color)
        }
        return material
    }

    private static func lineMaterial(color: Int? = nil, opacity: CGFloat = 1) -> LineBasicMaterial {
        let material = LineBasicMaterial()
        material.depthTest = false
        material.depthWrite = false
        material.fog = false
        material.toneMapped = false
        material.transparent = true
        material.opacity = opacity
        if let color {
            material.color.setHex(color)
        }
        return material
    }

    private func setupGizmo(_ entries: [(String, [Entry])]) -> Object3D {
        let group = Object3D()
        group.type = "TransformControlsGizmoGroup"
        for (name, list) in entries {
            for entry in list {
                let holder = Object3D()
                if let position = entry.position {
                    holder.position.copy(position)
                }
                if let rotation = entry.rotation {
                    holder.rotation = rotation
                }
                if let scale = entry.scale {
                    holder.scale.copy(scale)
                }
                holder.updateMatrix()

                let geometry = entry.geometry.clone()
                geometry.applyMatrix4(holder.matrix)

                let object: Object3D
                if entry.isLine {
                    object = Line(geometry, entry.material)
                } else {
                    object = Mesh(geometry, entry.material)
                }
                object.name = name
                if let tag = entry.tag {
                    object.userData["tag"] = tag
                }
                object.renderOrder = Int.max
                group.add(object)
            }
        }
        return group
    }

    func setColors(xAxis: Color, yAxis: Color, zAxis: Color, active: Color) {
        updateColor(materialLib.xAxis, xAxis)
        updateColor(materialLib.yAxis, yAxis)
        updateColor(materialLib.zAxis, zAxis)
        updateColor(materialLib.active, active)
        updateColor(materialLib.xAxisTransparent, xAxis)
        updateColor(materialLib.yAxisTransparent, yAxis)
        updateColor(materialLib.zAxisTransparent, zAxis)
        updateColor(materialLib.activeTransparent, active)
    }

    private func updateColor(_ material: MeshBasicMaterial, _ color: Color) {
        material.color = color
        let id = ObjectIdentifier(material)
        if var state = materialStates[id] {
            state.color = color
            materialStates[id] = state
        }
    }

    override func updateMatrixWorld(_ force: Bool = false) {
        guard let controls else {
            super.updateMatrixWorld(force)
            return
        }

        let mode = controls.mode
        let space = mode == "scale" ? "local" : controls.space
        let quaternion = space == "local" ? controls.worldQuaternion : Quaternion()

        gizmo["translate"]?.visible = mode == "translate"
        gizmo["rotate"]?.visible = mode == "rotate"
        gizmo["scale"]?.visible = mode == "scale"
        helper["translate"]?.visible = mode == "translate"
        helper["rotate"]?.visible = mode == "rotate"
        helper["scale"]?.visible = mode == "scale"

        var handles: [Object3D] = []
        if let modePicker = picker[mode] {
            handles.append(contentsOf: modePicker.children)
        }
        if let modeGizmo = gizmo[mode] {
            handles.append(contentsOf: modeGizmo.children)
        }
        if let modeHelper = helper[mode] {
            handles.append(contentsOf: modeHelper.children)
        }

        for handle in handles {
            handle.visible = true
            handle.rotation = Euler()
            handle.position.copy(controls.worldPosition)

            let factor: CGFloat
            if let orthographic = controls.camera as? OrthographicCamera {
                factor = (orthographic.top - orthographic.bottom) / orthographic.zoom
            } else if let perspective = controls.camera as? PerspectiveCamera {
                factor =
                    controls.worldPosition.distanceTo(controls.cameraPosition)
                    * min(
                        1.9 * tan(.pi * perspective.fov / 360) / perspective.zoom,
                        7,
                    )
            } else {
                factor = 1
            }
            handle.scale.set(1, 1, 1)
            handle.scale.multiplyScalar(factor * controls.size / 4)

            if (handle.userData["tag"] as? String) == "helper" {
                handle.visible = false
                switch handle.name {
                case "AXIS":
                    handle.visible = controls.axis != nil
                    if let axis = controls.axis {
                        var tempQuaternion = Quaternion()
                        switch axis {
                        case "X":
                            tempQuaternion.setFromEuler(Euler(0, 0, 0))
                            handle.quaternion = quaternion
                            var axisQuaternion = handle.quaternion
                            axisQuaternion.multiply(tempQuaternion)
                            handle.quaternion = axisQuaternion
                            var align = transformUnitX.clone()
                            align.applyQuaternion(quaternion)
                            if abs(align.dot(controls.eye)) > 0.9 {
                                handle.visible = false
                            }
                        case "Y":
                            tempQuaternion.setFromEuler(Euler(0, 0, .pi / 2))
                            handle.quaternion = quaternion
                            var axisQuaternion = handle.quaternion
                            axisQuaternion.multiply(tempQuaternion)
                            handle.quaternion = axisQuaternion
                            var align = transformUnitY.clone()
                            align.applyQuaternion(quaternion)
                            if abs(align.dot(controls.eye)) > 0.9 {
                                handle.visible = false
                            }
                        case "Z":
                            tempQuaternion.setFromEuler(Euler(0, .pi / 2, 0))
                            handle.quaternion = quaternion
                            var axisQuaternion = handle.quaternion
                            axisQuaternion.multiply(tempQuaternion)
                            handle.quaternion = axisQuaternion
                            var align = transformUnitZ.clone()
                            align.applyQuaternion(quaternion)
                            if abs(align.dot(controls.eye)) > 0.9 {
                                handle.visible = false
                            }
                        case "XYZE":
                            tempQuaternion.setFromEuler(Euler(0, .pi / 2, 0))
                            var lookAtMatrix = Matrix4()
                            lookAtMatrix.lookAt(Vector3(), controls.rotationAxis, transformUnitY)
                            var rotation = Quaternion()
                            rotation.setFromRotationMatrix(lookAtMatrix)
                            rotation.multiply(tempQuaternion)
                            handle.quaternion = rotation
                            handle.visible = controls.dragging
                        case "E":
                            handle.visible = false
                        default:
                            break
                        }
                    }
                case "START":
                    handle.position.copy(controls.worldPositionStart)
                    handle.visible = controls.dragging
                case "END":
                    handle.position.copy(controls.worldPosition)
                    handle.visible = controls.dragging
                case "DELTA":
                    handle.position.copy(controls.worldPositionStart)
                    handle.quaternion = controls.worldQuaternionStart
                    var delta = Vector3(1e-10, 1e-10, 1e-10)
                    delta.add(controls.worldPositionStart)
                    delta.sub(controls.worldPosition)
                    delta.multiplyScalar(-1)
                    var inverseStart = controls.worldQuaternionStart.clone()
                    inverseStart.invert()
                    delta.applyQuaternion(inverseStart)
                    handle.scale = delta
                    handle.visible = controls.dragging
                default:
                    handle.quaternion = quaternion
                    handle.position =
                        controls.dragging
                        ? controls.worldPositionStart
                        : controls.worldPosition
                    if let axis = controls.axis {
                        handle.visible = axis.contains(handle.name)
                    }
                }
                continue
            }

            handle.quaternion = quaternion

            if mode == "translate" || mode == "scale" {
                let axisHideThreshold: CGFloat = 0.99
                let planeHideThreshold: CGFloat = 0.2
                let hiddenScale = Vector3(1e-10, 1e-10, 1e-10)

                if handle.name == "X" {
                    var align = transformUnitX.clone()
                    align.applyQuaternion(quaternion)
                    if abs(align.dot(controls.eye)) > axisHideThreshold {
                        handle.scale = hiddenScale
                        handle.visible = false
                    }
                } else if handle.name == "Y" {
                    var align = transformUnitY.clone()
                    align.applyQuaternion(quaternion)
                    if abs(align.dot(controls.eye)) > axisHideThreshold {
                        handle.scale = hiddenScale
                        handle.visible = false
                    }
                } else if handle.name == "Z" {
                    var align = transformUnitZ.clone()
                    align.applyQuaternion(quaternion)
                    if abs(align.dot(controls.eye)) > axisHideThreshold {
                        handle.scale = hiddenScale
                        handle.visible = false
                    }
                } else if handle.name == "XY" {
                    var align = transformUnitZ.clone()
                    align.applyQuaternion(quaternion)
                    if abs(align.dot(controls.eye)) < planeHideThreshold {
                        handle.scale = hiddenScale
                        handle.visible = false
                    }
                } else if handle.name == "YZ" {
                    var align = transformUnitX.clone()
                    align.applyQuaternion(quaternion)
                    if abs(align.dot(controls.eye)) < planeHideThreshold {
                        handle.scale = hiddenScale
                        handle.visible = false
                    }
                } else if handle.name == "XZ" {
                    var align = transformUnitY.clone()
                    align.applyQuaternion(quaternion)
                    if abs(align.dot(controls.eye)) < planeHideThreshold {
                        handle.scale = hiddenScale
                        handle.visible = false
                    }
                }
            } else if mode == "rotate" {
                let baseQuaternion = quaternion
                var inverseQuaternion = quaternion.clone()
                inverseQuaternion.invert()
                var alignFromEye = controls.eye.clone()
                alignFromEye.applyQuaternion(inverseQuaternion)

                if handle.name.contains("E") {
                    var lookAtMatrix = Matrix4()
                    lookAtMatrix.lookAt(controls.eye, Vector3(), transformUnitY)
                    var rotation = Quaternion()
                    rotation.setFromRotationMatrix(lookAtMatrix)
                    handle.quaternion = rotation
                }

                if handle.name == "X" {
                    var rotation = Quaternion()
                    rotation.setFromAxisAngle(
                        transformUnitX,
                        atan2(-alignFromEye.y, alignFromEye.z),
                    )
                    rotation.multiplyQuaternions(baseQuaternion, rotation)
                    handle.quaternion = rotation
                } else if handle.name == "Y" {
                    var rotation = Quaternion()
                    rotation.setFromAxisAngle(
                        transformUnitY,
                        atan2(alignFromEye.x, alignFromEye.z),
                    )
                    rotation.multiplyQuaternions(baseQuaternion, rotation)
                    handle.quaternion = rotation
                } else if handle.name == "Z" {
                    var rotation = Quaternion()
                    rotation.setFromAxisAngle(
                        transformUnitZ,
                        atan2(alignFromEye.y, alignFromEye.x),
                    )
                    rotation.multiplyQuaternions(baseQuaternion, rotation)
                    handle.quaternion = rotation
                }
            }

            handle.visible = handle.visible && (!handle.name.contains("X") || controls.showX)
            handle.visible = handle.visible && (!handle.name.contains("Y") || controls.showY)
            handle.visible = handle.visible && (!handle.name.contains("Z") || controls.showZ)
            handle.visible =
                handle.visible
                && (!handle.name.contains("E")
                    || (controls.showX && controls.showY && controls.showZ))
            handle.visible = handle.visible && (!handle.name.contains("XY") || controls.showXY)
            handle.visible = handle.visible && (!handle.name.contains("YZ") || controls.showYZ)
            handle.visible = handle.visible && (!handle.name.contains("XZ") || controls.showXZ)
            handle.visible = handle.visible && (handle.name != "E" || controls.showE)
            handle.visible = handle.visible && (handle.name != "XYZE" || controls.showXYZE)

            if let mesh = handle as? Mesh, let material = mesh.material as? MeshBasicMaterial {
                let id = ObjectIdentifier(material)
                if let state = materialStates[id] {
                    material.color = state.color
                    material.opacity = state.opacity
                }
                if controls.enabled, let axis = controls.axis {
                    if handle.name == axis || axis.contains(handle.name) {
                        material.color = materialLib.active.color
                        material.opacity = 1
                    }
                }
            }
        }

        super.updateMatrixWorld(force)
    }
}

@MainActor
final class TransformControlsPlane: Mesh {
    weak var controls: TransformControls?

    required init() {
        super.init()
        type = "TransformControlsPlane"

        let geometry = PlaneGeometry(100000, 100000, 2, 2)
        let material = MeshBasicMaterial()
        material.visible = false
        material.wireframe = true
        material.side = DoubleSide
        material.transparent = true
        material.opacity = 0.1
        material.toneMapped = false
        self.geometry = geometry
        self.material = material
    }

    convenience init(controls: TransformControls) {
        self.init()
        self.controls = controls
    }

    override func updateMatrixWorld(_ force: Bool = false) {
        guard let controls else {
            super.updateMatrixWorld(force)
            return
        }

        let space = controls.mode == "scale" ? "local" : controls.space
        position.copy(controls.worldPosition)

        let quaternion = space == "local" ? controls.worldQuaternion : Quaternion()
        var v1 = transformUnitX.clone()
        v1.applyQuaternion(quaternion)
        var v2 = transformUnitY.clone()
        v2.applyQuaternion(quaternion)
        var v3 = transformUnitZ.clone()
        v3.applyQuaternion(quaternion)

        var align = v2.clone()
        var direction = Vector3()

        switch controls.mode {
        case "translate", "scale":
            switch controls.axis {
            case "X":
                align = controls.eye.clone()
                align.cross(v1)
                direction = v1.clone()
                direction.cross(align)
            case "Y":
                align = controls.eye.clone()
                align.cross(v2)
                direction = v2.clone()
                direction.cross(align)
            case "Z":
                align = controls.eye.clone()
                align.cross(v3)
                direction = v3.clone()
                direction.cross(align)
            case "XY":
                direction = v3
            case "YZ":
                direction = v1
            case "XZ":
                align = v3
                direction = v2
            case "XYZ", "E":
                direction = Vector3()
            default:
                break
            }
        case "rotate":
            fallthrough
        default:
            direction = Vector3()
        }

        if direction.length() == 0 {
            self.quaternion = controls.cameraQuaternion
        } else {
            var lookAtMatrix = Matrix4()
            lookAtMatrix.lookAt(Vector3(), direction, align)
            var rotation = Quaternion()
            rotation.setFromRotationMatrix(lookAtMatrix)
            self.quaternion = rotation
        }

        super.updateMatrixWorld(force)
    }
}
