import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeCurves
import ThreeMath

@testable import ThreeGeometries

@MainActor
@Suite("ExtrudeGeometry")
struct ExtrudeGeometryTests {
    private func makeSquareShape() -> Shape {
        let shape = Shape()
        shape.moveTo(0, 0)
        shape.lineTo(0, 2)
        shape.lineTo(2, 2)
        shape.lineTo(2, 0)
        return shape
    }

    private func makeGeometries() -> [ExtrudeGeometry] {
        let shape = makeSquareShape()
        let path = CatmullRomCurve3([
            Vector3(0, 0, 0),
            Vector3(0, 2, 0),
            Vector3(0, 4, 0),
        ])
        return [
            ExtrudeGeometry(),
            ExtrudeGeometry(shape),
            ExtrudeGeometry([shape]),
            ExtrudeGeometry(shape, ExtrudeGeometry.Options(bevelEnabled: false)),
            ExtrudeGeometry(shape, ExtrudeGeometry.Options(steps: 2, depth: 3, bevelEnabled: false)),
            ExtrudeGeometry(shape, ExtrudeGeometry.Options(steps: 4, extrudePath: path)),
        ]
    }

    @Test("Extending")
    func extending() {
        #expect((ExtrudeGeometry() as Any) is BufferGeometry)
    }

    @Test("Instancing")
    func instancing() {
        #expect(ExtrudeGeometry().type == "ExtrudeGeometry")
    }

    @Test("type")
    func type() {
        #expect(ExtrudeGeometry().type == "ExtrudeGeometry")
    }

    @Test("Standard geometry tests")
    func standardGeometryTests() {
        runStandardGeometryTests(makeGeometries())
    }

    @Test("default attributes, groups and bounds")
    func defaultGeometry() {
        let geometry = ExtrudeGeometry()
        #expect(geometry.isExtrudeGeometry)
        #expect(geometry.getIndex() == nil)
        #expect(geometry.getAttribute("position")?.count == 180)
        #expect(geometry.getAttribute("uv")?.count == 180)
        #expect(geometry.getAttribute("normal")?.count == 180)
        #expect(
            geometry.groups == [
                GeometryGroup(start: 0, count: 12, materialIndex: 0),
                GeometryGroup(start: 12, count: 168, materialIndex: 1),
            ]
        )

        geometry.computeBoundingBox()
        expectClose(geometry.boundingBox!.min, Vector3(-0.6, -0.6, -0.2), tolerance: 0.001)
        expectClose(geometry.boundingBox!.max, Vector3(0.6, 0.6, 1.2), tolerance: 0.001)

        let positions = geometry.getAttribute("position")!.array.toArray()
        expectElementsClose(
            Array(positions.prefix(18)),
            [
                0.5, 0.5, -0.2,
                0.5, -0.5, -0.2,
                -0.5, -0.5, -0.2,
                -0.5, -0.5, -0.2,
                -0.5, 0.5, -0.2,
                0.5, 0.5, -0.2,
            ],
            tolerance: 0.001,
        )

        let uvs = geometry.getAttribute("uv")!.array.toArray()
        expectElementsClose(
            Array(uvs.prefix(12)),
            [
                0.5, 0.5,
                0.5, -0.5,
                -0.5, -0.5,
                -0.5, -0.5,
                -0.5, 0.5,
                0.5, 0.5,
            ],
            tolerance: 0.001,
        )

