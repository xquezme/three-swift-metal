import CoreGraphics
import Foundation
import Testing
import ThreeMath

@testable import ThreeCurves

@MainActor
@Suite("EllipseCurve")
struct EllipseCurveTests {
    private func makeCurve() -> EllipseCurve {
        EllipseCurve(0, 0, 10, 10, 0, 2 * .pi, false, 0)
    }

    @Test("Extending")
    func extending() {
        let object = EllipseCurve()
        #expect(object is Curve<Vector2>)
    }

    @Test("Instancing")
    func instancing() {
        let object = EllipseCurve()
        #expect(object.type == "EllipseCurve")
        #expect(object.aX == 0)
        #expect(object.aY == 0)
        #expect(object.xRadius == 1)
        #expect(object.yRadius == 1)
        #expect(object.aStartAngle == 0)
        #expect(object.aEndAngle == 2 * .pi)
        #expect(object.aClockwise == false)
        #expect(object.aRotation == 0)
    }

    @Test("type")
    func type() {
        let object = EllipseCurve()
        #expect(object.type == "EllipseCurve")
    }

    @Test("isEllipseCurve")
    func isEllipseCurve() {
        let object = EllipseCurve()
        #expect(object.isEllipseCurve)
    }

    @Test("Simple curve")
    func simpleCurve() {
        let curve = makeCurve()
        let expectedPoints = [
            Vector2(10, 0),
            Vector2(0, 10),
            Vector2(-10, 0),
            Vector2(0, -10),
            Vector2(10, 0),
        ]

        let points = curve.getPoints(expectedPoints.count - 1)
        #expect(points.count == expectedPoints.count)
        for i in 0..<expectedPoints.count {
            expectClose(points[i], expectedPoints[i])
        }
    }

    @Test("getLength/getLengths")
    func getLengthGetLengths() {
        let curve = makeCurve()
        expectClose(curve.getLength(), 62.829269247282795)

        let expectedLengths: [CGFloat] = [
            0,
            11.755705045849462,
            23.51141009169892,
            35.26711513754839,
            47.02282018339785,
            58.77852522924731,
        ]
        let lengths = curve.getLengths(expectedLengths.count - 1)
        #expect(lengths.count == expectedLengths.count)
        for i in 0..<expectedLengths.count {
            expectClose(lengths[i], expectedLengths[i])
        }
    }

    @Test("getPoint/getPointAt")
    func getPointGetPointAt() {
        let curve = makeCurve()
        for value: CGFloat in [0, 0.3, 0.5, 0.7, 1] {
            let expectedX = cos(value * .pi * 2) * 10
            let expectedY = sin(value * .pi * 2) * 10
            let point = curve.getPoint(value)
            let at = curve.getPointAt(value)
            expectClose(point.x, expectedX, tolerance: 1e-4)
            expectClose(point.y, expectedY, tolerance: 1e-4)
            expectClose(at.x, expectedX, tolerance: 1e-4)
            expectClose(at.y, expectedY, tolerance: 1e-4)
        }
    }

    @Test("getTangent")
    func getTangent() {
        let curve = makeCurve()
        let expectedTangents = [
            Vector2(-0.000314159260186071, 0.9999999506519786),
            Vector2(-1, 0),
            Vector2(0, -1),
            Vector2(1, 0),
            Vector2(0.00031415926018600165, 0.9999999506519784),
        ]
        let values: [CGFloat] = [0, 0.25, 0.5, 0.75, 1]
        for i in 0..<values.count {
            let tangent = curve.getTangent(values[i])
            expectClose(tangent.x, expectedTangents[i].x, tolerance: 1e-3)
            expectClose(tangent.y, expectedTangents[i].y, tolerance: 1e-3)
        }
    }

    @Test("getUtoTmapping")
    func getUtoTmapping() {
        let curve = makeCurve()
        let start = curve.getUtoTmapping(0, 0)
        let end = curve.getUtoTmapping(0, curve.getLength())
        let somewhere = curve.getUtoTmapping(0.7, 1)
        #expect(start == 0)
        #expect(end == 1)
        expectClose(somewhere, 0.01591614882650014)
    }

    @Test("getSpacedPoints")
    func getSpacedPoints() {
        let curve = makeCurve()
        let expectedPoints = [
            Vector2(10, 0),
            Vector2(3.0901699437494603, 9.51056516295154),
            Vector2(-8.090169943749492, 5.877852522924707),
            Vector2(-8.090169943749459, -5.877852522924751),
            Vector2(3.0901699437494807, -9.510565162951533),
            Vector2(10, -2.4492935982947065e-15),
        ]
        let points = curve.getSpacedPoints()
        #expect(points.count == expectedPoints.count)
        for i in 0..<expectedPoints.count {
            expectClose(points[i], expectedPoints[i])
        }
    }

    @Test("clockwise, partial and rotated arcs")
    func variants() {
        let half = EllipseCurve(0, 0, 2, 2, 0, .pi, false, 0)
        expectClose(half.getPoint(0), Vector2(2, 0))
        expectClose(half.getPoint(0.5), Vector2(0, 2))
        expectClose(half.getPoint(1), Vector2(-2, 0))

        let clockwise = EllipseCurve(0, 0, 2, 2, 0, .pi, true, 0)
        expectClose(clockwise.getPoint(0.5), Vector2(0, -2))

        let rotated = EllipseCurve(0, 0, 2, 1, 0, 2 * .pi, false, .pi / 2)
        expectClose(rotated.getPoint(0.25), Vector2(-1, 0), tolerance: 1e-4)

        let same = EllipseCurve(0, 0, 1, 1, 0, 0, false, 0)
        expectClose(same.getPoint(0.5), Vector2(1, 0))
    }

    @Test("copy, clone and JSON")
    func copyAndJSON() {
        let curve = EllipseCurve(1, 2, 3, 4, 0.5, 2.5, true, 0.25)
        let copy = curve.clone()
        #expect(copy !== curve)
        #expect(copy.type == "EllipseCurve")
        #expect(copy.aX == 1)
        #expect(copy.aY == 2)
        #expect(copy.xRadius == 3)
        #expect(copy.yRadius == 4)
        #expect(copy.aStartAngle == 0.5)
        #expect(copy.aEndAngle == 2.5)
        #expect(copy.aClockwise)
        #expect(copy.aRotation == 0.25)

        let json = curve.toJSON()
        #expect(json["type"] as? String == "EllipseCurve")
        let restored = EllipseCurve().fromJSON(json)
        #expect(restored.aX == 1)
        #expect(restored.aY == 2)
        #expect(restored.xRadius == 3)
        #expect(restored.yRadius == 4)
        #expect(restored.aStartAngle == 0.5)
        #expect(restored.aEndAngle == 2.5)
        #expect(restored.aClockwise)
        #expect(restored.aRotation == 0.25)
    }
}
