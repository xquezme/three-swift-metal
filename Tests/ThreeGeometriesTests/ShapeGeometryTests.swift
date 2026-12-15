import Foundation
import Testing
import ThreeCore
import ThreeCurves
import ThreeMath

@testable import ThreeGeometries

@MainActor
@Suite("ShapeGeometry")
struct ShapeGeometryTests {
    private func makeTriangleShape() -> Shape {
        let shape = Shape()
        shape.moveTo(0, -1)
        shape.lineTo(1, 1)
        shape.lineTo(-1, 1)
        return shape
    }

    private func makeGeometries() -> [ShapeGeometry] {
        let triangle = makeTriangleShape()
        return [
            ShapeGeometry(),
            ShapeGeometry(triangle),
            ShapeGeometry([triangle]),
            ShapeGeometry(triangle, 6),
        ]
    }

    @Test("Extending")
    func extending() {
        #expect((ShapeGeometry() as Any) is BufferGeometry)
    }

    @Test("Instancing")
    func instancing() {
        #expect(ShapeGeometry().type == "ShapeGeometry")
    }

    @Test("type")
    func type() {
        #expect(ShapeGeometry().type == "ShapeGeometry")
    }

    @Test("Standard geometry tests")
    func standardGeometryTests() {
        runStandardGeometryTests(makeGeometries())
    }

    @Test("attributes and bounds")
    func attributesAndBounds() {
        let geometry = ShapeGeometry(makeTriangleShape())
        #expect(geometry.isShapeGeometry)
        #expect(geometry.getAttribute("position")?.count == 3)
        #expect(geometry.getAttribute("normal")?.count == 3)
        #expect(geometry.getAttribute("uv")?.count == 3)
        #expect(geometry.getIndex()?.count == 3)
        #expect(geometry.getIndex()!.array.toArray().map { Int($0) } == [1, 0, 2])
        #expect(geometry.groups.isEmpty)

        let positions = geometry.getAttribute("position")!.array.toArray()
        #expect(positions == [-1, 1, 0, 1, 1, 0, 0, -1, 0])
        let normals = geometry.getAttribute("normal")!.array.toArray()
        #expect(normals == [0, 0, 1, 0, 0, 1, 0, 0, 1])
        let uvs = geometry.getAttribute("uv")!.array.toArray()
        #expect(uvs == [-1, 1, 1, 1, 0, -1])

        geometry.computeBoundingBox()
        #expect(geometry.boundingBox?.min == Vector3(-1, -1, 0))
        #expect(geometry.boundingBox?.max == Vector3(1, 1, 0))
    }

    @Test("shape array adds groups")
    func shapeArrayGroups() {
        let triangle = makeTriangleShape()
        let geometry = ShapeGeometry([triangle, triangle])
        #expect(geometry.getAttribute("position")?.count == 6)
        #expect(geometry.getIndex()?.count == 6)
        #expect(geometry.groups.count == 2)
        #expect(
            geometry.groups == [
                GeometryGroup(start: 0, count: 3, materialIndex: 0),
                GeometryGroup(start: 3, count: 3, materialIndex: 1),
            ]
        )
    }

    @Test("shape with hole")
    func shapeWithHole() {
        let shape = Shape()
        shape.moveTo(0, 0)
        shape.lineTo(0, 2)
        shape.lineTo(2, 2)
        shape.lineTo(2, 0)

        let hole = Path()
        hole.moveTo(0.5, 0.5)
        hole.lineTo(0.5, 1.5)
        hole.lineTo(1.5, 1.5)
        hole.lineTo(1.5, 0.5)
        shape.holes.append(hole)

        let geometry = ShapeGeometry(shape)
        #expect(geometry.getAttribute("position")?.count == 8)
        #expect(geometry.getIndex()?.count == 24)
        #expect(
            geometry.getIndex()!.array.toArray().map { Int($0) } == [
                0, 7, 6, 4, 7, 0, 1, 0, 6, 4, 0, 3,
                2, 1, 6, 5, 4, 3, 2, 6, 5, 5, 3, 2,
            ]
        )
    }
}