        let normals = geometry.getAttribute("normal")!.array.toArray()
        expectElementsClose(
            Array(normals.prefix(9)),
            [
                0, 0, -1,
                0, 0, -1,
                0, 0, -1,
            ],
            tolerance: 0.001,
        )
    }

    @Test("bevel defaults and options")
    func bevelOptions() {
        let options = ExtrudeGeometry.Options()
        #expect(options.curveSegments == 12)
        #expect(options.steps == 1)
        #expect(options.depth == 1)
        #expect(options.bevelEnabled)
        #expect(options.bevelThickness == 0.2)
        #expect(options.bevelSize == 0.1)
        #expect(options.bevelOffset == 0)
        #expect(options.bevelSegments == 3)

        let geometry = ExtrudeGeometry(makeSquareShape())
        #expect(geometry.getAttribute("position")?.count == 180)
        geometry.computeBoundingBox()
        expectClose(geometry.boundingBox!.min, Vector3(-0.1, -0.1, -0.2), tolerance: 0.001)
        expectClose(geometry.boundingBox!.max, Vector3(2.1, 2.1, 1.2), tolerance: 0.001)

        let oneSegment = ExtrudeGeometry(
            makeSquareShape(),
            ExtrudeGeometry.Options(bevelSegments: 1),
        )
        #expect(oneSegment.getAttribute("position")?.count == 84)
        #expect(
            oneSegment.groups == [
                GeometryGroup(start: 0, count: 12, materialIndex: 0),
                GeometryGroup(start: 12, count: 72, materialIndex: 1),
            ]
        )
    }

    @Test("bevel disabled with depth and steps")
    func noBevelDepthAndSteps() {
        let shape = makeSquareShape()
        let geometry = ExtrudeGeometry(
            shape,
            ExtrudeGeometry.Options(bevelEnabled: false),
        )
        #expect(geometry.getAttribute("position")?.count == 36)
        #expect(
            geometry.groups == [
                GeometryGroup(start: 0, count: 12, materialIndex: 0),
                GeometryGroup(start: 12, count: 24, materialIndex: 1),
            ]
        )
        geometry.computeBoundingBox()
        expectClose(geometry.boundingBox!.min, Vector3(0, 0, 0), tolerance: 0.001)
        expectClose(geometry.boundingBox!.max, Vector3(2, 2, 1), tolerance: 0.001)

        let stepped = ExtrudeGeometry(
            shape,
            ExtrudeGeometry.Options(steps: 2, depth: 3, bevelEnabled: false),
        )
        #expect(stepped.getAttribute("position")?.count == 60)
        #expect(
            stepped.groups == [
                GeometryGroup(start: 0, count: 12, materialIndex: 0),
                GeometryGroup(start: 12, count: 48, materialIndex: 1),
            ]
        )
        stepped.computeBoundingBox()
        expectClose(stepped.boundingBox!.min, Vector3(0, 0, 0), tolerance: 0.001)
        expectClose(stepped.boundingBox!.max, Vector3(2, 2, 3), tolerance: 0.001)
    }

    @Test("shape with hole")
    func shapeWithHole() {
        let shape = makeSquareShape()
        let hole = Path()
        hole.moveTo(0.5, 0.5)
        hole.lineTo(0.5, 1.5)
        hole.lineTo(1.5, 1.5)
        hole.lineTo(1.5, 0.5)
        shape.holes.append(hole)

        let geometry = ExtrudeGeometry(
            shape,
            ExtrudeGeometry.Options(bevelEnabled: false),
        )
        #expect(geometry.getAttribute("position")?.count == 96)
        #expect(
            geometry.groups == [
                GeometryGroup(start: 0, count: 48, materialIndex: 0),
                GeometryGroup(start: 48, count: 48, materialIndex: 1),
            ]
        )
        let positions = geometry.getAttribute("position")!.array.toArray()
        expectElementsClose(
            Array(positions.prefix(18)),
            [
                0.5, 1.5, 0,
                0.5, 0.5, 0,
                0, 0, 0,
                0, 0, 0,
                0.5, 0.5, 0,
                1.5, 0.5, 0,
            ],
            tolerance: 0.001,
        )
    }

    @Test("extrude path")
    func extrudePath() {
        let shape = makeSquareShape()
        let path = CatmullRomCurve3([
            Vector3(0, 0, 0),
            Vector3(0, 2, 0),
            Vector3(0, 4, 0),
        ])
        let geometry = ExtrudeGeometry(
            shape,
            ExtrudeGeometry.Options(steps: 4, extrudePath: path),
        )
        #expect(geometry.getAttribute("position")?.count == 108)
        #expect(
            geometry.groups == [
                GeometryGroup(start: 0, count: 12, materialIndex: 0),
                GeometryGroup(start: 12, count: 96, materialIndex: 1),
            ]
        )
        geometry.computeBoundingBox()
        expectClose(geometry.boundingBox!.min, Vector3(-2, 0, -2), tolerance: 0.001)
        expectClose(geometry.boundingBox!.max, Vector3(0, 4, 0), tolerance: 0.001)

        let positions = geometry.getAttribute("position")!.array.toArray()
        expectElementsClose(
            Array(positions.prefix(18)),
            [
                0, 0, -2,
                0, 0, 0,
                -2, 0, 0,
                -2, 0, 0,
                -2, 0, -2,
                0, 0, -2,
            ],
            tolerance: 0.001,
        )
    }

    @Test("WorldUVGenerator")
    func worldUVGenerator() {
        let generator = WorldUVGenerator()
        let vertices: [CGFloat] = [
            0, 0, 0,
            1, 0, 0.5,
            0, 1, 0,
            1, 1, 1,
        ]
        let top = generator.generateTopUV(BufferGeometry(), vertices, 0, 1, 2)
        #expect(top == [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1)])

        let wall = generator.generateSideWallUV(BufferGeometry(), vertices, 0, 1, 2, 3)
        #expect(wall == [Vector2(0, 1), Vector2(1, 0.5), Vector2(0, 1), Vector2(1, 0)])
    }
}
