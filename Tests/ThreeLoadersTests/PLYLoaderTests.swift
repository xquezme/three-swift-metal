import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeLoaders
import ThreeMath

private let asciiPLYFixture = """
    ply
    format ascii 1.0
    comment created for tests
    element vertex 4
    property float x
    property float y
    property float z
    property float nx
    property float ny
    property float nz
    property float s
    property float t
    property uchar red
    property uchar green
    property uchar blue
    element face 2
    property list uchar int vertex_indices
    end_header
    0 0 0 0 0 1 0 0 255 0 0
    1 0 0 0 0 1 1 0 0 255 0
    1 1 0 0 0 1 1 1 0 0 255
    0 1 0 0 0 1 0 1 255 255 255
    3 0 1 2
    4 0 1 2 3
    """

private let mappedPLYFixture = """
    ply
    format ascii 1.0
    element vertex 2
    property float x
    property float y
    property float z
    property uchar diffuse_red
    property uchar diffuse_green
    property uchar diffuse_blue
    property float confidence
    property float intensity
    end_header
    0 0 0 255 0 0 0.5 1.0
    1 0 0 0 0 255 0.25 2.0
    """

private let faceAttributePLYFixture = """
    ply
    format ascii 1.0
    element vertex 4
    property float x
    property float y
    property float z
    element face 1
    property list uchar int vertex_indices
    property list uchar float texcoord
    property uchar red
    property uchar green
    property uchar blue
    end_header
    0 0 0
    1 0 0
    1 1 0
    0 1 0
    4 0 1 2 3 8 0 0 1 0 1 1 0 1 255 0 0
    """

private let binaryLEBase64 =
    "cGx5CmZvcm1hdCBiaW5hcnlfbGl0dGxlX2VuZGlhbiAxLjAKZWxlbWVudCB2ZXJ0ZXggMwpwcm9wZXJ0eSBmbG9hdCB4CnByb3BlcnR5IGZsb2F0IHkKcHJvcGVydHkgZmxvYXQgegpwcm9wZXJ0eSBmbG9hdCBueApwcm9wZXJ0eSBmbG9hdCBueQpwcm9wZXJ0eSBmbG9hdCBuegpwcm9wZXJ0eSBmbG9hdCBzCnByb3BlcnR5IGZsb2F0IHQKcHJvcGVydHkgdWNoYXIgcmVkCnByb3BlcnR5IHVjaGFyIGdyZWVuCnByb3BlcnR5IHVjaGFyIGJsdWUKZWxlbWVudCBmYWNlIDEKcHJvcGVydHkgbGlzdCB1Y2hhciBpbnQgdmVydGV4X2luZGljZXMKZW5kX2hlYWRlcgoAAAAAAAAAAAAAAAAAAAAAAAAAAAAAgD8AAAAAAAAAAP8AAAAAgD8AAAAAAAAAAAAAAAAAAAAAAACAPwAAgD8AAAAAAP8AAAAAAAAAgD8AAAAAAAAAAAAAAAAAAIA/AAAAAAAAgD8AAP8DAAAAAAEAAAACAAAA"

private let binaryBEBase64 =
    "cGx5CmZvcm1hdCBiaW5hcnlfYmlnX2VuZGlhbiAxLjAKZWxlbWVudCB2ZXJ0ZXggMwpwcm9wZXJ0eSBmbG9hdCB4CnByb3BlcnR5IGZsb2F0IHkKcHJvcGVydHkgZmxvYXQgegpwcm9wZXJ0eSBmbG9hdCBueApwcm9wZXJ0eSBmbG9hdCBueQpwcm9wZXJ0eSBmbG9hdCBuegpwcm9wZXJ0eSBmbG9hdCBzCnByb3BlcnR5IGZsb2F0IHQKcHJvcGVydHkgdWNoYXIgcmVkCnByb3BlcnR5IHVjaGFyIGdyZWVuCnByb3BlcnR5IHVjaGFyIGJsdWUKZWxlbWVudCBmYWNlIDEKcHJvcGVydHkgbGlzdCB1Y2hhciBpbnQgdmVydGV4X2luZGljZXMKZW5kX2hlYWRlcgoAAAAAAAAAAAAAAAAAAAAAAAAAAD+AAAAAAAAAAAAAAP8AAD+AAAAAAAAAAAAAAAAAAAAAAAAAP4AAAD+AAAAAAAAAAP8AAAAAAD+AAAAAAAAAAAAAAAAAAAA/gAAAAAAAAD+AAAAAAP8DAAAAAAAAAAEAAAAC"

