import CoreGraphics
import Foundation
import ThreeMath

/// A NURBS surface with homogeneous control points.
///
/// ```js
/// const surface = new NURBSSurface( degree1, degree2, knots1, knots2, controlPoints );
/// ```
///
/// ```swift
/// let surface = NURBSSurface(degree1: 2, degree2: 2, knots1: knots1, knots2: knots2, controlPoints: controlPoints)
/// ```
@MainActor
public final class NURBSSurface {
    public var degree1: Int
    public var degree2: Int
    public var knots1: [CGFloat]
    public var knots2: [CGFloat]
    public var controlPoints: [[Vector4]]

    public init(
        degree1: Int,
        degree2: Int,
        knots1: [CGFloat],
        knots2: [CGFloat],
        controlPoints: [[Vector4]],
    ) {
        self.degree1 = degree1
        self.degree2 = degree2
        self.knots1 = knots1
        self.knots2 = knots2
        self.controlPoints = controlPoints.map { row in row.map { $0.clone() } }
    }

    /// Evaluates the surface point at `(t1, t2)`.
    public func getPoint(_ t1: CGFloat, _ t2: CGFloat) -> Vector3 {
        var target = Vector3()
        getPoint(t1, t2, &target)
        return target
    }

    /// Evaluates the surface point and writes it into `target`.
    public func getPoint(_ t1: CGFloat, _ t2: CGFloat, _ target: inout Vector3) {
        let u = knots1[0] + t1 * (knots1[knots1.count - 1] - knots1[0])
        let v = knots2[0] + t2 * (knots2[knots2.count - 1] - knots2[0])
        NURBSUtils.calcSurfacePoint(degree1, degree2, knots1, knots2, controlPoints, u, v, &target)
    }
}
