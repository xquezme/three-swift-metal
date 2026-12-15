import ThreeMacros
import ThreeMath

/// The loop mode of an animation action.
///
/// ```js
/// action.setLoop( THREE.LoopPingPong, 3 );
/// ```
///
/// ```swift
/// action.setLoop(LoopPingPong, 3)
/// ```
public enum LoopMode: Int, Sendable, Hashable {
    case once = 2200
    case `repeat` = 2201
    case pingPong = 2202
}

/// Plays the animation once.
public let LoopOnce: LoopMode = .once

/// Replays the animation from the start after reaching its end.
public let LoopRepeat: LoopMode = .repeat

/// Alternates between playing forward and backward.
public let LoopPingPong: LoopMode = .pingPong

/// The interpolation mode used by a keyframe track.
///
/// ```js
/// const track = new THREE.NumberKeyframeTrack( '.opacity', [ 0, 1 ], [ 0, 1 ], THREE.InterpolateSmooth );
/// ```
///
/// ```swift
/// let track = NumberKeyframeTrack(".opacity", [0, 1], [0, 1], .smooth)
/// ```
public enum InterpolationMode: Int, Sendable, Hashable {
    case discrete = 2300
    case linear = 2301
    case smooth = 2302
    case bezier = 2303
}

/// Holds the value of the preceding keyframe.
public let InterpolateDiscrete: InterpolationMode = .discrete

/// Linearly blends neighboring keyframe values.
public let InterpolateLinear: InterpolationMode = .linear

/// Smoothly interpolates keyframe values with a cubic spline.
public let InterpolateSmooth: InterpolationMode = .smooth

/// Interpolates keyframe values with cubic Bezier curves and tangent data.
public let InterpolateBezier: InterpolationMode = .bezier

/// How an animation is blended with other active actions.
public enum AnimationBlendMode: Int, Sendable, Hashable {
    case normal = 2500
    case additive = 2501
}

/// Blends animation values normally.
public let NormalAnimationBlendMode: AnimationBlendMode = .normal

/// Adds deltas to the bound properties.
public let AdditiveAnimationBlendMode: AnimationBlendMode = .additive

/// An error raised by the animation module.
///
/// ```js
/// throw new Error( 'THREE.KeyframeTrack: no keyframes in track named opacity' );
/// ```
///
/// ```swift
/// throw AnimationError("THREE.KeyframeTrack: no keyframes in track named opacity")
/// ```
@ThreeMemberwiseInit
public struct AnimationError: Error, Sendable, Equatable, CustomStringConvertible {
    /// The error message.
    @ThreeInit(label: "_")
    public let message: String

    public var description: String {
        message
    }
}
