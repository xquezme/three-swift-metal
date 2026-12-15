import CoreGraphics
import Foundation
import Testing
import ThreeAnimation
import ThreeCore
import ThreeGeometries
import ThreeLoaders
import ThreeMaterials
import ThreeMath
import ThreeObjects

private let fbxASCIIFixture = """
    ; FBX 7.4.0 project file
    FBXHeaderExtension:  {
      FBXHeaderVersion: 1003
      FBXVersion: 7400
    }
    GlobalSettings:  {
      Version: 1000
      Properties70:  {
        P: "UpAxis", "int", "Integer", "",1
        P: "UnitScaleFactor", "double", "Number", "",1
        P: "AmbientColor", "Color", "", "A",0,0,0
      }
    }
    Objects:  {
      Geometry: 100, "Geometry::Quad", "Mesh" {
        Vertices: *12 {
          a: -1,-1,0,1,-1,0,1,1,0,-1,1,0
        }
        PolygonVertexIndex: *4 {
          a: 0,1,2,-4
        }
        LayerElementNormal: 0 {
          Version: 101
          Name: ""
          MappingInformationType: "ByPolygonVertex"
          ReferenceInformationType: "Direct"
          Normals: *12 {
            a: 0,0,1,0,0,1,0,0,1,0,0,1
          }
        }
        LayerElementUV: 0 {
          Version: 101
          Name: "UVMap"
          MappingInformationType: "ByPolygonVertex"
          ReferenceInformationType: "IndexToDirect"
          UV: *8 {
            a: 0,0,1,0,1,1,0,1
          }
          UVIndex: *4 {
            a: 0,1,2,3
          }
        }
        LayerElementMaterial: 0 {
          Version: 101
          Name: ""
          MappingInformationType: "ByPolygon"
          ReferenceInformationType: "IndexToDirect"
          Materials: *1 {
            a: 0
          }
        }
      }
      Model: 200, "Model::Cube", "Mesh" {
        Version: 232
        Properties70:  {
          P: "Lcl Translation", "Lcl Translation", "", "A",0,1,0
          P: "Lcl Rotation", "Lcl Rotation", "", "A",0,0,90
          P: "Lcl Scaling", "Lcl Scaling", "", "A",1,1,1
          P: "GeometricTranslation", "Vector3D", "Vector", "",0.5,0,0
        }
        Shading: T
        Culling: "CullingOff"
      }
      Model: 201, "Model::Parent", "Null" {
        Version: 232
        Properties70:  {
          P: "Lcl Translation", "Lcl Translation", "", "A",2,0,0
        }
      }
      Material: 300, "Material::Red", "" {
        Version: 102
        ShadingModel: "phong"
        Properties70:  {
          P: "DiffuseColor", "Color", "", "A",1,0,0
          P: "EmissiveColor", "Color", "", "A",0,0,0
          P: "SpecularColor", "Color", "", "A",0.5,0.5,0.5
          P: "TransparencyFactor", "Number", "", "A",0.25
          P: "Shininess", "Number", "", "A",50
        }
      }
      Texture: 400, "Texture::Checker", "" {
        Version: 101
        FileName: "checker.png"
        RelativeFilename: "textures/checker.png"
      }
      AnimationCurve: 500, "AnimCurve::", "" {
        Default: 0
        KeyVer: 4008
        KeyTime: *2 {
          a: 0,46186158000
        }
        KeyValueFloat: *2 {
          a: 0,10
        }
      }
      AnimationCurve: 501, "AnimCurve::", "" {
        Default: 0
        KeyVer: 4008
        KeyTime: *2 {
          a: 0,46186158000
        }
        KeyValueFloat: *2 {
          a: 1,3
        }
      }
      AnimationCurveNode: 600, "AnimCurveNode::T", "" {
        Properties70:  {
          P: "d|X", "Number", "", "A",1
          P: "d|Y", "Number", "", "A",1
          P: "d|Z", "Number", "", "A",1
        }
      }
      AnimationLayer: 700, "AnimLayer::BaseLayer", "" {
      }
      AnimationStack: 800, "AnimStack::Take 001", "" {
        Properties70:  {
          P: "LocalStart", "KTime", "Time", "",0
          P: "LocalStop", "KTime", "Time", "",46186158000
        }
      }
    }
    Connections:  {
      C: "OO",100,200
      C: "OO",300,200
      C: "OP",400,300, "DiffuseColor"
      C: "OO",200,201
      C: "OP",500,600, "d|X"
      C: "OP",501,600, "d|Y"
      C: "OP",600,200, "Lcl Translation"
      C: "OO",600,700
      C: "OO",700,800
    }
    Takes:  {
      Current: "Take 001"
    }
    """

