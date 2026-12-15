import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath
import ThreeObjects

/// An alternative implementation of `FlyControls` for first person movement.
///
/// ```js
/// const controls = new FirstPersonControls( camera, renderer.domElement );
/// controls.movementSpeed = 1000;
/// controls.lookSpeed = 0.1;
///
/// function animate() {
/// 	controls.update( delta );
/// 	renderer.render( scene, camera );
/// }
/// ```
///
/// ```swift
/// let controls = FirstPersonControls(camera, host)
/// controls.movementSpeed = 1000
/// controls.lookSpeed = 0.1
///
/// controls.update(1 / 60)
/// ```
@MainActor
open class FirstPersonControls: Controls {
    /// The movement speed.
    public var movementSpeed: CGFloat = 1.0

    /// The look around speed.
    public var lookSpeed: CGFloat = 0.005

    /// Whether look input is active.
    public var activeLook: Bool = true

    /// How quickly movement and look velocity catches up to input.
    public var dampingFactor: CGFloat = 0.1

    /// Whether vertical look is enabled.
    public var lookVertical: Bool = true

    /// Whether the camera automatically moves forward.
    public var autoForward: Bool = false

    /// Whether the camera height influences forward movement speed.
    public var heightSpeed: Bool = false

    /// How much faster the camera moves near `heightMax`.
    public var heightCoef: CGFloat = 1.0

    /// Lower camera height limit used for movement speed adjustment.
    public var heightMin: CGFloat = 0.0

    /// Upper camera height limit used for movement speed adjustment.
    public var heightMax: CGFloat = 1.0

    /// Whether vertical look is constrained by `verticalMin` and `verticalMax`.
    public var constrainVertical: Bool = false

    /// Lower vertical look limit in radians.
    public var verticalMin: CGFloat = 0

    /// Upper vertical look limit in radians.
    public var verticalMax: CGFloat = .pi

    /// Whether a pointer is currently pressed.
    public var mouseDragOn: Bool = false

    private var velocity: Vector3 = Vector3()
    private var pointerX: CGFloat = 0
    private var pointerY: CGFloat = 0
    private var pointerDownX: CGFloat = 0
    private var pointerDownY: CGFloat = 0
    private var pointerCount: Int = 0

    private var keyForward: Bool = false
    private var keyBackward: Bool = false
    private var pointerForward: Bool = false
    private var pointerBackward: Bool = false
    private var moveLeft: Bool = false
    private var moveRight: Bool = false
    private var moveUp: Bool = false
    private var moveDown: Bool = false

    private var lat: CGFloat = 0
    private var lon: CGFloat = 0
    private var lonVelocity: CGFloat = 0
    private var latVelocity: CGFloat = 0

    private var lookDirection: Vector3 = Vector3()
    private var spherical: Spherical = Spherical()
    private var lookTarget: Vector3 = Vector3()
    private var targetPosition: Vector3 = Vector3()
    private var targetVelocity: Vector3 = Vector3()

    /// Creates a first person controls instance.
    public init(_ object: Object3D, _ host: (any ControlsHost)? = nil) {
        super.init(object, host)
        setOrientation()
    }

    open override func connect(_ element: AnyObject) {
        super.connect(element)
    }

    open override func disconnect() {}

    open override func dispose() {
        disconnect()
    }

