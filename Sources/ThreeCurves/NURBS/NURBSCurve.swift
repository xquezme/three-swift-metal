import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath

/// A NURBS curve using homogeneous control points.
///
/// ```js
/// const curve = new NURBSCurve( degree, knots, controlPoints );
/// ```
///
/// ```swift
/// let curve = NURBSCurve(degree: degree, knots: knots, controlPoints: controlPoints)
/// ```
@MainActor
public final class NURBSCurve: Curve<Vector3> {
    /// The NURBS degree.
    public var degree: Int = 0
    /// The knot vector.
    public var knots: [CGFloat] = []
    /// The homogeneous control points.
    public var controlPoints: [Vector4] = []
    /// The start knot index.
    public var startKnot: Int = 0
    /// The end knot index.
    public var endKnot: Int = 0

    public required init() {
        super.init()
        type = "NURBSCurve"
    }

    /// Creates a NURBS curve.
    public init(
        degree: Int,
        knots: [CGFloat],
        controlPoints: [Vector4],
        startKnot: Int? = nil,
        endKnot: Int? = nil,
    ) {
        self.degree = degree
        self.knots = knots
        self.controlPoints = controlPoints.map { $0.clone() }
        let knotsLength = max(knots.count - 1, 0)
        self.startKnot = startKnot ?? 0
        self.endKnot = endKnot ?? knotsLength
        super.init()
        type = "NURBSCurve"
    }

    /// Creates a NURBS curve from 3D control points with unit weights.
    public convenience init(
        degree: Int,
        knots: [CGFloat],
        controlPoints: [Vector3],
        startKnot: Int? = nil,
        endKnot: Int? = nil,
    ) {
        self.init(
            degree: degree,
            knots: knots,
            controlPoints: controlPoints.map { Vector4($0.x, $0.y, $0.z, 1) },
            startKnot: startKnot,
            endKnot: endKnot,
        )
    }

    /// Creates a NURBS curve from 2D control points with unit weights.
    public convenience init(
        degree: Int,
        knots: [CGFloat],
        controlPoints: [Vector2],
        startKnot: Int? = nil,
        endKnot: Int? = nil,
    ) {
        self.init(
            degree: degree,
            knots: knots,
            controlPoints: controlPoints.map { Vector4($0.x, $0.y, 0, 1) },
            startKnot: startKnot,
            endKnot: endKnot,
        )
    }

    /// Returns the curve point at parameter `t`.
    public override func getPoint(_ t: CGFloat) -> Vector3 {
        if knots.isEmpty || controlPoints.isEmpty { return Vector3() }
        let u = knots[startKnot] + t * (knots[endKnot] - knots[startKnot])
        var hpoint = NURBSUtils.calcBSplinePoint(degree, knots, controlPoints, u)
        if hpoint.w != 1 {
            hpoint.divideScalar(hpoint.w)
        }
        return Vector3(hpoint.x, hpoint.y, hpoint.z)
    }

    /// Returns the unit tangent at parameter `t`.
    public override func getTangent(_ t: CGFloat) -> Vector3 {
        if knots.isEmpty || controlPoints.isEmpty { return Vector3() }
        let u = knots[0] + t * (knots[knots.count - 1] - knots[0])
        let ders = NURBSUtils.calcNURBSDerivatives(degree, knots, controlPoints, u, 1)
        guard ders.count > 1 else { return Vector3() }
        var tangent = ders[1].clone()
        tangent.normalize()
        return tangent
    }

    /// Copies another NURBS curve.
    @discardableResult
    public override func copy(_ source: Curve<Vector3>) -> Self {
        super.copy(source)
        if let source = source as? NURBSCurve {
            degree = source.degree
            knots = source.knots
            controlPoints = source.controlPoints.map { $0.clone() }
            startKnot = source.startKnot
            endKnot = source.endKnot
        }
        return self
    }

    /// Serializes the curve to a JSON-compatible dictionary.
    public override func toJSON() -> [String: Any] {
        var data = super.toJSON()
        data["degree"] = degree
        data["knots"] = knots
        data["controlPoints"] = controlPoints.map { $0.toArray() }
        data["startKnot"] = startKnot
        data["endKnot"] = endKnot
        return data
    }

    /// Restores the curve from a serialized dictionary.
    @discardableResult
    public override func fromJSON(_ json: [String: Any]) -> Self {
        super.fromJSON(json)
        if let value = (json["degree"] as? NSNumber)?.intValue { degree = value }
        if let values = json["knots"] as? [NSNumber] { knots = values.map { CGFloat($0.doubleValue) } }
        if let points = json["controlPoints"] as? [[NSNumber]] {
            controlPoints = points.map { values in
                Vector4(
                    values.count > 0 ? CGFloat(values[0].doubleValue) : 0,
                    values.count > 1 ? CGFloat(values[1].doubleValue) : 0,
                    values.count > 2 ? CGFloat(values[2].doubleValue) : 0,
                    values.count > 3 ? CGFloat(values[3].doubleValue) : 1,
                )
            }
        }
        if let value = (json["startKnot"] as? NSNumber)?.intValue { startKnot = value }
        if let value = (json["endKnot"] as? NSNumber)?.intValue { endKnot = value }
        return self
    }
}
