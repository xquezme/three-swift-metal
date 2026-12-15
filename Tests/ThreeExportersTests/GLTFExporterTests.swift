import CoreGraphics
import Foundation
import ImageIO
import Testing
import ThreeAnimation
import ThreeCore
import ThreeExporters
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

@MainActor
@Suite("GLTFExporter")
struct GLTFExporterTests {
    private func triangleGeometry() -> BufferGeometry {
        let geometry = BufferGeometry()
        geometry.setAttribute(
            "position",
            Float32BufferAttribute([0, 0, 0, 1, 0, 0, 0, 1, 0], 3),
        )
        geometry.setAttribute(
            "normal",
            Float32BufferAttribute([0, 0, 1, 0, 0, 1, 0, 0, 1], 3),
        )
        geometry.setAttribute(
            "uv",
            Float32BufferAttribute([0, 0, 1, 0, 0, 1], 2),
        )
        geometry.setIndex([0, 1, 2])
        return geometry
    }

    private func jsonDictionary(_ result: Any) throws -> [String: Any] {
        try #require(result as? [String: Any])
    }

    private func array(_ json: [String: Any], _ key: String) throws -> [[String: Any]] {
        try #require(json[key] as? [[String: Any]])
    }

    private func number(_ value: Any?) -> Double {
        if let number = value as? NSNumber { return number.doubleValue }
        if let value = value as? Double { return value }
        if let value = value as? CGFloat { return Double(value) }
        if let value = value as? Int { return Double(value) }
        return .nan
    }

    private func numbers(_ value: Any?) -> [Double] {
        if let array = value as? [Any] {
            return array.map { number($0) }
        }
        return []
    }

    private func decodeDataURI(_ uri: String, prefix: String) throws -> Data {
        try #require(uri.hasPrefix(prefix))
        let base64 = String(uri.dropFirst(prefix.count))
        return try #require(Data(base64Encoded: base64))
    }

    private func readFloat32Accessor(
        _ json: [String: Any],
        _ buffer: Data,
        accessorIndex: Int,
    ) throws -> [CGFloat] {
        let accessors = try array(json, "accessors")
        let bufferViews = try array(json, "bufferViews")
        let accessor = accessors[accessorIndex]
        let count = try #require(accessor["count"] as? Int)
        let itemSize: Int
        switch accessor["type"] as? String {
        case "SCALAR": itemSize = 1
        case "VEC2": itemSize = 2
        case "VEC3": itemSize = 3
        case "VEC4": itemSize = 4
        default: itemSize = 1
        }
        let viewIndex = try #require(accessor["bufferView"] as? Int)
        let view = bufferViews[viewIndex]
        let byteOffset = (view["byteOffset"] as? Int) ?? 0
        let byteStride = (view["byteStride"] as? Int) ?? (itemSize * 4)
        var values: [CGFloat] = []
        for index in 0..<count {
            for component in 0..<itemSize {
                let offset = byteOffset + index * byteStride + component * 4
                var bits: UInt32 = 0
                for byte in 0..<4 {
                    bits |= UInt32(buffer[offset + byte]) << UInt32(byte * 8)
                }
                values.append(CGFloat(floatBits: bits))
            }
        }
        return values
    }

