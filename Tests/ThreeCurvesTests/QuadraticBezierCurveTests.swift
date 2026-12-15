import CoreGraphics
import Testing
import ThreeMath

@testable import ThreeCurves

@MainActor
@Suite("QuadraticBezierCurve")
struct QuadraticBezierCurveTests {
    private func makeCurve() -> QuadraticBezierCurve {
        QuadraticBezierCurve(
            Vector2(-10, 0),
            Vector2(20, 15),
            Vector2(10, 0),
        )
    }

    @Test("Extending")
    func extending() {
        let object = QuadraticBezierCurve()
        #expect(object is Curve<Vector2>)
    }

    @Test("Instancing")
    func instancing() {
        let object = QuadraticBezierCurve()
        #expect(object.type == "QuadraticBezierCurve")
    }

    @Test("type")
    func type() {
        let object = QuadraticBezierCurve()
        #expect(object.type == "QuadraticBezierCurve")
    }

    @Test("isQuadraticBezierCurve")
    func isQuadraticBezierCurve() {
        let object = QuadraticBezierCurve()
        #expect(object.isQuadraticBezierCurve)
    }

    @Test("Simple curve")
    func simpleCurve() {
        let curve = makeCurve()
        let expectedPoints = [
            Vector2(-10, 0),
            Vector2(2.5, 5.625),
            Vector2(10, 7.5),
            Vector2(12.5, 5.625),
            Vector2(10, 0),
        ]
        var points = curve.getPoints(expectedPoints.count - 1)
        #expect(points.count == expectedPoints.count)
        for i in 0..<expectedPoints.count {
            expectClose(points[i], expectedPoints[i])
        }

        let curveRev = QuadraticBezierCurve(curve.v2, curve.v1, curve.v0)
        points = curveRev.getPoints(expectedPoints.count - 1)
        #expect(points.count == expectedPoints.count)
        for i in 0..<expectedPoints.count {
            expectClose(points[i], expectedPoints[expectedPoints.count - 1 - i])
        }
    }

    @Test("getLength/getLengths")
    func getLengthGetLengths() {
        let curve = makeCurve()
        expectClose(curve.getLength(), 31.269026549416683)

        let expectedLengths: [CGFloat] = [
            0,
            13.707320124663317,
            21.43814317269643,
            24.56314317269643,
            30.718679298818998,
        ]
        let lengths = curve.getLengths(expectedLengths.count - 1)
        #expect(lengths.count == expectedLengths.count)
        for i in 0..<expectedLengths.count {
            expectClose(lengths[i], expectedLengths[i])
        }
    }

    @Test("getPointAt")
    func getPointAt() {
        let curve = makeCurve()
        let expectedPoints = [
            Vector2(-10, 0),
            Vector2(-1.5127849599387615, 3.993582003773624),
            Vector2(4.310076165722796, 6.269921971403917),
            Vector2(10, 0),
        ]
        let values: [CGFloat] = [0, 0.3, 0.5, 1]
        for i in 0..<values.count {
            expectClose(curve.getPointAt(values[i]), expectedPoints[i])
        }
    }

    @Test("getTangent/getTangentAt")
    func getTangentGetTangentAt() {
        let curve = makeCurve()
        let values: [CGFloat] = [0, 0.25, 0.5, 0.75, 1]
        let expectedTangents = [
            Vector2(0.89443315420562, 0.44720166888975904),
            Vector2(0.936329177569021, 0.3511234415884543),
            Vector2(1, 0),
            Vector2(-5.921189464667277e-13, -1),
            Vector2(-0.5546617882904897, -0.8320758983472577),
        ]
        for i in 0..<values.count {
            expectClose(curve.getTangent(values[i]), expectedTangents[i], tolerance: 1e-3)
        }

        let expectedAt = [
            Vector2(0.89443315420562, 0.44720166888975904),
            Vector2(0.9125211423360805, 0.40902954024086674),
            Vector2(0.9480289098765387, 0.3181842014278863),
            Vector2(0.7969127189169473, -0.6040944615111106),
            Vector2(-0.5546617882904897, -0.8320758983472577),
        ]
        for i in 0..<values.count {
            expectClose(curve.getTangentAt(values[i]), expectedAt[i], tolerance: 1e-3)
        }
    }

    @Test("getUtoTmapping")
    func getUtoTmapping() {
        let curve = makeCurve()
        let start = curve.getUtoTmapping(0, 0)
        let end = curve.getUtoTmapping(0, curve.getLength())
        let somewhere = curve.getUtoTmapping(0.5, 1)
        #expect(start == 0)
        #expect(end == 1)
        expectClose(somewhere, 0.015073978276116116)
    }

    @Test("getSpacedPoints")
    func getSpacedPoints() {
        let curve = makeCurve()
        let expectedPoints = [
            Vector2(-10, 0),
            Vector2(-4.366603655406173, 2.715408933540383),
            Vector2(1.3752241477827831, 5.191972084404416),
            Vector2(7.312990279153634, 7.136310044848586),
            Vector2(12.499856644824826, 5.653289188715387),
            Vector2(10, 0),
        ]
        let points = curve.getSpacedPoints()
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
        expectClose(copy.v0, curve.v0)
        expectClose(copy.v1, curve.v1)
        expectClose(copy.v2, curve.v2)

        let restored = QuadraticBezierCurve().fromJSON(curve.toJSON())
        expectClose(restored.v0, curve.v0)
        expectClose(restored.v1, curve.v1)
        expectClose(restored.v2, curve.v2)
    }
}
