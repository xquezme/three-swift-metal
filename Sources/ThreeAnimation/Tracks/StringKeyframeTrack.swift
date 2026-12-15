import CoreGraphics

/// A track for string keyframe values.
///
/// ```js
/// const track = new THREE.StringKeyframeTrack( '.name', [ 0, 1 ], [ 'foo', 'bar' ] );
/// ```
///
/// ```swift
/// let track = StringKeyframeTrack(".name", [0, 1], ["foo", "bar"])
/// ```
@MainActor
public final class StringKeyframeTrack: KeyframeTrack {
    /// The keyframe values.
    public var values: [String] {
        get {
            if case .strings(let values) = _values { return values }
            return []
        }
        set {
            _values = .strings(newValue)
        }
    }

    public init(_ name: String, _ times: [CGFloat], _ values: [String]) {
        super.init(name: name, times: times, storage: .strings(values), interpolation: .discrete)
    }

    public required init() {
        super.init()
    }

    public override var ValueTypeName: String {
        "string"
    }

    public override class var DefaultInterpolation: InterpolationMode {
        .discrete
    }

    public override class var supportedInterpolations: [InterpolationMode] {
        [.discrete]
    }
}
