import CoreGraphics
import ThreeCore
import ThreeMath
import ThreeObjects

/// Controls that provide drag-and-drop interaction for objects.
///
/// ```js
/// const controls = new DragControls( objects, camera, renderer.domElement );
/// controls.addEventListener( 'dragstart', function ( event ) {
/// 	event.object.material.emissive.set( 0xaaaaaa );
/// } );
/// ```
///
/// ```swift
/// let controls = DragControls(objects, camera, host)
/// controls.addEventListener("dragstart") { event in
///     let object = event.value("object", as: Object3D.self)
/// }
/// ```
@MainActor
open class DragControls: Controls {
    private enum ControlState: Int {
        case none = -1
        case pan = 0
        case rotate = 1
    }

    /// The draggable 3D objects.
    public var objects: [Object3D]

    /// Whether children of draggable objects can be dragged independently.
    public var recursive: Bool = true

    /// Whether the entire group is transformed instead of individual objects.
    public var transformGroup: Bool = false

    /// The speed at which objects rotate in rotate mode.
    public var rotateSpeed: CGFloat = 1

    /// The raycaster used to find draggable objects.
    public var raycaster: Raycaster = Raycaster()

    private var selected: Object3D?
    private var hovered: Object3D?
    private var plane: Plane = Plane()
    private var pointer: Vector2 = Vector2()
    private var offset: Vector3 = Vector3()
    private var diff: Vector2 = Vector2()
    private var previousPointer: Vector2 = Vector2()
    private var intersection: Vector3 = Vector3()
    private var worldPosition: Vector3 = Vector3()
    private var inverseMatrix: Matrix4 = Matrix4()
    private var up: Vector3 = Vector3()
    private var right: Vector3 = Vector3()

    /// Creates a drag controls instance.
    public init(
        _ objects: [Object3D],
        _ camera: Object3D,
        _ host: (any ControlsHost)? = nil,
    ) {
        self.objects = objects
        super.init(camera, host)
        state = ControlState.none.rawValue
        mouseButtons = Controls.MouseButtons(
            LEFT: ControlsMouseAction.pan.rawValue,
            MIDDLE: ControlsMouseAction.pan.rawValue,
            RIGHT: ControlsMouseAction.rotate.rawValue,
        )
        touches = Controls.TouchButtons(ONE: ControlsTouchAction.pan.rawValue)
    }

    open override func connect(_ element: AnyObject) {
        super.connect(element)
    }

    open override func disconnect() {
        state = ControlState.none.rawValue
        selected = nil
        controlsHost?.setCursor("auto")
    }

    open override func dispose() {
        disconnect()
    }

    // MARK: - Public event handler adaptation

    /// Handles a pointer-down event.
    public func handlePointerDown(_ event: ControlsPointerEvent) {
        guard enabled else { return }
        updatePointer(event)
        updateState(event)
        guard let camera = object as? any RaycasterCamera else { return }
        raycaster.setFromCamera(pointer, camera)
        let intersections = raycaster.intersectObjects(objects, recursive: recursive)
        if let hitObject = intersections.first?.object {
            if transformGroup {
                selected = findGroup(hitObject)
            } else {
                selected = hitObject
            }
            guard let current = selected else { return }
            worldPosition.setFromMatrixPosition(current.matrixWorld)
            var direction = Vector3()
            object.getWorldDirection(&direction)
            plane.setFromNormalAndCoplanarPoint(direction, worldPosition)
            var hit = Vector3()
            if raycaster.ray.intersectPlane(plane, &hit) != nil {
                intersection.copy(hit)
                if state == ControlState.pan.rawValue {
                    if let parent = current.parent {
                        inverseMatrix.copy(parent.matrixWorld)
                    } else {
                        inverseMatrix.identity()
                    }
                    inverseMatrix.invert()
                    offset.copy(intersection)
                    offset.sub(worldPosition)
                    controlsHost?.setCursor("move")
                    dispatchDrag("dragstart", current)
                } else if state == ControlState.rotate.rawValue {
                    up.set(0, 1, 0)
                    up.applyQuaternion(cameraQuaternion)
                    up.normalize()
                    right.set(1, 0, 0)
                    right.applyQuaternion(cameraQuaternion)
                    right.normalize()
                    controlsHost?.setCursor("move")
                    dispatchDrag("dragstart", current)
                }
            }
        }
        previousPointer.copy(pointer)
    }

