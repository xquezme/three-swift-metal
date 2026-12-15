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
@Suite("PLYExporter")
struct PLYExporterTests {
    private func triangleGeometry(includeAttributes: Bool = true) -> BufferGeometry {
        let geometry = BufferGeometry()
        geometry.setAttribute(
            "position",
            Float32BufferAttribute([0, 0, 0, 1, 0, 0, 0, 1, 0], 3),
        )
        if includeAttributes {
            geometry.setAttribute(
                "normal",
                Float32BufferAttribute([0, 0, 1, 0, 0, 1, 0, 0, 1], 3),
            )
            geometry.setAttribute(
                "uv",
                Float32BufferAttribute([0, 0, 1, 0, 0, 1], 2),
            )
            geometry.setAttribute(
                "color",
                Uint8BufferAttribute([255, 0, 0, 0, 255, 0, 0, 0, 255], 3, true),
            )
        }
        geometry.setIndex([0, 1, 2])
        return geometry
    }

    @Test("ASCII header, vertices, and faces")
    func asciiOutput() throws {
        let mesh = Mesh(triangleGeometry(), MeshBasicMaterial())
        mesh.updateMatrixWorld()
        var callbackResult: PLYExportResult?
        let result = PLYExporter().parse(mesh, { callbackResult = $0 })
        #expect(callbackResult == result)
        let text = try #require(result?.string)
        #expect(text.hasPrefix("ply\nformat ascii 1.0\n"))
        #expect(text.contains("element vertex 3\n"))
        #expect(text.contains("property float x\nproperty float y\nproperty float z\n"))
        #expect(text.contains("property float nx\nproperty float ny\nproperty float nz\n"))
        #expect(text.contains("property float s\nproperty float t\n"))
        #expect(text.contains("property float red\nproperty float green\nproperty float blue\n"))
        #expect(text.contains("element face 1\nproperty list uchar int vertex_index\nend_header\n"))
        let rows = text.split(separator: "\n").map(String.init)
        let headerEnd = try #require(rows.firstIndex(of: "end_header"))
        #expect(rows[headerEnd + 1].hasPrefix("0 0 0"))
        #expect(rows[headerEnd + 2].hasPrefix("1 0 0"))
        #expect(rows[headerEnd + 3].hasPrefix("0 1 0"))
        #expect(rows[headerEnd + 4] == "3 0 1 2")
    }

    @Test("binary little endian layout")
    func binaryLittleEndian() throws {
        let mesh = Mesh(triangleGeometry(), MeshBasicMaterial())
        mesh.updateMatrixWorld()
        let result = PLYExporter().parse(mesh, options: .init(binary: true, littleEndian: true))
        let data = try #require(result?.data)
        let headerText = "ply\nformat binary_little_endian 1.0\n"
        let headerEnd = try #require(data.range(of: Data("end_header\n".utf8)))
        #expect(String(decoding: data.prefix(headerText.utf8.count), as: UTF8.self) == headerText)
        let headerString = String(decoding: data.prefix(headerEnd.upperBound), as: UTF8.self)
        #expect(headerString.contains("element vertex 3\n"))
        #expect(headerString.contains("element face 1\n"))
        let fullHeader = headerEnd.upperBound
        let stride = 3 * 4 + 3 * 4 + 2 * 4 + 3 * 4
        #expect(data.count == fullHeader + 3 * stride + 13)
        let faceOffset = fullHeader + 3 * stride
        #expect(data[faceOffset] == 3)
        #expect(readLE32(data, faceOffset + 1) == 0)
        #expect(readLE32(data, faceOffset + 5) == 1)
        #expect(readLE32(data, faceOffset + 9) == 2)
    }

