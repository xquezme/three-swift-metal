import CoreGraphics
import Foundation
import Testing
import ThreeMath

@testable import ThreeGeometries

@Suite("ShapeUtils")
struct ShapeUtilsTests {
    @Test("area")
    func area() {
        let clockwise = [
            Vector2(0, 0),
            Vector2(0, 1),
            Vector2(1, 1),
            Vector2(1, 0),
        ]
        #expect(ShapeUtils.area(clockwise) == -1)
        #expect(ShapeUtils.area(clockwise.reversed()) == 1)
    }

    @Test("isClockWise")
    func isClockWise() {
        let clockwise = [
            Vector2(0, 0),
            Vector2(0, 1),
            Vector2(1, 1),
            Vector2(1, 0),
        ]
        #expect(ShapeUtils.isClockWise(clockwise))
        #expect(!ShapeUtils.isClockWise(Array(clockwise.reversed())))
    }

    @Test("removeDupEndPts")
    func removeDupEndPts() {
        var contour = [
            Vector2(0, 0),
            Vector2(1, 0),
            Vector2(1, 1),
            Vector2(0, 0),
        ]
        ShapeUtils.removeDupEndPts(&contour)
        #expect(contour.count == 3)

        var short = [Vector2(0, 0), Vector2(0, 0)]
        ShapeUtils.removeDupEndPts(&short)
        #expect(short.count == 2)
    }

    @Test("addContour")
    func addContour() {
        var vertices: [CGFloat] = [9]
        ShapeUtils.addContour(&vertices, [Vector2(1, 2), Vector2(3, 4)])
        #expect(vertices == [9, 1, 2, 3, 4])
    }

    @Test("triangulateShape")
    func triangulateShape() {
        let square = [
            Vector2(0, 0),
            Vector2(0, 1),
            Vector2(1, 1),
            Vector2(1, 0),
        ]
        #expect(ShapeUtils.triangulateShape(square, []) == [[1, 0, 3], [3, 2, 1]])

        let concave = [
            Vector2(0, 0),
            Vector2(0, 2),
            Vector2(1, 1),
            Vector2(2, 2),
            Vector2(2, 0),
        ]
        #expect(ShapeUtils.triangulateShape(concave, []) == [[4, 3, 2], [2, 1, 0], [0, 4, 2]])
    }

    @Test("triangulateShape with hole")
    func triangulateShapeWithHole() {
        let square = [
            Vector2(0, 0),
            Vector2(0, 1),
            Vector2(1, 1),
            Vector2(1, 0),
        ]
        let hole = [
            Vector2(0.25, 0.25),
            Vector2(0.75, 0.25),
            Vector2(0.75, 0.75),
            Vector2(0.25, 0.75),
        ]
        let faces = ShapeUtils.triangulateShape(square, [hole])
        #expect(faces.count == 8)
        let expected: [[Int]] = [
            [0, 4, 7],
            [5, 4, 0],
            [1, 0, 7],
            [5, 0, 3],
            [2, 1, 7],
            [6, 5, 3],
            [2, 7, 6],
            [6, 3, 2],
        ]
        #expect(faces == expected)
    }

    @Test("triangulateShape removes duplicate end points")
    func triangulateShapeDuplicates() {
        let square = [
            Vector2(0, 0),
            Vector2(1, 1),
            Vector2(1, 0),
            Vector2(0, 0),
        ]
        #expect(!ShapeUtils.triangulateShape(square, []).isEmpty)
    }
}
