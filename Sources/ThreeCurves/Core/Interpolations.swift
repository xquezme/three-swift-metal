import CoreGraphics
import Foundation

/// Spline and Bezier interpolation functions used by the built-in curves.
///
/// ```js
/// const value = THREE.CubicBezier( 0.5, 0, 1, 2, 3 );
/// ```
///
/// ```swift
/// let value = Interpolations.CubicBezier(0.5, 0, 1, 2, 3)
/// ```
public enum Interpolations: Sendable {
    /// Computes a point on a Catmull-Rom spline.
    public static func CatmullRom(
        _ t: CGFloat,
        _ p0: CGFloat,
        _ p1: CGFloat,
        _ p2: CGFloat,
        _ p3: CGFloat,
    ) -> CGFloat {
        let v0 = (p2 - p0) * 0.5
        let v1 = (p3 - p1) * 0.5
        let t2 = t * t
        let t3 = t * t2
        return (2 * p1 - 2 * p2 + v0 + v1) * t3
            + (-3 * p1 + 3 * p2 - 2 * v0 - v1) * t2
            + v0 * t
            + p1
    }

    /// Computes a point on a quadratic Bezier curve.
    public static func QuadraticBezier(
        _ t: CGFloat,
        _ p0: CGFloat,
        _ p1: CGFloat,
        _ p2: CGFloat,
    ) -> CGFloat {
        let k = 1 - t
        return k * k * p0 + 2 * k * t * p1 + t * t * p2
    }

    /// Computes a point on a cubic Bezier curve.
    public static func CubicBezier(
        _ t: CGFloat,
        _ p0: CGFloat,
        _ p1: CGFloat,
        _ p2: CGFloat,
        _ p3: CGFloat,
    ) -> CGFloat {
        let k = 1 - t
        return k * k * k * p0
            + 3 * k * k * t * p1
            + 3 * k * t * t * p2
            + t * t * t * p3
    }
}
