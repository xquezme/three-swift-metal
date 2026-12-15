import Testing
import ThreeMath

@testable import ThreeCurves

@MainActor
@Suite("ShapePath")
struct ShapePathTests {
    @Test("Instancing")
    func instancing() {
        let object = ShapePath()
        #expect(object.type == "ShapePath")
        #expect(object.subPaths.isEmpty)
        #expect(object.currentPath == nil)
        #expect(object.userData.isEmpty)
    }

    @Test("type")
    func type() {
        let object = ShapePath()
        #expect(object.type == "ShapePath")
    }

    @Test("path commands")
    func pathCommands() {
        let path = ShapePath()
        path.moveTo(0, 0)
        #expect(path.subPaths.count == 1)
        #expect(path.currentPath != nil)

        path.lineTo(1, 0)
        path.quadraticCurveTo(1.5, 0.5, 1, 1)
        path.bezierCurveTo(0.8, 1.2, 0.2, 1.2, 0, 1)
        path.splineThru([Vector2(-0.2, 0.8), Vector2(0, 0)])

        #expect(path.subPaths.count == 1)
        let curves = path.subPaths[0].curves
        #expect(curves.count == 4)
        #expect(curves[0] is LineCurve)
        #expect(curves[1] is QuadraticBezierCurve)
        #expect(curves[2] is CubicBezierCurve)
        #expect(curves[3] is SplineCurve)

        path.moveTo(5, 5)
        #expect(path.subPaths.count == 2)
        #expect(path.currentPath === path.subPaths[1])
    }

    @Test("single rectangle shape")
    func rectangleShape() {
        let path = ShapePath()
        path.moveTo(0, 0)
        path.lineTo(4, 0)
        path.lineTo(4, 4)
        path.lineTo(0, 4)

        let shapes = path.toShapes()
        #expect(shapes.count == 1)
        #expect(shapes[0].curves.count == 3)
        #expect(shapes[0].holes.isEmpty)
        expectClose(shapes[0].curves[0].getPoint(0), Vector2(0, 0))
        expectClose(shapes[0].curves[2].getPoint(1), Vector2(0, 4))
    }

    @Test("circle shape")
    func circleShape() {
        let path = ShapePath()
        path.moveTo(0, 2)
        path.splineThru([
            Vector2(2, 0),
            Vector2(0, -2),
            Vector2(-2, 0),
            Vector2(0, 2),
        ])

        let shapes = path.toShapes()
        #expect(shapes.count == 1)
        #expect(shapes[0].curves.count == 1)
        #expect(shapes[0].holes.isEmpty)
    }

    @Test("holes honor winding order")
    func windingHoles() {
        let outer = ShapePath()
        outer.moveTo(0, 0)
        outer.lineTo(4, 0)
        outer.lineTo(4, 4)
        outer.lineTo(0, 4)

        let sameWinding = ShapePath()
        sameWinding.moveTo(0, 0)
        sameWinding.lineTo(4, 0)
        sameWinding.lineTo(4, 4)
        sameWinding.lineTo(0, 4)
        sameWinding.moveTo(1, 1)
        sameWinding.lineTo(3, 1)
        sameWinding.lineTo(3, 3)
        sameWinding.lineTo(1, 3)

        let sameShapes = sameWinding.toShapes()
        #expect(sameShapes.count == 1)
        #expect(sameShapes[0].holes.isEmpty)

        let opposite = ShapePath()
        opposite.moveTo(0, 0)
        opposite.lineTo(4, 0)
        opposite.lineTo(4, 4)
        opposite.lineTo(0, 4)
        opposite.moveTo(1, 1)
        opposite.lineTo(1, 3)
        opposite.lineTo(3, 3)
        opposite.lineTo(3, 1)

        let oppositeShapes = opposite.toShapes()
        #expect(oppositeShapes.count == 1)
        #expect(oppositeShapes[0].holes.count == 1)
        #expect(oppositeShapes[0].holes[0].curves.count == 3)
    }

    @Test("evenodd fill rule")
    func evenoddFillRule() {
        let path = ShapePath()
        path.userData["style"] = ["fillRule": "evenodd"]
        path.moveTo(0, 0)
        path.lineTo(4, 0)
        path.lineTo(4, 4)
        path.lineTo(0, 4)
        path.moveTo(1, 1)
        path.lineTo(3, 1)
        path.lineTo(3, 3)
        path.lineTo(1, 3)

        let shapes = path.toShapes()
        #expect(shapes.count == 1)
        #expect(shapes[0].holes.count == 1)
    }

    @Test("disjoint shapes")
    func disjointShapes() {
        let path = ShapePath()
        path.moveTo(0, 0)
        path.lineTo(2, 0)
        path.lineTo(2, 2)
        path.lineTo(0, 2)
        path.moveTo(5, 5)
        path.lineTo(7, 5)
        path.lineTo(7, 7)
        path.lineTo(5, 7)

        let shapes = path.toShapes()
        #expect(shapes.count == 2)
        #expect(shapes.allSatisfy { $0.holes.isEmpty })
    }

    @Test("degenerate sub-paths are ignored")
    func degenerateSubPaths() {
        let path = ShapePath()
        path.moveTo(0, 0)
        path.lineTo(1, 0)

        #expect(path.toShapes().isEmpty)

        let flat = ShapePath()
        flat.moveTo(0, 0)
        flat.lineTo(1, 0)
        flat.lineTo(2, 0)
        #expect(flat.toShapes().isEmpty)
    }
}
