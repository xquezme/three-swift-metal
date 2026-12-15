import CoreGraphics
import Foundation
import Testing
import ThreeAnimation
import ThreeGeometries
import ThreeLoaders
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

@testable import ThreeCore

private func appendUInt32(_ data: inout Data, _ value: UInt32) {
    data.append(UInt8(truncatingIfNeeded: value))
    data.append(UInt8(truncatingIfNeeded: value >> 8))
    data.append(UInt8(truncatingIfNeeded: value >> 16))
    data.append(UInt8(truncatingIfNeeded: value >> 24))
}

private func floatBytes(_ values: [CGFloat]) -> [UInt8] {
    var bytes: [UInt8] = []
    bytes.reserveCapacity(values.count * 4)
    for value in values {
        let raw = value.floatBitPattern
        bytes.append(UInt8(truncatingIfNeeded: raw))
        bytes.append(UInt8(truncatingIfNeeded: raw >> 8))
        bytes.append(UInt8(truncatingIfNeeded: raw >> 16))
        bytes.append(UInt8(truncatingIfNeeded: raw >> 24))
    }
    return bytes
}

private func uint16Bytes(_ values: [UInt16]) -> [UInt8] {
    var bytes: [UInt8] = []
    for value in values {
        bytes.append(UInt8(truncatingIfNeeded: value))
        bytes.append(UInt8(truncatingIfNeeded: value >> 8))
    }
    return bytes
}

private func uint32Bytes(_ values: [UInt32]) -> [UInt8] {
    var bytes: [UInt8] = []
    for value in values {
        bytes.append(UInt8(truncatingIfNeeded: value))
        bytes.append(UInt8(truncatingIfNeeded: value >> 8))
        bytes.append(UInt8(truncatingIfNeeded: value >> 16))
        bytes.append(UInt8(truncatingIfNeeded: value >> 24))
    }
    return bytes
}

private func dataURI(_ bytes: [UInt8]) -> String {
    "data:application/octet-stream;base64," + Data(bytes).base64EncodedString()
}

private func jsonData(_ json: [String: Any]) throws -> Data {
    try JSONSerialization.data(withJSONObject: json, options: [.sortedKeys])
}

private func makeGLB(json: [String: Any], binary: Data?) throws -> Data {
    var jsonBytes = try jsonData(json)
    while jsonBytes.count % 4 != 0 {
        jsonBytes.append(0x20)
    }
    var binaryBytes: Data?
    if var binary {
        while binary.count % 4 != 0 {
            binary.append(0)
        }
        binaryBytes = binary
    }

    var total = 12 + 8 + jsonBytes.count
    if let binaryBytes {
        total += 8 + binaryBytes.count
    }

    var data = Data()
    appendUInt32(&data, 0x4654_6C67)
    appendUInt32(&data, 2)
    appendUInt32(&data, UInt32(total))
    appendUInt32(&data, UInt32(jsonBytes.count))
    appendUInt32(&data, 0x4E4F_534A)
    data.append(jsonBytes)
    if let binaryBytes {
        appendUInt32(&data, UInt32(binaryBytes.count))
        appendUInt32(&data, 0x004E_4942)
        data.append(binaryBytes)
    }
    return data
}

private let trianglePositions: [CGFloat] = [
    0, 0, 0,
    1, 0, 0,
    0, 1, 0,
]
private let triangleIndices: [UInt16] = [0, 1, 2]

private func triangleBinary() -> [UInt8] {
    floatBytes(trianglePositions) + uint16Bytes(triangleIndices)
}

private func triangleJSON(bufferURI: String) -> [String: Any] {
    [
        "asset": ["version": "2.0", "generator": "ThreeLoaderTests"],
        "scene": 0,
        "scenes": [["name": "Main", "nodes": [0]]],
        "nodes": [["name": "Triangle", "mesh": 0, "translation": [1, 2, 3]]],
        "meshes": [
            [
                "name": "TriangleMesh",
                "primitives": [
                    [
                        "attributes": ["POSITION": 0],
                        "indices": 1,
                        "material": 0,
                    ]
                ],
            ]
        ],
        "materials": [
            [
                "name": "Base",
                "pbrMetallicRoughness": [
                    "baseColorFactor": [1, 0, 0, 1],
                    "metallicFactor": 0.25,
                    "roughnessFactor": 0.75,
                ],
            ]
        ],
        "buffers": [["byteLength": 42, "uri": bufferURI]],
        "bufferViews": [
            ["buffer": 0, "byteOffset": 0, "byteLength": 36],
            ["buffer": 0, "byteOffset": 36, "byteLength": 6],
        ],
        "accessors": [
            [
                "bufferView": 0,
                "componentType": 5126,
                "count": 3,
                "type": "VEC3",
                "min": [0, 0, 0],
                "max": [1, 1, 0],
            ],
            [
                "bufferView": 1,
                "componentType": 5123,
                "count": 3,
                "type": "SCALAR",
            ],
        ],
    ]
}

private func parseTriangle() async throws -> GLTF {
    let json = triangleJSON(bufferURI: dataURI(triangleBinary()))
    return try await GLTFLoader().parseAsync(jsonData(json))
}

@MainActor
private func gltfError(_ body: @MainActor () async throws -> GLTF) async -> GLTFError? {
    do {
        _ = try await body()
        return nil
    } catch let error as GLTFError {
        return error
    } catch {
        return nil
    }
}

@MainActor
@Suite("GLTFLoader")
struct GLTFLoaderTests {
    @Test("Instancing and loader defaults")
    func instancing() {
        let loader = GLTFLoader()
        let base: Loader = loader
        #expect(base === loader)
        #expect(loader.path == "")
        #expect(loader.resourcePath == "")
        #expect(loader.crossOrigin == "anonymous")
        #expect(loader.requestHeader.isEmpty)
    }

    @Test("Parse minimal triangle glTF")
    func parseMinimalTriangle() async throws {
        let gltf = try await parseTriangle()

        #expect(gltf.scenes.count == 1)
        #expect(gltf.scene === gltf.scenes[0])
        #expect(gltf.scene.name == "Main")
        #expect(gltf.scene.children.count == 1)
        #expect(gltf.asset["version"] as? String == "2.0")
        #expect(gltf.parser.json["asset"] != nil)

        let mesh = try #require(gltf.scene.children.first as? Mesh)
        #expect(mesh.name == "Triangle")
        #expect(mesh.position.x == 1)
        #expect(mesh.position.y == 2)
        #expect(mesh.position.z == 3)

        let positions = try #require(mesh.geometry.getAttribute("position") as? BufferAttribute)
        #expect(positions.itemSize == 3)
        #expect(positions.count == 3)
        #expect(positions.array.toArray() == trianglePositions)

        let indices = try #require(mesh.geometry.index)
        #expect(indices.count == 3)
        #expect(indices.array.kind == .uint16)
        #expect(indices.array.toArray() == [0, 1, 2])

        let box = try #require(mesh.geometry.boundingBox)
        #expect(box.min.x == 0 && box.min.y == 0 && box.min.z == 0)
        #expect(box.max.x == 1 && box.max.y == 1 && box.max.z == 0)
        #expect(mesh.geometry.boundingSphere != nil)

        let material = try #require(mesh.material as? MeshStandardMaterial)
        #expect(material.name == "Base")
        #expect(abs(material.color.r - 1) < 0.0001)
        #expect(abs(material.color.g) < 0.0001)
        #expect(abs(material.color.b) < 0.0001)
        #expect(abs(material.metalness - 0.25) < 0.0001)
        #expect(abs(material.roughness - 0.75) < 0.0001)
    }

