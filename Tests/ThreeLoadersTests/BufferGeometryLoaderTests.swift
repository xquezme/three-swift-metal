import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeLoaders

@MainActor
@Suite("BufferGeometryLoader")
struct BufferGeometryLoaderTests {
    @Test("Extending")
    func extending() {
        let object = BufferGeometryLoader()
        let base: Loader = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = BufferGeometryLoader()
        #expect(object.priority == "auto")
        #expect(object.path == "")
    }

    @Test("parser - attributes - circlable")
    func parserAttributesCirclable() throws {
        let loader = BufferGeometryLoader()
        let geometry = BufferGeometry()
        let attr = BufferAttribute(TypedArray([7, 8, 9, 10, 11, 12], kind: .float32), 2, true)
        attr.name = "attribute"
        attr.setUsage(DynamicDrawUsage)
        geometry.setAttribute("attr", attr)

        let geometry2 = loader.parse(geometry.toJSON())
        let attribute2 = geometry2.getAttribute("attr") as? BufferAttribute
        #expect(attribute2 != nil, "Serialized attribute can be deserialized under the same attribute key.")
        #expect(attribute2?.array == attr.array, "Serialized attribute can be deserialized correctly.")
        #expect(attribute2?.itemSize == 2)
        #expect(attribute2?.normalized == true)
        #expect(attribute2?.name == "attribute")
        #expect(attribute2?.usage == DynamicDrawUsage)
    }

    @Test("parser - interleaved attributes - views into a shared array buffer")
    func parserInterleavedAttributes() throws {
        let positionWords = float32Words([1, 2, 3, 0, 4, 5, 6, 0])
        let normalWords = float32Words([7, 8, 9, 0, 10, 11, 12, 0])
        let json: [String: Any] = [
            "type": "BufferGeometry",
            "uuid": "geometry-uuid",
            "data": [
                "attributes": [
                    "position": [
                        "isInterleavedBufferAttribute": true,
                        "itemSize": 3,
                        "data": "position-buffer",
                        "offset": 0,
                        "normalized": false,
                    ],
                    "normal": [
                        "isInterleavedBufferAttribute": true,
                        "itemSize": 3,
                        "data": "normal-buffer",
                        "offset": 0,
                        "normalized": false,
                    ],
                ],
                "interleavedBuffers": [
                    "position-buffer": [
                        "uuid": "position-buffer",
                        "buffer": "position-key",
                        "type": "Float32Array",
                        "stride": 4,
                    ],
                    "normal-buffer": [
                        "uuid": "normal-buffer",
                        "buffer": "normal-key",
                        "type": "Float32Array",
                        "stride": 4,
                    ],
                ],
                "arrayBuffers": [
                    "position-key": positionWords,
                    "normal-key": normalWords,
                ],
            ],
        ]

        let geometry2 = BufferGeometryLoader().parse(json)
        guard let position = geometry2.getAttribute("position") as? InterleavedBufferAttribute,
            let normal = geometry2.getAttribute("normal") as? InterleavedBufferAttribute
        else {
            Issue.record("Expected interleaved attributes")
            return
        }
        #expect(position.data.array.toArray() == [1, 2, 3, 0, 4, 5, 6, 0], "first view was deserialized")
        #expect(normal.data.array.toArray() == [7, 8, 9, 0, 10, 11, 12, 0], "second view was deserialized")
        #expect(normal.count == 2, "count is preserved")
    }

    @Test("load geometry JSON")
    func loadGeometryJSON() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let geometry = BufferGeometry()
        geometry.setAttribute(
            "position",
            BufferAttribute(TypedArray([0, 0, 0, 1, 0, 0, 0, 1, 0], kind: .float32), 3),
        )
        geometry.setIndex([0, 1, 2])
        geometry.addGroup(0, 3, 0)
        let data = try JSONSerialization.data(withJSONObject: geometry.toJSON())
        let url = try writeTemporaryFile(name: "geometry.json", data: data, in: directory)

        let loader = BufferGeometryLoader()
        let loaded = try await loader.loadAsync(url.path) as? BufferGeometry
        #expect(loaded?.uuid == geometry.uuid)
        #expect(loaded?.getAttribute("position")?.count == 3)
        #expect(loaded?.index?.count == 3)
        #expect(loaded?.groups.count == 1)
    }

    @Test("load callback and error")
    func loadCallbackAndError() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let geometry = BufferGeometry()
        geometry.name = "callback-geometry"
        let data = try JSONSerialization.data(withJSONObject: geometry.toJSON())
        let url = try writeTemporaryFile(name: "callback.json", data: data, in: directory)

        let loader = BufferGeometryLoader()
        let loaded = try await awaitLoaderCallback {
            (onLoad: @escaping (BufferGeometry) -> Void, onError: @escaping (Error) -> Void) in
            loader.load(url.path, onLoad, nil, onError)
        }
        #expect(loaded.name == "callback-geometry")

        let bad = try writeTemporaryFile(name: "bad.json", data: Data("not json".utf8), in: directory)
        await #expect(throws: LoaderError.self) {
            _ = try await loader.loadAsync(bad.path)
        }
    }
}

private func float32Words(_ values: [CGFloat]) -> [Int] {
    var words: [Int] = []
    for value in values {
        words.append(Int(value.floatBitPattern))
    }
    return words
}
