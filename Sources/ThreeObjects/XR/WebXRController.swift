import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// A pose for an XR controller space or hand joint.
@ThreeMemberwiseInit
public struct WebXRPose: Sendable, Equatable {
    /// The world-space transform matrix.
    @ThreeInit(default: Matrix4())
    public var transform: Matrix4
    /// The optional linear velocity.
    @ThreeInit(default: nil)
    public var linearVelocity: Vector3?
    /// The optional angular velocity.
    @ThreeInit(default: nil)
    public var angularVelocity: Vector3?
    /// The optional joint radius.
    @ThreeInit(default: nil)
    public var radius: CGFloat?
}

/// Input state attached to a hand controller space.
@ThreeMemberwiseInit
public struct WebXRInputState: Sendable, Equatable {
    /// Whether the hand is currently pinching.
    @ThreeInit(default: false)
    public var pinching: Bool
}

/// A group representing one coordinate space of an XR controller.
@MainActor
public final class WebXRControllerSpace: Group {
    /// Hand joint groups keyed by joint name.
    public var joints: [String: Group] = [:]
    /// Pinch and gesture input state.
    public var inputState = WebXRInputState()
    /// Whether linear velocity data is available.
    public var hasLinearVelocity = false
    /// The latest linear velocity.
    public var linearVelocity = Vector3()
    /// Whether angular velocity data is available.
    public var hasAngularVelocity = false
    /// The latest angular velocity.
    public var angularVelocity = Vector3()
    /// Whether grip update events are dispatched.
    public var eventsEnabled = false
    /// The joint radius for hand joint spaces.
    public var jointRadius: CGFloat = 0
    /// The Three.js joint name for hand joint spaces.
    public var jointName = ""
    /// The handedness label of the input source (`"left"`, `"right"`, or `"none"`).
    public var handedness = "none"
}

/// A typed XR input source consumed by `WebXRController`.
@ThreeMemberwiseInit
public struct WebXRInputSource: Sendable, Equatable {
    /// The handedness label (`"left"`, `"right"`, or `"none"`).
    @ThreeInit(default: "none")
    public var handedness: String
    /// Whether the source exposes hand joints.
    @ThreeInit(default: false)
    public var hasHand: Bool
    /// The target ray pose.
    @ThreeInit(default: nil)
    public var targetRayPose: WebXRPose?
    /// The grip pose.
    @ThreeInit(default: nil)
    public var gripPose: WebXRPose?
    /// Hand joint poses keyed by joint name.
    @ThreeInit(default: [:])
    public var jointPoses: [String: WebXRPose]
    /// Whether the session visibility is blurred.
    @ThreeInit(default: false)
    public var isVisibilityBlurred: Bool
    /// The input profile name reported by the XR input source.
    @ThreeInit(default: "")
    public var profile: String
    /// The target ray mode (`"tracked-pointer"`, `"gaze"`, or `"screen"`).
    @ThreeInit(default: "tracked-pointer")
    public var targetRayMode: String
    /// Whether a gamepad is attached to the input source.
    @ThreeInit(default: false)
    public var hasGamepad: Bool
}

/// A controller with target-ray, grip, and hand coordinate spaces.
///
/// ```js
/// const controller = new THREE.WebXRController();
/// const grip = controller.getGripSpace();
/// ```
///
/// ```swift
/// let controller = WebXRController()
/// let grip = controller.getGripSpace()
/// ```
@MainActor
public final class WebXRController {
    private var targetRaySpace: WebXRControllerSpace?
    private var gripSpace: WebXRControllerSpace?
    private var handSpace: WebXRControllerSpace?

    public init() {}

    /// Returns the hand space group, creating it on demand.
    public func getHandSpace() -> WebXRControllerSpace {
        if let handSpace { return handSpace }
        let hand = WebXRControllerSpace()
        hand.matrixAutoUpdate = false
        hand.visible = false
        handSpace = hand
        return hand
    }

    /// Returns the target ray space group, creating it on demand.
    public func getTargetRaySpace() -> WebXRControllerSpace {
        if let targetRaySpace { return targetRaySpace }
        let targetRay = WebXRControllerSpace()
        targetRay.matrixAutoUpdate = false
        targetRay.visible = false
        targetRaySpace = targetRay
        return targetRay
    }

    /// Returns the grip space group, creating it on demand.
    public func getGripSpace() -> WebXRControllerSpace {
        if let gripSpace { return gripSpace }
        let grip = WebXRControllerSpace()
        grip.matrixAutoUpdate = false
        grip.visible = false
        grip.eventsEnabled = false
        gripSpace = grip
        return grip
    }

    /// Dispatches an event to every created controller space.
    @discardableResult
    public func dispatchEvent(_ event: Event) -> WebXRController {
        targetRaySpace?.dispatchEvent(event)
        gripSpace?.dispatchEvent(event)
        handSpace?.dispatchEvent(event)
        return self
    }

