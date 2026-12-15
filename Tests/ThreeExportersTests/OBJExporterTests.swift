import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeExporters
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("OBJExporter")
struct OBJExporterTests {
    private func createSquare(_ index: [Int]) -> BufferGeometry {
        let geometry = BufferGeometry()
        geometry.setAttribute(
            "position",
            Float32BufferAttribute([0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 1, 0], 3),
        )
        geometry.setIndex(index)
        return geometry
    }

    private func lines(in output: String) -> [String] {
        output.split(separator: "\n").map(String.init).filter { $0.hasPrefix("l ") }
    }

    @Test("indexed line segments")
    func indexedLineSegments() {
        let object = LineSegments(createSquare([0, 1, 1, 2, 2, 3, 3, 0]))
        let result = OBJExporter().parse(object)
        #expect(lines(in: result) == ["l 1 2", "l 2 3", "l 3 4", "l 4 1"])
    }

    @Test("indexed line")
    func indexedLine() {
        let object = Line(createSquare([0, 1, 2, 3, 0]))
        let result = OBJExporter().parse(object)
        #expect(lines(in: result) == ["l 1 2 3 4 1 "])
    }

    @Test("mesh vertices normals uvs materials and faces")
    func meshAttributes() {
        let geometry = BufferGeometry()
        geometry.setAttribute(
            "position",
            Float32BufferAttribute([0, 0, 0, 1, 0, 0, 0, 1, 0], 3),
        )
        geometry.setAttribute(
            "normal",
            Float32BufferAttribute([0, 0, 1, 0, 0, 1, 0, 0, 1], 3),
        )
        geometry.setAttribute(
            "uv",
            Float32BufferAttribute([0, 0, 1, 0, 0, 1], 2),
        )
        geometry.setIndex([0, 1, 2])

        let material = MeshStandardMaterial(parameters: .init(name: "paint"))
        let mesh = Mesh(geometry, material)
        mesh.name = "triangle"
        mesh.position.set(1, 2, 3)
        mesh.updateMatrixWorld()

        let result = OBJExporter().parse(mesh)
        let rows = result.split(separator: "\n").map(String.init)
        #expect(rows[0] == "o triangle")
        #expect(rows[1] == "usemtl paint")
        #expect(rows[2] == "v 1 2 3")
        #expect(rows[3] == "v 2 2 3")
        #expect(rows[4] == "v 1 3 3")
        #expect(rows.contains("vt 0 0"))
        #expect(rows.contains("vt 1 0"))
        #expect(rows.contains("vt 0 1"))
        #expect(rows.contains("vn 0 0 1"))
        #expect(rows.contains("f 1/1/1 2/2/2 3/3/3"))
    }

    @Test("non-indexed geometry, ignored normal and uv")
    func nonIndexedGeometry() {
        let geometry = BufferGeometry()
        geometry.setAttribute(
            "position",
            Float32BufferAttribute([0, 0, 0, 1, 0, 0, 0, 1, 0], 3),
        )
        let mesh = Mesh(geometry, MeshBasicMaterial())
        mesh.name = "raw"
        mesh.updateMatrixWorld()

        let rows = OBJExporter().parse(mesh).split(separator: "\n").map(String.init)
        #expect(rows.contains("f 1 2 3"))
        #expect(!rows.contains { $0.hasPrefix("vt ") })
        #expect(!rows.contains { $0.hasPrefix("vn ") })
    }

    @Test("vertex colors exported as sRGB")
    func vertexColors() {
        let geometry = BufferGeometry()
        geometry.setAttribute(
            "position",
            Float32BufferAttribute([0, 0, 0, 1, 0, 0, 0, 1, 0], 3),
        )
        geometry.setAttribute(
            "color",
            Float32BufferAttribute([1, 0, 0, 0, 1, 0, 0, 0, 1], 3),
        )
        let mesh = Mesh(geometry, MeshBasicMaterial())
        mesh.updateMatrixWorld()
        let output = OBJExporter().parse(mesh)
        let vertexLines = output.split(separator: "\n").map(String.init).filter { $0.hasPrefix("v ") }
        #expect(vertexLines[0].split(separator: " ").count == 7)
        let components = vertexLines[0].split(separator: " ").dropFirst().compactMap { CGFloat($0) }
        #expect(abs(components[3] - 1) < 0.0001)
        #expect(abs(components[4]) < 0.0001)
        #expect(abs(components[5]) < 0.0001)
    }

    @Test("hierarchy traversal, points, and shared index offsets")
    func hierarchyPointsAndOffsets() {
        let scene = Scene()
        let first = BufferGeometry()
        first.setAttribute("position", Float32BufferAttribute([0, 0, 0, 1, 0, 0, 0, 1, 0], 3))
        let mesh = Mesh(first, MeshBasicMaterial())
        mesh.name = "first"
        mesh.updateMatrixWorld()

        let pointsGeometry = BufferGeometry()
        pointsGeometry.setAttribute(
            "position",
            Float32BufferAttribute([2, 2, 2, 3, 3, 3], 3),
        )
        let points = Points(pointsGeometry, PointsMaterial())
        points.name = "cloud"
        points.updateMatrixWorld()

        scene.add(mesh, points)
        scene.updateMatrixWorld()

        let output = OBJExporter().parse(scene)
        let rows = output.split(separator: "\n").map(String.init)
        #expect(rows.contains("o first"))
        #expect(rows.contains("o cloud"))
        #expect(rows.contains("v 2 2 2"))
        #expect(rows.contains("p 4 5 "))
    }

    @Test("mesh without material name omits usemtl")
    func meshWithoutMaterialName() {
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute([0, 0, 0, 1, 0, 0, 0, 1, 0], 3))
        let mesh = Mesh(geometry, MeshBasicMaterial())
        mesh.updateMatrixWorld()
        let output = OBJExporter().parse(mesh)
        #expect(!output.contains("usemtl"))
    }
}
