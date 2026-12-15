import CoreGraphics

/// A track for numeric keyframe values.
///
/// ```js
/// const track = new THREE.NumberKeyframeTrack( '.material.opacity', [ 0, 1 ], [ 0, 0.5 ] );
/// ```
///
/// ```swift
/// let track = NumberKeyframeTrack(".material.opacity", [0, 1], [0, 0.5])
/// ```
@MainActor
public final class NumberKeyframeTrack: KeyframeTrack {
    /// The keyframe values.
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
        "number"
    }
}