@MainActor
@Suite("PLYLoader")
struct PLYLoaderTests {
    @Test("Extending")
    func extending() {
        let object = PLYLoader()
        let base: Loader = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = PLYLoader()
        #expect(object.priority == "auto")
        #expect(object.path == "")
        #expect(object.propertyNameMapping.isEmpty)
        #expect(object.customPropertyMapping.isEmpty)
    }

    @Test("parse ascii")
    func parseASCII() throws {
        let geometry = try PLYLoader().parse(asciiPLYFixture)

        let positions = geometry.getAttribute("position") as? BufferAttribute
        let normals = geometry.getAttribute("normal") as? BufferAttribute
        let uvs = geometry.getAttribute("uv") as? BufferAttribute
        let colors = geometry.getAttribute("color") as? BufferAttribute
        #expect(positions?.count == 4)
        #expect(positions?.array.kind == .float32)
        #expect(positions?.array.toArray() == [0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 1, 0])
        #expect(normals?.count == 4)
        #expect(normals?.array.toArray() == [0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1])
        #expect(uvs?.count == 4)
        #expect(uvs?.array.toArray() == [0, 0, 1, 0, 1, 1, 0, 1])
        #expect(colors?.count == 4)
        #expect(colors?.normalized == true)
        #expect(colors?.array.kind == .uint8)
        #expect(colors?.array.toArray() == [255, 0, 0, 0, 255, 0, 0, 0, 255, 255, 255, 255])

        let index = geometry.index
        #expect(index?.count == 9)
        #expect(index?.array.toArray() == [0, 1, 2, 0, 1, 2, 0, 2, 3])
        #expect(geometry.boundingSphere != nil)
        #expect((geometry.boundingSphere?.radius ?? 0) > 0.5)
    }

    @Test("parse binary little endian")
    func parseBinaryLE() throws {
        let data = try #require(Data(base64Encoded: binaryLEBase64))
        let geometry = try PLYLoader().parse(data)
        assertBinaryGeometry(geometry)
    }

    @Test("parse binary big endian")
    func parseBinaryBE() throws {
        let data = try #require(Data(base64Encoded: binaryBEBase64))
        let geometry = try PLYLoader().parse(data)
        assertBinaryGeometry(geometry)
    }

    private func assertBinaryGeometry(_ geometry: BufferGeometry) {
        let positions = geometry.getAttribute("position") as? BufferAttribute
        let normals = geometry.getAttribute("normal") as? BufferAttribute
        let uvs = geometry.getAttribute("uv") as? BufferAttribute
        let colors = geometry.getAttribute("color") as? BufferAttribute
        #expect(positions?.array.toArray() == [0, 0, 0, 1, 0, 0, 0, 1, 0])
        #expect(normals?.array.toArray() == [0, 0, 1, 0, 0, 1, 0, 0, 1])
        #expect(uvs?.array.toArray() == [0, 0, 1, 0, 0, 1])
        #expect(colors?.normalized == true)
        #expect(colors?.array.toArray() == [255, 0, 0, 0, 255, 0, 0, 0, 255])
        #expect(geometry.index?.array.toArray() == [0, 1, 2])
        #expect(geometry.boundingSphere != nil)
    }