    @Test("binary defaults to big endian")
    func binaryBigEndian() throws {
        let mesh = Mesh(triangleGeometry(includeAttributes: false), MeshBasicMaterial())
        mesh.updateMatrixWorld()
        let result = PLYExporter().parse(mesh, options: .init(binary: true))
        let data = try #require(result?.data)
        let text = String(decoding: data.prefix(64), as: UTF8.self)
        #expect(text.hasPrefix("ply\nformat binary_big_endian 1.0\n"))
        let endHeader = try #require(data.range(of: Data("end_header\n".utf8)))
        let offset = endHeader.upperBound
        #expect(readBE32(data, offset) == 0)
        #expect(readBE32(data, offset + 4) == 0)
        #expect(readBE32(data, offset + 8) == 0)
        #expect(abs(readBEFloat(data, offset + 12) - 1) < 0.0001)
    }

    @Test("excluded attributes and points cloud")
    func excludeAttributesAndPoints() throws {
        let mesh = Mesh(triangleGeometry(), MeshBasicMaterial())
        mesh.updateMatrixWorld()
        let result = PLYExporter().parse(
            mesh,
            options: .init(excludeAttributes: ["normal", "uv", "color", "index"]),
        )
        let text = try #require(result?.string)
        #expect(!text.contains("property float nx"))
        #expect(!text.contains("property float s"))
        #expect(!text.contains("property uchar red"))
        #expect(!text.contains("element face"))
        let rows = text.split(separator: "\n").map(String.init)
        let headerEnd = rows.firstIndex(of: "end_header")!
        #expect(rows[headerEnd + 1] == "0 0 0")
        #expect(rows[headerEnd + 2] == "1 0 0")
        #expect(rows[headerEnd + 3] == "0 1 0")

        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute([1, 2, 3, 4, 5, 6], 3))
        let points = Points(geometry, PointsMaterial())
        points.updateMatrixWorld()
        let pointResult = PLYExporter().parse(points)
        let pointText = try #require(pointResult?.string)
        #expect(pointText.contains("element vertex 2\n"))
        #expect(!pointText.contains("element face"))
        #expect(pointText.contains("1 2 3\n4 5 6\n"))
    }

    @Test("custom property mapping")
    func customPropertyMapping() throws {
        let geometry = triangleGeometry(includeAttributes: false)
        geometry.setAttribute(
            "temperature",
            Float32BufferAttribute([10, 20, 30], 1),
        )
        let mesh = Mesh(geometry, MeshBasicMaterial())
        mesh.updateMatrixWorld()
        let options = PLYExporter.Options(
            customPropertyMapping: ["temperature": ["temperature"]]
        )
        let text = try #require(PLYExporter().parse(mesh, options: options)?.string)
        #expect(text.contains("property float temperature\n"))
        let rows = text.split(separator: "\n").map(String.init)
        let headerEnd = rows.firstIndex(of: "end_header")!
        #expect(rows[headerEnd + 1].hasSuffix(" 10"))
        #expect(rows[headerEnd + 2].hasSuffix(" 20"))
        #expect(rows[headerEnd + 3].hasSuffix(" 30"))
    }

    @Test("invalid triangle count returns nil")
    func invalidTriangleCount() {
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute([0, 0, 0, 1, 0, 0], 3))
        let mesh = Mesh(geometry, MeshBasicMaterial())
        let result = PLYExporter().parse(mesh)
        #expect(result == nil)
    }

    @Test("async parse")
    func asyncParse() async throws {
        let mesh = Mesh(triangleGeometry(includeAttributes: false), MeshBasicMaterial())
        mesh.updateMatrixWorld()
        let result = await PLYExporter().parseAsync(mesh)
        let text = try #require(result?.string)
        #expect(text.contains("element vertex 3\n"))
    }
}

private func readLE32(_ data: Data, _ offset: Int) -> UInt32 {
    var value: UInt32 = 0
    for index in 0..<4 {
        value |= UInt32(data[offset + index]) << UInt32(index * 8)
    }
    return value
}

private func readBE32(_ data: Data, _ offset: Int) -> UInt32 {
    var value: UInt32 = 0
    for index in 0..<4 {
        value = (value << 8) | UInt32(data[offset + index])
    }
    return value
}

private func readBEFloat(_ data: Data, _ offset: Int) -> CGFloat {
    CGFloat(floatBits: readBE32(data, offset))
}