private func fbxPropString(_ value: String) -> Data {
    let bytes = Array(value.utf8)
    var data = Data([0x53])
    appendLE32(&data, UInt32(bytes.count))
    data.append(contentsOf: bytes)
    return data
}

private func fbxPropInt32(_ value: Int32) -> Data {
    var data = Data([0x49])
    appendLE32(&data, UInt32(bitPattern: value))
    return data
}

private func fbxPropDouble(_ value: Double) -> Data {
    var data = Data([0x44])
    appendLE64(&data, value.bitPattern)
    return data
}

private func fbxPropDoubleArray(_ values: [Double]) -> Data {
    var data = Data([0x64])
    appendLE32(&data, UInt32(values.count))
    appendLE32(&data, 0)
    appendLE32(&data, UInt32(values.count * 8))
    for value in values {
        appendLE64(&data, value.bitPattern)
    }
    return data
}

private func fbxPropInt32Array(_ values: [Int32]) -> Data {
    var data = Data([0x69])
    appendLE32(&data, UInt32(values.count))
    appendLE32(&data, 0)
    appendLE32(&data, UInt32(values.count * 4))
    for value in values {
        appendLE32(&data, UInt32(bitPattern: value))
    }
    return data
}

private final class FBXFixtureNode {
    let name: String
    let properties: [Data]
    let children: [FBXFixtureNode]

    init(_ name: String, _ properties: [Data] = [], _ children: [FBXFixtureNode] = []) {
        self.name = name
        self.properties = properties
        self.children = children
    }
}

private func fbxNodeHeaderSize(_ version: UInt32) -> Int {
    version >= 7500 ? 25 : 13
}

private func fbxFixtureNodeLength(_ node: FBXFixtureNode, version: UInt32) -> Int {
    let nameLength = node.name.utf8.count
    let propertyLength = node.properties.reduce(0) { $0 + $1.count }
    let childrenLength = node.children.reduce(0) { $0 + fbxFixtureNodeLength($1, version: version) }
    return fbxNodeHeaderSize(version) + nameLength + propertyLength + childrenLength
}

private func fbxAppendNode(_ node: FBXFixtureNode, version: UInt32, to data: inout Data) {
    let start = data.count
    let totalLength = fbxFixtureNodeLength(node, version: version)
    let wide = version >= 7500
    let propertyLength = node.properties.reduce(0) { $0 + $1.count }
    let nameBytes = Array(node.name.utf8)
    if wide {
        appendLE64(&data, UInt64(start + totalLength))
        appendLE64(&data, UInt64(node.properties.count))
        appendLE64(&data, UInt64(propertyLength))
    } else {
        appendLE32(&data, UInt32(start + totalLength))
        appendLE32(&data, UInt32(node.properties.count))
        appendLE32(&data, UInt32(propertyLength))
    }
    data.append(UInt8(nameBytes.count))
    data.append(contentsOf: nameBytes)
    for property in node.properties {
        data.append(property)
    }
    for child in node.children {
        fbxAppendNode(child, version: version, to: &data)
    }
}

private func fbxP(_ name: String, _ type: String, _ values: [Double]) -> FBXFixtureNode {
    var props: [Data] = [
        fbxPropString(name),
        fbxPropString(type),
        fbxPropString(""),
        fbxPropString("A"),
    ]
    for value in values {
        props.append(fbxPropDouble(value))
    }
    return FBXFixtureNode("P", props, [])
}

