import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

private struct CubicPoly {
    var c0: CGFloat = 0
    var c1: CGFloat = 0
    var c2: CGFloat = 0
    var c3: CGFloat = 0

    mutating func initPoly(_ x0: CGFloat, _ x1: CGFloat, _ t0: CGFloat, _ t1: CGFloat) {
        c0 = x0
        c1 = t0
        c2 = -3 * x0 + 3 * x1 - 2 * t0 - t1
        c3 = 2 * x0 - 2 * x1 + t0 + t1
    }

    mutating func initCatmullRom(_ x0: CGFloat, _ x1: CGFloat, _ x2: CGFloat, _ x3: CGFloat, _ tension: CGFloat) {
        initPoly(x1, x2, tension * (x2 - x0), tension * (x3 - x1))
    }

    mutating func initNonuniformCatmullRom(
        _ x0: CGFloat,
        _ x1: CGFloat,
        _ x2: CGFloat,
        _ x3: CGFloat,
        _ dt0: CGFloat,
        _ dt1: CGFloat,
        _ dt2: CGFloat,
    ) {
        var t1 = (x1 - x0) / dt0 - (x2 - x0) / (dt0 + dt1) + (x2 - x1) / dt1
        var t2 = (x2 - x1) / dt1 - (x3 - x1) / (dt1 + dt2) + (x3 - x2) / dt2
        t1 *= dt1
        t2 *= dt1
        initPoly(x1, x2, t1, t2)
    }

    func calc(_ t: CGFloat) -> CGFloat {
        let t2 = t * t
        let t3 = t2 * t
        return c0 + c1 * t + c2 * t2 + c3 * t3
    }
}

/// A curve representing a Catmull-Rom spline.
///
/// ```js
/// //Create a closed wavey loop
/// const curve = new THREE.CatmullRomCurve3( [
/// 	new THREE.Vector3( - 10, 0, 10 ),
/// 	new THREE.Vector3( - 5, 5, 5 ),
/// 	new THREE.Vector3( 0, 0, 0 ),
/// 	new THREE.Vector3( 5, - 5, 5 ),
/// 	new THREE.Vector3( 10, 0, 10 )
/// ] );
///
/// const points = curve.getPoints( 50 );
/// ```
///
/// ```swift
/// // Create a closed wavey loop
/// let curve = CatmullRomCurve3([
///     Vector3(-10, 0, 10),
///     Vector3(-5, 5, 5),
///     Vector3(0, 0, 0),
///     Vector3(5, -5, 5),
///     Vector3(10, 0, 10),
/// ])
///
/// let points = curve.getPoints(50)
/// ```
@MainActor
@ThreeFlag("isCatmullRomCurve3")
open class CatmullRomCurve3: Curve<Vector3> {
    /// The curve type used by the Catmull-Rom spline.
    public enum CurveType: String, Sendable, Hashable, CaseIterable {
        case centripetal
        case chordal
        case catmullrom
    }

    /// The control points defining the curve.
    public var points: [Vector3] = []

    /// Whether the curve is closed.
    public var closed: Bool = false

    /// The curve type.
    public var curveType: CurveType = .centripetal

    /// The tension of the curve for the `catmullrom` curve type.
    public var tension: CGFloat = 0.5

    public required init() {
        super.init()
        type = "CatmullRomCurve3"
    }

    public convenience init(
        _ points: [Vector3] = [],
        _ closed: Bool = false,
        _ curveType: CurveType = .centripetal,
        _ tension: CGFloat = 0.5,
    ) {
        self.init()
        self.points = points
        self.closed = closed
        self.curveType = curveType
        self.tension = tension
    }

    /// Returns a point on the curve.
    public override func getPoint(_ t: CGFloat) -> Vector3 {
        let points = self.points
        let l = points.count
        guard l > 1 else { return points.first?.clone() ?? Vector3() }

        let p = CGFloat(l - (closed ? 0 : 1)) * t
        var intPoint = Int(floor(p))
        var weight = p - CGFloat(intPoint)

        if closed {
            intPoint +=
                intPoint > 0
                ? 0
                : (Int(floor(abs(CGFloat(intPoint)) / CGFloat(l))) + 1) * l
        } else if weight == 0 && intPoint == l - 1 {
            intPoint = l - 2
            weight = 1
        }

        let p0: Vector3
        let p3: Vector3

        if closed || intPoint > 0 {
            p0 = points[(intPoint - 1) % l]
        } else {
            var extrapolated = points[0].clone()
            extrapolated.subVectors(points[0], points[1])
            extrapolated.add(points[0])
            p0 = extrapolated
        }

        let p1 = points[intPoint % l]
        let p2 = points[(intPoint + 1) % l]

        if closed || intPoint + 2 < l {
            p3 = points[(intPoint + 2) % l]
        } else {
            var extrapolated = points[l - 1].clone()
            extrapolated.subVectors(points[l - 1], points[l - 2])
            extrapolated.add(points[l - 1])
            p3 = extrapolated
        }

        var px = CubicPoly()
        var py = CubicPoly()
        var pz = CubicPoly()

        if curveType == .centripetal || curveType == .chordal {
            let exponent: CGFloat = curveType == .chordal ? 0.5 : 0.25
            var dt0 = pow(p0.distanceToSquared(p1), exponent)
            var dt1 = pow(p1.distanceToSquared(p2), exponent)
            var dt2 = pow(p2.distanceToSquared(p3), exponent)

            if dt1 < 1e-4 { dt1 = 1.0 }
            if dt0 < 1e-4 { dt0 = dt1 }
            if dt2 < 1e-4 { dt2 = dt1 }

            px.initNonuniformCatmullRom(p0.x, p1.x, p2.x, p3.x, dt0, dt1, dt2)
            py.initNonuniformCatmullRom(p0.y, p1.y, p2.y, p3.y, dt0, dt1, dt2)
            pz.initNonuniformCatmullRom(p0.z, p1.z, p2.z, p3.z, dt0, dt1, dt2)
        } else if curveType == .catmullrom {
            px.initCatmullRom(p0.x, p1.x, p2.x, p3.x, tension)
            py.initCatmullRom(p0.y, p1.y, p2.y, p3.y, tension)
            pz.initCatmullRom(p0.z, p1.z, p2.z, p3.z, tension)
        }

        return Vector3(px.calc(weight), py.calc(weight), pz.calc(weight))
    }

    @discardableResult
    public override func copy(_ source: Curve<Vector3>) -> Self {
        super.copy(source)
        if let source = source as? CatmullRomCurve3 {
            points = source.points.map { $0.clone() }
            closed = source.closed
            curveType = source.curveType
            tension = source.tension
        }
        return self
    }

    public override func toJSON() -> [String: Any] {
        var data = super.toJSON()
        data["points"] = points.map { $0.toArray() }
        data["closed"] = closed
        data["curveType"] = curveType.rawValue
        data["tension"] = tension
        return data
    }

    @discardableResult
    public override func fromJSON(_ json: [String: Any]) -> Self {
        super.fromJSON(json)
        if let value = CurveJSON.vectors3(json["points"]) { points = value }
        if let value = JSONSupport.bool(json["closed"]) { closed = value }
        if let value = JSONSupport.string(json["curveType"]),
            let curveType = CurveType(rawValue: value)
        {
            self.curveType = curveType
        }
        if let value = JSONSupport.float(json["tension"]) { tension = value }
        return self
    }
}
