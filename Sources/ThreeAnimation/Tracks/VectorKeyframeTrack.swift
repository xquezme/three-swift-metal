import CoreGraphics

/// A track for vector keyframe values.
///
/// ```js
/// const track = new THREE.VectorKeyframeTrack( '.position', [ 0, 1 ], [ 0, 0, 0, 1, 2, 3 ] );
/// ```
///
/// ```swift
/// let track = VectorKeyframeTrack(".position", [0, 1], [0, 0, 0, 1, 2, 3])
/// ```
@MainActor
public final class VectorKeyframeTrack: KeyframeTrack {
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
        "vector"
    }
}