private func makeFBXBinaryFixture(version: UInt32 = 7400) -> Data {
    let geometry = FBXFixtureNode(
        "Geometry",
        [
            fbxPropInt32(100),
            fbxPropString("Geometry::Quad"),
            fbxPropString("Mesh"),
        ],
        [
            FBXFixtureNode(
                "Vertices",
                [
                    fbxPropDoubleArray([-1, -1, 0, 1, -1, 0, 1, 1, 0, -1, 1, 0])
                ],
            ),
            FBXFixtureNode(
                "PolygonVertexIndex",
                [
                    fbxPropInt32Array([0, 1, 2, -4])
                ],
            ),
            FBXFixtureNode(
                "LayerElementNormal",
                [fbxPropInt32(0)],
                [
                    FBXFixtureNode("MappingInformationType", [fbxPropString("ByPolygonVertex")]),
                    FBXFixtureNode("ReferenceInformationType", [fbxPropString("Direct")]),
                    FBXFixtureNode(
                        "Normals",
                        [
                            fbxPropDoubleArray([0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1])
                        ],
                    ),
                ],
            ),
            FBXFixtureNode(
                "LayerElementUV",
                [fbxPropInt32(0)],
                [
                    FBXFixtureNode("MappingInformationType", [fbxPropString("ByPolygonVertex")]),
                    FBXFixtureNode("ReferenceInformationType", [fbxPropString("IndexToDirect")]),
                    FBXFixtureNode("UV", [fbxPropDoubleArray([0, 0, 1, 0, 1, 1, 0, 1])]),
                    FBXFixtureNode("UVIndex", [fbxPropInt32Array([0, 1, 2, 3])]),
                ],
            ),
            FBXFixtureNode(
                "LayerElementMaterial",
                [fbxPropInt32(0)],
                [
                    FBXFixtureNode("MappingInformationType", [fbxPropString("ByPolygon")]),
                    FBXFixtureNode("ReferenceInformationType", [fbxPropString("Direct")]),
                    FBXFixtureNode("Materials", [fbxPropInt32Array([0])]),
                ],
            ),
        ],
    )

    let cube = FBXFixtureNode(
        "Model",
        [
            fbxPropInt32(200),
            fbxPropString("Model::Cube"),
            fbxPropString("Mesh"),
        ],
        [
            FBXFixtureNode("Version", [fbxPropInt32(232)]),
            FBXFixtureNode(
                "Properties70",
                [],
                [
                    fbxP("Lcl Translation", "Lcl Translation", [0, 1, 0]),
                    fbxP("Lcl Rotation", "Lcl Rotation", [0, 0, 90]),
                    fbxP("Lcl Scaling", "Lcl Scaling", [1, 1, 1]),
                ],
            ),
        ],
    )

    let parent = FBXFixtureNode(
        "Model",
        [
            fbxPropInt32(201),
            fbxPropString("Model::Parent"),
            fbxPropString("Null"),
        ],
        [
            FBXFixtureNode(
                "Properties70",
                [],
                [
                    fbxP("Lcl Translation", "Lcl Translation", [2, 0, 0])
                ],
            )
        ],
    )

    let material = FBXFixtureNode(
        "Material",
        [
            fbxPropInt32(300),
            fbxPropString("Material::Red"),
            fbxPropString(""),
        ],
        [
            FBXFixtureNode("ShadingModel", [fbxPropString("phong")]),
            FBXFixtureNode(
                "Properties70",
                [],
                [
                    fbxP("DiffuseColor", "Color", [1, 0, 0]),
                    fbxP("TransparencyFactor", "Number", [0.25]),
                    fbxP("Shininess", "Number", [50]),
                ],
            ),
        ],
    )

    let texture = FBXFixtureNode(
        "Texture",
        [
            fbxPropInt32(400),
            fbxPropString("Texture::Checker"),
            fbxPropString(""),
        ],
        [
            FBXFixtureNode("FileName", [fbxPropString("binary-checker.png")])
        ],
    )

    let objects = FBXFixtureNode("Objects", [], [geometry, cube, parent, material, texture])
    let globalSettings = FBXFixtureNode(
        "GlobalSettings",
        [],
        [
            FBXFixtureNode(
                "Properties70",
                [],
                [
                    fbxP("UpAxis", "int", [1]),
                    fbxP("UnitScaleFactor", "double", [1]),
                ],
            )
        ],
    )
    let connections = FBXFixtureNode(
        "Connections",
        [],
        [
            FBXFixtureNode("C", [fbxPropString("OO"), fbxPropInt32(100), fbxPropInt32(200)]),
            FBXFixtureNode("C", [fbxPropString("OO"), fbxPropInt32(300), fbxPropInt32(200)]),
            FBXFixtureNode(
                "C",
                [
                    fbxPropString("OP"),
                    fbxPropInt32(400),
                    fbxPropInt32(300),
                    fbxPropString("DiffuseColor"),
                ],
            ),
            FBXFixtureNode("C", [fbxPropString("OO"), fbxPropInt32(200), fbxPropInt32(201)]),
        ],
    )
    let header = FBXFixtureNode(
        "FBXHeaderExtension",
        [],
        [
            FBXFixtureNode("FBXVersion", [fbxPropInt32(Int32(version))])
        ],
    )

    var data = Data(Array("Kaydara FBX Binary  \0".utf8))
    data.append(contentsOf: [0x1A, 0x00])
    appendLE32(&data, version)
    for node in [header, globalSettings, objects, connections] {
        fbxAppendNode(node, version: version, to: &data)
    }
    data.append(Data(repeating: 0, count: fbxNodeHeaderSize(version)))
    return data
}

