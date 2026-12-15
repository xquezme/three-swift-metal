import CoreGraphics
import ThreeMacros
import ThreeMath

/// A curve representing a 2D cubic Bezier curve.
///
/// ```js
/// const curve = new THREE.CubicBezierCurve(
/// 	new THREE.Vector2( - 0, 0 ),
/// 	new THREE.Vector2( - 5, 15 ),
/// 	new THREE.Vector2( 20, 15 ),
/// 	new THREE.Vector2( 10, 0 )
/// );
///
/// const points = curve.getPoints( 50 );
/// ```
///
/// ```swift
/// let curve = CubicBezierCurve(
///     Vector2(0, 0),
///     Vector2(-5, 15),
///     Vector2(20, 15),
///     Vector2(10, 0)
/// )
///
/// let points = curve.getPoints(50)
/// ```
@MainActor
@ThreeFlag("isCubicBezierCurve")
open class CubicBezierCurve: Curve<Vector2> {
    /// The start point.
    public var v0: Vector2 = Vector2()

    /// The first control point.
    public var v1: Vector2 = Vector2()

    /// The second control point.
    public var v2: Vector2 = Vector2()

    /// The end point.
    public var v3: Vector2 = Vector2()

    public required init() {
        super.init()
        type = "CubicBezierCurve"
    }

    public convenience init(
        _ v0: Vector2 = Vector2(),
        _ v1: Vector2 = Vector2(),
        _ v2: Vector2 = Vector2(),
        _ v3: Vector2 = Vector2(),
    ) {
        self.init()
        self.v0 = v0
        self.v1 = v1
        self.v2 = v2
        self.v3 = v3
    }

    /// Returns a point on the curve.
    public override func getPoint(_ t: CGFloat) -> Vector2 {
        Vector2(
            Interpolations.CubicBezier(t, v0.x, v1.x, v2.x, v3.x),
            Interpolations.CubicBezier(t, v0.y, v1.y, v2.y, v3.y),
        )
    }

    @discardableResult
    public override func copy(_ source: Curve<Vector2>) -> Self {
        super.copy(source)
        if let source = source as? CubicBezierCurve {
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
        if let value = CurveJSON.vector2(json["v0"]) { v0 = value }
        if let value = CurveJSON.vector2(json["v1"]) { v1 = value }
        if let value = CurveJSON.vector2(json["v2"]) { v2 = value }
        if let value = CurveJSON.vector2(json["v3"]) { v3 = value }
        return self
    }
}