    @Test("property name mapping and custom attributes")
    func mappings() throws {
        let loader = PLYLoader()
        loader.setPropertyNameMapping([
            "diffuse_red": "red",
            "diffuse_green": "green",
            "diffuse_blue": "blue",
        ])
        loader.setCustomPropertyNameMapping(["extra": ["confidence", "intensity"]])
        let geometry = try loader.parse(mappedPLYFixture)

        let colors = geometry.getAttribute("color") as? BufferAttribute
        #expect(colors?.array.toArray() == [255, 0, 0, 0, 0, 255])
        let extra = geometry.getAttribute("extra") as? BufferAttribute
        #expect(extra?.itemSize == 2)
        #expect(extra?.count == 2)
        #expect(extra?.array.toArray() == [0.5, 1, 0.25, 2])
    }

    @Test("face texcoords and colors convert to non-indexed")
    func faceAttributes() throws {
        let geometry = try PLYLoader().parse(faceAttributePLYFixture)
        #expect(geometry.index == nil)
        let positions = geometry.getAttribute("position") as? BufferAttribute
        #expect(positions?.count == 6)
        #expect(positions?.array.toArray() == [0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 0, 0, 1, 1, 0, 0, 1, 0])

        let uvs = geometry.getAttribute("uv") as? BufferAttribute
        #expect(uvs?.count == 6)
        #expect(uvs?.array.toArray() == [0, 0, 1, 0, 1, 1, 0, 0, 1, 1, 0, 1])

        let colors = geometry.getAttribute("color") as? BufferAttribute
        #expect(colors?.count == 6)
        #expect(colors?.normalized == true)
        let colorValues = colors?.array.toArray() ?? []
        #expect(colorValues.count == 18)
        for index in stride(from: 0, to: colorValues.count, by: 3) {
            #expect(abs(colorValues[index] - 255) < 2)
            #expect(colorValues[index + 1] == 0)
            #expect(colorValues[index + 2] == 0)
        }
    }

    @Test("malformed headers throw")
    func malformedHeaders() {
        #expect(throws: LoaderError.self) {
            _ = try PLYLoader().parse("ply\nformat ascii 1.0\nelement vertex 1\nproperty float x\n")
        }
        #expect(throws: LoaderError.self) {
            _ = try PLYLoader().parse("notply\nformat ascii 1.0\nelement vertex 1\nproperty float x\nend_header\n")
        }
        #expect(throws: LoaderError.self) {
            _ = try PLYLoader().parse("ply\nformat unknown 1.0\nelement vertex 1\nproperty float x\nend_header\n")
        }
        #expect(throws: LoaderError.self) {
            _ = try PLYLoader().parse(
                "ply\nformat ascii 1.0\nelement face 1\nproperty list uchar int vertex_indices\nend_header\n"
            )
        }
        #expect(throws: LoaderError.self) {
            _ = try PLYLoader().parse("ply\nformat ascii 1.0\nelement vertex 1\nproperty unknown x\nend_header\n")
        }
        #expect(throws: LoaderError.self) {
            _ = try PLYLoader().parse("ply\nformat ascii 1.0\nproperty float x\nend_header\n")
        }
    }

    @Test("truncated binary data throws")
    func truncatedBinary() throws {
        let data = try #require(Data(base64Encoded: binaryLEBase64))
        let truncated = data.dropLast(5)
        #expect(throws: LoaderError.self) {
            _ = try PLYLoader().parse(Data(truncated))
        }
    }

    @Test("load asynchronously")
    func loadAsync() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "model.ply", data: Data(asciiPLYFixture.utf8), in: directory)

        let loader = PLYLoader()
        let geometry = try await loader.loadAsync(url.path) as? BufferGeometry
        #expect(geometry?.getAttribute("position")?.count == 4)
        #expect(geometry?.index?.count == 9)
    }

    @Test("load malformed file reports error")
    func loadMalformed() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "broken.ply", data: Data("nope".utf8), in: directory)

        let loader = PLYLoader()
        await #expect(throws: LoaderError.self) {
            _ = try await loader.loadAsync(url.path)
        }
    }
}
