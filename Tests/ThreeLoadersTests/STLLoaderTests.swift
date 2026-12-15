import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeLoaders
import ThreeMath

private let asciiSTLFixture = """
    solid triangle
    facet normal 0 0 1
    outer loop
    vertex 0 0 0
    vertex 1 0 0
    vertex 0 1 0
    endloop
    endfacet
    endsolid triangle
    solid second
    facet normal 0 1 0
    outer loop
    vertex 0 0 1
    vertex 0 0 0
    vertex 1 0 0
    endloop
    endfacet
    endsolid second
    """

private let binarySTLBase64 =
    "Q09MT1I9AP8AgCAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICACAAAAAAAAAAAAAAAAAIA/AAAAAAAAAAAAAAAAAACAPwAAAAAAAAAAAAAAAAAAgD8AAAAAHwAAAAAAAACAPwAAAAAAAAAAAAAAAAAAgD8AAAAAAAAAAAAAAAAAAIA/AAAAAAAAAAAAgA=="

@MainActor
@Suite("STLLoader")
struct STLLoaderTests {
    @Test("Extending")
    func extending() {
        let object = STLLoader()
        let base: Loader = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = STLLoader()
        #expect(object.priority == "auto")
        #expect(object.path == "")
        #expect(object.resourcePath == "")
    }

    @Test("parse ascii")
    func parseASCII() throws {
        let loader = STLLoader()
        let geometry = try loader.parse(asciiSTLFixture)

        #expect(geometry.index == nil)
        let positions = geometry.getAttribute("position") as? BufferAttribute
        let normals = geometry.getAttribute("normal") as? BufferAttribute
        #expect(positions?.count == 6)
        #expect(normals?.count == 6)
        #expect(positions?.array.toArray() == [0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0])
        #expect(normals?.array.toArray() == [0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 1, 0, 0, 1, 0, 0, 1, 0])
        #expect(geometry.groups.count == 2)
        #expect(geometry.groups[0].start == 0)
        #expect(geometry.groups[0].count == 3)
        #expect(geometry.groups[0].materialIndex == 0)
        #expect(geometry.groups[1].start == 3)
        #expect(geometry.groups[1].count == 3)
        #expect(geometry.groups[1].materialIndex == 1)
        #expect(geometry.userData["groupNames"] as? [String] == ["triangle", "second"])
    }

    @Test("parse binary with header colors")
    func parseBinaryColors() throws {
        let data = try #require(Data(base64Encoded: binarySTLBase64))
        let geometry = try STLLoader().parse(data)

        #expect(geometry.hasColors)
        #expect(abs(geometry.alpha - CGFloat(128) / 255) < 0.0001)
        let positions = geometry.getAttribute("position") as? BufferAttribute
        let normals = geometry.getAttribute("normal") as? BufferAttribute
        #expect(positions?.count == 6)
        #expect(normals?.array.toArray() == [0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 1, 0, 0, 1, 0, 0, 1, 0])
        #expect(positions?.array.toArray() == [0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0])

        let colors = geometry.getAttribute("color") as? BufferAttribute
        let values = colors?.array.toArray() ?? []
        #expect(values.count == 18)
        #expect(abs(values[0] - 1) < 0.0001)
        #expect(abs(values[1]) < 0.0001)
        #expect(abs(values[2]) < 0.0001)
        #expect(abs(values[9]) < 0.0001)
        #expect(abs(values[10] - 1) < 0.0001)
        #expect(abs(values[11]) < 0.0001)
    }

    @Test("parse through base entry point")
    func parseThroughBase() throws {
        let data = try #require(Data(base64Encoded: binarySTLBase64))
        let result = STLLoader().parse(data as Any) as? BufferGeometry
        #expect(result?.getAttribute("position")?.count == 6)
    }

    @Test("truncated binary throws")
    func truncatedBinary() throws {
        let data = try #require(Data(base64Encoded: binarySTLBase64))
        let truncated = data.dropLast(10)
        #expect(throws: LoaderError.self) {
            _ = try STLLoader().parse(Data(truncated))
        }
        #expect(throws: LoaderError.self) {
            _ = try STLLoader().parse(Data([1, 2, 3]))
        }
    }

    @Test("load asynchronously")
    func loadAsync() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "model.stl", data: Data(asciiSTLFixture.utf8), in: directory)

        let loader = STLLoader()
        let geometry = try await loader.loadAsync(url.path) as? BufferGeometry
        #expect(geometry?.getAttribute("position")?.count == 6)
    }

    @Test("load malformed file reports error")
    func loadMalformed() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let data = try #require(Data(base64Encoded: binarySTLBase64)).dropLast(10)
        let url = try writeTemporaryFile(name: "broken.stl", data: Data(data), in: directory)

        let loader = STLLoader()
        await #expect(throws: LoaderError.self) {
            _ = try await loader.loadAsync(url.path)
        }
    }
}
