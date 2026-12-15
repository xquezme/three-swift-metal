import ThreeMath

/// Namespace for the built-in curve classes.
///
/// The nested type aliases mirror the `Curves` namespace from Three.js. Curve
/// instances are normally imported directly by type name.
public enum Curves: Sendable {
    /// A curve representing a circular arc.
    public typealias ArcCurve = ThreeCurves.ArcCurve
    /// A curve representing a Catmull-Rom spline.
    public typealias CatmullRomCurve3 = ThreeCurves.CatmullRomCurve3
    /// A curve representing a 2D cubic Bezier curve.
    public typealias CubicBezierCurve = ThreeCurves.CubicBezierCurve
    /// A curve representing a 3D cubic Bezier curve.
    public typealias CubicBezierCurve3 = ThreeCurves.CubicBezierCurve3
    /// A curve representing an ellipse.
    public typealias EllipseCurve = ThreeCurves.EllipseCurve
    /// A curve representing a 2D line segment.
    public typealias LineCurve = ThreeCurves.LineCurve
    /// A curve representing a 3D line segment.
    public typealias LineCurve3 = ThreeCurves.LineCurve3
    /// A curve representing a 2D quadratic Bezier curve.
    public typealias QuadraticBezierCurve = ThreeCurves.QuadraticBezierCurve
    /// A curve representing a 3D quadratic Bezier curve.
    public typealias QuadraticBezierCurve3 = ThreeCurves.QuadraticBezierCurve3
    /// A curve representing a 2D spline.
    public typealias SplineCurve = ThreeCurves.SplineCurve

    static let typeNames: [String] = [
        "ArcCurve",
        "CatmullRomCurve3",
        "CubicBezierCurve",
        "CubicBezierCurve3",
        "EllipseCurve",
        "LineCurve",
        "LineCurve3",
        "QuadraticBezierCurve",
        "QuadraticBezierCurve3",
        "SplineCurve",
    ]

    @MainActor
    static func makeCurve2D(_ type: String) -> Curve<Vector2>? {
        switch type {
        case "ArcCurve": ArcCurve()
        case "CubicBezierCurve": CubicBezierCurve()
        case "EllipseCurve": EllipseCurve()
        case "LineCurve": LineCurve()
        case "QuadraticBezierCurve": QuadraticBezierCurve()
        case "SplineCurve": SplineCurve()
        default: nil
        }
    }

    @MainActor
    static func makeCurve3D(_ type: String) -> Curve<Vector3>? {
        switch type {
        case "CatmullRomCurve3": CatmullRomCurve3()
        case "CubicBezierCurve3": CubicBezierCurve3()
        case "LineCurve3": LineCurve3()
        case "QuadraticBezierCurve3": QuadraticBezierCurve3()
        default: nil
        }
    }
}
