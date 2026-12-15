import CoreGraphics
import Foundation
import Testing
import ThreeAnimation
import ThreeCore
import ThreeGeometries
import ThreeLoaders
import ThreeMath

private func appendMD2Int32(_ value: Int32, to data: inout Data) {
    let raw = UInt32(bitPattern: value)
    data.append(UInt8(raw & 0xff))
    data.append(UInt8((raw >> 8) & 0xff))
    data.append(UInt8((raw >> 16) & 0xff))
    data.append(UInt8((raw >> 24) & 0xff))
}

private func appendMD2UInt16(_ value: UInt16, to data: inout Data) {
    data.append(UInt8(value & 0xff))
    data.append(UInt8(value >> 8))
}

private func appendMD2Float(_ value: CGFloat, to data: inout Data) {
    appendMD2Int32(Int32(bitPattern: value.floatBitPattern), to: &data)
}

private func makeMD2Fixture() -> Data {
    let skinWidth: Int32 = 4
    let skinHeight: Int32 = 4
    let numVertices: Int32 = 3
    let numST: Int32 = 3
    let numTris: Int32 = 1
    let numFrames: Int32 = 2
    let frameSize: Int32 = 40 + numVertices * 4
    let offsetST = 68
    let offsetTris = offsetST + Int(numST) * 4
    let offsetFrames = offsetTris + Int(numTris) * 12
    let offsetEnd = offsetFrames + Int(numFrames * frameSize)

    var data = Data()
    appendMD2Int32(844_121_161, to: &data)
    appendMD2Int32(8, to: &data)
    appendMD2Int32(skinWidth, to: &data)
    appendMD2Int32(skinHeight, to: &data)
    appendMD2Int32(frameSize, to: &data)
    appendMD2Int32(0, to: &data)
    appendMD2Int32(numVertices, to: &data)
    appendMD2Int32(numST, to: &data)
    appendMD2Int32(numTris, to: &data)
    appendMD2Int32(0, to: &data)
    appendMD2Int32(numFrames, to: &data)
    appendMD2Int32(0, to: &data)
    appendMD2Int32(Int32(offsetST), to: &data)
    appendMD2Int32(Int32(offsetTris), to: &data)
    appendMD2Int32(Int32(offsetFrames), to: &data)
    appendMD2Int32(0, to: &data)
    appendMD2Int32(Int32(offsetEnd), to: &data)

    appendMD2UInt16(0, to: &data)
    appendMD2UInt16(0, to: &data)
    appendMD2UInt16(4, to: &data)
    appendMD2UInt16(0, to: &data)
    appendMD2UInt16(0, to: &data)
    appendMD2UInt16(4, to: &data)

    appendMD2UInt16(0, to: &data)
    appendMD2UInt16(1, to: &data)
    appendMD2UInt16(2, to: &data)
    appendMD2UInt16(0, to: &data)
    appendMD2UInt16(1, to: &data)
    appendMD2UInt16(2, to: &data)

    func appendFrame(name: String, scale: CGFloat, translate: CGFloat) {
        appendMD2Float(scale, to: &data)
        appendMD2Float(scale, to: &data)
        appendMD2Float(scale, to: &data)
        appendMD2Float(translate, to: &data)
        appendMD2Float(translate, to: &data)
        appendMD2Float(translate, to: &data)
        var nameBytes = [UInt8](name.utf8)
        nameBytes.append(contentsOf: [UInt8](repeating: 0, count: 16 - nameBytes.count))
        data.append(contentsOf: nameBytes)
        let vertices: [(UInt8, UInt8, UInt8, UInt8)] = [
            (1, 2, 3, 0),
            (4, 5, 6, 1),
            (7, 8, 9, 2),
        ]
        for vertex in vertices {
            data.append(vertex.0)
            data.append(vertex.1)
            data.append(vertex.2)
            data.append(vertex.3)
        }
    }
    appendFrame(name: "frame0", scale: 1, translate: 0)
    appendFrame(name: "frame1", scale: 2, translate: 10)
    return data
}

