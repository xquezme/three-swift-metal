import Foundation
import Testing
import ThreeMath

@testable import ThreeCurves

@MainActor
@Suite("Curve")
struct CurveTests {
    @Test("Instancing")
    func instancing() {
        let object = Curve<Vector2>()
        #expect(object.type == "Curve")
        #expect(object.arcLengthDivisions == 200)
        #expect(object.needsUpdate == false)
    }

    @Test("type")
    func type() {
        let object = Curve<Vector2>()
        #expect(object.type == "Curve")
    }

    @Test("clone and copy")
    func cloneAndCopy() {
        let object = Curve<Vector2>()
        object.arcLengthDivisions = 64
        object.needsUpdate = true

        let copy = object.clone()
        #expect(copy.type == "Curve")
        #expect(copy.arcLengthDivisions == 64)
        #expect(copy.cacheArcLengths == nil)
        #expect(copy !== object)
    }

    @Test("toJSON and fromJSON")
    func json() {
        let curve = Curve<Vector2>()
        curve.arcLengthDivisions = 32
        let json = curve.toJSON()

        #expect(json["type"] as? String == "Curve")
        #expect(json["arcLengthDivisions"] as? Int == 32)
        let metadata = json["metadata"] as? [String: Any]
        #expect(metadata?["version"] as? Double == 4.7)
        #expect(metadata?["type"] as? String == "Curve")
        #expect(metadata?["generator"] as? String == "Curve.toJSON")

        let restored = Curve<Vector2>()
        restored.arcLengthDivisions = 200
        restored.fromJSON(json)
        #expect(restored.arcLengthDivisions == 32)
    }

    @Test("CurvePoint conformances")
    func curvePointConformances() {
        #expect(Vector2().equals(Vector2(0, 0)))
        #expect(Vector3().equals(Vector3(0, 0, 0)))
    }

    @Test("arcLengthDivisions and updateArcLengths")
    func arcLengthDivisionsAndUpdate() {
        let curve = LineCurve(Vector2(0, 0), Vector2(3, 4))
        curve.arcLengthDivisions = 16
        #expect(curve.getLengths().count == 17)
        expectClose(curve.getLength(), 5)

        curve.v2 = Vector2(6, 8)
        expectClose(curve.getLength(), 5)

        curve.updateArcLengths()
        expectClose(curve.getLength(), 10)
        #expect(curve.needsUpdate == false)
    }

    @Test("target overloads")
    func targetOverloads() {
        let curve = LineCurve(Vector2(0, 0), Vector2(10, 0))

        var point = Vector2()
        expectClose(curve.getPoint(0.5, &point), Vector2(5, 0))
        expectClose(point, Vector2(5, 0))

        var at = Vector2()
        expectClose(curve.getPointAt(0.25, &at), Vector2(2.5, 0))
        expectClose(at, Vector2(2.5, 0))

        var tangent = Vector2()
        expectClose(curve.getTangent(0.5, &tangent), Vector2(1, 0))
        expectClose(tangent, Vector2(1, 0))

        var tangentAt = Vector2()
        expectClose(curve.getTangentAt(0.5, &tangentAt), Vector2(1, 0))
        expectClose(tangentAt, Vector2(1, 0))
    }

    @Test("Curves namespace aliases")
    func curvesNamespace() {
        let line: Curves.LineCurve = Curves.LineCurve(Vector2(), Vector2(1, 1))
        #expect(line is LineCurve)
        let line3: Curves.LineCurve3 = Curves.LineCurve3()
        #expect(line3.type == "LineCurve3")
        let arc: Curves.ArcCurve = Curves.ArcCurve()
        #expect(arc.type == "ArcCurve")
        let ellipse: Curves.EllipseCurve = Curves.EllipseCurve()
        #expect(ellipse.type == "EllipseCurve")
        let cubic: Curves.CubicBezierCurve = Curves.CubicBezierCurve()
        #expect(cubic.type == "CubicBezierCurve")
        let cubic3: Curves.CubicBezierCurve3 = Curves.CubicBezierCurve3()
        #expect(cubic3.type == "CubicBezierCurve3")
        let quadratic: Curves.QuadraticBezierCurve = Curves.QuadraticBezierCurve()
        #expect(quadratic.type == "QuadraticBezierCurve")
        let quadratic3: Curves.QuadraticBezierCurve3 = Curves.QuadraticBezierCurve3()
        #expect(quadratic3.type == "QuadraticBezierCurve3")
        let spline: Curves.SplineCurve = Curves.SplineCurve()
        #expect(spline.type == "SplineCurve")
        let catmull: Curves.CatmullRomCurve3 = Curves.CatmullRomCurve3()
        #expect(catmull.type == "CatmullRomCurve3")
    }

    @Test("JSONSerialization roundtrip")
    func jsonSerializationRoundtrip() throws {
        let curve = CubicBezierCurve(
            Vector2(-10, 0),
            Vector2(-5, 15),
            Vector2(20, 15),
            Vector2(10, 0),
        )
        let data = try JSONSerialization.data(withJSONObject: curve.toJSON())
        let object = try #require(
            try JSONSerialization.jsonObject(with: data) as? [String: Any]
        )
        let restored = CubicBezierCurve().fromJSON(object)
        expectClose(restored.v0, curve.v0)
        expectClose(restored.v1, curve.v1)
        expectClose(restored.v2, curve.v2)
        expectClose(restored.v3, curve.v3)

        let path = Path()
        path.moveTo(0, 0)
        path.lineTo(3, 4)
        let pathData = try JSONSerialization.data(withJSONObject: path.toJSON())
        let pathObject = try #require(
            try JSONSerialization.jsonObject(with: pathData) as? [String: Any]
        )
        let restoredPath = Path().fromJSON(pathObject)
        #expect(restoredPath.curves.count == 1)
        expectClose(restoredPath.currentPoint, Vector2(3, 4))
        expectClose(restoredPath.getLength(), 5)
    }
}
