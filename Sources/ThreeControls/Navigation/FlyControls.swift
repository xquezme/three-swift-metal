import CoreGraphics
import ThreeCore
import ThreeMath
import ThreeObjects

/// Controls that enable navigation similar to fly modes in DCC tools.
///
/// The camera can be freely transformed in 3D space without a target.
///
/// ```js
/// const controls = new FlyControls( camera, renderer.domElement );
/// controls.movementSpeed = 1000;
/// controls.rollSpeed = Math.PI / 24;
///
/// function animate() {
/// 	controls.update( delta );
/// 	renderer.render( scene, camera );
/// }
/// ```
///
/// ```swift
/// let controls = FlyControls(camera, host)
/// controls.movementSpeed = 1000
/// controls.rollSpeed = .pi / 24
///
/// controls.update(1 / 60)
/// ```
@MainActor
open class FlyControls: Controls {
    private struct MoveState {
        var up: CGFloat = 0
        var down: CGFloat = 0
        var left: CGFloat = 0
        var right: CGFloat = 0
        var forward: CGFloat = 0
        var back: CGFloat = 0
        var pitchUp: CGFloat = 0
        var pitchDown: CGFloat = 0
        var yawLeft: CGFloat = 0
        var yawRight: CGFloat = 0
        var rollLeft: CGFloat = 0
        var rollRight: CGFloat = 0
    }

    private let eps: CGFloat = 0.000001

    /// The movement speed.
    public var movementSpeed: CGFloat = 1.0

    /// The rotation speed.
    public var rollSpeed: CGFloat = 0.005

    /// Whether looking around requires a drag interaction.
    public var dragToLook: Bool = false

    /// Whether the camera automatically moves forward when initially translated.
    public var autoForward: Bool = false

    /// The temporary speed multiplier used while a shift key is held.
    public var movementSpeedMultiplier: CGFloat = 1

    private var moveState: MoveState = MoveState()
    private var moveVector: Vector3 = Vector3()
    private var rotationVector: Vector3 = Vector3()
    private var lastQuaternion: Quaternion = Quaternion()
    private var lastPosition: Vector3 = Vector3()
    private var status: Int = 0
    private var tmpQuaternion: Quaternion = Quaternion()

    /// Creates a fly controls instance.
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

    /// Updates the camera for the given delta time in seconds.
    open override func update(_ delta: CGFloat = 0) {
        guard enabled else { return }
        let moveMult = delta * movementSpeed
        let rotMult = delta * rollSpeed
        object.translateX(moveVector.x * moveMult)
        object.translateY(moveVector.y * moveMult)
        object.translateZ(moveVector.z * moveMult)
        tmpQuaternion.set(
            rotationVector.x * rotMult,
            rotationVector.y * rotMult,
            rotationVector.z * rotMult,
            1,
        )
        tmpQuaternion.normalize()
        var quaternion = object.quaternion
        quaternion.multiply(tmpQuaternion)
        object.quaternion = quaternion
        if lastPosition.distanceToSquared(object.position) > eps
            || 8 * (1 - lastQuaternion.dot(object.quaternion)) > eps
        {
            dispatchEvent("change")
            lastQuaternion.copy(object.quaternion)
            lastPosition.copy(object.position)
        }
    }

    // MARK: - Public event handler adaptation

    /// Handles a key-down event.
    public func handleKeyDown(_ event: ControlsKeyEvent) {
        if event.altKey || !enabled {
            return
        }
        switch event.code {
        case "ShiftLeft", "ShiftRight":
            movementSpeedMultiplier = 0.1
        case "KeyW":
            moveState.forward = 1
        case "KeyS":
            moveState.back = 1
        case "KeyA":
            moveState.left = 1
        case "KeyD":
            moveState.right = 1
        case "KeyR":
            moveState.up = 1
        case "KeyF":
            moveState.down = 1
        case "ArrowUp":
            moveState.pitchUp = 1
        case "ArrowDown":
            moveState.pitchDown = 1
        case "ArrowLeft":
            moveState.yawLeft = 1
        case "ArrowRight":
            moveState.yawRight = 1
        case "KeyQ":
            moveState.rollLeft = 1
        case "KeyE":
            moveState.rollRight = 1
        default:
            break
        }
        updateMovementVector()
        updateRotationVector()
    }

    /// Handles a key-up event.
    public func handleKeyUp(_ event: ControlsKeyEvent) {
        guard enabled else { return }
        switch event.code {
        case "ShiftLeft", "ShiftRight":
            movementSpeedMultiplier = 1
        case "KeyW":
            moveState.forward = 0
        case "KeyS":
            moveState.back = 0
        case "KeyA":
            moveState.left = 0
        case "KeyD":
            moveState.right = 0
        case "KeyR":
            moveState.up = 0
        case "KeyF":
            moveState.down = 0
        case "ArrowUp":
            moveState.pitchUp = 0
        case "ArrowDown":
            moveState.pitchDown = 0
        case "ArrowLeft":
            moveState.yawLeft = 0
        case "ArrowRight":
            moveState.yawRight = 0
        case "KeyQ":
            moveState.rollLeft = 0
        case "KeyE":
            moveState.rollRight = 0
        default:
            break
        }
        updateMovementVector()
        updateRotationVector()
    }

    /// Handles a pointer-down event.
    public func handlePointerDown(_ event: ControlsPointerEvent) {
        guard enabled else { return }
        if dragToLook {
            status += 1
        } else {
            switch event.button {
            case 0:
                moveState.forward = 1
            case 2:
                moveState.back = 1
            default:
                break
            }
            updateMovementVector()
        }
    }

    /// Handles a pointer-move event.
    public func handlePointerMove(_ event: ControlsPointerEvent) {
        guard enabled else { return }
        if !dragToLook || status > 0 {
            let container = controlsBounds
            let halfWidth = container.width / 2
            let halfHeight = container.height / 2
            moveState.yawLeft = CGFloat(-((CGFloat(event.pageX) - container.left) - halfWidth) / halfWidth)
            moveState.pitchDown = CGFloat(((CGFloat(event.pageY) - container.top) - halfHeight) / halfHeight)
            updateRotationVector()
        }
    }

    /// Handles a pointer-up event.
    public func handlePointerUp(_ event: ControlsPointerEvent) {
        guard enabled else { return }
        if dragToLook {
            status -= 1
            moveState.yawLeft = 0
            moveState.pitchDown = 0
        } else {
            switch event.button {
            case 0:
                moveState.forward = 0
            case 2:
                moveState.back = 0
            default:
                break
            }
            updateMovementVector()
        }
        updateRotationVector()
    }

    /// Handles a pointer-cancel event.
    public func handlePointerCancel() {
        guard enabled else { return }
        if dragToLook {
            status = 0
            moveState.yawLeft = 0
            moveState.pitchDown = 0
        } else {
            moveState.forward = 0
            moveState.back = 0
            updateMovementVector()
        }
        updateRotationVector()
    }

    /// Handles a context-menu event.
    public func handleContextMenu() {}

    // MARK: - Input vectors

    private func updateMovementVector() {
        let forward: CGFloat = (moveState.forward != 0 || (autoForward && moveState.back == 0)) ? 1 : 0
        moveVector.x = -moveState.left + moveState.right
        moveVector.y = -moveState.down + moveState.up
        moveVector.z = -forward + moveState.back
    }

    private func updateRotationVector() {
        rotationVector.x = -moveState.pitchDown + moveState.pitchUp
        rotationVector.y = -moveState.yawRight + moveState.yawLeft
        rotationVector.z = -moveState.rollRight + moveState.rollLeft
    }
}
