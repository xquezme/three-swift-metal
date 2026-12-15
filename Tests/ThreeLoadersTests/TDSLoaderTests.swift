import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeLoaders
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

private func tdsChunk(_ id: UInt16, _ payload: Data) -> Data {
    var chunk = Data()
    appendLE16(&chunk, id)
    appendLE32(&chunk, UInt32(payload.count + 6))
    chunk.append(payload)
    return chunk
}

private func tdsString(_ value: String) -> Data {
    var data = Data(value.utf8)
    data.append(0)
    return data
}

private func makeTDSFixture(includeMap: Bool = true) -> Data {
    var material = Data()
    material.append(tdsChunk(0xA000, tdsString("RedMat")))
    material.append(
        tdsChunk(
            0xA020,
            {
                var payload = Data()
                appendLE16(&payload, 0x0011)
                appendLE32(&payload, 9)
                payload.append(contentsOf: [255, 0, 0])
                return payload
            }(),
        )
    )
    material.append(
        tdsChunk(
            0xA030,
            {
                var payload = Data()
                appendLE16(&payload, 0x0013)
                appendLE32(&payload, 18)
                appendLEFloat(&payload, 0.5)
                appendLEFloat(&payload, 0.5)
                appendLEFloat(&payload, 0.25)
                return payload
            }(),
        )
    )
    material.append(
        tdsChunk(
            0xA040,
            tdsChunk(
                0x0030,
                {
                    var payload = Data()
                    appendLE16(&payload, 80)
                    return payload
                }(),
            ),
        )
    )
    material.append(
        tdsChunk(
            0xA050,
            tdsChunk(
                0x0030,
                {
                    var payload = Data()
                    appendLE16(&payload, 25)
                    return payload
                }(),
            ),
        )
    )
    material.append(tdsChunk(0xA081, Data()))
    if includeMap {
        var mapPayload = Data()
        mapPayload.append(tdsChunk(0xA300, tdsString("checker.png")))
        var uOffset = Data()
        appendLEFloat(&uOffset, 0.1)
        mapPayload.append(tdsChunk(0xA358, uOffset))
        var vOffset = Data()
        appendLEFloat(&vOffset, 0.2)
        mapPayload.append(tdsChunk(0xA35A, vOffset))
        var uScale = Data()
        appendLEFloat(&uScale, 2)
        mapPayload.append(tdsChunk(0xA354, uScale))
        var vScale = Data()
        appendLEFloat(&vScale, 3)
        mapPayload.append(tdsChunk(0xA356, vScale))
        material.append(tdsChunk(0xA200, mapPayload))
    }
    let materialChunk = tdsChunk(0xAFFF, material)

    var points = Data()
    appendLE16(&points, 4)
    for value: CGFloat in [0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 1, 0] {
        appendLEFloat(&points, value)
    }
    var uvs = Data()
    appendLE16(&uvs, 4)
    for value: CGFloat in [0, 0, 1, 0, 1, 1, 0, 1] {
        appendLEFloat(&uvs, value)
    }
    var faces = Data()
    appendLE16(&faces, 2)
    for index: UInt16 in [0, 1, 2, 0, 0, 2, 3, 0] {
        appendLE16(&faces, index)
    }
    var materialGroup = Data()
    materialGroup.append(tdsString("RedMat"))
    appendLE16(&materialGroup, 2)
    appendLE16(&materialGroup, 0)
    appendLE16(&materialGroup, 1)
    faces.append(tdsChunk(0x4130, materialGroup))
    let faceChunk = tdsChunk(0x4120, faces)

    var matrix = Data()
    for value: CGFloat in [1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0] {
        appendLEFloat(&matrix, value)
    }
    var triMesh = Data()
    triMesh.append(tdsChunk(0x4110, points))
    triMesh.append(tdsChunk(0x4140, uvs))
    triMesh.append(faceChunk)
    triMesh.append(tdsChunk(0x4160, matrix))
    var named = tdsString("Cube")
    named.append(tdsChunk(0x4100, triMesh))
    let objectChunk = tdsChunk(0x4000, named)

    var scalePayload = Data()
    appendLEFloat(&scalePayload, 1)
    var meshData = Data()
    meshData.append(tdsChunk(0x0100, scalePayload))
    meshData.append(materialChunk)
    meshData.append(objectChunk)
    let mdataChunk = tdsChunk(0x3D3D, meshData)

    var mainPayload = Data()
    var version = Data()
    appendLE32(&version, 3)
    mainPayload.append(tdsChunk(0x0002, version))
    mainPayload.append(mdataChunk)
    return tdsChunk(0x4D4D, mainPayload)
}

@MainActor
@Suite("TDSLoader")
struct TDSLoaderTests {
    @Test("Instancing and defaults")
    func instancing() {
        let loader = TDSLoader()
        #expect(loader.debug == false)
        #expect(loader.priority == "auto")
        let base: Loader = loader
        #expect(base === loader)
    }