@MainActor
@Suite("MD2Loader")
struct MD2LoaderTests {
    @Test("Extending")
    func extending() {
        let object = MD2Loader()
        let base: Loader = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let loader = MD2Loader()
        #expect(loader.priority == "auto")
        #expect(loader.path == "")
    }

    @Test("parse static mesh and morph frames")
    func parseMD2() throws {
        let geometry = try MD2Loader().parse(makeMD2Fixture())

        let positions = geometry.getAttribute("position") as? BufferAttribute
        let normals = geometry.getAttribute("normal") as? BufferAttribute
        let uvs = geometry.getAttribute("uv") as? BufferAttribute
        #expect(positions?.count == 3)
        #expect(positions?.array.toArray() == [1, 3, 2, 4, 6, 5, 7, 9, 8])
        #expect(normals?.count == 3)
        let normalValues = normals?.array.toArray() ?? []
        #expect(abs(normalValues[0] - (-0.525731)) < 0.0001)
        #expect(abs(normalValues[1] - 0.850651) < 0.0001)
        #expect(abs(normalValues[2]) < 0.0001)
        #expect(abs(normalValues[3] - (-0.442863)) < 0.0001)
        #expect(abs(normalValues[4] - 0.864188) < 0.0001)
        #expect(abs(normalValues[5] - 0.238856) < 0.0001)
        #expect(uvs?.array.toArray() == [0, 1, 1, 1, 0, 0])

        #expect(geometry.morphTargetsRelative == false)
        let morphPositions = geometry.morphAttributes["position"]
        let morphNormals = geometry.morphAttributes["normal"]
        #expect(morphPositions?.count == 2)
        #expect(morphNormals?.count == 2)
        #expect(morphPositions?[0].name == "frame0")
        #expect(morphPositions?[1].name == "frame1")
        #expect(morphPositions?[1].array.toArray() == [12, 16, 14, 18, 22, 20, 24, 28, 26])
        #expect(morphNormals?[1].array.toArray() == normalValues)

        let animations = geometry.animations
        #expect(animations.count == 1)
        #expect(animations.first?.name == "frame")
        #expect(animations.first?.tracks.count == 2)
        #expect(animations.first?.tracks.first?.name == ".morphTargetInfluences[frame0]")
        #expect(animations.first?.duration == 0.2)
    }

    @Test("base entry point")
    func baseEntryPoint() throws {
        let result = MD2Loader().parse(makeMD2Fixture() as Any) as? BufferGeometry
        #expect(result?.getAttribute("position")?.count == 3)
    }

    @Test("load asynchronously")
    func loadAsync() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "model.md2", data: makeMD2Fixture(), in: directory)

        let loader = MD2Loader()
        let geometry = try await loader.loadAsync(url.path) as? BufferGeometry
        #expect(geometry?.getAttribute("position")?.count == 3)
        #expect(geometry?.animations.count == 1)
    }

    @Test("typed load callback")
    func typedLoadCallback() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "callback.md2", data: makeMD2Fixture(), in: directory)
        let loader = MD2Loader()
        let geometry = try await awaitLoaderCallback { onLoad, onError in
            loader.load(url.path, { (geometry: BufferGeometry) in onLoad(geometry) }, nil, onError)
        }
        #expect(geometry.getAttribute("position")?.count == 3)
    }

    @Test("malformed input throws")
    func malformedInput() throws {
        let valid = makeMD2Fixture()
        #expect(throws: LoaderError.self) {
            _ = try MD2Loader().parse(Data([1, 2, 3]))
        }
        var badIdent = valid
        badIdent[0] = 0
        #expect(throws: LoaderError.self) {
            _ = try MD2Loader().parse(badIdent)
        }
        #expect(throws: LoaderError.self) {
            _ = try MD2Loader().parse(valid.dropLast(5))
        }
        var badNormal = valid
        let firstFrame = 92
        badNormal[firstFrame + 24 + 16 + 3] = 255
        #expect(throws: LoaderError.self) {
            _ = try MD2Loader().parse(badNormal)
        }
    }
}
