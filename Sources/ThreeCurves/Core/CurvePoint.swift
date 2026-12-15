import CoreGraphics
import ThreeMath

/// A point type returned by a curve.
///
/// `Vector2` and `Vector3` conform to this protocol. It keeps `Curve` generic
/// over its point dimension while sharing the API of 2D and 3D curves.
public protocol CurvePoint: Sendable, Equatable {
    /// Creates a zero point.
    init()

    /// Returns `true` if this point has exactly the same components as `v`.
    func equals(_ v: Self) -> Bool

    /// Returns the Euclidean distance to `v`.
    func distanceTo(_ v: Self) -> CGFloat

    /// Subtracts `v` from this point.
    @discardableResult
    mutating func sub(_ v: Self) -> Self

    /// Normalizes this point to unit length.
    @discardableResult
    mutating func normalize() -> Self
}

extension Vector2: CurvePoint {
    /// Creates a zero 2D vector.
    public init() {
        self.init(0, 0)
    }
}

extension Vector3: CurvePoint {
    /// Creates a zero 3D vector.
    public init() {
        self.init(0, 0, 0)
    }
}
