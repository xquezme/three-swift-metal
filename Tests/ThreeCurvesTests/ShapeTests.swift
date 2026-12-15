import Testing
import ThreeMath

@testable import ThreeCurves

@MainActor
@Suite("Shape")
struct ShapeTests {
    @Test("Extending")
    func extending() {
        let object = Shape()
        #expect(object is Path)
    }

    @Test("Instancing")
    func instancing() {
        let object = Shape()
        #expect(object.type == "Shape")
        #expect(!object.uuid.isEmpty)
        #expect(object.holes.isEmpty)
    }

    @Test("type")
    func type() {
        let object = Shape()
        #expect(object.type == "Shape")
    }

    @Test("setFromPoints and extractPoints")
    func extractPoints() {
        let shape = Shape([
            Vector2(0, 0),
            Vector2(4, 0),
            Vector2(4, 4),
            Vector2(0, 4),
        ])
        #expect(shape.curves.count == 3)
        #expect(shape.currentPoint.equals(Vector2(0, 4)))

        let contours = shape.extractPoints(1)
        #expect(contours.holes.isEmpty)
        #expect(contours.shape.count == 4)
        expectClose(contours.shape[0], Vector2(0, 0))
        expectClose(contours.shape[1], Vector2(4, 0))
        expectClose(contours.shape[2], Vector2(4, 4))
        expectClose(contours.shape[3], Vector2(0, 4))
    }

    @Test("holes and getPointsHoles")
    func holes() {
        let shape = Shape()
        shape.moveTo(0, 0)
        shape.lineTo(10, 0)
        shape.lineTo(10, 10)
        shape.lineTo(0, 10)
        shape.lineTo(0, 0)

        let hole = Path()
        hole.moveTo(2, 2)
        hole.lineTo(2, 8)
        hole.lineTo(8, 8)
        hole.lineTo(8, 2)
        hole.lineTo(2, 2)
        shape.holes.append(hole)

        let holePoints = shape.getPointsHoles(1)
        #expect(holePoints.count == 1)
        #expect(holePoints[0].count == 5)
        expectClose(holePoints[0][0], Vector2(2, 2))
        expectClose(holePoints[0][2], Vector2(8, 8))

        let contours = shape.extractPoints(1)
        #expect(contours.shape.count == 5)
        #expect(contours.holes.count == 1)
        #expect(contours.holes[0].count == 5)
    }

    @Test("copy and clone")
    func copyAndClone() {
        let shape = Shape()
        shape.moveTo(0, 0)
        shape.lineTo(5, 0)
        shape.lineTo(5, 5)
        shape.lineTo(0, 0)
        let hole = Path()
        hole.moveTo(1, 1)
        hole.lineTo(1, 2)
        hole.lineTo(2, 2)
        hole.lineTo(1, 1)
        shape.holes.append(hole)

        let copy = shape.clone()
        #expect(copy !== shape)
        #expect(copy.type == "Shape")
        #expect(copy.uuid != shape.uuid)
        #expect(copy.curves.count == shape.curves.count)
        #expect(copy.curves[0] !== shape.curves[0])
        #expect(copy.holes.count == 1)
        #expect(copy.holes[0] !== shape.holes[0])
        expectClose(copy.currentPoint, shape.currentPoint)
        expectClose(copy.holes[0].currentPoint, hole.currentPoint)
    }

    @Test("toJSON and fromJSON")
    func json() {
        let shape = Shape()
        shape.moveTo(0, 0)
        shape.lineTo(4, 0)
        shape.lineTo(4, 4)
        shape.lineTo(0, 0)
        let hole = Path()
        hole.moveTo(1, 1)
        hole.lineTo(2, 1)
        hole.lineTo(2, 2)
        hole.lineTo(1, 1)
        shape.holes.append(hole)

        let json = shape.toJSON()
        #expect(json["type"] as? String == "Shape")
        #expect(json["uuid"] as? String == shape.uuid)
        let holeItems = json["holes"] as? [[String: Any]]
        #expect(holeItems?.count == 1)

        let restored = Shape().fromJSON(json)
        #expect(restored.uuid == shape.uuid)
        #expect(restored.curves.count == 3)
        #expect(restored.holes.count == 1)
        #expect(restored.holes[0].curves.count == 3)
        expectClose(restored.currentPoint, shape.currentPoint)
        expectClose(restored.holes[0].currentPoint, hole.currentPoint)
    }
}
