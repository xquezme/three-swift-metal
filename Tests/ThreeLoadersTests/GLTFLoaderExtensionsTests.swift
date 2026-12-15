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

private func extensionJSONData(_ json: [String: Any]) throws -> Data {
    try JSONSerialization.data(withJSONObject: json, options: [.sortedKeys])
}

private func dataURIString(_ data: Data) -> String {
    "data:application/octet-stream;base64," + data.base64EncodedString()
}

private func meshoptJSON() -> [String: Any] {
    [
        "asset": ["version": "2.0"],
        "extensionsUsed": ["EXT_meshopt_compression"],
        "extensionsRequired": ["EXT_meshopt_compression"],
        "buffers": [
            [
                "byteLength": 8,
                "uri": dataURIString(Data([1, 2, 3, 4, 5, 6, 7, 8])),
            ]
        ],
        "bufferViews": [
            [
                "buffer": 0,
                "byteOffset": 0,
                "byteLength": 8,
                "byteStride": 12,
                "extensions": [
                    "EXT_meshopt_compression": [
                        "buffer": 0,
                        "byteOffset": 0,
                        "byteLength": 8,
                        "byteStride": 12,
                        "count": 1,
                        "mode": "ATTRIBUTES",
                    ]
                ],
            ]
        ],
        "accessors": [
            [
                "bufferView": 0,
                "componentType": 5126,
                "count": 1,
                "type": "VEC3",
            ]
        ],
        "meshes": [
            [
                "primitives": [
                    ["attributes": ["POSITION": 0]]
                ]
            ]
        ],
        "nodes": [["mesh": 0]],
        "scenes": [["nodes": [0]]],
        "scene": 0,
    ]
}

private let dracoGridBase64 = """
    RFJBQ08CAgEBAAAAGSADIAMACu/T6lOt6lPVqhr/ARH/AsxC/wLMQv8CzEIE/wABAAAAAQAAAgAAAQAJAwAAAgEBCQMAAQMB
    AwkCAAICAQIJAwADAgEBAQEHgAiRH2kDaQM/3Avca2kDkQJFBLUB/x+RAkUE//vc////79zc3P/////////7tQEdzFQfOBWF
    YhM/h8Mqlq0qcjNC6axfMPNoLr3Rf4sAAAAA/wMAAAAAgL8AAIC/AACAvgAAAEAKBgMBAAkPXQ9dDwdJIQcI5kKMJ62J5Bjz
    GOgV+wSjil6BXjGPgV4Rz+Hgbj9/QUI7qgTvO7jHc9jPX5DQDv8AAAB/AAAAAQKaQQgFAQEACQPtEe0RCRcLkQKRAgh1ZCKl
    klt7T////j8sjBV6hwkKAi6IICgXAAAAAQJ4QQAAAAD/AAAAAAAAAAAAAAAAAABACAEBAQAJA9kjPQoPzQwhBQjcPjP/ERZP
    gP////4/oA+AFgKhEAAAkgAA0hBCBABQCgAAGwEAAAAA/wAAAAAAAAAAAAAAAAAAAAAAgD8I
    """

private func dracoJSON() -> [String: Any] {
    let data = Data(base64Encoded: dracoGridBase64, options: .ignoreUnknownCharacters) ?? Data()
    return [
        "asset": ["version": "2.0"],
        "extensionsUsed": ["KHR_draco_mesh_compression"],
        "extensionsRequired": ["KHR_draco_mesh_compression"],
        "buffers": [
            ["byteLength": data.count, "uri": dataURIString(data)]
        ],
        "bufferViews": [
            ["buffer": 0, "byteLength": data.count]
        ],
        "accessors": [
            ["bufferView": 0, "componentType": 5126, "count": 25, "type": "VEC3"]
        ],
        "meshes": [
            [
                "primitives": [
                    [
                        "attributes": ["POSITION": 0],
                        "extensions": [
                            "KHR_draco_mesh_compression": [
                                "bufferView": 0,
                                "attributes": ["POSITION": 0, "NORMAL": 1, "TEXCOORD_0": 2, "COLOR_0": 3],
                            ]
                        ],
                    ]
                ]
            ]
        ],
        "nodes": [["mesh": 0]],
        "scenes": [["nodes": [0]]],
        "scene": 0,
    ]
}

private func basisuJSON(
    ktxData: Data,
    includeBaseSource: Bool = false,
    required: Bool = true,
) -> [String: Any] {
    var positions = Data()
    for value: CGFloat in [0, 0, 0, 1, 0, 0, 0, 1, 0] {
        appendLEFloat(&positions, value)
    }
    var texture: [String: Any] = [
        "extensions": ["KHR_texture_basisu": ["source": 0]]
    ]
    if includeBaseSource {
        texture["source"] = 0
    }
    var json: [String: Any] = [
        "asset": ["version": "2.0"],
        "extensionsUsed": ["KHR_texture_basisu"],
        "buffers": [
            ["byteLength": ktxData.count, "uri": dataURIString(ktxData)],
            ["byteLength": positions.count, "uri": dataURIString(positions)],
        ],
        "bufferViews": [
            ["buffer": 0, "byteLength": ktxData.count],
            ["buffer": 1, "byteLength": positions.count],
        ],
        "accessors": [
            [
                "bufferView": 1,
                "componentType": 5126,
                "count": 3,
                "type": "VEC3",
                "min": [0, 0, 0],
                "max": [1, 1, 0],
            ]
        ],
        "images": [
            ["bufferView": 0, "mimeType": "image/ktx2"]
        ],
        "textures": [texture],
        "materials": [
            [
                "pbrMetallicRoughness": [
                    "baseColorTexture": ["index": 0],
                    "metallicFactor": 0,
                ]
            ]
        ],
        "meshes": [
            [
                "primitives": [
                    ["attributes": ["POSITION": 0], "material": 0]
                ]
            ]
        ],
        "nodes": [["mesh": 0]],
        "scenes": [["nodes": [0]]],
        "scene": 0,
    ]
    if required {
        json["extensionsRequired"] = ["KHR_texture_basisu"]
    }
    return json
}