@MainActor
@Suite("FBXLoader")
struct FBXLoaderTests {
    @Test("Instancing and defaults")
    func instancing() {
        let loader = FBXLoader()
        #expect(loader.trimAnimationClips == false)
        let base: Loader = loader
        #expect(base === loader)
        loader.trimAnimationClips = true
        #expect(loader.trimAnimationClips)
    }

    @Test("parse ASCII geometry, hierarchy, materials, and animation")
    func parseASCII() throws {
        let group = try FBXLoader().parse(fbxASCIIFixture)
        #expect(group.name == "Parent")
        #expect(abs(group.position.x - 2) < 0.0001)
        #expect(abs(group.position.y) < 0.0001)
        #expect(group.children.count == 1)

        let mesh = try #require(group.children.first as? Mesh)
        #expect(mesh.name == "Cube")
        #expect(abs(mesh.position.x) < 0.0001)
        #expect(abs(mesh.position.y - 1) < 0.0001)
        #expect(abs(mesh.position.z) < 0.0001)
        #expect(abs(mesh.quaternion.z - 0.7071068) < 0.001)
        #expect(abs(mesh.scale.x - 1) < 0.0001)
        #expect(mesh.userData["fbxID"] as? Int == 200)
        #expect(mesh.userData["fbxType"] as? String == "Mesh")

        let positions = try #require(mesh.geometry.getAttribute("position") as? BufferAttribute)
        #expect(positions.count == 6)
        let pos = positions.array.toArray()
        #expect(abs(pos[0] - (-0.5)) < 0.0001)
        #expect(abs(pos[1] - (-1)) < 0.0001)
        #expect(abs(pos[3] - 1.5) < 0.0001)
        #expect(abs(pos[6] - 1.5) < 0.0001)
        #expect(abs(pos[8] - 0) < 0.0001)
        let normals = try #require(mesh.geometry.getAttribute("normal") as? BufferAttribute)
        #expect(normals.array.toArray() == [0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1])
        let uvs = try #require(mesh.geometry.getAttribute("uv") as? BufferAttribute)
        #expect(uvs.array.toArray() == [0, 0, 1, 0, 1, 1, 0, 0, 1, 1, 0, 1])
        #expect(mesh.geometry.groups.count == 1)
        #expect(mesh.geometry.groups[0].start == 0)
        #expect(mesh.geometry.groups[0].count == 6)
        #expect(mesh.geometry.groups[0].materialIndex == 0)

        let material = try #require(mesh.material as? MeshStandardMaterial)
        #expect(material.name == "Red")
        var expected = Color()
        expected.setRGB(1, 0, 0, SRGBColorSpace)
        #expect(abs(material.color.r - expected.r) < 0.0001)
        #expect(abs(material.color.g - expected.g) < 0.0001)
        #expect(abs(material.opacity - 0.75) < 0.0001)
        #expect(material.transparent)
        #expect(abs(material.roughness - 0.5) < 0.0001)
        #expect(material.userData["fbxShadingModel"] as? String == "phong")
        #expect((material.userData["fbxSpecularColor"] as? [CGFloat]) == [0.5, 0.5, 0.5])
        let maps = try #require(material.userData["fbxTextures"] as? [String: String])
        #expect(maps["DiffuseColor"] == "textures/checker.png")
        #expect(group.userData["unitScaleFactor"] as? Double == 1)

        let clip = try #require(group.animations.first as? AnimationClip)
        #expect(clip.name == "Take 001")
        #expect(clip.tracks.count == 1)
        let track = try #require(clip.tracks.first as? VectorKeyframeTrack)
        #expect(track.name == "Cube.position")
        #expect(track.times.count == 2)
        #expect(abs(track.times[0]) < 0.0001)
        #expect(abs(track.times[1] - 1) < 0.0001)
        let values = track.values
        #expect(values.count == 6)
        #expect(abs(values[0]) < 0.0001)
        #expect(abs(values[1] - 1) < 0.0001)
        #expect(abs(values[2]) < 0.0001)
        #expect(abs(values[3] - 10) < 0.0001)
        #expect(abs(values[4] - 3) < 0.0001)
        #expect(abs(values[5]) < 0.0001)
    }

    @Test("parse binary FBX version 7400")
    func parseBinary7400() throws {
        try assertBinaryFixture(version: 7400)
    }

    @Test("parse binary FBX version 7500")
    func parseBinary7500() throws {
        try assertBinaryFixture(version: 7500)
    }