    @Test("glTF JSON scene, mesh, accessors, buffer, and material")
    func gltfJSONCore() async throws {
        let geometry = triangleGeometry()
        let material = MeshStandardMaterial(
            parameters: .init(
                name: "metal",
                color: Color(0.25, 0.5, 0.75),
                roughness: 0.4,
                metalness: 0.2,
                emissive: Color(0.1, 0, 0),
            )
        )
        let mesh = Mesh(geometry, material)
        mesh.name = "triangle"
        mesh.position.set(1, 2, 3)

        let group = Group()
        group.name = "root"
        group.add(mesh)
        let scene = Scene()
        scene.name = "TestScene"
        scene.add(group)
        group.updateMatrixWorld(true)
        mesh.updateMatrixWorld(true)

        let result = try await GLTFExporter().parseAsync(scene)
        let json = try jsonDictionary(result)

        let asset = try #require(json["asset"] as? [String: Any])
        #expect(asset["version"] as? String == "2.0")
        #expect((asset["generator"] as? String)?.contains("GLTFExporter") == true)

        let scenes = try array(json, "scenes")
        #expect(scenes.count == 1)
        #expect(scenes[0]["name"] as? String == "TestScene")
        #expect(scenes[0]["nodes"] as? [Int] == [0])
        #expect(json["scene"] as? Int == 0)

        let nodes = try array(json, "nodes")
        #expect(nodes.count == 2)
        #expect(nodes[0]["name"] as? String == "root")
        #expect(nodes[0]["children"] as? [Int] == [1])
        #expect(nodes[1]["name"] as? String == "triangle")
        #expect(nodes[1]["mesh"] as? Int == 0)
        let matrix = numbers(nodes[1]["matrix"])
        #expect(matrix.count == 16)
        #expect(abs(matrix[12] - 1) < 0.0001)
        #expect(abs(matrix[13] - 2) < 0.0001)
        #expect(abs(matrix[14] - 3) < 0.0001)

        let meshes = try array(json, "meshes")
        #expect(meshes.count == 1)
        let primitives = try #require(meshes[0]["primitives"] as? [[String: Any]])
        #expect(primitives.count == 1)
        #expect(primitives[0]["mode"] as? Int == 4)
        #expect(primitives[0]["material"] as? Int == 0)
        let attributes = try #require(primitives[0]["attributes"] as? [String: Int])
        #expect(Set(attributes.keys) == ["POSITION", "NORMAL", "TEXCOORD_0"])
        #expect(attributes["POSITION"] == 0)
        #expect(primitives[0]["indices"] as? Int == 3)

        let accessors = try array(json, "accessors")
        #expect(accessors.count == 4)
        #expect(accessors[0]["type"] as? String == "VEC3")
        #expect(accessors[0]["componentType"] as? Int == 5126)
        #expect(accessors[0]["count"] as? Int == 3)
        #expect(numbers(accessors[0]["min"]) == [0, 0, 0])
        #expect(numbers(accessors[0]["max"]) == [1, 1, 0])
        #expect(accessors[2]["type"] as? String == "VEC2")
        #expect(accessors[3]["type"] as? String == "SCALAR")
        #expect(accessors[3]["componentType"] as? Int == 5123)
        #expect(accessors[3]["count"] as? Int == 3)

        let bufferViews = try array(json, "bufferViews")
        #expect(bufferViews.count == 4)
        for view in bufferViews {
            let offset = try #require(view["byteOffset"] as? Int)
            let length = try #require(view["byteLength"] as? Int)
            #expect(offset % 4 == 0)
            #expect(length % 4 == 0)
            #expect(view["buffer"] as? Int == 0)
        }
        #expect(bufferViews[0]["target"] as? Int == 34962)
        #expect(bufferViews[0]["byteStride"] as? Int == 12)
        #expect(bufferViews[3]["target"] as? Int == 34963)

        let buffers = try array(json, "buffers")
        #expect(buffers.count == 1)
        let data = try decodeDataURI(
            try #require(buffers[0]["uri"] as? String),
            prefix: "data:application/octet-stream;base64,",
        )
        #expect(buffers[0]["byteLength"] as? Int == data.count)
        let positions = try readFloat32Accessor(json, data, accessorIndex: 0)
        #expect(positions == [0, 0, 0, 1, 0, 0, 0, 1, 0])

        let materials = try array(json, "materials")
        #expect(materials.count == 1)
        #expect(materials[0]["name"] as? String == "metal")
        let pbr = try #require(materials[0]["pbrMetallicRoughness"] as? [String: Any])
        let baseColor = numbers(pbr["baseColorFactor"])
        #expect(abs(baseColor[0] - 0.25) < 0.0001)
        #expect(abs(baseColor[1] - 0.5) < 0.0001)
        #expect(abs(baseColor[2] - 0.75) < 0.0001)
        #expect(abs(baseColor[3] - 1) < 0.0001)
        #expect(abs(number(pbr["roughnessFactor"]) - 0.4) < 0.0001)
        #expect(abs(number(pbr["metallicFactor"]) - 0.2) < 0.0001)
        let emissive = numbers(materials[0]["emissiveFactor"])
        #expect(abs(emissive[0] - 0.1) < 0.0001)
        #expect(emissive[1] == 0)
        #expect(json["extensionsUsed"] == nil)
    }