    @Test("Parse callback API")
    func parseCallbacks() async throws {
        let data = try jsonData(triangleJSON(bufferURI: dataURI(triangleBinary())))
        let loader = GLTFLoader()
        let gltf = try await awaitLoaderCallback { onLoad, onError in
            loader.parse(data, "", onLoad: onLoad, onError: onError)
        }
        #expect(gltf.scene.children.count == 1)

        let labeled = try await awaitLoaderCallback { onLoad, onError in
            loader.parse(data, path: "", onLoad: onLoad, onError: onError)
        }
        #expect(labeled.scene.children.count == 1)

        let asyncPositional = try await loader.parseAsync(data, "")
        #expect(asyncPositional.scene.children.count == 1)
        let asyncLabeled = try await loader.parseAsync(data, path: "")
        #expect(asyncLabeled.scene.children.count == 1)
    }

    @Test("Node hierarchy with TRS and matrix")
    func nodeHierarchy() async throws {
        let json: [String: Any] = [
            "asset": ["version": "2.0"],
            "scene": 0,
            "scenes": [["nodes": [0, 3]]],
            "nodes": [
                [
                    "name": "Root",
                    "translation": [1, 2, 3],
                    "rotation": [0, 0, 0, 1],
                    "scale": [2, 4, 6],
                    "children": [1, 2],
                ],
                ["name": "Child", "matrix": [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 4, 5, 6, 1]],
                ["name": "Duplicate"],
                ["name": "Duplicate"],
            ],
        ]

        let gltf = try await GLTFLoader().parseAsync(jsonData(json))
        #expect(gltf.scene.children.count == 2)
        let root = gltf.scene.children[0]
        #expect(root.name == "Root")
        #expect(root.position.x == 1 && root.position.y == 2 && root.position.z == 3)
        #expect(root.scale.x == 2 && root.scale.y == 4 && root.scale.z == 6)
        #expect(root.quaternion.w == 1)
        #expect(root.children.count == 2)
        let child = root.children[0]
        #expect(child.name == "Child")
        #expect(child.parent === root)
        #expect(abs(child.position.x - 4) < 0.0001)
        #expect(abs(child.position.y - 5) < 0.0001)
        #expect(abs(child.position.z - 6) < 0.0001)
        #expect(child.matrixAutoUpdate)
        #expect(gltf.scene.children[1].name == "Duplicate_1")
        #expect(gltf.scene.children[1].parent === gltf.scene)
    }

    @Test("Parse GLB container roundtrip")
    func parseGLB() async throws {
        var json = triangleJSON(bufferURI: "")
        json["buffers"] = [["byteLength": 42]]
        let glb = try makeGLB(json: json, binary: Data(triangleBinary()))

        let gltf = try await GLTFLoader().parseAsync(glb)
        let mesh = try #require(gltf.scene.children.first as? Mesh)
        let positions = try #require(mesh.geometry.getAttribute("position") as? BufferAttribute)
        #expect(positions.array.toArray() == trianglePositions)
        #expect(mesh.geometry.index?.array.toArray() == [0, 1, 2])
    }

    @Test("Interleaved, normalized, and sparse accessors")
    func accessorLayouts() async throws {
        let positions: [CGFloat] = [
            0, 0, 0,
            1, 0, 0,
        ]
        let uvs: [CGFloat] = [0, 0, 1, 1]
        var interleaved: [UInt8] = []
        for index in 0..<2 {
            interleaved += floatBytes(Array(positions[index * 3..<(index * 3 + 3)]))
            interleaved += floatBytes(Array(uvs[index * 2..<(index * 2 + 2)]))
        }
        var primitiveData = interleaved
        primitiveData += [255, 0, 0, 255, 0, 255, 0, 128]
        var indexedData = primitiveData
        indexedData += uint16Bytes([0, 1, 2])

        let json: [String: Any] = [
            "asset": ["version": "2.0"],
            "scene": 0,
            "scenes": [["nodes": [0]]],
            "nodes": [["mesh": 0]],
            "meshes": [
                [
                    "primitives": [
                        [
                            "attributes": [
                                "POSITION": 0,
                                "TEXCOORD_0": 1,
                                "COLOR_0": 2,
                            ],
                            "indices": 3,
                        ]
                    ]
                ]
            ],
            "buffers": [["byteLength": indexedData.count, "uri": dataURI(indexedData)]],
            "bufferViews": [
                ["buffer": 0, "byteOffset": 0, "byteLength": 40, "byteStride": 20],
                ["buffer": 0, "byteOffset": 40, "byteLength": 8],
                ["buffer": 0, "byteOffset": 48, "byteLength": 6],
            ],
            "accessors": [
                [
                    "bufferView": 0,
                    "byteOffset": 0,
                    "componentType": 5126,
                    "count": 2,
                    "type": "VEC3",
                    "min": [0, 0, 0],
                    "max": [1, 0, 0],
                ],
                [
                    "bufferView": 0,
                    "byteOffset": 12,
                    "componentType": 5126,
                    "count": 2,
                    "type": "VEC2",
                ],
                [
                    "bufferView": 1,
                    "componentType": 5121,
                    "normalized": true,
                    "count": 2,
                    "type": "VEC4",
                ],
                [
                    "bufferView": 2,
                    "componentType": 5123,
                    "count": 3,
                    "type": "SCALAR",
                ],
            ],
        ]

        let gltf = try await GLTFLoader().parseAsync(jsonData(json))
        let mesh = try #require(gltf.scene.children.first as? Mesh)
        let positionAttribute = try #require(mesh.geometry.getAttribute("position"))
        #expect(positionAttribute is InterleavedBufferAttribute)
        #expect(positionAttribute.count == 2)
        #expect(positionAttribute.getX(0) == 0)
        #expect(positionAttribute.getX(1) == 1)
        #expect(positionAttribute.getY(1) == 0)
        #expect(positionAttribute.getZ(1) == 0)

        let uvAttribute = try #require(mesh.geometry.getAttribute("uv"))
        #expect(uvAttribute is InterleavedBufferAttribute)
        #expect(uvAttribute.getX(0) == 0)
        #expect(uvAttribute.getY(0) == 0)
        #expect(uvAttribute.getX(1) == 1)
        #expect(uvAttribute.getY(1) == 1)

        let colorAttribute = try #require(mesh.geometry.getAttribute("color") as? BufferAttribute)
        #expect(colorAttribute.normalized)
        #expect(abs(colorAttribute.getX(0) - 1) < 0.0001)
        #expect(abs(colorAttribute.getY(1) - 1) < 0.0001)
        #expect(abs(colorAttribute.getW(1) - 128.0 / 255.0) < 0.0001)

        // Sparse accessor replaces selected vertices on a zero-filled base.
        let sparseIndices = uint16Bytes([0, 2])
        let sparseValues = floatBytes([1, 2, 3, 4, 5, 6])
        let sparseData = sparseIndices + sparseValues
        let sparseJSON: [String: Any] = [
            "asset": ["version": "2.0"],
            "scene": 0,
            "scenes": [["nodes": [0]]],
            "nodes": [["mesh": 0]],
            "meshes": [
                [
                    "primitives": [
                        [
                            "attributes": ["POSITION": 0],
                            "mode": 0,
                        ]
                    ]
                ]
            ],
            "buffers": [["byteLength": sparseData.count, "uri": dataURI(sparseData)]],
            "bufferViews": [
                ["buffer": 0, "byteOffset": 0, "byteLength": 4],
                ["buffer": 0, "byteOffset": 4, "byteLength": 24],
            ],
            "accessors": [
                [
                    "componentType": 5126,
                    "count": 3,
                    "type": "VEC3",
                    "sparse": [
                        "count": 2,
                        "indices": ["bufferView": 0, "componentType": 5123],
                        "values": ["bufferView": 1],
                    ],
                ]
            ],
        ]

        let sparseGLTF = try await GLTFLoader().parseAsync(jsonData(sparseJSON))
        let points = try #require(sparseGLTF.scene.children.first as? Points)
        let sparsePositions = try #require(points.geometry.getAttribute("position") as? BufferAttribute)
        #expect(sparsePositions.array.toArray() == [1, 2, 3, 0, 0, 0, 4, 5, 6])
    }