    private func assertBinaryFixture(version: UInt32) throws {
        let data = makeFBXBinaryFixture(version: version)
        let group = try FBXLoader().parse(data)
        #expect(group.name == "Parent")
        #expect(abs(group.position.x - 2) < 0.0001)
        let mesh = try #require(group.children.first as? Mesh)
        #expect(mesh.name == "Cube")
        #expect(abs(mesh.position.y - 1) < 0.0001)
        #expect(abs(mesh.quaternion.z - 0.7071068) < 0.001)
        let positions = try #require(mesh.geometry.getAttribute("position") as? BufferAttribute)
        #expect(positions.count == 6)
        #expect(positions.array.toArray() == [-1, -1, 0, 1, -1, 0, 1, 1, 0, -1, -1, 0, 1, 1, 0, -1, 1, 0])
        let normals = try #require(mesh.geometry.getAttribute("normal") as? BufferAttribute)
        #expect(normals.array.toArray() == [0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1])
        let uvs = try #require(mesh.geometry.getAttribute("uv") as? BufferAttribute)
        #expect(uvs.array.toArray() == [0, 0, 1, 0, 1, 1, 0, 0, 1, 1, 0, 1])
        let material = try #require(mesh.material as? MeshStandardMaterial)
        #expect(material.name == "Red")
        #expect(abs(material.color.r - 1) < 0.0001)
        #expect(abs(material.opacity - 0.75) < 0.0001)
        let maps = try #require(material.userData["fbxTextures"] as? [String: String])
        #expect(maps["DiffuseColor"] == "binary-checker.png")
    }

    @Test("invalid and truncated inputs report errors")
    func invalidData() throws {
        #expect(throws: LoaderError.self) {
            _ = try FBXLoader().parse(Data("not fbx".utf8))
        }
        #expect(throws: LoaderError.self) {
            _ = try FBXLoader().parse(Data("Objects: {\n}".utf8))
        }
        #expect(throws: LoaderError.self) {
            _ = try FBXLoader().parse(
                """
                FBXHeaderExtension: {
                  FBXVersion: 6100
                }
                """
            )
        }
        #expect(throws: LoaderError.self) {
            _ = try FBXLoader().parse(
                """
                FBXHeaderExtension: {
                  FBXVersion: 7400
                """
            )
        }
        var oldBinary = Data(Array("Kaydara FBX Binary  \0".utf8))
        oldBinary.append(contentsOf: [0x1A, 0x00])
        appendLE32(&oldBinary, 6000)
        #expect(throws: LoaderError.self) {
            _ = try FBXLoader().parse(oldBinary)
        }
        let valid = makeFBXBinaryFixture()
        #expect(throws: LoaderError.self) {
            _ = try FBXLoader().parse(valid.prefix(valid.count / 2))
        }
        var badMagic = valid
        badMagic[0] = 0x00
        #expect(throws: LoaderError.self) {
            _ = try FBXLoader().parse(badMagic)
        }
    }

    @Test("load asynchronously")
    func loadAsync() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "model.fbx", data: Data(fbxASCIIFixture.utf8), in: directory)
        let group = try await FBXLoader().loadAsync(url.path)
        #expect(group.name == "Parent")
        #expect(group.children.first is Mesh)
        let untyped = try await FBXLoader().loadAsync(url.path, nil) as? Group
        #expect(untyped?.name == "Parent")
        let callback = try await awaitLoaderCallback {
            (onLoad: @escaping (Group) -> Void, onError: @escaping (Error) -> Void) in
            FBXLoader().load(url.path, onLoad, nil, onError)
        }
        #expect(callback.name == "Parent")

        let binaryURL = try writeTemporaryFile(name: "binary.fbx", data: makeFBXBinaryFixture(), in: directory)
        let binaryGroup = try await FBXLoader().loadAsync(binaryURL.path)
        #expect(binaryGroup.getObjectByName("Cube") is Mesh)
    }

    @Test("parse through untyped entry point")
    func untypedParse() {
        let base: Loader = FBXLoader()
        #expect(base.parse(Data(fbxASCIIFixture.utf8)) is Group)
        #expect(base.parse(fbxASCIIFixture) is Group)
        #expect(base.parse(42) == nil)
    }

    @Test("load malformed file reports error")
    func loadMalformed() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "broken.fbx", data: Data("broken".utf8), in: directory)
        await #expect(throws: LoaderError.self) {
            _ = try await FBXLoader().loadAsync(url.path)
        }
    }
}