    /// Connects the controller to an input source and dispatches a connected event.
    @discardableResult
    public func connect(_ inputSource: WebXRInputSource? = nil) -> WebXRController {
        if let inputSource, inputSource.hasHand, let hand = handSpace {
            for name in inputSource.jointPoses.keys {
                _ = handJoint(hand, name: name)
            }
        }
        var details: [String: Any] = [:]
        if let inputSource { details["data"] = inputSource }
        dispatchEvent(Event("connected", details: details))
        return self
    }

    /// Disconnects the controller and hides its spaces.
    @discardableResult
    public func disconnect(_ inputSource: WebXRInputSource? = nil) -> WebXRController {
        var details: [String: Any] = [:]
        if let inputSource { details["data"] = inputSource }
        dispatchEvent(Event("disconnected", details: details))
        targetRaySpace?.visible = false
        gripSpace?.visible = false
        handSpace?.visible = false
        return self
    }

    /// Updates the controller spaces from an input source pose.
    @discardableResult
    public func update(_ inputSource: WebXRInputSource?) -> WebXRController {
        guard let inputSource, !inputSource.isVisibilityBlurred else {
            targetRaySpace?.visible = false
            gripSpace?.visible = false
            handSpace?.visible = false
            return self
        }

        var targetRayPose = inputSource.targetRayPose
        if handSpace != nil, inputSource.hasHand {
            updateHand(inputSource)
        } else if let grip = gripSpace, let pose = inputSource.gripPose {
            apply(pose, to: grip)
            if pose.linearVelocity != nil { grip.hasLinearVelocity = true } else { grip.hasLinearVelocity = false }
            if let linear = pose.linearVelocity { grip.linearVelocity.copy(linear) }
            if pose.angularVelocity != nil { grip.hasAngularVelocity = true } else { grip.hasAngularVelocity = false }
            if let angular = pose.angularVelocity { grip.angularVelocity.copy(angular) }
            if grip.eventsEnabled {
                grip.dispatchEvent(Event("gripUpdated", details: ["data": inputSource]))
            }
        }

        if targetRayPose == nil, inputSource.hasHand == false {
            targetRayPose = inputSource.gripPose
        }
        if let targetRay = targetRaySpace, let pose = targetRayPose {
            apply(pose, to: targetRay)
            if pose.linearVelocity != nil {
                targetRay.hasLinearVelocity = true
            } else {
                targetRay.hasLinearVelocity = false
            }
            if let linear = pose.linearVelocity { targetRay.linearVelocity.copy(linear) }
            if pose.angularVelocity != nil {
                targetRay.hasAngularVelocity = true
            } else {
                targetRay.hasAngularVelocity = false
            }
            if let angular = pose.angularVelocity { targetRay.angularVelocity.copy(angular) }
            dispatchEvent(Event("move"))
        }

        targetRaySpace?.visible = targetRayPose != nil
        gripSpace?.visible = inputSource.gripPose != nil
        handSpace?.visible = inputSource.hasHand
        return self
    }

    private func updateHand(_ inputSource: WebXRInputSource) {
        guard let hand = handSpace else { return }
        for (name, pose) in inputSource.jointPoses {
            let joint = handJoint(hand, name: name)
            apply(pose, to: joint)
            joint.jointRadius = pose.radius ?? 0
            joint.visible = true
        }
        if let indexTip = hand.joints["index-finger-tip"], let thumbTip = hand.joints["thumb-tip"] {
            let distance = indexTip.position.distanceTo(thumbTip.position)
            let threshold: CGFloat = 0.005
            if hand.inputState.pinching && distance > 0.02 + threshold {
                hand.inputState.pinching = false
                dispatchEvent(Event("pinchend", details: ["handedness": inputSource.handedness, "target": self]))
            } else if !hand.inputState.pinching && distance <= 0.02 - threshold {
                hand.inputState.pinching = true
                dispatchEvent(Event("pinchstart", details: ["handedness": inputSource.handedness, "target": self]))
            }
        }
    }

    private func handJoint(_ hand: WebXRControllerSpace, name: String) -> WebXRControllerSpace {
        if let existing = hand.joints[name] as? WebXRControllerSpace {
            return existing
        }
        let joint = WebXRControllerSpace()
        joint.matrixAutoUpdate = false
        joint.visible = false
        joint.jointName = name
        hand.joints[name] = joint
        hand.add(joint)
        return joint
    }

    private func apply(_ pose: WebXRPose, to space: WebXRControllerSpace) {
        var matrix = pose.transform
        var position = Vector3()
        var quaternion = Quaternion()
        var scale = Vector3()
        matrix.decompose(&position, &quaternion, &scale)
        space.position.copy(position)
        space.quaternion.copy(quaternion)
        space.scale.copy(scale)
        space.matrix.copy(matrix)
        space.matrixWorldNeedsUpdate = true
    }
}
