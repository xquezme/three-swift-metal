import CoreGraphics
import Testing
import ThreeMath

@testable import ThreeCurves

@MainActor
@Suite("CubicBezierCurve")
struct CubicBezierCurveTests {
    private func makeCurve() -> CubicBezierCurve {
        CubicBezierCurve(
            Vector2(-10, 0),
            Vector2(-5, 15),
            Vector2(20, 15),
            Vector2(10, 0),
        )
    }

    @Test("Extending")
    func extending() {
        let object = CubicBezierCurve()
        #expect(object is Curve<Vector2>)
    }

    @Test("Instancing")
    func instancing() {
        let object = CubicBezierCurve()
        #expect(object.type == "CubicBezierCurve")
    }

    @Test("type")
    func type() {
        let object = CubicBezierCurve()
        #expect(object.type == "CubicBezierCurve")
    }

    @Test("isCubicBezierCurve")
    func isCubicBezierCurve() {
        let object = CubicBezierCurve()
        #expect(object.isCubicBezierCurve)
    }

    @Test("Simple curve")
    func simpleCurve() {
        let curve = makeCurve()
        let expectedPoints = [
            Vector2(-10, 0),
            Vector2(-3.359375, 8.4375),
            Vector2(5.625, 11.25),
            Vector2(11.796875, 8.4375),
            Vector2(10, 0),
        ]
        var points = curve.getPoints(expectedPoints.count - 1)
        #expect(points.count == expectedPoints.count)
        for i in 0..<expectedPoints.count {
            expectClose(points[i], expectedPoints[i])
        }

        let curveRev = CubicBezierCurve(curve.v3, curve.v2, curve.v1, curve.v0)
        points = curveRev.getPoints(expectedPoints.count - 1)
        #expect(points.count == expectedPoints.count)
        for i in 0..<expectedPoints.count {
            expectClose(points[i], expectedPoints[expectedPoints.count - 1 - i])
        }
    }

    @Test("getLength/getLengths")
    func getLengthGetLengths() {
        let curve = makeCurve()
        expectClose(curve.getLength(), 36.64630888504102)

        let expectedLengths: [CGFloat] = [
            0,
            10.737285813492393,
            20.15159143794633,
            26.93408340370825,
            35.56079575637337,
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
            Vector2(-3.3188282598022596, 8.463722639089221),
            Vector2(3.4718554735926617, 11.07899406116314),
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
            Vector2(0.316370061632252, 0.9486358543207215),
            Vector2(0.838961283088303, 0.5441911111721949),
            Vector2(1, 0),
            Vector2(0.47628313192245453, -0.8792919755383518),
            Vector2(-0.5546041767829665, -0.8321142992972107),
        ]
        for i in 0..<values.count {
            expectClose(curve.getTangent(values[i]), expectedTangents[i], tolerance: 1e-3)
        }

        let expectedAt = [
            Vector2(0.316370061632252, 0.9486358543207215),
            Vector2(0.7794223085548987, 0.6264988945935596),
            Vector2(0.988266153082452, 0.15274164681452052),
            Vector2(0.5004110404199416, -0.8657879593906534),
            Vector2(-0.5546041767829665, -0.8321142992972107),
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
        expectClose(somewhere, 0.02130029182257093)
    }

    @Test("getSpacedPoints")
    func getSpacedPoints() {
        let curve = makeCurve()
        let expectedPoints = [
            Vector2(-10, 0),
            Vector2(-6.16826457740703, 6.17025727295411),
            Vector2(-0.058874033259857184, 10.1240558653185),
            Vector2(7.123523032625162, 11.154913869041575),
            Vector2(12.301846885754463, 6.808865855469985),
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
        expectClose(copy.v3, curve.v3)

        let json = curve.toJSON()
        let restored = CubicBezierCurve().fromJSON(json)
        expectClose(restored.v0, curve.v0)
        expectClose(restored.v1, curve.v1)
        expectClose(restored.v2, curve.v2)
        expectClose(restored.v3, curve.v3)
    }
}
