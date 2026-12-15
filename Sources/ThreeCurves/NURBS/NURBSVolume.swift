import CoreGraphics
import Foundation
import ThreeMath

/// A NURBS volume with homogeneous control points.
///
/// ```js
/// const volume = new NURBSVolume( degree1, degree2, degree3, knots1, knots2, knots3, controlPoints );
/// ```
///
/// ```swift
/// let volume = NURBSVolume(degree1: 2, degree2: 2, degree3: 2, knots1: knots1, knots2: knots2, knots3: knots3, controlPoints: controlPoints)
/// ```
@MainActor
public final class NURBSVolume {
    public var degree1: Int
    public var degree2: Int
    public var degree3: Int
    public var knots1: [CGFloat]
    public var knots2: [CGFloat]
    public var knots3: [CGFloat]
    public var controlPoints: [[[Vector4]]]

    public init(
        degree1: Int,
        degree2: Int,
        degree3: Int,
        knots1: [CGFloat],
        knots2: [CGFloat],
        knots3: [CGFloat],
        controlPoints: [[[Vector4]]],
    ) {
        self.degree1 = degree1
        self.degree2 = degree2
        self.degree3 = degree3
        self.knots1 = knots1
        self.knots2 = knots2
        self.knots3 = knots3
        self.controlPoints = controlPoints.map { plane in
            plane.map { row in row.map { $0.clone() } }
        }
    }

    /// Evaluates the volume point at `(t1, t2, t3)`.
    public func getPoint(_ t1: CGFloat, _ t2: CGFloat, _ t3: CGFloat) -> Vector3 {
        var target = Vector3()
        getPoint(t1, t2, t3, &target)
        return target
    }

    /// Evaluates the volume point and writes it into `target`.
    public func getPoint(_ t1: CGFloat, _ t2: CGFloat, _ t3: CGFloat, _ target: inout Vector3) {
        let u = knots1[0] + t1 * (knots1[knots1.count - 1] - knots1[0])
        let v = knots2[0] + t2 * (knots2[knots2.count - 1] - knots2[0])
        let w = knots3[0] + t3 * (knots3[knots3.count - 1] - knots3[0])
        NURBSUtils.calcVolumePoint(
            degree1,
            degree2,
            degree3,
            knots1,
            knots2,
            knots3,
            controlPoints,
            u,
            v,
            w,
            &target,
        )
    }
}
