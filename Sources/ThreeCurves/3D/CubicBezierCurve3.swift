import CoreGraphics
import ThreeMacros
import ThreeMath

/// A curve representing a 3D cubic Bezier curve.
@MainActor
@ThreeFlag("isCubicBezierCurve3")
open class CubicBezierCurve3: Curve<Vector3> {
    /// The start point.
    public var v0: Vector3 = Vector3()

    /// The first control point.
    public var v1: Vector3 = Vector3()

    /// The second control point.
    public var v2: Vector3 = Vector3()

    /// The end point.
    public var v3: Vector3 = Vector3()

    public required init() {
        super.init()
        type = "CubicBezierCurve3"
    }

    public convenience init(
        _ v0: Vector3 = Vector3(),
        _ v1: Vector3 = Vector3(),
        _ v2: Vector3 = Vector3(),
        _ v3: Vector3 = Vector3(),
    ) {
        self.init()
        self.v0 = v0
        self.v1 = v1
        self.v2 = v2
        self.v3 = v3
    }

    /// Returns a point on the curve.
    public override func getPoint(_ t: CGFloat) -> Vector3 {
        Vector3(
            Interpolations.CubicBezier(t, v0.x, v1.x, v2.x, v3.x),
            Interpolations.CubicBezier(t, v0.y, v1.y, v2.y, v3.y),
            Interpolations.CubicBezier(t, v0.z, v1.z, v2.z, v3.z),
        )
    }

    @discardableResult
    public override func copy(_ source: Curve<Vector3>) -> Self {
        super.copy(source)
        if let source = source as? CubicBezierCurve3 {
            v0.copy(source.v0)
            v1.copy(source.v1)
            v2.copy(source.v2)
            v3.copy(source.v3)
        }
        return self
    }

    public override func toJSON() -> [String: Any] {
        var data = super.toJSON()
        data["v0"] = v0.toArray()
        data["v1"] = v1.toArray()
        data["v2"] = v2.toArray()
        data["v3"] = v3.toArray()
        return data
    }

    @discardableResult
    public override func fromJSON(_ json: [String: Any]) -> Self {
        super.fromJSON(json)
        if let value = CurveJSON.vector3(json["v0"]) { v0 = value }
        if let value = CurveJSON.vector3(json["v1"]) { v1 = value }
        if let value = CurveJSON.vector3(json["v2"]) { v2 = value }
        if let value = CurveJSON.vector3(json["v3"]) { v3 = value }
        return self
    }
}