    @Test("Materials, textures, samplers, and extensions")
    func materialsAndTextures() async throws {
        let png = makeTestPNGData(width: 2, height: 2)
        let imageURI = "data:image/png;base64," + png.base64EncodedString()
        let json: [String: Any] = [
            "asset": ["version": "2.0"],
            "extensionsUsed": ["KHR_materials_emissive_strength", "KHR_texture_transform"],
            "scene": 0,
            "scenes": [["nodes": [0]]],
            "nodes": [["mesh": 0]],
            "meshes": [
                [
                    "primitives": [
                        [
                            "attributes": ["POSITION": 0],
                            "material": 0,
                        ]
                    ]
                ]
            ],
            "materials": [
                [
                    "name": "PBR",
                    "pbrMetallicRoughness": [
                        "baseColorFactor": [0.25, 0.5, 0.75, 0.4],
                        "metallicFactor": 0.3,
                        "roughnessFactor": 0.6,
                        "baseColorTexture": [
                            "index": 0,
                            "extensions": [
                                "KHR_texture_transform": [
                                    "texCoord": 1,
                                    "offset": [0.1, 0.2],
                                    "rotation": 0.5,
                                    "scale": [2, 3],
                                ]
                            ],
                        ],
                        "metallicRoughnessTexture": ["index": 1],
                    ],
                    "normalTexture": ["index": 2, "scale": 2],
                    "occlusionTexture": ["index": 3, "strength": 0.7],
                    "emissiveFactor": [0.1, 0.2, 0.3],
                    "emissiveTexture": ["index": 4],
                    "alphaMode": "MASK",
                    "alphaCutoff": 0.25,
                    "doubleSided": true,
                    "extensions": [
                        "KHR_materials_emissive_strength": ["emissiveStrength": 3.0]
                    ],
                ]
            ],
            "textures": [
                ["source": 0, "sampler": 0],
                ["source": 0, "sampler": 1],
                ["source": 0, "sampler": 2],
                ["source": 0, "sampler": 3],
                ["source": 0, "sampler": 4],
            ],
            "samplers": [
                ["magFilter": 9728, "minFilter": 9985, "wrapS": 33071, "wrapT": 33648],
                ["magFilter": 9729, "minFilter": 9728, "wrapS": 10497, "wrapT": 10497],
                ["magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497],
                ["magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497],
                ["magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497],
            ],
            "images": [["uri": imageURI, "name": "Pixel"]],
            "buffers": [["byteLength": 42, "uri": dataURI(triangleBinary())]],
            "bufferViews": [
                ["buffer": 0, "byteOffset": 0, "byteLength": 36],
                ["buffer": 0, "byteOffset": 36, "byteLength": 6],
            ],
            "accessors": [
                ["bufferView": 0, "componentType": 5126, "count": 3, "type": "VEC3"],
                ["bufferView": 1, "componentType": 5123, "count": 3, "type": "SCALAR"],
            ],
        ]

        let gltf = try await GLTFLoader().parseAsync(jsonData(json))
        let mesh = try #require(gltf.scene.children.first as? Mesh)
        let material = try #require(mesh.material as? MeshStandardMaterial)
        #expect(material.name == "PBR")
        #expect(abs(material.color.r - 0.25) < 0.0001)
        #expect(abs(material.color.g - 0.5) < 0.0001)
        #expect(abs(material.color.b - 0.75) < 0.0001)
        #expect(abs(material.opacity - 0.4) < 0.0001)
        #expect(abs(material.metalness - 0.3) < 0.0001)
        #expect(abs(material.roughness - 0.6) < 0.0001)
        #expect(material.side == DoubleSide)
        #expect(material.transparent == false)
        #expect(abs(material.alphaTest - 0.25) < 0.0001)
        #expect(abs(material.emissiveIntensity - 3.0) < 0.0001)
        #expect(abs(material.emissive.r - 0.1) < 0.0001)
        #expect(abs(material.emissive.g - 0.2) < 0.0001)
        #expect(abs(material.emissive.b - 0.3) < 0.0001)
        #expect(abs(material.normalScale.x - 2) < 0.0001)
        #expect(abs(material.normalScale.y + 2) < 0.0001)
        #expect(abs(material.aoMapIntensity - 0.7) < 0.0001)

        let map = try #require(material.map)
        #expect(map.width == 2 && map.height == 2)
        #expect(map.image != nil)
        #expect(map.colorSpace == SRGBColorSpace)
        #expect(map.flipY == false)
        #expect(map.channel == 1)
        #expect(map.magFilter == NearestFilter)
        #expect(map.minFilter == LinearMipmapNearestFilter)
        #expect(map.wrapS == ClampToEdgeWrapping)
        #expect(map.wrapT == MirroredRepeatWrapping)
        #expect(map.generateMipmaps)
        #expect(abs(map.offset.x - 0.1) < 0.0001)
        #expect(abs(map.offset.y - 0.2) < 0.0001)
        #expect(abs(map.`repeat`.x - 2) < 0.0001)
        #expect(abs(map.`repeat`.y - 3) < 0.0001)
        #expect(abs(map.rotation - 0.5) < 0.0001)
        #expect(map.matrixAutoUpdate == false)
        #expect(abs(map.matrix.elements[0] - CGFloat(2 * cos(0.5))) < 0.0001)
        #expect(map.userData["mimeType"] as? String == "image/png")

        let metalRough = try #require(material.metalnessMap)
        #expect(material.roughnessMap === metalRough)
        #expect(metalRough.colorSpace == NoColorSpace)
        #expect(metalRough.magFilter == LinearFilter)
        #expect(metalRough.minFilter == NearestFilter)
        #expect(metalRough.generateMipmaps == false)
        #expect(metalRough.wrapS == RepeatWrapping)
        #expect(metalRough.wrapT == RepeatWrapping)

        let normalMap = try #require(material.normalMap)
        #expect(normalMap.colorSpace == NoColorSpace)
        #expect(material.aoMap != nil)
        let emissiveMap = try #require(material.emissiveMap)
        #expect(emissiveMap.colorSpace == SRGBColorSpace)
    }

    @Test("Unlit material extension")
    func unlitMaterial() async throws {
        var json = triangleJSON(bufferURI: dataURI(triangleBinary()))
        json["extensionsUsed"] = ["KHR_materials_unlit"]
        json["materials"] = [
            [
                "name": "Unlit",
                "pbrMetallicRoughness": ["baseColorFactor": [0.2, 0.4, 0.6, 0.8]],
                "extensions": ["KHR_materials_unlit": [:]],
                "alphaMode": "BLEND",
            ]
        ]
        let gltf = try await GLTFLoader().parseAsync(jsonData(json))
        let mesh = try #require(gltf.scene.children.first as? Mesh)
        let material = try #require(mesh.material as? MeshBasicMaterial)
        #expect(material.name == "Unlit")
        #expect(abs(material.color.r - 0.2) < 0.0001)
        #expect(abs(material.color.g - 0.4) < 0.0001)
        #expect(abs(material.color.b - 0.6) < 0.0001)
        #expect(abs(material.opacity - 0.8) < 0.0001)
        #expect(material.transparent)
        #expect(material.depthWrite == false)
    }

    @Test("Camera parsing")
    func cameras() async throws {
        let json: [String: Any] = [
            "asset": ["version": "2.0"],
            "scene": 0,
            "scenes": [["nodes": [0, 1]]],
            "nodes": [
                ["camera": 0],
                ["camera": 1],
            ],
            "cameras": [
                [
                    "name": "Perspective",
                    "type": "perspective",
                    "perspective": [
                        "yfov": CGFloat.pi / 3,
                        "aspectRatio": 16.0 / 9.0,
                        "znear": 0.1,
                        "zfar": 100,
                    ],
                ],
                [
                    "name": "Orthographic",
                    "type": "orthographic",
                    "orthographic": [
                        "xmag": 2,
                        "ymag": 3,
                        "znear": 0.1,
                        "zfar": 50,
                    ],
                ],
            ],
        ]
        let gltf = try await GLTFLoader().parseAsync(jsonData(json))
        #expect(gltf.cameras.count == 2)
        let perspective = try #require(gltf.cameras[0] as? PerspectiveCamera)
        #expect(perspective.name == "Perspective")
        #expect(abs(perspective.fov - 60) < 0.001)
        #expect(abs(perspective.aspect - 16.0 / 9.0) < 0.0001)
        #expect(abs(perspective.near - 0.1) < 0.0001)
        #expect(abs(perspective.far - 100) < 0.0001)
        #expect(gltf.scene.children[0] === perspective)

        let orthographic = try #require(gltf.cameras[1] as? OrthographicCamera)
        #expect(orthographic.name == "Orthographic")
        #expect(orthographic.left == -2)
        #expect(orthographic.right == 2)
        #expect(orthographic.top == 3)
        #expect(orthographic.bottom == -3)
        #expect(orthographic.near == 0.1)
        #expect(orthographic.far == 50)
        #expect(gltf.scene.children[1] === orthographic)
    }

    @Test("Punctual lights extension")
    func punctualLights() async throws {
        let json: [String: Any] = [
            "asset": ["version": "2.0"],
            "extensionsUsed": ["KHR_lights_punctual"],
            "extensionsRequired": ["KHR_lights_punctual"],
            "scene": 0,
            "scenes": [["nodes": [0, 1, 2]]],
            "nodes": [
                ["extensions": ["KHR_lights_punctual": ["light": 0]]],
                ["extensions": ["KHR_lights_punctual": ["light": 1]]],
                ["extensions": ["KHR_lights_punctual": ["light": 2]]],
            ],
            "extensions": [
                "KHR_lights_punctual": [
                    "lights": [
                        [
                            "type": "directional",
                            "name": "Sun",
                            "color": [1, 0.5, 0.25],
                            "intensity": 2,
                        ],
                        [
                            "type": "point",
                            "color": [0, 1, 0],
                            "intensity": 3,
                            "range": 10,
                        ],
                        [
                            "type": "spot",
                            "color": [0, 0, 1],
                            "intensity": 1.5,
                            "range": 5,
                            "spot": ["innerConeAngle": 0.2, "outerConeAngle": 0.8],
                        ],
                    ]
                ]
            ],
        ]
        let gltf = try await GLTFLoader().parseAsync(jsonData(json))
        let directional = try #require(gltf.scene.children[0] as? DirectionalLight)
        #expect(directional.name == "Sun")
        #expect(abs(directional.intensity - 2) < 0.0001)
        #expect(abs(directional.color.r - 1) < 0.0001)
        #expect(abs(directional.color.g - 0.5) < 0.0001)
        #expect(abs(directional.color.b - 0.25) < 0.0001)
        #expect(directional.target.position.z == -1)
        let point = try #require(gltf.scene.children[1] as? PointLight)
        #expect(point.name == "light_1")
        #expect(abs(point.intensity - 3) < 0.0001)
        #expect(point.distance == 10)
        let spot = try #require(gltf.scene.children[2] as? SpotLight)
        #expect(abs(spot.intensity - 1.5) < 0.0001)
        #expect(spot.distance == 5)
        #expect(abs(spot.angle - 0.8) < 0.0001)
        #expect(abs(spot.penumbra - (1 - 0.2 / 0.8)) < 0.0001)
        #expect(spot.target.position.z == -1)
    }

    @Test("Animation tracks")
    func animations() async throws {
        let times: [CGFloat] = [0, 1]
        let translation: [CGFloat] = [0, 0, 0, 1, 2, 3]
        let rotation: [CGFloat] = [0, 0, 0, 1, 0, 0, CGFloat(Float(0.7071068)), CGFloat(Float(0.7071068))]
        let scale: [CGFloat] = [1, 1, 1, 2, 2, 2]
        let cubic: [CGFloat] = [
            0, 0, 0, 0, 0, 0, 0, 0, 0,
            0, 0, 0, 1, 2, 3, 0, 0, 0,
        ]
        var bytes: [UInt8] = []
        var views: [[String: Any]] = []
        var accessors: [[String: Any]] = []
        func addView(_ chunk: [UInt8]) -> Int {
            let offset = bytes.count
            bytes += chunk
            let index = views.count
            views.append(["buffer": 0, "byteOffset": offset, "byteLength": chunk.count])
            return index
        }
        func addAccessor(_ view: Int, type: String, componentType: Int, count: Int) -> Int {
            let index = accessors.count
            accessors.append([
                "bufferView": view,
                "componentType": componentType,
                "count": count,
                "type": type,
            ])
            return index
        }

        let timeView = addView(floatBytes(times))
        let timeAccessor = addAccessor(timeView, type: "SCALAR", componentType: 5126, count: 2)
        let translationView = addView(floatBytes(translation))
        let translationAccessor = addAccessor(translationView, type: "VEC3", componentType: 5126, count: 2)
        let rotationView = addView(floatBytes(rotation))
        let rotationAccessor = addAccessor(rotationView, type: "VEC4", componentType: 5126, count: 2)
        let scaleView = addView(floatBytes(scale))
        let scaleAccessor = addAccessor(scaleView, type: "VEC3", componentType: 5126, count: 2)
        let cubicView = addView(floatBytes(cubic))
        let cubicAccessor = addAccessor(cubicView, type: "VEC3", componentType: 5126, count: 6)

        let json: [String: Any] = [
            "asset": ["version": "2.0"],
            "scene": 0,
            "scenes": [["nodes": [0]]],
            "nodes": [["name": "AnimatedNode"]],
            "animations": [
                [
                    "name": "Move",
                    "samplers": [
                        ["input": timeAccessor, "output": translationAccessor, "interpolation": "LINEAR"],
                        ["input": timeAccessor, "output": rotationAccessor, "interpolation": "LINEAR"],
                        ["input": timeAccessor, "output": scaleAccessor, "interpolation": "STEP"],
                        ["input": timeAccessor, "output": cubicAccessor, "interpolation": "CUBICSPLINE"],
                    ],
                    "channels": [
                        ["sampler": 0, "target": ["node": 0, "path": "translation"]],
                        ["sampler": 1, "target": ["node": 0, "path": "rotation"]],
                        ["sampler": 2, "target": ["node": 0, "path": "scale"]],
                        ["sampler": 3, "target": ["node": 0, "path": "translation"]],
                    ],
                ]
            ],
            "buffers": [["byteLength": bytes.count, "uri": dataURI(bytes)]],
            "bufferViews": views,
            "accessors": accessors,
        ]

        let gltf = try await GLTFLoader().parseAsync(jsonData(json))
        #expect(gltf.animations.count == 1)
        let clip = gltf.animations[0]
        #expect(clip.name == "Move")
        #expect(clip.tracks.count == 4)

        let vector = try #require(clip.tracks[0] as? VectorKeyframeTrack)
        #expect(vector.name == "AnimatedNode.position")
        #expect(vector.times == times)
        #expect(vector.values == translation)
        #expect(vector.getInterpolation() == .linear)

        let quaternion = try #require(clip.tracks[1] as? QuaternionKeyframeTrack)
        #expect(quaternion.name == "AnimatedNode.quaternion")
        #expect(quaternion.times == times)
        #expect(quaternion.values == rotation)

        let step = try #require(clip.tracks[2] as? VectorKeyframeTrack)
        #expect(step.name == "AnimatedNode.scale")
        #expect(step.getInterpolation() == .discrete)
        #expect(step.values == scale)

        let cubicTrack = clip.tracks[3]
        #expect(cubicTrack.name == "AnimatedNode.position")
        #expect(cubicTrack.ValueTypeName == "vector")
        #expect(cubicTrack.getValueSize() == 9)
        var interpolant = cubicTrack.createInterpolant()
        let midpoint = interpolant.evaluate(0.5)
        #expect(midpoint.count == 3)
        #expect(abs(midpoint[0] - 0.5) < 0.0001)
        #expect(abs(midpoint[1] - 1.0) < 0.0001)
        #expect(abs(midpoint[2] - 1.5) < 0.0001)

        let atEnd = interpolant.evaluate(1.0)
        #expect(abs(atEnd[0] - 1) < 0.0001)
        #expect(abs(atEnd[1] - 2) < 0.0001)
        #expect(abs(atEnd[2] - 3) < 0.0001)
    }

    @Test("Skinning and skinned mesh binding")
    func skinning() async throws {
        let identityMatrix: [CGFloat] = [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]
        var bytes: [UInt8] = []
        var views: [[String: Any]] = []
        var accessors: [[String: Any]] = []
        func addView(_ chunk: [UInt8]) -> Int {
            let offset = bytes.count
            bytes += chunk
            let index = views.count
            views.append(["buffer": 0, "byteOffset": offset, "byteLength": chunk.count])
            return index
        }
        func addAccessor(_ view: Int?, type: String, componentType: Int, count: Int, normalized: Bool? = nil) -> Int {
            let index = accessors.count
            var accessor: [String: Any] = [
                "componentType": componentType,
                "count": count,
                "type": type,
            ]
            if let view { accessor["bufferView"] = view }
            if let normalized { accessor["normalized"] = normalized }
            accessors.append(accessor)
            return index
        }

        let positionView = addView(floatBytes([0, 0, 0, 1, 0, 0, 0, 1, 0]))
        let positionAccessor = addAccessor(positionView, type: "VEC3", componentType: 5126, count: 3)
        let jointsView = addView([0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0])
        let jointsAccessor = addAccessor(jointsView, type: "VEC4", componentType: 5121, count: 3)
        let weightsValues: [CGFloat] = [
            0.5, 0.5, 0, 0,
            0.25, 0.75, 0, 0,
            0.5, 0.25, 0.25, 0,
        ]
        let weightsView = addView(floatBytes(weightsValues))
        let weightsAccessor = addAccessor(weightsView, type: "VEC4", componentType: 5126, count: 3)
        let inverseView = addView(floatBytes(identityMatrix + identityMatrix))
        let inverseAccessor = addAccessor(inverseView, type: "MAT4", componentType: 5126, count: 2)

        let json: [String: Any] = [
            "asset": ["version": "2.0"],
            "scene": 0,
            "scenes": [["nodes": [0]]],
            "nodes": [
                ["name": "Armature", "children": [1, 3]],
                ["name": "BoneRoot", "children": [2]],
                ["name": "BoneChild"],
                ["name": "SkinnedNode", "mesh": 0, "skin": 0, "translation": [0, 1, 0]],
            ],
            "skins": [
                [
                    "joints": [1, 2],
                    "inverseBindMatrices": inverseAccessor,
                ]
            ],
            "meshes": [
                [
                    "primitives": [
                        [
                            "attributes": [
                                "POSITION": positionAccessor,
                                "JOINTS_0": jointsAccessor,
                                "WEIGHTS_0": weightsAccessor,
                            ]
                        ]
                    ]
                ]
            ],
            "buffers": [["byteLength": bytes.count, "uri": dataURI(bytes)]],
            "bufferViews": views,
            "accessors": accessors,
        ]

        let gltf = try await GLTFLoader().parseAsync(jsonData(json))
        let armature = try #require(gltf.scene.children.first)
        #expect(armature.name == "Armature")
        let boneRoot = try #require(armature.children[0] as? Bone)
        #expect(boneRoot.name == "BoneRoot")
        #expect(boneRoot.children.count == 1)
        let boneChild = try #require(boneRoot.children[0] as? Bone)
        #expect(boneChild.name == "BoneChild")

        let skinned = try #require(armature.children[1] as? SkinnedMesh)
        #expect(skinned.name == "SkinnedNode")
        #expect(skinned.position.y == 1)
        #expect(skinned.skeleton.bones.count == 2)
        #expect(skinned.skeleton.bones[0] === boneRoot)
        #expect(skinned.skeleton.bones[1] === boneChild)
        #expect(skinned.skeleton.boneInverses.count == 2)
        #expect(abs(skinned.skeleton.boneInverses[0].elements[0] - 1) < 0.0001)
        #expect(skinned.bindMatrix.elements[0] == 1)
        #expect(skinned.bindMatrix.elements[15] == 1)
        #expect(skinned.geometry.getAttribute("skinIndex") != nil)
        #expect(skinned.geometry.getAttribute("skinWeight") != nil)
    }

    @Test("Images from bufferView and external resources")
    func imageSources() async throws {
        let png = makeTestPNGData(width: 3, height: 2)
        var bufferBytes = triangleBinary()
        let pngOffset = ((bufferBytes.count + 3) / 4) * 4
        if bufferBytes.count < pngOffset {
            bufferBytes += [UInt8](repeating: 0, count: pngOffset - bufferBytes.count)
        }
        let pngStart = bufferBytes.count
        bufferBytes += [UInt8](png)
        let totalLength = bufferBytes.count

        var json = triangleJSON(bufferURI: "")
        json["buffers"] = [["byteLength": totalLength]]
        json["bufferViews"] = [
            ["buffer": 0, "byteOffset": 0, "byteLength": 36],
            ["buffer": 0, "byteOffset": 36, "byteLength": 6],
            ["buffer": 0, "byteOffset": pngStart, "byteLength": png.count],
        ]
        json["images"] = [["bufferView": 2, "mimeType": "image/png"]]
        json["textures"] = [["source": 0, "sampler": 0]]
        json["samplers"] = [["magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497]]
        json["materials"] = [
            [
                "pbrMetallicRoughness": [
                    "baseColorTexture": ["index": 0]
                ]
            ]
        ]

        let glb = try makeGLB(json: json, binary: Data(bufferBytes))
        let gltf = try await GLTFLoader().parseAsync(glb)
        let mesh = try #require(gltf.scene.children.first as? Mesh)
        let material = try #require(mesh.material as? MeshStandardMaterial)
        let map = try #require(material.map)
        #expect(map.width == 3 && map.height == 2)
        #expect(map.colorSpace == SRGBColorSpace)
        #expect(map.userData["mimeType"] as? String == "image/png")

        // External .bin and .png resources relative to resourcePath.
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let binURL = try writeTemporaryFile(name: "triangle.bin", data: Data(triangleBinary()), in: directory)
        _ = binURL
        let pngURL = try writeTemporaryFile(name: "texture.png", data: png, in: directory)
        _ = pngURL

        var externalJSON = triangleJSON(bufferURI: "triangle.bin")
        externalJSON["images"] = [["uri": "texture.png"]]
        externalJSON["textures"] = [["source": 0, "sampler": 0]]
        externalJSON["materials"] = [
            [
                "pbrMetallicRoughness": ["baseColorTexture": ["index": 0]]
            ]
        ]
        let gltfURL = try writeTemporaryFile(name: "scene.gltf", data: try jsonData(externalJSON), in: directory)
        let loaded = try await GLTFLoader().loadAsync(gltfURL.path)
        let externalMesh = try #require(loaded.scene.children.first as? Mesh)
        let externalMaterial = try #require(externalMesh.material as? MeshStandardMaterial)
        let externalMap = try #require(externalMaterial.map)
        #expect(externalMap.width == 3 && externalMap.height == 2)
        #expect(externalMap.name == "texture.png")
    }

    @Test("Load callbacks and progress")
    func loadCallbacks() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let json = triangleJSON(bufferURI: "triangle.bin")
        try Data(triangleBinary()).write(to: directory.appendingPathComponent("triangle.bin"))
        let gltfURL = try writeTemporaryFile(name: "triangle.gltf", data: try jsonData(json), in: directory)

        let loader = GLTFLoader()
        let gltf: GLTF = try await awaitLoaderCallback { onLoad, onError in
            loader.load(gltfURL.path, { (value: GLTF) in onLoad(value) }, nil, onError)
        }
        #expect(gltf.scene.children.count == 1)

        let asyncLoaded = try await GLTFLoader().loadAsync(gltfURL.path)
        #expect(asyncLoaded.scene.children.count == 1)

        let untypedAny = try await GLTFLoader().loadAsync(gltfURL.path, nil) as? GLTF
        #expect(untypedAny?.scene.children.count == 1)
    }

    @Test("Primitive modes and default material")
    func primitiveModes() async throws {
        let positions: [CGFloat] = [
            0, 0, 0,
            1, 0, 0,
            0, 1, 0,
            1, 1, 0,
        ]
        let bytes = floatBytes(positions)
        let json: [String: Any] = [
            "asset": ["version": "2.0"],
            "scene": 0,
            "scenes": [["nodes": [0]]],
            "nodes": [["name": "Modes", "mesh": 0]],
            "meshes": [
                [
                    "primitives": [
                        ["attributes": ["POSITION": 0], "mode": 0],
                        ["attributes": ["POSITION": 0], "mode": 1],
                        ["attributes": ["POSITION": 0], "mode": 2],
                        ["attributes": ["POSITION": 0], "mode": 3],
                        ["attributes": ["POSITION": 0], "mode": 5],
                    ]
                ]
            ],
            "buffers": [["byteLength": bytes.count, "uri": dataURI(bytes)]],
            "bufferViews": [["buffer": 0, "byteOffset": 0, "byteLength": bytes.count]],
            "accessors": [
                [
                    "bufferView": 0,
                    "componentType": 5126,
                    "count": 4,
                    "type": "VEC3",
                    "min": [0, 0, 0],
                    "max": [1, 1, 0],
                ]
            ],
        ]

        let gltf = try await GLTFLoader().parseAsync(jsonData(json))
        let group = try #require(gltf.scene.children.first as? Group)
        #expect(group.name == "Modes")
        #expect(group.children.count == 5)

        let points = try #require(group.children[0] as? Points)
        let pointsMaterial = try #require(points.material as? PointsMaterial)
        #expect(pointsMaterial.color.getHex() == 0xFFFFFF)
        #expect(pointsMaterial.sizeAttenuation == false)
        #expect(group.children[1] is LineSegments)
        #expect(group.children[2] is LineLoop)
        #expect(group.children[3] is Line)

        let strip = try #require(group.children[4] as? Mesh)
        #expect(strip.name == "mesh_0_4")
        let stripIndices = try #require(strip.geometry.index)
        #expect(stripIndices.array.toArray() == [0, 1, 2, 3, 2, 1])
        let stripMaterial = try #require(strip.material as? MeshStandardMaterial)
        #expect(stripMaterial.metalness == 1)
        #expect(stripMaterial.roughness == 1)
        #expect(stripMaterial.color.getHex() == 0xFFFFFF)
    }

    @Test("Morph targets and weights")
    func morphTargets() async throws {
        let basePositions: [CGFloat] = [0, 0, 0, 1, 0, 0, 0, 1, 0]
        let targetPositions: [CGFloat] = [0, 0, 1, 0, 0, 1, 0, 0, 1]
        let bytes = floatBytes(basePositions) + floatBytes(targetPositions)
        let json: [String: Any] = [
            "asset": ["version": "2.0"],
            "scene": 0,
            "scenes": [["nodes": [0]]],
            "nodes": [["mesh": 0]],
            "meshes": [
                [
                    "weights": [0.5],
                    "extras": ["targetNames": ["Smile"]],
                    "primitives": [
                        [
                            "attributes": ["POSITION": 0],
                            "targets": [["POSITION": 1]],
                        ]
                    ],
                ]
            ],
            "buffers": [["byteLength": bytes.count, "uri": dataURI(bytes)]],
            "bufferViews": [
                ["buffer": 0, "byteOffset": 0, "byteLength": basePositions.count * 4],
                ["buffer": 0, "byteOffset": basePositions.count * 4, "byteLength": targetPositions.count * 4],
            ],
            "accessors": [
                ["bufferView": 0, "componentType": 5126, "count": 3, "type": "VEC3"],
                ["bufferView": 1, "componentType": 5126, "count": 3, "type": "VEC3"],
            ],
        ]

        let gltf = try await GLTFLoader().parseAsync(jsonData(json))
        let mesh = try #require(gltf.scene.children.first as? Mesh)
        #expect(mesh.geometry.morphTargetsRelative)
        let morphPositions = try #require(mesh.geometry.morphAttributes["position"] as [any GeometryAttribute]?)
        #expect(morphPositions.count == 1)
        #expect(morphPositions[0].getX(0) == 0)
        #expect(morphPositions[0].getZ(0) == 1)
        #expect(mesh.morphTargetInfluences == [0.5])
        #expect(mesh.morphTargetDictionary?["Smile"] == 0)
    }

    @Test("Scene selection and resourcePath")
    func sceneSelectionAndResourcePath() async throws {
        let json: [String: Any] = [
            "asset": ["version": "2.0"],
            "scene": 1,
            "scenes": [
                ["name": "First", "nodes": [0]],
                ["name": "Second", "nodes": [1]],
            ],
            "nodes": [["name": "A"], ["name": "B"]],
        ]
        let gltf = try await GLTFLoader().parseAsync(jsonData(json))
        #expect(gltf.scenes.count == 2)
        #expect(gltf.scene === gltf.scenes[1])
        #expect(gltf.scene.name == "Second")
        #expect(gltf.scenes[0].children.first?.name == "A")
        #expect(gltf.scenes[1].children.first?.name == "B")

        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        try Data(triangleBinary()).write(to: directory.appendingPathComponent("triangle.bin"))
        let loader = GLTFLoader()
        loader.setResourcePath(directory.path + "/")
        let externalJSON = triangleJSON(bufferURI: "triangle.bin")
        let loaded = try await loader.parseAsync(try jsonData(externalJSON))
        #expect(loaded.scene.children.count == 1)
    }

    @Test("Accessor component types")
    func accessorComponentTypes() async throws {
        let bytes: [UInt8] = [
            0x80, 0x7F,
            0xD4, 0xFE, 0x64, 0x00,
            0xA0, 0x86, 0x01, 0x00, 0x02, 0x00, 0x00, 0x00,
        ]
        let json: [String: Any] = [
            "asset": ["version": "2.0"],
            "scene": 0,
            "scenes": [["nodes": [0]]],
            "nodes": [["mesh": 0]],
            "meshes": [
                [
                    "primitives": [
                        [
                            "attributes": [
                                "_BYTE": 0,
                                "_SHORT": 1,
                                "_UINT": 2,
                            ],
                            "mode": 0,
                        ]
                    ]
                ]
            ],
            "buffers": [["byteLength": bytes.count, "uri": dataURI(bytes)]],
            "bufferViews": [
                ["buffer": 0, "byteOffset": 0, "byteLength": 2],
                ["buffer": 0, "byteOffset": 2, "byteLength": 4],
                ["buffer": 0, "byteOffset": 6, "byteLength": 8],
            ],
            "accessors": [
                ["bufferView": 0, "componentType": 5120, "count": 2, "type": "SCALAR"],
                ["bufferView": 1, "componentType": 5122, "count": 2, "type": "SCALAR"],
                ["bufferView": 2, "componentType": 5125, "count": 2, "type": "SCALAR"],
            ],
        ]
        let gltf = try await GLTFLoader().parseAsync(jsonData(json))
        let points = try #require(gltf.scene.children.first as? Points)
        let byteAttribute = try #require(points.geometry.getAttribute("_byte") as? BufferAttribute)
        #expect(byteAttribute.array.kind == .int8)
        #expect(byteAttribute.getX(0) == -128)
        #expect(byteAttribute.getX(1) == 127)
        let shortAttribute = try #require(points.geometry.getAttribute("_short") as? BufferAttribute)
        #expect(shortAttribute.array.kind == .int16)
        #expect(shortAttribute.getX(0) == -300)
        #expect(shortAttribute.getX(1) == 100)
        let uintAttribute = try #require(points.geometry.getAttribute("_uint") as? BufferAttribute)
        #expect(uintAttribute.array.kind == .uint32)
        #expect(uintAttribute.getX(0) == 100000)
        #expect(uintAttribute.getX(1) == 2)
    }

    @Test("Extras and unknown extensions")
    func extrasAndUnknownExtensions() async throws {
        var json = triangleJSON(bufferURI: dataURI(triangleBinary()))
        json["extras"] = ["author": "test"]
        json["extensions"] = ["EXT_unknown": ["root": true]]
        var nodes = json["nodes"] as! [[String: Any]]
        nodes[0]["extras"] = ["id": 7]
        nodes[0]["extensions"] = ["EXT_node_unknown": ["flag": true]]
        json["nodes"] = nodes
        let gltf = try await GLTFLoader().parseAsync(jsonData(json))
        #expect(gltf.userData["author"] as? String == "test")
        let rootUnknown = try #require(gltf.userData["gltfExtensions"] as? [String: Any])
        #expect(rootUnknown["EXT_unknown"] != nil)
        let node = gltf.scene.children[0]
        #expect(node.userData["id"] as? Int == 7)
        let nodeUnknown = try #require(node.userData["gltfExtensions"] as? [String: Any])
        #expect(nodeUnknown["EXT_node_unknown"] != nil)
    }

    @Test("Error paths")
    func errorPaths() async throws {
        let loader = GLTFLoader()

        let malformedJSON = await gltfError {
            try await loader.parseAsync(Data("{ not json".utf8))
        }
        if case .malformedJSON = malformedJSON {
        } else {
            Issue.record("Expected malformedJSON, got \(String(describing: malformedJSON))")
        }

        var glbJSON = triangleJSON(bufferURI: "")
        glbJSON["buffers"] = [["byteLength": 42]]
        let validGLB = try makeGLB(json: glbJSON, binary: Data(triangleBinary()))

        var badMagic = validGLB
        badMagic[0] = 0x58
        let magicError = await gltfError { try await loader.parseAsync(badMagic) }
        if case .invalidContainer = magicError {
        } else {
            Issue.record("Expected invalidContainer for bad magic, got \(String(describing: magicError))")
        }

        var badVersion = validGLB
        badVersion[4] = 1
        badVersion[5] = 0
        badVersion[6] = 0
        badVersion[7] = 0
        let versionError = await gltfError { try await loader.parseAsync(badVersion) }
        if case .unsupportedVersion = versionError {
        } else {
            Issue.record("Expected unsupportedVersion, got \(String(describing: versionError))")
        }

        let truncated = validGLB.dropLast(4)
        let truncatedError = await gltfError { try await loader.parseAsync(Data(truncated)) }
        if case .invalidContainer = truncatedError {
        } else {
            Issue.record("Expected invalidContainer for truncated GLB, got \(String(describing: truncatedError))")
        }

        let oldVersionJSON = try jsonData([
            "asset": ["version": "1.0"]
        ])
        let oldVersionError = await gltfError { try await loader.parseAsync(oldVersionJSON) }
        if case .unsupportedVersion = oldVersionError {
        } else {
            Issue.record("Expected unsupportedVersion for glTF 1.0, got \(String(describing: oldVersionError))")
        }

        var requiredJSON = triangleJSON(bufferURI: dataURI(triangleBinary()))
        requiredJSON["extensionsUsed"] = ["KHR_draco_mesh_compression"]
        requiredJSON["extensionsRequired"] = ["KHR_draco_mesh_compression"]
        let extensionError = await gltfError { try await loader.parseAsync(try jsonData(requiredJSON)) }
        #expect(extensionError == .unsupportedExtension("KHR_draco_mesh_compression"))
        #expect(extensionError?.message.contains("KHR_draco_mesh_compression") == true)

        for name in ["EXT_meshopt_compression", "KHR_texture_basisu", "KHR_materials_variants"] {
            var json = triangleJSON(bufferURI: dataURI(triangleBinary()))
            json["extensionsUsed"] = [name]
            json["extensionsRequired"] = [name]
            let error = await gltfError { try await loader.parseAsync(try jsonData(json)) }
            #expect(error == .unsupportedExtension(name))
        }

        let missingBufferJSON = triangleJSON(bufferURI: "missing-file.bin")
        let missingBufferError = await gltfError {
            try await loader.parseAsync(try jsonData(missingBufferJSON))
        }
        if case .missingResource = missingBufferError {
        } else {
            Issue.record("Expected missingResource, got \(String(describing: missingBufferError))")
        }

        var badByteLength = triangleJSON(bufferURI: dataURI([0, 1, 2, 3]))
        badByteLength["buffers"] = [["byteLength": 12, "uri": dataURI([0, 1, 2, 3])]]
        let byteLengthError = await gltfError { try await loader.parseAsync(try jsonData(badByteLength)) }
        if case .invalidData = byteLengthError {
        } else {
            Issue.record("Expected invalidData for byteLength, got \(String(describing: byteLengthError))")
        }

        var outOfBoundsJSON = triangleJSON(bufferURI: dataURI(triangleBinary()))
        outOfBoundsJSON["accessors"] = [
            [
                "bufferView": 0,
                "componentType": 5126,
                "count": 4,
                "type": "VEC3",
            ]
        ]
        outOfBoundsJSON["meshes"] = [
            [
                "primitives": [
                    [
                        "attributes": ["POSITION": 0],
                        "mode": 0,
                    ]
                ]
            ]
        ]
        outOfBoundsJSON["nodes"] = [["mesh": 0]]
        let boundsError = await gltfError { try await loader.parseAsync(try jsonData(outOfBoundsJSON)) }
        if case .invalidData = boundsError {
        } else {
            Issue.record("Expected invalidData for accessor bounds, got \(String(describing: boundsError))")
        }

        var malformedNodeJSON = triangleJSON(bufferURI: dataURI(triangleBinary()))
        malformedNodeJSON["nodes"] = [["name": "Broken", "mesh": 0, "translation": [1, 2]]]
        let nodeError = await gltfError { try await loader.parseAsync(try jsonData(malformedNodeJSON)) }
        if case .invalidData = nodeError {
        } else {
            Issue.record("Expected invalidData for node translation, got \(String(describing: nodeError))")
        }

        var badImageJSON = triangleJSON(bufferURI: dataURI(triangleBinary()))
        badImageJSON["images"] = [["uri": "data:image/png;base64,AAAA"]]
        badImageJSON["textures"] = [["source": 0]]
        badImageJSON["materials"] = [
            [
                "pbrMetallicRoughness": ["baseColorTexture": ["index": 0]]
            ]
        ]
        let imageError = await gltfError { try await loader.parseAsync(try jsonData(badImageJSON)) }
        if case .imageDecodingFailed = imageError {
        } else {
            Issue.record("Expected imageDecodingFailed, got \(String(describing: imageError))")
        }
    }

    @Test("Child loader credentials propagate from the glTF loader")
    func childCredentials() async throws {
        let loader = GLTFLoader()
        loader.setWithCredentials(true)
        let json = try JSONSerialization.data(withJSONObject: ["asset": ["version": "2.0"]])
        let gltf = try await loader.parseAsync(json, "")
        #expect(gltf.parser.fileLoader.withCredentials == true)
        #expect(gltf.parser.textureLoader.withCredentials == true)
    }

    @Test("CUBICSPLINE animations can be made additive at an interpolated frame")
    func cubicSplineAdditiveAtInterpolatedFrame() async throws {
        let values: [CGFloat] = [
            0, 1,
            0, 0, 0, 1, 2, 3, 0, 0, 0,
            0, 0, 0, 3, 4, 5, 0, 0, 0,
        ]
        var data = Data()
        for value in values {
            var bits = Float(value).bitPattern.littleEndian
            withUnsafeBytes(of: &bits) { data.append(contentsOf: $0) }
        }
        let json: [String: Any] = [
            "asset": ["version": "2.0"],
            "scene": 0,
            "scenes": [["nodes": [0]]],
            "nodes": [[:]],
            "buffers": [
                [
                    "byteLength": data.count,
                    "uri": "data:application/octet-stream;base64," + data.base64EncodedString(),
                ]
            ],
            "bufferViews": [
                ["buffer": 0, "byteLength": 8],
                ["buffer": 0, "byteOffset": 8, "byteLength": 72],
            ],
            "accessors": [
                ["bufferView": 0, "componentType": 5126, "count": 2, "type": "SCALAR", "min": [0], "max": [1]],
                ["bufferView": 1, "componentType": 5126, "count": 6, "type": "VEC3"],
            ],
            "animations": [
                [
                    "samplers": [["input": 0, "output": 1, "interpolation": "CUBICSPLINE"]],
                    "channels": [["sampler": 0, "target": ["node": 0, "path": "translation"]]],
                ]
            ],
        ]
        let encoded = try JSONSerialization.data(withJSONObject: json)
        let gltf = try await GLTFLoader().parseAsync(encoded, "")
        let clip = gltf.animations[0]
        let additive = AnimationUtils.makeClipAdditive(clip, 15, clip, 30)
        let track = additive.tracks[0]
        #expect((track.toJSON()["values"] as? [CGFloat]) == [0, 0, 0, -1, -1, -1, 0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0])
    }

    @Test("Loads KHR_gaussian_splatting primitives as GaussianSplat")
    func gaussianSplatPrimitive() async throws {
        let loader = GLTFLoader()
        loader.register { parser in GLTFGaussianSplatLoaderExtension(parser: parser) }
        let json = makeGaussianSplatJSON()
        let encoded = try JSONSerialization.data(withJSONObject: json)
        let gltf = try await loader.parseAsync(encoded, "")
        let mesh = try #require(gltf.scene.children[0] as? GaussianSplat)
        #expect(mesh.isGaussianSplat)
        let position = try #require(mesh.splatGeometry.attributes["position"] as? BufferAttribute).toArray()
        #expect(position == [1, 2, 3])
        let covariance = try #require(mesh.splatGeometry.attributes["covariance"] as? BufferAttribute).toArray()
        #expect(abs(covariance[0] - 4) < 1e-5)
        #expect(abs(covariance[3] - 9) < 1e-5)
        #expect(abs(covariance[5] - 16) < 1e-5)
        let color = try #require(mesh.splatGeometry.attributes["color"] as? BufferAttribute).toArray()
        #expect(color == [128, 128, 128, 128])
    }

    @Test("Loads KHR_gaussian_splatting spherical harmonics attributes")
    func gaussianSplatSphericalHarmonics() async throws {
        let loader = GLTFLoader()
        loader.register { parser in GLTFGaussianSplatLoaderExtension(parser: parser) }
        let encoded = try JSONSerialization.data(withJSONObject: makeGaussianSplatJSON(sphericalHarmonicsDegree: 1))
        let gltf = try await loader.parseAsync(encoded, "")
        let mesh = try #require(gltf.scene.children[0] as? GaussianSplat)
        let attribute = try #require(mesh.splatGeometry.attributes["sphericalHarmonics1"] as? BufferAttribute)
        let bytes = attribute.array.buffer.bytes(
            offset: attribute.array.byteOffset,
            length: attribute.array.byteLength,
        )
        #expect(Array(bytes.prefix(9)) == [129, 130, 131, 130, 131, 132, 131, 132, 133])
    }
}

private func makeGaussianSplatJSON(sphericalHarmonicsDegree: Int = 0) -> [String: Any] {
    var data = Data()
    var bufferViews: [[String: Any]] = []
    var accessors: [[String: Any]] = []
    var attributes: [String: Any] = [:]

    func addAccessor(
        _ bytes: [UInt8],
        type: String,
        componentType: Int,
        normalized: Bool = false,
        min: [CGFloat]? = nil,
        max: [CGFloat]? = nil,
    ) -> Int {
        while data.count % 4 != 0 { data.append(0) }
        let offset = data.count
        let viewIndex = bufferViews.count
        bufferViews.append(["buffer": 0, "byteOffset": offset, "byteLength": bytes.count])
        data.append(contentsOf: bytes)
        var accessor: [String: Any] = [
            "bufferView": viewIndex,
            "componentType": componentType,
            "count": 1,
            "type": type,
        ]
        if normalized { accessor["normalized"] = true }
        if let min { accessor["min"] = min }
        if let max { accessor["max"] = max }
        accessors.append(accessor)
        return accessors.count - 1
    }

    attributes["POSITION"] = addAccessor(
        floatBytes([1, 2, 3]),
        type: "VEC3",
        componentType: 5126,
        min: [1, 2, 3],
        max: [1, 2, 3],
    )
    attributes["KHR_gaussian_splatting:SCALE"] = addAccessor(floatBytes([2, 3, 4]), type: "VEC3", componentType: 5126)
    attributes["KHR_gaussian_splatting:ROTATION"] = addAccessor(
        [0, 0, 0, 127],
        type: "VEC4",
        componentType: 5120,
        normalized: true,
    )
    attributes["KHR_gaussian_splatting:OPACITY"] = addAccessor(
        [128],
        type: "SCALAR",
        componentType: 5121,
        normalized: true,
    )
    attributes["KHR_gaussian_splatting:SH_DEGREE_0_COEF_0"] = addAccessor(
        floatBytes([0, 0, 0]),
        type: "VEC3",
        componentType: 5126,
    )
    if sphericalHarmonicsDegree >= 1 {
        for coefficient in 0..<3 {
            attributes["KHR_gaussian_splatting:SH_DEGREE_1_COEF_\(coefficient)"] = addAccessor(
                floatBytes([
                    CGFloat(coefficient + 1) / 128, CGFloat(coefficient + 2) / 128, CGFloat(coefficient + 3) / 128,
                ]),
                type: "VEC3",
                componentType: 5126,
            )
        }
    }
    return [
        "asset": ["version": "2.0"],
        "scene": 0,
        "scenes": [["nodes": [0]]],
        "nodes": [["mesh": 0]],
        "meshes": [
            [
                "primitives": [
                    [
                        "mode": 0,
                        "attributes": attributes,
                        "extensions": [
                            "KHR_gaussian_splatting": ["kernel": "ellipse", "colorSpace": "srgb_rec709_display"]
                        ],
                    ]
                ]
            ]
        ],
        "accessors": accessors,
        "bufferViews": bufferViews,
        "buffers": [
            ["byteLength": data.count, "uri": "data:application/octet-stream;base64," + data.base64EncodedString()]
        ],
        "extensionsUsed": ["KHR_gaussian_splatting"],
    ]
}
