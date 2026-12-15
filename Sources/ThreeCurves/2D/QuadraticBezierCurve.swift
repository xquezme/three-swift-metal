import CoreGraphics
import ThreeMacros
import ThreeMath

/// A curve representing a 2D quadratic Bezier curve.
///
/// ```js
/// const curve = new THREE.QuadraticBezierCurve(
/// 	new THREE.Vector2( - 10, 0 ),
/// 	new THREE.Vector2( 20, 15 ),
/// 	new THREE.Vector2( 10, 0 )
/// );
///
/// const points = curve.getPoints( 50 );
/// ```
///
/// ```swift
/// let curve = QuadraticBezierCurve(
///     Vector2(-10, 0),
///     Vector2(20, 15),
///     Vector2(10, 0)
/// )
///
/// let points = curve.getPoints(50)
/// ```
@MainActor
@ThreeFlag("isQuadraticBezierCurve")
open class QuadraticBezierCurve: Curve<Vector2> {
    /// The start point.
    public var v0: Vector2 = Vector2()

    /// The control point.
    public var v1: Vector2 = Vector2()

    /// The end point.
    public var v2: Vector2 = Vector2()

    public required init() {
        super.init()
        type = "QuadraticBezierCurve"
    }

    public convenience init(
        _ v0: Vector2 = Vector2(),
        _ v1: Vector2 = Vector2(),
        _ v2: Vector2 = Vector2(),
    ) {
        self.init()
        self.v0 = v0
        self.v1 = v1
        self.v2 = v2
    }

    /// Returns a point on the curve.
    public override func getPoint(_ t: CGFloat) -> Vector2 {
        Vector2(
            Interpolations.QuadraticBezier(t, v0.x, v1.x, v2.x),
            Interpolations.QuadraticBezier(t, v0.y, v1.y, v2.y),
        )
    }

    @discardableResult
    public override func copy(_ source: Curve<Vector2>) -> Self {
        super.copy(source)
        if let source = source as? QuadraticBezierCurve {
            v0.copy(source.v0)
            v1.copy(source.v1)
            v2.copy(source.v2)
        }
        return self
    }

    public override func toJSON() -> [String: Any] {
        var data = super.toJSON()
        data["v0"] = v0.toArray()
        data["v1"] = v1.toArray()
        data["v2"] = v2.toArray()
        return data
    }

    @discardableResult
    public override func fromJSON(_ json: [String: Any]) -> Self {
        super.fromJSON(json)
        if let value = CurveJSON.vector2(json["v0"]) { v0 = value }
        if let value = CurveJSON.vector2(json["v1"]) { v1 = value }
        if let value = CurveJSON.vector2(json["v2"]) { v2 = value }
        return self
    }
}
