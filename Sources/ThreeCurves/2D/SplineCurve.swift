import CoreGraphics
import Foundation
import ThreeMacros
import ThreeMath

/// A curve representing a 2D spline.
///
/// ```js
/// // Create a sine-like wave
/// const curve = new THREE.SplineCurve( [
/// 	new THREE.Vector2( - 10, 0 ),
/// 	new THREE.Vector2( - 5, 5 ),
/// 	new THREE.Vector2( 0, 0 ),
/// 	new THREE.Vector2( 5, - 5 ),
/// 	new THREE.Vector2( 10, 0 )
/// ] );
///
/// const points = curve.getPoints( 50 );
/// ```
///
/// ```swift
/// let curve = SplineCurve([
///     Vector2(-10, 0),
///     Vector2(-5, 5),
///     Vector2(0, 0),
///     Vector2(5, -5),
///     Vector2(10, 0),
/// ])
///
/// let points = curve.getPoints(50)
/// ```
@MainActor
@ThreeFlag("isSplineCurve")
open class SplineCurve: Curve<Vector2> {
    /// The control points defining the curve.
    public var points: [Vector2] = []

    public required init() {
        super.init()
        type = "SplineCurve"
    }

    public convenience init(_ points: [Vector2] = []) {
        self.init()
        self.points = points
    }

    /// Returns a point on the curve.
    public override func getPoint(_ t: CGFloat) -> Vector2 {
        let points = self.points
        guard points.count >= 2 else { return points.first?.clone() ?? Vector2() }

        let p = CGFloat(points.count - 1) * t
        let intPoint = Int(floor(p))
        let weight = p - CGFloat(intPoint)

        let p0 = points[intPoint == 0 ? intPoint : intPoint - 1]
        let p1 = points[intPoint]
        let p2 = points[intPoint > points.count - 2 ? points.count - 1 : intPoint + 1]
        let p3 = points[intPoint > points.count - 3 ? points.count - 1 : intPoint + 2]

        return Vector2(
            Interpolations.CatmullRom(weight, p0.x, p1.x, p2.x, p3.x),
            Interpolations.CatmullRom(weight, p0.y, p1.y, p2.y, p3.y),
        )
    }

    @discardableResult
    public override func copy(_ source: Curve<Vector2>) -> Self {
        super.copy(source)
        if let source = source as? SplineCurve {
            points = source.points.map { $0.clone() }
        }
        return self
    }

    public override func toJSON() -> [String: Any] {
        var data = super.toJSON()
        data["points"] = points.map { $0.toArray() }
        return data
    }

    @discardableResult
    public override func fromJSON(_ json: [String: Any]) -> Self {
        super.fromJSON(json)
        if let value = CurveJSON.vectors2(json["points"]) { points = value }
        return self
    }
}