    @Test("trs, onlyVisible, and camera and light nodes")
    func trsVisibilityCamerasLights() async throws {
        let geometry = triangleGeometry()
        let mesh = Mesh(geometry, MeshBasicMaterial())
        mesh.name = "visible"
        mesh.position.set(1, 2, 3)
        mesh.scale.set(2, 2, 2)

        let hidden = Mesh(geometry, MeshBasicMaterial())
        hidden.name = "hidden"
        hidden.visible = false

        let camera = PerspectiveCamera(60, 1.5, 0.1, 100)
        camera.name = "Main"
        let ortho = OrthographicCamera(-2, 2, 3, -3, 0.5, 50)

        let directional = DirectionalLight(0xff0000, 2)
        directional.name = "sun"
        let point = PointLight(0x00ff00, 3, 10)
        let spot = SpotLight(0x0000ff, 4, 20, 0.5, 0.25)
        let ambient = AmbientLight(0x999999)

        let scene = Scene()
        scene.add(mesh, hidden, camera, ortho, directional, point, spot, ambient)

        let options = GLTFExporter.Options(trs: true)
        let result = try await GLTFExporter().parseAsync(scene, options)
        let json = try jsonDictionary(result)

        let nodes = try array(json, "nodes")
        #expect(nodes.count == 7)
        let visibleNode = try #require(nodes.first { $0["name"] as? String == "visible" })
        #expect(visibleNode["matrix"] == nil)
        #expect(numbers(visibleNode["translation"]) == [1, 2, 3])
        #expect(numbers(visibleNode["scale"]) == [2, 2, 2])
        #expect(!nodes.contains { $0["name"] as? String == "hidden" })

        let cameras = try array(json, "cameras")
        #expect(cameras.count == 2)
        let perspective = try #require(cameras.first { $0["type"] as? String == "perspective" })
        #expect(perspective["name"] as? String == "PerspectiveCamera")
        let perspectiveDef = try #require(perspective["perspective"] as? [String: Any])
        #expect(abs(number(perspectiveDef["aspectRatio"]) - 1.5) < 0.0001)
        #expect(abs(number(perspectiveDef["yfov"]) - Double(CGFloat.pi / 3)) < 0.0001)
        #expect(abs(number(perspectiveDef["zfar"]) - 100) < 0.0001)
        #expect(abs(number(perspectiveDef["znear"]) - 0.1) < 0.0001)
        let orthographic = try #require(cameras.first { $0["type"] as? String == "orthographic" })
        let orthographicDef = try #require(orthographic["orthographic"] as? [String: Any])
        #expect(abs(number(orthographicDef["xmag"]) - 2) < 0.0001)
        #expect(abs(number(orthographicDef["ymag"]) - 3) < 0.0001)

        let extensions = try #require(json["extensions"] as? [String: Any])
        let lightExtension = try #require(extensions["KHR_lights_punctual"] as? [String: Any])
        let lights = try #require(lightExtension["lights"] as? [[String: Any]])
        #expect(lights.count == 3)
        #expect(lights[0]["type"] as? String == "directional")
        #expect(lights[0]["name"] as? String == "sun")
        #expect(numbers(lights[0]["color"]) == [1, 0, 0])
        #expect(lights[1]["type"] as? String == "point")
        #expect(abs(number(lights[1]["range"]) - 10) < 0.0001)
        #expect(lights[2]["type"] as? String == "spot")
        let spotDef = try #require(lights[2]["spot"] as? [String: Any])
        #expect(abs(number(spotDef["outerConeAngle"]) - 0.5) < 0.0001)
        #expect(abs(number(spotDef["innerConeAngle"]) - 0.375) < 0.0001)
        #expect((json["extensionsUsed"] as? [String])?.contains("KHR_lights_punctual") == true)

        let allNodes = try array(json, "nodes")
        let directionalNode = try #require(allNodes.first { ($0["name"] as? String) == "sun" })
        let nodeExtension = try #require(
            (directionalNode["extensions"] as? [String: Any])?["KHR_lights_punctual"] as? [String: Any]
        )
        #expect(nodeExtension["light"] as? Int == 0)
        let ambientNode = allNodes[6]
        #expect(ambientNode["extensions"] == nil)
        #expect(ambientNode["name"] == nil)

