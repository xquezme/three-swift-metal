import Testing
import ThreeMath

@testable import ThreeCurves

@MainActor
@Suite("CurvePath")
struct CurvePathTests {
    @Test("Extending")
    func extending() {
        let object = CurvePath<Vector2>()
        #expect(object is Curve<Vector2>)
    }

    @Test("Instancing")
    func instancing() {
        let object = CurvePath<Vector2>()
        #expect(object.type == "CurvePath")
        #expect(object.curves.isEmpty)
        #expect(object.autoClose == false)
    }

    @Test("type")
    func type() {
        let object = Curve<Vector2>()
        #expect(object.type == "Curve")
        #expect(CurvePath<Vector2>().type == "CurvePath")
    }

    @Test("add and closePath")
    func addAndClosePath() {
        let path = CurvePath<Vector2>()
        path.add(LineCurve(Vector2(0, 0), Vector2(10, 10)))
        path.add(LineCurve(Vector2(10, 10), Vector2(20, 10)))
        #expect(path.curves.count == 2)

        path.closePath()
        #expect(path.curves.count == 3)
        let closing = path.curves[2]
        expectClose(closing.getPoint(0), Vector2(20, 10))
        expectClose(closing.getPoint(1), Vector2(0, 0))

        path.closePath()
        #expect(path.curves.count == 3)
    }

    @Test("closePath 3D")
    func closePath3D() {
        let path = CurvePath<Vector3>()
        path.add(LineCurve3(Vector3(0, 0, 0), Vector3(1, 0, 0)))
        path.closePath()
        #expect(path.curves.count == 2)
        #expect(path.curves[1] is LineCurve3)
        expectClose(path.curves[1].getPoint(0), Vector3(1, 0, 0))
        expectClose(path.curves[1].getPoint(1), Vector3(0, 0, 0))
    }

    private func makeSquarePath() -> CurvePath<Vector2> {
        let path = CurvePath<Vector2>()
        path.add(LineCurve(Vector2(0, 0), Vector2(10, 0)))
        path.add(LineCurve(Vector2(10, 0), Vector2(10, 10)))
        return path
    }

    @Test("getPoint and getLength")
    func getPointAndGetLength() {
        let path = makeSquarePath()
        #expect(path.curves.count == 2)
        expectClose(path.getLength(), 20)
        expectClose(path.getCurveLengths(), [10, 20])

        expectClose(path.getPoint(0), Vector2(0, 0))
        expectClose(path.getPoint(0.25), Vector2(5, 0))
        expectClose(path.getPoint(0.5), Vector2(10, 0))
        expectClose(path.getPoint(0.75), Vector2(10, 5))
        expectClose(path.getPoint(1), Vector2(10, 10))

        let empty = CurvePath<Vector2>()
        expectClose(empty.getPoint(0.5), Vector2(0, 0))
        #expect(empty.getLength() == 0)
    }

    @Test("updateArcLengths")
    func updateArcLengths() {
        let path = makeSquarePath()
        expectClose(path.getLength(), 20)

        let first = path.curves[0] as! LineCurve
        first.v2 = Vector2(30, 0)
        expectClose(path.getLength(), 20)

        first.updateArcLengths()
        path.updateArcLengths()
        expectClose(path.getLength(), 40)
        expectClose(path.getPoint(0.25), Vector2(10, 0))
    }

    @Test("getSpacedPoints")
    func getSpacedPoints() {
        let path = makeSquarePath()
        let points = path.getSpacedPoints(4)
        let expected = [
            Vector2(0, 0),
            Vector2(5, 0),
            Vector2(10, 0),
            Vector2(10, 5),
            Vector2(10, 10),
        ]
        #expect(points.count == expected.count)
        for i in 0..<expected.count {
            expectClose(points[i], expected[i])
        }

        path.autoClose = true
        let closed = path.getSpacedPoints(4)
        #expect(closed.count == 6)
        expectClose(closed[5], Vector2(0, 0))
    }

    @Test("getPoints")
    func getPoints() {
        let path = makeSquarePath()
        let points = path.getPoints()
        let expected = [
            Vector2(0, 0),
            Vector2(10, 0),
            Vector2(10, 10),
        ]
        #expect(points.count == expected.count)
        for i in 0..<expected.count {
            expectClose(points[i], expected[i])
        }

        path.autoClose = true
        let closed = path.getPoints()
        #expect(closed.count == 4)
        expectClose(closed[3], Vector2(0, 0))
    }

    @Test("getPoints uses curve-specific resolutions")
    func getPointsResolutions() {
        let path = CurvePath<Vector2>()
        path.add(EllipseCurve(0, 0, 1, 1, 0, .pi, false, 0))
        let ellipsePoints = path.getPoints(2)
        #expect(ellipsePoints.count == 5)

        let splinePath = CurvePath<Vector2>()
        splinePath.add(
            SplineCurve([
                Vector2(0, 0),
                Vector2(1, 1),
                Vector2(2, 0),
            ])
        )
        let splinePoints = splinePath.getPoints(2)
        #expect(splinePoints.count == 7)
    }

    @Test("copy, clone and JSON")
    func copyAndJSON() {
        let path = CurvePath<Vector2>()
        path.add(LineCurve(Vector2(0, 0), Vector2(3, 4)))
        path.add(LineCurve(Vector2(3, 4), Vector2(3, 10)))
        path.autoClose = true

        let copied = path.clone()
        #expect(copied !== path)
        #expect(copied.type == "CurvePath")
        #expect(copied.autoClose)
        #expect(copied.curves.count == 2)
        #expect(copied.curves[0] !== path.curves[0])
        expectClose(copied.getLength(), 11)

        let json = path.toJSON()
        #expect(json["type"] as? String == "CurvePath")
        #expect(json["autoClose"] as? Bool == true)
        let curveItems = json["curves"] as? [[String: Any]]
        #expect(curveItems?.count == 2)
        #expect(curveItems?[0]["type"] as? String == "LineCurve")

        let restored = CurvePath<Vector2>().fromJSON(json)
        #expect(restored.autoClose)
        #expect(restored.curves.count == 2)
        expectClose(restored.curves[0].getPoint(0), Vector2(0, 0))
        expectClose(restored.curves[1].getPoint(1), Vector2(3, 10))
        expectClose(restored.getLength(), 11)
    }

    @Test("3D JSON roundtrip")
    func json3D() {
        let path = CurvePath<Vector3>()
        path.add(LineCurve3(Vector3(0, 0, 0), Vector3(0, 0, 5)))
        let restored = CurvePath<Vector3>().fromJSON(path.toJSON())
        #expect(restored.curves.count == 1)
        #expect(restored.curves[0] is LineCurve3)
        expectClose(restored.getLength(), 5)
    }
}