@MainActor
@Suite("GLTFLoader extensions")
struct GLTFLoaderExtensionsTests {
    @Test("extension decoder setters configure the parser")
    func setters() {
        let draco = DRACOLoader()
        let ktx2 = KTX2Loader()
        let meshopt = MeshoptDecoder()
        let loader = GLTFLoader()
        #expect(loader.setDRACOLoader(draco) === loader)
        #expect(loader.setKTX2Loader(ktx2) === loader)
        #expect(loader.setMeshoptDecoder(meshopt) === loader)
        #expect(loader.dracoLoader === draco)
        #expect(loader.ktx2Loader === ktx2)
        #expect(loader.meshoptDecoder === meshopt)
        loader.setDRACOLoader(nil)
        #expect(loader.dracoLoader == nil)
    }

    @Test("meshopt extension uses configured decoder and fails clearly")
    func meshoptConfigured() async throws {
        let loader = GLTFLoader()
        loader.setMeshoptDecoder(MeshoptDecoder.shared)
        do {
            _ = try await loader.parseAsync(try extensionJSONData(meshoptJSON()))
            Issue.record("Expected meshopt decode failure")
        } catch let error as GLTFError {
            guard case .unsupportedFeature(let detail) = error else {
                Issue.record("Unexpected GLTFError: \(error)")
                return
            }
            #expect(detail.contains("EXT_meshopt_compression"))
            #expect(detail.contains("Malformed") || detail.contains("unavailable"))
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }

    @Test("meshopt extension without decoder still reports unsupported extension")
    func meshoptUnconfigured() async throws {
        let data = try extensionJSONData(meshoptJSON())
        await #expect(throws: GLTFError.unsupportedExtension("EXT_meshopt_compression")) {
            _ = try await GLTFLoader().parseAsync(data)
        }
    }

    @Test("draco extension decodes through configured loader")
    func dracoConfigured() async throws {
        let loader = GLTFLoader()
        loader.setDRACOLoader(DRACOLoader())
        let gltf = try await loader.parseAsync(try extensionJSONData(dracoJSON()))
        let mesh = try #require(gltf.scene.children.compactMap { $0 as? Mesh }.first)
        let geometry = mesh.geometry
        #expect(geometry.getAttribute("position")?.count == 25)
        #expect(geometry.getAttribute("normal")?.count == 25)
        #expect(geometry.getAttribute("uv")?.count == 25)
        #expect(geometry.getAttribute("color")?.count == 25)
        #expect(geometry.getIndex()?.count == 96)
    }

    @Test("draco extension without loader reports unsupported extension")
    func dracoUnconfigured() async throws {
        let data = try extensionJSONData(dracoJSON())
        await #expect(throws: GLTFError.unsupportedExtension("KHR_draco_mesh_compression")) {
            _ = try await GLTFLoader().parseAsync(data)
        }
    }

    @Test("basisu texture uses configured KTX2 loader")
    func basisuConfigured() async throws {
        let pixels: [UInt8] = [
            255, 0, 0, 255,
            0, 255, 0, 255,
            0, 0, 255, 255,
            255, 255, 255, 255,
        ]
        let ktx = makeTestKTX2Data(vkFormat: 43, width: 2, height: 2, levels: [pixels])
        let loader = GLTFLoader()
        loader.setKTX2Loader(KTX2Loader())
        let gltf = try await loader.parseAsync(
            try extensionJSONData(basisuJSON(ktxData: ktx))
        )
        let mesh = try #require(gltf.scene.children.first as? Mesh)
        let material = try #require(mesh.material as? MeshStandardMaterial)
        let map = try #require(material.map as? CompressedTexture)
        #expect(map.width == 2)
        #expect(map.height == 2)
        #expect(map.format == RGBAFormat)
        #expect(map.colorSpace == SRGBColorSpace)
        #expect(map.mipmaps.count == 1)
        #expect(map.mipmaps[0].data?.toArray() == pixels.map { CGFloat($0) })
    }

    @Test("basisu texture without KTX2 loader reports unsupported extension")
    func basisuUnconfigured() async throws {
        let ktx = makeTestKTX2Data(vkFormat: 37, width: 1, height: 1, levels: [[1, 2, 3, 4]])
        let json = basisuJSON(ktxData: ktx, required: false)
        await #expect(throws: GLTFError.unsupportedExtension("KHR_texture_basisu")) {
            _ = try await GLTFLoader().parseAsync(try extensionJSONData(json))
        }
    }

    @Test("basisu texture with compressed Basis KTX2 fails with typed KTX2 error")
    func basisuCompressedUnsupported() async throws {
        let basis = makeTestKTX2Data(
            vkFormat: 0,
            width: 1,
            height: 1,
            levels: [[1, 2, 3, 4]],
            supercompressionScheme: 1,
        )
        let loader = GLTFLoader()
        loader.setKTX2Loader(KTX2Loader())
        await #expect(throws: KTX2LoaderError.basisTranscodingUnavailable) {
            _ = try await loader.parseAsync(try extensionJSONData(basisuJSON(ktxData: basis)))
        }
    }
}
