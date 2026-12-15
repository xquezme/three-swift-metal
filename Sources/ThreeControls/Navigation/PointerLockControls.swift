import CoreGraphics
import ThreeCore
import ThreeMath
import ThreeObjects

/// Controls for first person 3D games using a pointer lock model.
///
/// ```js
/// const controls = new PointerLockControls( camera, document.body );
/// controls.addEventListener( 'lock', function () {
/// 	menu.style.display = 'none';
/// } );
/// ```
///
/// ```swift
/// let controls = PointerLockControls(camera, host)
/// controls.addEventListener("lock") { event in
///     // update menu visibility
/// }
/// ```
@MainActor
open class PointerLockControls: Controls {
    private let mouseSensitivity: CGFloat = 0.002
    private let halfPi: CGFloat = .pi / 2

    /// Whether the controls are locked.
    public var isLocked: Bool = false

    /// Camera pitch lower limit in radians.
    public var minPolarAngle: CGFloat = 0

    /// Camera pitch upper limit in radians.
    public var maxPolarAngle: CGFloat = .pi

    /// Multiplier for how much pointer movement influences camera rotation.
    public var pointerSpeed: CGFloat = 1.0

    private var euler: Euler = Euler(0, 0, 0, .yxz)
    private var vector: Vector3 = Vector3()

    /// Creates a pointer lock controls instance.
    public init(_ object: Object3D, _ host: (any ControlsHost)? = nil) {
        super.init(object, host)
    }

    open override func connect(_ element: AnyObject) {
        super.connect(element)
    }

    open override func disconnect() {}

    open override func dispose() {
        disconnect()
    }

    /// Returns the object managed by the controls.
    public func getObject() -> Object3D {
        object
    }

    /// Returns the look direction of the camera.
    @discardableResult
    public func getDirection(_ target: inout Vector3) -> Vector3 {
        target.set(0, 0, -1)
        target.applyQuaternion(object.quaternion)
        return target
    }

    /// Returns the look direction of the camera.
    public func getDirection() -> Vector3 {
        var target = Vector3()
        return getDirection(&target)
    }

    /// Moves the camera forward parallel to the xz-plane.
    public func moveForward(_ distance: CGFloat) {
        guard enabled else { return }
        let camera = object
        vector.setFromMatrixColumn(camera.matrix, 0)
        vector.crossVectors(camera.up, vector)
        camera.position.addScaledVector(vector, distance)
    }

    /// Moves the camera sideways parallel to the xz-plane.
    public func moveRight(_ distance: CGFloat) {
        guard enabled else { return }
        let camera = object
        vector.setFromMatrixColumn(camera.matrix, 0)
        camera.position.addScaledVector(vector, distance)
    }

    /// Requests pointer lock on the host.
    public func lock(unadjustedMovement: Bool = false) {
        controlsHost?.requestPointerLock(unadjustedMovement: unadjustedMovement)
    }

    /// Releases pointer lock on the host.
    public func unlock() {
        controlsHost?.exitPointerLock()
    }

    // MARK: - Public event handler adaptation

    /// Handles a pointer-move event with pointer lock movement deltas.
    public func handlePointerMove(_ event: ControlsPointerEvent) {
        guard enabled, isLocked else { return }
        let camera = object
        euler.setFromQuaternion(camera.quaternion)
        euler.y -= event.movementX * mouseSensitivity * pointerSpeed
        euler.x -= event.movementY * mouseSensitivity * pointerSpeed
        euler.x = Swift.max(
            halfPi - maxPolarAngle,
            Swift.min(halfPi - minPolarAngle, euler.x),
        )
        var quaternion = camera.quaternion
        quaternion.setFromEuler(euler)
        camera.quaternion = quaternion
        dispatchEvent("change")
    }

    /// Handles a mouse-move event with pointer lock movement deltas.
    public func handleMouseMove(_ event: ControlsPointerEvent) {
        handlePointerMove(event)
    }

    /// Handles a pointer lock state change.
    public func handlePointerLockChange() {
        let locked = controlsHost?.isPointerLocked ?? false
        handlePointerLockChange(locked)
    }

    /// Handles a pointer lock state change with an explicit locked state.
    public func handlePointerLockChange(_ locked: Bool) {
        if locked {
            dispatchEvent("lock")
            isLocked = true
        } else {
            dispatchEvent("unlock")
            isLocked = false
        }
    }

    /// Handles a pointer lock error.
    public func handlePointerLockError() {}
}
