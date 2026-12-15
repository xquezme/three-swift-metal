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
@Suite("STLExporter")
struct STLExporterTests {
    private func triangleGeometry() -> BufferGeometry {
        let geometry = BufferGeometry()
        geometry.setAttribute(
            "position",
            Float32BufferAttribute([0, 0, 0, 1, 0, 0, 0, 1, 0], 3),
        )
        return geometry
    }

    @Test("ASCII output")
    func asciiOutput() throws {
        let mesh = Mesh(triangleGeometry(), MeshBasicMaterial())
        mesh.updateMatrixWorld()
        let result = STLExporter().parse(mesh)
        let text = try #require(result.string)
        #expect(text.hasPrefix("solid exported\n"))
        #expect(text.hasSuffix("endsolid exported\n"))
        #expect(text.components(separatedBy: "facet normal").count - 1 == 1)
        #expect(text.contains("facet normal 0 0 1"))
        #expect(text.contains("vertex 0 0 0"))
        #expect(text.contains("vertex 1 0 0"))
        #expect(text.contains("vertex 0 1 0"))
        #expect(result.data == nil)
    }

    @Test("binary output header, count, and triangles")
    func binaryOutput() throws {
        let mesh = Mesh(triangleGeometry(), MeshBasicMaterial())
        mesh.position.set(0, 0, 2)
        mesh.updateMatrixWorld()
        let result = STLExporter().parse(mesh, STLExporter.Options(binary: true))
        let data = try #require(result.data)
        #expect(data.count == 80 + 4 + 50)
        let count = readUInt32(data, 80)
        #expect(count == 1)
        let normalX = readFloat(data, 84)
        let normalY = readFloat(data, 88)
        let normalZ = readFloat(data, 92)
        #expect(abs(normalX) < 0.0001)
        #expect(abs(normalY) < 0.0001)
        #expect(abs(normalZ - 1) < 0.0001)
        #expect(abs(readFloat(data, 96)) < 0.0001)
        #expect(abs(readFloat(data, 104) - 2) < 0.0001)
        #expect(abs(readFloat(data, 108) - 1) < 0.0001)
        #expect(abs(readFloat(data, 116) - 2) < 0.0001)
        #expect(readUInt16(data, 132) == 0)
        #expect(result.string == nil)
    }

    @Test("multiple meshes merged and indexed geometry")
    func multipleMeshesAndIndexed() throws {
        let indexed = BufferGeometry()
        indexed.setAttribute(
            "position",
            Float32BufferAttribute([0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 1, 0], 3),
        )
        indexed.setIndex([0, 1, 2, 0, 2, 3])
        let first = Mesh(indexed, MeshBasicMaterial())
        let second = Mesh(triangleGeometry(), MeshBasicMaterial())
        second.position.x = 5
        let scene = Scene()
        scene.add(first, second)
        scene.updateMatrixWorld()

        let result = STLExporter().parse(scene, STLExporter.Options(binary: true))
        let data = try #require(result.data)
        #expect(readUInt32(data, 80) == 3)
        #expect(data.count == 84 + 3 * 50)
    }

    @Test("geometry without position is skipped")
    func missingPosition() throws {
        let mesh = Mesh(BufferGeometry(), MeshBasicMaterial())
        mesh.updateMatrixWorld()
        let result = STLExporter().parse(mesh)
        let text = try #require(result.string)
        #expect(!text.contains("facet normal"))
    }
}

private func readUInt32(_ data: Data, _ offset: Int) -> UInt32 {
    var value: UInt32 = 0
    for index in 0..<4 {
        value |= UInt32(data[offset + index]) << UInt32(index * 8)
    }
    return value
}

private func readUInt16(_ data: Data, _ offset: Int) -> UInt16 {
    UInt16(data[offset]) | (UInt16(data[offset + 1]) << 8)
}

private func readFloat(_ data: Data, _ offset: Int) -> CGFloat {
    CGFloat(floatBits: readUInt32(data, offset))
}