    /// Handles a pointer-move event.
    public func handlePointerMove(_ event: ControlsPointerEvent) {
        guard enabled else { return }
        guard let camera = object as? any RaycasterCamera else { return }
        updatePointer(event)
        raycaster.setFromCamera(pointer, camera)

        if let current = selected {
            if state == ControlState.pan.rawValue {
                var hit = Vector3()
                if raycaster.ray.intersectPlane(plane, &hit) != nil {
                    intersection.copy(hit)
                    intersection.sub(offset)
                    intersection.applyMatrix4(inverseMatrix)
                    current.position.copy(intersection)
                    dispatchDrag("drag", current)
                }
            } else if state == ControlState.rotate.rawValue {
                diff.subVectors(pointer, previousPointer)
                diff.multiplyScalar(rotateSpeed)
                current.rotateOnWorldAxis(up, diff.x)
                right.normalize()
                current.rotateOnWorldAxis(right, -diff.y)
                dispatchDrag("drag", current)
            }
            previousPointer.copy(pointer)
        } else {
            if event.pointerType == .mouse || event.pointerType == .pen {
                let intersections = raycaster.intersectObjects(objects, recursive: recursive)
                if let hitObject = intersections.first?.object {
                    var direction = Vector3()
                    self.object.getWorldDirection(&direction)
                    worldPosition.setFromMatrixPosition(hitObject.matrixWorld)
                    plane.setFromNormalAndCoplanarPoint(direction, worldPosition)
                    if hovered !== hitObject && hovered != nil {
                        if let old = hovered {
                            dispatchDrag("hoveroff", old)
                        }
                        controlsHost?.setCursor("auto")
                        hovered = nil
                    }
                    if hovered !== hitObject {
                        dispatchDrag("hoveron", hitObject)
                        controlsHost?.setCursor("pointer")
                        hovered = hitObject
                    }
                } else if let old = hovered {
                    dispatchDrag("hoveroff", old)
                    controlsHost?.setCursor("auto")
                    hovered = nil
                }
            }
        }

        if selected == nil {
            previousPointer.copy(pointer)
        }
    }

    /// Handles a pointer-up event.
    public func handlePointerUp(_ event: ControlsPointerEvent) {
        handlePointerCancel()
    }

    /// Handles a pointer-cancel or pointer-leave event.
    public func handlePointerCancel() {
        guard enabled else { return }
        if let current = selected {
            dispatchDrag("dragend", current)
            selected = nil
        }
        controlsHost?.setCursor(hovered != nil ? "pointer" : "auto")
        state = ControlState.none.rawValue
    }

    /// Handles a pointer-cancel event.
    public func handlePointerCancel(_ event: ControlsPointerEvent) {
        handlePointerCancel()
    }

    /// Handles a pointer-leave event.
    public func handlePointerLeave() {
        handlePointerCancel()
    }

    /// Handles a context-menu event.
    public func handleContextMenu() {}

    // MARK: - Internal state

    private var cameraQuaternion: Quaternion {
        object.quaternion
    }

    private func updatePointer(_ event: ControlsPointerEvent) {
        let rect = controlsBounds
        let left = CGFloat(rect.left)
        let top = CGFloat(rect.top)
        let width = CGFloat(rect.width)
        let height = CGFloat(rect.height)
        pointer.x = (event.clientX - left) / width * 2 - 1
        pointer.y = -(event.clientY - top) / height * 2 + 1
    }

    private func updateState(_ event: ControlsPointerEvent) {
        let action: Int?
        if event.pointerType == .touch {
            action = touches.ONE
        } else {
            switch event.button {
            case 0:
                action = mouseButtons.LEFT
            case 1:
                action = mouseButtons.MIDDLE
            case 2:
                action = mouseButtons.RIGHT
            default:
                action = nil
            }
        }
        let value = action ?? -999
        if value == ControlsMouseAction.pan.rawValue || value == ControlsTouchAction.pan.rawValue {
            state = ControlState.pan.rawValue
        } else if value == ControlsMouseAction.rotate.rawValue || value == ControlsTouchAction.rotate.rawValue {
            state = ControlState.rotate.rawValue
        } else {
            state = ControlState.none.rawValue
        }
    }

    private func dispatchDrag(_ type: String, _ object: Object3D) {
        dispatchEvent(type, ["object": object])
    }

    private func findGroup(_ object: Object3D) -> Object3D? {
        var current: Object3D? = object
        var group: Object3D?
        while let node = current {
            if node is Group {
                group = node
            }
            current = node.parent
        }
        return group
    }
}
