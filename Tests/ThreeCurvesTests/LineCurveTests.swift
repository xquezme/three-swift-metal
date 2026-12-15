import CoreGraphics
import Testing
import ThreeMath

@testable import ThreeCurves

@MainActor
@Suite("LineCurve")
struct LineCurveTests {
    private let points = [
        Vector2(0, 0),
        Vector2(10, 10),
        Vector2(-10, 10),
        Vector2(-8, 5),
    ]

    private func makeCurve() -> LineCurve {
        LineCurve(points[0], points[1])
    }

    @Test("Extending")
    func extending() {
        let object = LineCurve()
        #expect(object is Curve<Vector2>)
    }

    @Test("Instancing")
    func instancing() {
        let object = LineCurve()
        #expect(object.type == "LineCurve")
        #expect(object.v1.equals(Vector2(0, 0)))
        #expect(object.v2.equals(Vector2(0, 0)))
    }

    @Test("type")
    func type() {
        let object = LineCurve()
        #expect(object.type == "LineCurve")
    }

    @Test("isLineCurve")
    func isLineCurve() {
        let object = LineCurve()
        #expect(object.isLineCurve)
    }

    @Test("getPointAt")
    func getPointAt() {
        let curve = LineCurve(points[0], points[3])
        let expectedPoints = [
            Vector2(0, 0),
            Vector2(-2.4, 1.5),
            Vector2(-4, 2.5),
            Vector2(-8, 5),
        ]
        let values: [CGFloat] = [0, 0.3, 0.5, 1]
        for i in 0..<values.count {
            expectClose(curve.getPointAt(values[i]), expectedPoints[i])
        }
    }

    @Test("getTangent/getTangentAt")
    func getTangentGetTangentAt() {
        let curve = makeCurve()
        let tangent = curve.getTangent(0)
        let expectedTangent = CGFloat(0.5).squareRoot()
        expectClose(tangent.x, expectedTangent)
        expectClose(tangent.y, expectedTangent)

        let tangentAt = curve.getTangentAt(0)
        expectClose(tangentAt.x, expectedTangent)
        expectClose(tangentAt.y, expectedTangent)
    }

    @Test("Simple curve")
    func simpleCurve() {
        let curve = makeCurve()
        let expectedPoints = [
            Vector2(0, 0),
            Vector2(2, 2),
            Vector2(4, 4),
            Vector2(6, 6),
            Vector2(8, 8),
            Vector2(10, 10),
        ]
        let points = curve.getPoints()
        #expect(points.count == expectedPoints.count)
        for i in 0..<expectedPoints.count {
            expectClose(points[i], expectedPoints[i])
        }

        let second = LineCurve(self.points[1], self.points[2])
        let secondExpected = [
            Vector2(10, 10),
            Vector2(6, 10),
            Vector2(2, 10),
            Vector2(-2, 10),
            Vector2(-6, 10),
            Vector2(-10, 10),
        ]
        let secondPoints = second.getPoints()
        #expect(secondPoints.count == secondExpected.count)
        for i in 0..<secondExpected.count {
            expectClose(secondPoints[i], secondExpected[i])
        }
    }

    @Test("getLength/getLengths")
    func getLengthGetLengths() {
        let curve = makeCurve()
        expectClose(curve.getLength(), CGFloat(200).squareRoot())

        let lengths = curve.getLengths(5)
        let expectedLengths: [CGFloat] = [
            0,
            CGFloat(8).squareRoot(),
            CGFloat(32).squareRoot(),
            CGFloat(72).squareRoot(),
            CGFloat(128).squareRoot(),
            CGFloat(200).squareRoot(),
        ]
        #expect(lengths.count == expectedLengths.count)
        for i in 0..<expectedLengths.count {
            expectClose(lengths[i], expectedLengths[i])
        }
    }

    @Test("getUtoTmapping")
    func getUtoTmapping() {
        let curve = makeCurve()
        let start = curve.getUtoTmapping(0, 0)
        let end = curve.getUtoTmapping(0, curve.getLength())
        let somewhere = curve.getUtoTmapping(0.3, 0)
        #expect(start == 0)
        #expect(end == 1)
        expectClose(somewhere, 0.3)
    }

    @Test("getSpacedPoints")
    func getSpacedPoints() {
        let curve = makeCurve()
        let expectedPoints = [
            Vector2(0, 0),
            Vector2(2.5, 2.5),
            Vector2(5, 5),
            Vector2(7.5, 7.5),
            Vector2(10, 10),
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
        curve.arcLengthDivisions = 50
        let copy = curve.clone()
        #expect(copy !== curve)
        #expect(copy.arcLengthDivisions == 50)
        expectClose(copy.v1, points[0])
        expectClose(copy.v2, points[1])

        let json = curve.toJSON()
        #expect(json["type"] as? String == "LineCurve")
        let restored = LineCurve().fromJSON(json)
        expectClose(restored.v1, points[0])
        expectClose(restored.v2, points[1])
        #expect(restored.arcLengthDivisions == 50)
    }
}
