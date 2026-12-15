import CoreGraphics

/// A track for color keyframe values.
///
/// ```js
/// const track = new THREE.ColorKeyframeTrack( '.material.color', [ 0, 1 ], [ 0, 0, 0, 1, 0, 0 ] );
/// ```
///
/// ```swift
/// let track = ColorKeyframeTrack(".material.color", [0, 1], [0, 0, 0, 1, 0, 0])
/// ```
@MainActor
public final class ColorKeyframeTrack: KeyframeTrack {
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
        "color"
    }
}