    @Test("parse mesh, materials, texture map, and groups")
    func parseMesh() throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        _ = try writeTestPNG(name: "checker.png", in: directory)
        let data = makeTDSFixture()

        let group = try TDSLoader().parse(data, directory.path + "/")
        #expect(group.children.count == 1)
        #expect(abs(group.scale.x - 1) < 0.0001)
        let mesh = try #require(group.children.first as? Mesh)
        #expect(mesh.name == "Cube")
        #expect(mesh.position.x == 0)
        #expect(mesh.position.y == 0)
        #expect(mesh.position.z == 0)
        #expect(mesh.scale.x == 1)

        let positions = try #require(mesh.geometry.getAttribute("position") as? BufferAttribute)
        #expect(positions.count == 4)
        #expect(positions.array.toArray() == [0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 1, 0])
        let uvs = try #require(mesh.geometry.getAttribute("uv") as? BufferAttribute)
        #expect(uvs.count == 4)
        #expect(uvs.array.toArray() == [0, 0, 1, 0, 1, 1, 0, 1])
        let normals = try #require(mesh.geometry.getAttribute("normal") as? BufferAttribute)
        #expect(normals.count == 4)
        #expect(abs(normals.getX(0) - 0) < 0.001)
        #expect(abs(normals.getY(0) - 0) < 0.001)
        #expect(abs(normals.getZ(0) - 1) < 0.001)
        #expect(mesh.geometry.index?.array.toArray() == [0, 1, 2, 0, 2, 3])
        #expect(mesh.geometry.groups.count == 1)
        #expect(mesh.geometry.groups[0].start == 0)
        #expect(mesh.geometry.groups[0].count == 6)
        #expect(mesh.geometry.groups[0].materialIndex == 0)

        let material = try #require(mesh.material as? MeshPhongMaterial)
        #expect(material.name == "RedMat")
        #expect(abs(material.color.r - 1) < 0.0001)
        #expect(abs(material.color.g - 0) < 0.0001)
        #expect(abs(material.color.b - 0) < 0.0001)
        #expect(abs(material.specular.r - 0.5) < 0.0001)
        #expect(abs(material.specular.g - 0.5) < 0.0001)
        #expect(abs(material.specular.b - 0.25) < 0.0001)
        #expect(abs(material.shininess - 80) < 0.001)
        #expect(abs(material.opacity - 0.75) < 0.0001)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        let map = try #require(material.map)
        #expect(map.name == "checker.png")
        #expect(abs(map.offset.x - 0.1) < 0.0001)
        #expect(abs(map.offset.y - 0.2) < 0.0001)
        #expect(abs(map.`repeat`.x - 2) < 0.0001)
        #expect(abs(map.`repeat`.y - 3) < 0.0001)
    }

    @Test("material without texture map")
    func materialWithoutMap() throws {
        let data = makeTDSFixture(includeMap: false)
        let group = try TDSLoader().parse(data)
        let mesh = try #require(group.children.first as? Mesh)
        let material = try #require(mesh.material as? MeshPhongMaterial)
        #expect(material.map == nil)
        #expect(material.name == "RedMat")
    }

    @Test("invalid header and truncated data throw")
    func invalidData() {
        #expect(throws: LoaderError.self) {
            _ = try TDSLoader().parse(Data())
        }
        #expect(throws: LoaderError.self) {
            _ = try TDSLoader().parse(Data([0x11, 0x22, 0x33, 0x44, 0x55, 0x66]))
        }
        var badSize = Data()
        appendLE16(&badSize, 0x4D4D)
        appendLE32(&badSize, 1000)
        #expect(throws: LoaderError.self) {
            _ = try TDSLoader().parse(badSize)
        }
        let fixture = makeTDSFixture()
        #expect(throws: LoaderError.self) {
            _ = try TDSLoader().parse(fixture.dropLast(4))
        }
    }

    @Test("load asynchronously")
    func loadAsync() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "model.3ds", data: makeTDSFixture(includeMap: false), in: directory)
        let group = try await TDSLoader().loadAsync(url.path)
        #expect(group.children.count == 1)
        #expect((group.children.first as? Mesh)?.name == "Cube")

        let untyped = try await TDSLoader().loadAsync(url.path, nil) as? Group
        #expect(untyped?.children.count == 1)

        let callbackGroup = try await awaitLoaderCallback {
            (onLoad: @escaping (Group) -> Void, onError: @escaping (Error) -> Void) in
            TDSLoader().load(url.path, onLoad, nil, onError)
        }
        #expect(callbackGroup.children.count == 1)
    }

    @Test("load malformed file reports error")
    func loadMalformed() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "broken.3ds", data: Data("not 3ds".utf8), in: directory)
        await #expect(throws: LoaderError.self) {
            _ = try await TDSLoader().loadAsync(url.path)
        }
    }
}
