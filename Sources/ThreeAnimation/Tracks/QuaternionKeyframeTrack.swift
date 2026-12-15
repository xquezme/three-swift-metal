import CoreGraphics
import ThreeMath

/// A track for quaternion keyframe values.
///
/// ```js
/// const track = new THREE.QuaternionKeyframeTrack( '.quaternion', [ 0, 1 ], [ 0, 0, 0, 1, 0, 0, 1, 0 ] );
/// ```
///
/// ```swift
/// let track = QuaternionKeyframeTrack(".quaternion", [0, 1], [0, 0, 0, 1, 0, 0, 1, 0])
/// ```
@MainActor
public final class QuaternionKeyframeTrack: KeyframeTrack {
    /// The keyframe values stored as a flat array.
    public var values: [CGFloat] {
        get {
            if case .floats(let values) = _values { return values }
            return []
        }
        set {
            _values = .floats(newValue)
        }
    }

    public override init(
        _ name: String,
        _ times: [CGFloat],
        _ values: [CGFloat],
        _ interpolation: InterpolationMode? = nil,
    ) {
        super.init(name: name, times: times, storage: .floats(values), interpolation: interpolation)
    }

    public required init() {
        super.init()
    }

    public override var ValueTypeName: String {
        "quaternion"
    }

    public override class var supportedInterpolations: [InterpolationMode] {
        [.discrete, .linear, .bezier]
    }

    public override func createInterpolant(_ result: [CGFloat]? = nil) -> any Interpolant {
        if getInterpolation() == .linear {
            return QuaternionLinearInterpolant(times, numericValues, getValueSize(), result)
        }
        return super.createInterpolant(result)
    }

    override func makeLinearInterpolant(
        _ times: [CGFloat],
        _ values: [CGFloat],
        _ stride: Int,
        _ result: [CGFloat]?,
    ) -> any Interpolant {
        QuaternionLinearInterpolant(times, values, stride, result)
    }
}