    /// Rotates the camera toward the given target position.
    @discardableResult
    public func lookAt(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> Self {
        lookTarget.set(x, y, z)
        object.lookAt(lookTarget)
        setOrientation()
        return self
    }

    /// Rotates the camera toward the given target position.
    @discardableResult
    public func lookAt(_ vector: Vector3) -> Self {
        lookTarget.copy(vector)
        object.lookAt(lookTarget)
        setOrientation()
        return self
    }

    /// Updates the camera for the given delta time in seconds.
    open override func update(_ delta: CGFloat = 0) {
        guard enabled else { return }
        var drive: CGFloat = (keyForward ? 1 : 0) - (keyBackward ? 1 : 0)
        var lookMove: CGFloat = (pointerForward ? 1 : 0) - (pointerBackward ? 1 : 0)
        if autoForward && drive == 0 && lookMove == 0 {
            lookMove = 1
        }
        var forwardSpeed = movementSpeed
        if heightSpeed {
            let y = MathUtils.clamp(object.position.y, heightMin, heightMax)
            forwardSpeed += (y - heightMin) * heightCoef
        }
        let yaw = MathUtils.degToRad(lon)
        let sinYaw = sin(yaw)
        let cosYaw = cos(yaw)
        var strafe: CGFloat = (moveRight ? 1 : 0) - (moveLeft ? 1 : 0)
        var climb: CGFloat = (moveUp ? 1 : 0) - (moveDown ? 1 : 0)
        let keyScale = 1 / Swift.max(1, (strafe * strafe + climb * climb + drive * drive).squareRoot())
        strafe *= movementSpeed * keyScale
        climb *= movementSpeed * keyScale
        drive *= (drive > 0 ? forwardSpeed : movementSpeed) * keyScale
        targetVelocity.set(
            sinYaw * drive - cosYaw * strafe,
            climb,
            cosYaw * drive + sinYaw * strafe,
        )
        if lookMove != 0 {
            lookDirection.set(0, 0, -1)
            lookDirection.applyQuaternion(object.quaternion)
            targetVelocity.addScaledVector(
                lookDirection,
                lookMove * (lookMove > 0 ? forwardSpeed : movementSpeed),
            )
        }
        velocity.lerp(targetVelocity, dampingFactor)
        object.position.addScaledVector(velocity, delta)
        var verticalLookRatio: CGFloat = 1
        if constrainVertical {
            verticalLookRatio = .pi / (verticalMax - verticalMin)
        }
        let targetLon = (mouseDragOn && activeLook) ? -pointerX * lookSpeed : 0
        let targetLat =
            (mouseDragOn && activeLook && lookVertical)
            ? -pointerY * lookSpeed * verticalLookRatio
            : 0
        lonVelocity = MathUtils.lerp(lonVelocity, targetLon, dampingFactor)
        latVelocity = MathUtils.lerp(latVelocity, targetLat, dampingFactor)
        lon += lonVelocity * delta
        lat += latVelocity * delta
        lat = Swift.max(-85, Swift.min(85, lat))
        var phi = MathUtils.degToRad(90 - lat)
        let theta = MathUtils.degToRad(lon)
        if constrainVertical {
            phi = MathUtils.mapLinear(phi, 0, .pi, verticalMin, verticalMax)
        }
        targetPosition.setFromSphericalCoords(1, phi, theta)
        targetPosition.add(object.position)
        object.lookAt(targetPosition)
    }

    private func setOrientation() {
        lookDirection.set(0, 0, -1)
        lookDirection.applyQuaternion(object.quaternion)
        spherical.setFromVector3(lookDirection)
        lat = 90 - MathUtils.radToDeg(spherical.phi)
        lon = MathUtils.radToDeg(spherical.theta)
    }

    /// Former resize handler retained for API compatibility.
    @available(*, deprecated, message: "handleResize() has been removed.")
    public func handleResize() {}

    // MARK: - Public event handler adaptation

    /// Handles a pointer-down event.
    public func handlePointerDown(_ event: ControlsPointerEvent) {
        controlsHost?.setPointerCapture(event.pointerId)
        pointerCount += 1
        if event.pointerType == .touch {
            pointerForward = pointerCount == 1
            pointerBackward = pointerCount >= 2
        } else {
            switch event.button {
            case 0:
                if !keyForward && !keyBackward { pointerForward = true }
            case 2:
                if !keyForward && !keyBackward { pointerBackward = true }
            default:
                break
            }
        }
        pointerDownX = event.pageX
        pointerDownY = event.pageY
        pointerX = 0
        pointerY = 0
        mouseDragOn = true
    }

    /// Handles a pointer-up event.
    public func handlePointerUp(_ event: ControlsPointerEvent) {
        if !mouseDragOn { return }
        controlsHost?.releasePointerCapture(event.pointerId)
        pointerCount -= 1
        if event.pointerType == .touch {
            pointerForward = pointerCount == 1
            pointerBackward = false
        } else {
            switch event.button {
            case 0:
                pointerForward = false
            case 2:
                pointerBackward = false
            default:
                break
            }
        }
        pointerX = 0
        pointerY = 0
        if pointerCount == 0 {
            mouseDragOn = false
        }
    }

    /// Handles a pointer-cancel event.
    public func handlePointerCancel(_ event: ControlsPointerEvent) {
        handlePointerUp(event)
    }

    /// Handles a pointer-move event.
    public func handlePointerMove(_ event: ControlsPointerEvent) {
        guard mouseDragOn else { return }
        pointerX = event.pageX - pointerDownX
        pointerY = event.pageY - pointerDownY
    }

    /// Handles a key-down event.
    public func handleKeyDown(_ event: ControlsKeyEvent) {
        switch event.code {
        case "ArrowUp", "KeyW":
            keyForward = true
        case "ArrowLeft", "KeyA":
            moveLeft = true
        case "ArrowDown", "KeyS":
            keyBackward = true
        case "ArrowRight", "KeyD":
            moveRight = true
        case "KeyR":
            moveUp = true
        case "KeyF":
            moveDown = true
        default:
            break
        }
    }

    /// Handles a key-up event.
    public func handleKeyUp(_ event: ControlsKeyEvent) {
        switch event.code {
        case "ArrowUp", "KeyW":
            keyForward = false
        case "ArrowLeft", "KeyA":
            moveLeft = false
        case "ArrowDown", "KeyS":
            keyBackward = false
        case "ArrowRight", "KeyD":
            moveRight = false
        case "KeyR":
            moveUp = false
        case "KeyF":
            moveDown = false
        default:
            break
        }
    }

    /// Handles a context-menu event.
    public func handleContextMenu() {}
}