        var includeHidden = options
        includeHidden.onlyVisible = false
        let withHidden = try jsonDictionary(try await GLTFExporter().parseAsync(scene, includeHidden))
        #expect(try array(withHidden, "nodes").contains { $0["name"] as? String == "hidden" })
    }

    @Test("GLB header, chunks, and buffers")
    func glbOutput() async throws {
        let geometry = triangleGeometry()
        let material = MeshBasicMaterial(parameters: .init(opacity: 0.5, transparent: true, color: Color(1, 0, 0)))
        let mesh = Mesh(geometry, material)
        mesh.name = "triangle"
        mesh.updateMatrixWorld()
        let scene = Scene()
        scene.add(mesh)

        let result = try await GLTFExporter().parseAsync(scene, GLTFExporter.Options(binary: true))
        let data = try #require(result as? Data)
        #expect(data.count > 12)
        #expect(data.prefix(4) == Data("glTF".utf8))
        #expect(readLE32(data, 0) == 0x4654_6C67)
        #expect(readLE32(data, 4) == 2)
        #expect(Int(readLE32(data, 8)) == data.count)

        let jsonLength = Int(readLE32(data, 12))
        #expect(readLE32(data, 16) == 0x4E4F_534A)
        #expect(jsonLength % 4 == 0)
        let jsonData = data.subdata(in: 20..<(20 + jsonLength))
        let json = try #require(try JSONSerialization.jsonObject(with: jsonData) as? [String: Any])
        #expect((try array(json, "scenes")).count == 1)

        let binPrefix = 20 + jsonLength
        let binLength = Int(readLE32(data, binPrefix))
        #expect(readLE32(data, binPrefix + 4) == 0x004E_4942)
        #expect(binLength % 4 == 0)
        #expect(12 + 8 + jsonLength + 8 + binLength == data.count)
        let binData = data.subdata(in: (binPrefix + 8)..<(binPrefix + 8 + binLength))
        let buffers = try array(json, "buffers")
        #expect(buffers[0]["byteLength"] as? Int == binLength)
        #expect(buffers[0]["uri"] == nil)
        let positions = try readFloat32Accessor(json, binData, accessorIndex: 0)
        #expect(positions == [0, 0, 0, 1, 0, 0, 0, 1, 0])

        let materials = try array(json, "materials")
        #expect(materials[0]["alphaMode"] as? String == "BLEND")
        let pbr = try #require(materials[0]["pbrMetallicRoughness"] as? [String: Any])
        #expect(number(pbr["metallicFactor"]) == 0)
        #expect(abs(number(pbr["roughnessFactor"]) - 0.9) < 0.0001)
        let baseColor = numbers(pbr["baseColorFactor"])
        #expect(baseColor[0] == 1)
        #expect(abs(baseColor[3] - 0.5) < 0.0001)
        #expect((materials[0]["extensions"] as? [String: Any])?["KHR_materials_unlit"] != nil)
        #expect(json["extensionsUsed"] as? [String] == ["KHR_materials_unlit"])
    }

    @Test("embedded textures, samplers, and texture transforms")
    func textures() async throws {
        let pixels = Data([
            255, 0, 0, 255, 0, 255, 0, 255,
            0, 0, 255, 255, 255, 255, 0, 255,
        ])
        let texture = DataTexture(
            data: pixels,
            width: 2,
            height: 2,
            format: RGBAFormat,
            type: UnsignedByteType,
            colorSpace: SRGBColorSpace,
        )
        texture.name = "checker"
        texture.wrapS = RepeatWrapping
        texture.wrapT = MirroredRepeatWrapping
        texture.magFilter = NearestFilter
        texture.minFilter = LinearFilter
        texture.offset.set(0.5, 0)
        texture.repeat.set(2, 2)
        texture.rotation = 0.5

        let material = MeshStandardMaterial(parameters: .init(map: texture))
        let mesh = Mesh(triangleGeometry(), material)
        let scene = Scene()
        scene.add(mesh)

        let json = try jsonDictionary(
            try await GLTFExporter().parseAsync(scene)
        )
        let images = try array(json, "images")
        #expect(images.count == 1)
        #expect(images[0]["mimeType"] as? String == "image/png")
        let uri = try #require(images[0]["uri"] as? String)
        let png = try decodeDataURI(uri, prefix: "data:image/png;base64,")
        #expect(png.prefix(8) == Data([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]))
        let source = try #require(CGImageSourceCreateWithData(png as CFData, nil))
        let image = try #require(CGImageSourceCreateImageAtIndex(source, 0, nil))
        #expect(image.width == 2)
        #expect(image.height == 2)

        let samplers = try array(json, "samplers")
        #expect(samplers.count == 1)
        #expect(samplers[0]["magFilter"] as? Int == 9728)
        #expect(samplers[0]["minFilter"] as? Int == 9729)
        #expect(samplers[0]["wrapS"] as? Int == 10497)
        #expect(samplers[0]["wrapT"] as? Int == 33648)

        let textures = try array(json, "textures")
        #expect(textures.count == 1)
        #expect(textures[0]["source"] as? Int == 0)
        #expect(textures[0]["sampler"] as? Int == 0)
        #expect(textures[0]["name"] as? String == "checker")

        let materials = try array(json, "materials")
        let pbr = try #require(materials[0]["pbrMetallicRoughness"] as? [String: Any])
        let baseColorTexture = try #require(pbr["baseColorTexture"] as? [String: Any])
        #expect(baseColorTexture["index"] as? Int == 0)
        #expect(baseColorTexture["texCoord"] as? Int == 0)
        let transform = try #require(
            ((baseColorTexture["extensions"] as? [String: Any])?["KHR_texture_transform"] as? [String: Any])
        )
        #expect(numbers(transform["offset"]) == [0.5, 0])
        #expect(numbers(transform["scale"]) == [2, 2])
        #expect(abs(number(transform["rotation"]) - 0.5) < 0.0001)
        #expect((json["extensionsUsed"] as? [String])?.contains("KHR_texture_transform") == true)

        let glb = try #require(
            try await GLTFExporter().parseAsync(
                scene,
                GLTFExporter.Options(binary: true, maxTextureSize: 1),
            ) as? Data
        )
        let glbJSON = try self.glbJSON(glb)
        let glbImages = try array(glbJSON, "images")
        #expect(glbImages[0]["uri"] == nil)
        let imageBufferViewIndex = try #require(glbImages[0]["bufferView"] as? Int)
        let bin = try self.glbBinary(glb)
        let bufferViews = try array(glbJSON, "bufferViews")
        let imageView = bufferViews[imageBufferViewIndex]
        let offset = try #require(imageView["byteOffset"] as? Int)
        let length = try #require(imageView["byteLength"] as? Int)
        let imageData = bin.subdata(in: offset..<(offset + length))
        #expect(imageData.prefix(8) == Data([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]))
        let resizedSource = try #require(CGImageSourceCreateWithData(imageData as CFData, nil))
        let resizedImage = try #require(CGImageSourceCreateImageAtIndex(resizedSource, 0, nil))
        #expect(resizedImage.width == 1)
        #expect(resizedImage.height == 1)
    }

    @Test("animations force TRS and export samplers and channels")
    func animations() async throws {
        let geometry = triangleGeometry()
        let material = MeshBasicMaterial()
        let mesh = Mesh(geometry, material)
        mesh.name = "cube"
        mesh.position.set(1, 2, 3)

        let positionTrack = VectorKeyframeTrack(
            "cube.position",
            [0, 1],
            [0, 0, 0, 1, 2, 3],
        )
        let rotationTrack = QuaternionKeyframeTrack(
            "cube.quaternion",
            [0, 1],
            [0, 0, 0, 1, 0, 0, 0.7071068, 0.7071068],
        )
        let clip = AnimationClip("Move", 1, [positionTrack, rotationTrack])
        let scene = Scene()
        scene.add(mesh)

        let options = GLTFExporter.Options(animations: [clip])
        let result = try await GLTFExporter().parseAsync(scene, options)
        let json = try jsonDictionary(result)

        let nodes = try array(json, "nodes")
        #expect(nodes[0]["matrix"] == nil)
        #expect(numbers(nodes[0]["translation"]) == [1, 2, 3])

        let animations = try array(json, "animations")
        #expect(animations.count == 1)
        #expect(animations[0]["name"] as? String == "Move")
        let channels = try #require(animations[0]["channels"] as? [[String: Any]])
        #expect(channels.count == 2)
        let paths = channels.compactMap { ($0["target"] as? [String: Any])?["path"] as? String }
        #expect(Set(paths) == ["translation", "rotation"])
        for channel in channels {
            let target = try #require(channel["target"] as? [String: Any])
            #expect(target["node"] as? Int == 0)
        }
        let samplers = try #require(animations[0]["samplers"] as? [[String: Any]])
        #expect(samplers.count == 2)
        #expect(samplers[0]["interpolation"] as? String == "LINEAR")
        let accessors = try array(json, "accessors")
        let inputAccessor = try #require(samplers[0]["input"] as? Int)
        let outputAccessor = try #require(samplers[0]["output"] as? Int)
        #expect(accessors[inputAccessor]["count"] as? Int == 2)
        #expect(accessors[inputAccessor]["type"] as? String == "SCALAR")
        #expect(accessors[outputAccessor]["type"] as? String == "VEC3")
        #expect(accessors[outputAccessor]["count"] as? Int == 2)

        let buffers = try array(json, "buffers")
        let buffer = try decodeDataURI(
            try #require(buffers[0]["uri"] as? String),
            prefix: "data:application/octet-stream;base64,",
        )
        let times = try readFloat32Accessor(json, buffer, accessorIndex: inputAccessor)
        #expect(times == [0, 1])
        let values = try readFloat32Accessor(json, buffer, accessorIndex: outputAccessor)
        #expect(values == [0, 0, 0, 1, 2, 3])
    }

    @Test("multiple materials with groups, points, and lines")
    func multipleMaterialsAndModes() async throws {
        let geometry = BufferGeometry()
        geometry.setAttribute(
            "position",
            Float32BufferAttribute([0, 0, 0, 1, 0, 0, 0, 1, 0, 2, 0, 0, 3, 0, 0, 2, 1, 0], 3),
        )
        geometry.setIndex([0, 1, 2, 3, 4, 5])
        geometry.addGroup(0, 3, 0)
        geometry.addGroup(3, 3, 1)
        let red = MeshStandardMaterial(parameters: .init(name: "red", color: Color(1, 0, 0)))
        let blue = MeshStandardMaterial(parameters: .init(name: "blue", color: Color(0, 0, 1)))
        let mesh = Mesh(geometry, [red, blue])
        mesh.name = "two-materials"
        let scene = Scene()
        scene.add(mesh)

        let json = try jsonDictionary(try await GLTFExporter().parseAsync(scene))
        let meshes = try array(json, "meshes")
        #expect(meshes.count == 1)
        let primitives = try #require(meshes[0]["primitives"] as? [[String: Any]])
        #expect(primitives.count == 2)
        #expect(primitives[0]["material"] as? Int == 0)
        #expect(primitives[1]["material"] as? Int == 1)
        let accessors = try array(json, "accessors")
        let firstIndices = try #require(primitives[0]["indices"] as? Int)
        let secondIndices = try #require(primitives[1]["indices"] as? Int)
        #expect(accessors[firstIndices]["count"] as? Int == 3)
        #expect(accessors[secondIndices]["count"] as? Int == 3)
        let materials = try array(json, "materials")
        #expect(materials.count == 2)
        #expect(materials[0]["name"] as? String == "red")
        #expect(materials[1]["name"] as? String == "blue")

        let lineGeometry = BufferGeometry()
        lineGeometry.setAttribute(
            "position",
            Float32BufferAttribute([0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 1, 0], 3),
        )
        lineGeometry.setIndex([0, 1, 1, 2, 2, 3, 3, 0])
        let lineSegments = LineSegments(lineGeometry, LineBasicMaterial())
        let lineLoop = LineLoop(lineGeometry, LineBasicMaterial())
        let line = Line(lineGeometry, LineBasicMaterial())
        let pointsGeometry = BufferGeometry()
        pointsGeometry.setAttribute(
            "position",
            Float32BufferAttribute([0, 0, 0, 1, 2, 3], 3),
        )
        let pointsGeometry2 = pointsGeometry
        let points = Points(pointsGeometry2, PointsMaterial())

        let modesScene = Scene()
        modesScene.add(lineSegments, lineLoop, line, points)
        let modesJSON = try jsonDictionary(try await GLTFExporter().parseAsync(modesScene))
        let modeMeshes = try array(modesJSON, "meshes")
        let modes = modeMeshes.compactMap { (($0["primitives"] as? [[String: Any]])?.first)?["mode"] as? Int }
        #expect(modes == [1, 2, 3, 0])
    }

    @Test("vertex attributes, normalized normals, and custom attributes")
    func attributes() async throws {
        let geometry = BufferGeometry()
        geometry.setAttribute(
            "position",
            Float32BufferAttribute([0, 0, 0, 1, 0, 0, 0, 1, 0], 3),
        )
        geometry.setAttribute(
            "normal",
            Float32BufferAttribute([0, 0, 2, 0, 0, 2, 0, 0, 2], 3),
        )
        geometry.setAttribute(
            "color",
            Float32BufferAttribute([1, 0, 0, 0, 1, 0, 0, 0, 1], 3),
        )
        geometry.setAttribute(
            "uv1",
            Float32BufferAttribute([0, 0, 1, 0, 0, 1], 2),
        )
        geometry.setAttribute(
            "temperature",
            Float32BufferAttribute([10, 20, 30], 1),
        )
        let mesh = Mesh(geometry, MeshBasicMaterial())
        let scene = Scene()
        scene.add(mesh)

        let json = try jsonDictionary(try await GLTFExporter().parseAsync(scene))
        let primitives = try #require((try array(json, "meshes"))[0]["primitives"] as? [[String: Any]])
        let attributes = try #require(primitives[0]["attributes"] as? [String: Int])
        #expect(Set(attributes.keys) == ["POSITION", "NORMAL", "COLOR_0", "TEXCOORD_1", "_TEMPERATURE"])
        #expect(primitives[0]["indices"] == nil)

        let accessors = try array(json, "accessors")
        let normalAccessor = accessors[try #require(attributes["NORMAL"])]
        #expect(numbers(normalAccessor["min"]) == [0, 0, 1])
        #expect(numbers(normalAccessor["max"]) == [0, 0, 1])

        let buffers = try array(json, "buffers")
        let buffer = try decodeDataURI(
            try #require(buffers[0]["uri"] as? String),
            prefix: "data:application/octet-stream;base64,",
        )
        let normals = try readFloat32Accessor(json, buffer, accessorIndex: try #require(attributes["NORMAL"]))
        for component in normals {
            #expect(abs(component - (component == 0 ? 0 : 1)) < 0.0001)
        }
    }

    @Test("user data extras and custom extensions")
    func userDataAndExtensions() async throws {
        let geometry = triangleGeometry()
        geometry.userData = ["part": "body"]
        let material = MeshStandardMaterial()
        material.userData = ["finish": "matte"]
        let mesh = Mesh(geometry, material)
        mesh.name = "mesh"
        mesh.userData = [
            "tag": "value",
            "gltfExtensions": ["EXT_test_extension": ["enabled": true]],
        ]
        let scene = Scene()
        scene.add(mesh)

        let options = GLTFExporter.Options(includeCustomExtensions: true, copyright: "Example")
        let json = try jsonDictionary(try await GLTFExporter().parseAsync(scene, options))
        let asset = try #require(json["asset"] as? [String: Any])
        #expect(asset["copyright"] as? String == "Example")
        let node = try #require((try array(json, "nodes")).first)
        let extras = try #require(node["extras"] as? [String: Any])
        #expect(extras["tag"] as? String == "value")
        #expect(extras["gltfExtensions"] == nil)
        let extensionValue = try #require(
            (node["extensions"] as? [String: Any])?["EXT_test_extension"] as? [String: Any]
        )
        #expect(extensionValue["enabled"] as? Bool == true)
        #expect((json["extensionsUsed"] as? [String])?.contains("EXT_test_extension") == true)
        let primitives = try #require((try array(json, "meshes"))[0]["primitives"] as? [[String: Any]])
        #expect((primitives[0]["extras"] as? [String: Any])?["part"] as? String == "body")
        let materials = try array(json, "materials")
        #expect((materials[0]["extras"] as? [String: Any])?["finish"] as? String == "matte")
    }

    @Test("pivot nodes and unsupported input errors")
    func pivotAndErrors() async throws {
        let mesh = Mesh(triangleGeometry(), MeshBasicMaterial())
        mesh.name = "pivoted"
        mesh.pivot = Vector3(0.5, 0, 0)
        mesh.position.set(1, 2, 3)
        let scene = Scene()
        scene.add(mesh)

        let json = try jsonDictionary(try await GLTFExporter().parseAsync(scene))
        let nodes = try array(json, "nodes")
        #expect(nodes.count == 2)
        #expect(nodes[0]["name"] as? String == "pivoted")
        #expect(numbers(nodes[0]["translation"]) == [1.5, 2, 3])
        #expect(numbers((nodes[0]["extras"] as? [String: Any])?["pivot"]) == [0.5, 0, 0])
        #expect(nodes[0]["children"] as? [Int] == [1])
        #expect(nodes[1]["mesh"] as? Int == 0)

        var callbackError: Error?
        GLTFExporter().parse(
            input: "not an object",
            onDone: { _ in Issue.record("onDone should not run") },
            onError: { callbackError = $0 },
        )
        #expect(callbackError != nil)

        do {
            _ = try await GLTFExporter().parseAsync(42)
            Issue.record("Expected invalid input error")
        } catch {
            #expect(String(describing: error).contains("Invalid input"))
        }

        let unsupportedGeometry = BufferGeometry()
        unsupportedGeometry.setAttribute(
            "position",
            Float32BufferAttribute([0, 0, 0], 3),
        )
        let unsupportedTexture = Texture(.dimensions(ImageDimensions(width: 1, height: 1)))
        let unsupportedMaterial = MeshStandardMaterial(parameters: .init(map: unsupportedTexture))
        let unsupportedScene = Scene()
        unsupportedScene.add(Mesh(unsupportedGeometry, unsupportedMaterial))
        do {
            _ = try await GLTFExporter().parseAsync(unsupportedScene)
            Issue.record("Expected image source error")
        } catch {
            #expect(String(describing: error).contains("GLTFExporter"))
        }
    }

    @Test("shader material is omitted from primitives")
    func shaderMaterialOmitted() async throws {
        let material = ShaderMaterial()
        let mesh = Mesh(triangleGeometry(), material)
        let scene = Scene()
        scene.add(mesh)
        let json = try jsonDictionary(try await GLTFExporter().parseAsync(scene))
        let primitives = try #require((try array(json, "meshes"))[0]["primitives"] as? [[String: Any]])
        #expect(primitives[0]["material"] == nil)
        #expect(json["materials"] == nil)
    }

    private func glbJSON(_ data: Data) throws -> [String: Any] {
        let jsonLength = Int(readLE32(data, 12))
        let jsonData = data.subdata(in: 20..<(20 + jsonLength))
        return try #require(try JSONSerialization.jsonObject(with: jsonData) as? [String: Any])
    }

    private func glbBinary(_ data: Data) throws -> Data {
        let jsonLength = Int(readLE32(data, 12))
        let prefix = 20 + jsonLength
        let length = Int(readLE32(data, prefix))
        return data.subdata(in: (prefix + 8)..<(prefix + 8 + length))
    }
}

private func readLE32(_ data: Data, _ offset: Int) -> UInt32 {
    var value: UInt32 = 0
    for index in 0..<4 {
        value |= UInt32(data[offset + index]) << UInt32(index * 8)
    }
    return value
}
