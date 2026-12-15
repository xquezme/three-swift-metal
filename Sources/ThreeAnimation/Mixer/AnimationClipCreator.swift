import CoreGraphics
import Foundation
import ThreeMath

/// Factory methods for common procedural animation clips.
///
/// ```js
/// const clip = AnimationClipCreator.CreateRotationAnimation( 100, 'y' );
/// ```
///
/// ```swift
/// let clip = AnimationClipCreator.CreateRotationAnimation(100, "y")
/// ```
@MainActor
public enum AnimationClipCreator {
    /// Creates a rotation animation around one axis.
    public static func CreateRotationAnimation(_ period: CGFloat, _ axis: String = "x") -> AnimationClip {
        let times: [CGFloat] = [0, period]
        let values: [CGFloat] = [0, 360]
        let track = NumberKeyframeTrack(".rotation[\(axis)]", times, values)
        return AnimationClip("", period, [track])
    }

    /// Creates a scale animation along one axis.
    public static func CreateScaleAxisAnimation(_ period: CGFloat, _ axis: String = "x") -> AnimationClip {
        let times: [CGFloat] = [0, period]
        let values: [CGFloat] = [0, 1]
        let track = NumberKeyframeTrack(".scale[\(axis)]", times, values)
        return AnimationClip("", period, [track])
    }

    /// Creates a random positional shake animation.
    public static func CreateShakeAnimation(_ duration: CGFloat, _ shakeScale: Vector3) -> AnimationClip {
        var times: [CGFloat] = []
        var values: [CGFloat] = []
        var tmp = Vector3()
        let count = Int(duration * 10)
        for i in 0..<count {
            times.append(CGFloat(i) / 10)
            tmp.set(
                CGFloat.random(in: -1...1),
                CGFloat.random(in: -1...1),
                CGFloat.random(in: -1...1),
            )
            tmp.multiply(shakeScale)
            values.append(contentsOf: [tmp.x, tmp.y, tmp.z])
        }
        let track = VectorKeyframeTrack(".position", times, values)
        return AnimationClip("", duration, [track])
    }

    /// Creates a random uniform pulse animation.
    public static func CreatePulsationAnimation(_ duration: CGFloat, _ pulseScale: Vector3) -> AnimationClip {
        var times: [CGFloat] = []
        var values: [CGFloat] = []
        var tmp = Vector3()
        let count = Int(duration * 10)
        for i in 0..<count {
            times.append(CGFloat(i) / 10)
            let scaleFactor = CGFloat.random(in: 0...1)
            tmp.set(scaleFactor * pulseScale.x, scaleFactor * pulseScale.y, scaleFactor * pulseScale.z)
            values.append(contentsOf: [tmp.x, tmp.y, tmp.z])
        }
        let track = VectorKeyframeTrack(".scale", times, values)
        return AnimationClip("", duration, [track])
    }

    /// Creates a visibility toggle animation.
    public static func CreateVisibilityAnimation(_ duration: CGFloat) -> AnimationClip {
        let times: [CGFloat] = [0, duration / 2, duration]
        let values: [Bool] = [true, false, true]
        let track = BooleanKeyframeTrack(".visible", times, values)
        return AnimationClip("", duration, [track])
    }

    /// Creates a material color animation from a sequence of colors.
    public static func CreateMaterialColorAnimation(_ duration: CGFloat, _ colors: [Color]) -> AnimationClip {
        var times: [CGFloat] = []
        var values: [CGFloat] = []
        let timeStep = colors.count > 1 ? duration / CGFloat(colors.count - 1) : 0
        for (i, color) in colors.enumerated() {
            times.append(CGFloat(i) * timeStep)
            values.append(contentsOf: [color.r, color.g, color.b])
        }
        let track = ColorKeyframeTrack(".material.color", times, values)
        return AnimationClip("", duration, [track])
    }
}
