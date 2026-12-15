import CoreGraphics
import Testing
import ThreeMath

@testable import ThreeCurves

@MainActor
@Suite("SplineCurve")
struct SplineCurveTests {
    private func makeCurve() -> SplineCurve {
        SplineCurve([
            Vector2(-10, 0),
            Vector2(-5, 5),
            Vector2(0, 0),
            Vector2(5, -5),
            Vector2(10, 0),
        ])
    }

    @Test("Extending")
    func extending() {
        let object = SplineCurve()
        #expect(object is Curve<Vector2>)
    }

    @Test("Instancing")
    func instancing() {
        let object = SplineCurve()
        #expect(object.type == "SplineCurve")
    }

    @Test("type")
    func type() {
        let object = SplineCurve()
        #expect(object.type == "SplineCurve")
    }

    @Test("isSplineCurve")
    func isSplineCurve() {
        let object = SplineCurve()
        #expect(object.isSplineCurve)
    }

    @Test("Simple curve")
    func simpleCurve() {
        let curve = makeCurve()
        let expectedPoints = [
            Vector2(-10, 0),
            Vector2(-6.08, 4.56),
            Vector2(-2, 2.48),
            Vector2(2, -2.48),
            Vector2(6.08, -4.56),
            Vector2(10, 0),
        ]
        var points = curve.getPoints(5)
        #expect(points.count == expectedPoints.count)
        for i in 0..<expectedPoints.count {
            expectClose(points[i], expectedPoints[i])
        }

        points = curve.getPoints(4)
        for i in 0..<curve.points.count {
            expectClose(points[i], curve.points[i])
        }
    }

    @Test("getLength/getLengths")
    func getLengthGetLengths() {
        let curve = makeCurve()
        expectClose(curve.getLength(), 28.876950901868135)

        let expectedLengths: [CGFloat] = [
            0,
            CGFloat(50).squareRoot(),
            CGFloat(200).squareRoot(),
            CGFloat(450).squareRoot(),
            CGFloat(800).squareRoot(),
        ]
        let lengths = curve.getLengths(4)
        #expect(lengths.count == expectedLengths.count)
        for i in 0..<expectedLengths.count {
            expectClose(lengths[i], expectedLengths[i])
        }
    }

    @Test("getPointAt")
    func getPointAt() {
        let curve = makeCurve()
        let start = curve.getPointAt(0)
        #expect(start.equals(curve.points[0]))
        let end = curve.getPointAt(1)
        #expect(end.equals(curve.points[4]))

        let middle = curve.getPointAt(0.5)
        expectClose(middle.x, 0)
        expectClose(middle.y, 0)
    }

    @Test("getTangent")
    func getTangent() {
        let curve = makeCurve()
        let expectedTangent = [
            Vector2(0.7068243340243188, 0.7073891155729485),
            Vector2(0.7069654305325396, -0.7072481035902046),
            Vector2(0.7068243340245123, 0.7073891155727552),
        ]
        let values: [CGFloat] = [0, 0.5, 1]
        for i in 0..<values.count {
            let tangent = curve.getTangent(values[i])
            expectClose(tangent.x, expectedTangent[i].x, tolerance: 1e-3)
            expectClose(tangent.y, expectedTangent[i].y, tolerance: 1e-3)
        }
    }

    @Test("getUtoTmapping")
    func getUtoTmapping() {
        let curve = makeCurve()
        let start = curve.getUtoTmapping(0, 0)
        let end = curve.getUtoTmapping(0, curve.getLength())
        let middle = curve.getUtoTmapping(0.5, 0)
        #expect(start == 0)
        #expect(end == 1)
        expectClose(middle, 0.5)
    }

    @Test("getSpacedPoints")
    func getSpacedPoints() {
        let curve = makeCurve()
        let expectedPoints = [
            Vector2(-10, 0),
            Vector2(-4.996509634683014, 4.999995128640857),
            Vector2(0, 0),
            Vector2(4.996509634683006, -4.999995128640857),
            Vector2(10, 0),
        ]
        let points = curve.getSpacedPoints(4)
        #expect(points.count == expectedPoints.count)
        for i in 0..<expectedPoints.count {
            expectClose(points[i], expectedPoints[i])
        }
    }

    @Test("copy, clone and JSON")
    func copyAndJSON() {
        let curve = makeCurve()
        let copy = curve.clone()
        #expect(copy !== curve)
        #expect(copy.points.count == curve.points.count)
        for i in 0..<curve.points.count {
            expectClose(copy.points[i], curve.points[i])
        }
        curve.points[0].x = 99
        expectClose(copy.points[0].x, -10)

        let restored = SplineCurve().fromJSON(curve.toJSON())
        expectClose(restored.points[0], Vector2(99, 0))
        expectClose(restored.points[4], Vector2(10, 0))
    }
}
