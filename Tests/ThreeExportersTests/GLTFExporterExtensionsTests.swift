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
@Suite("GLTFExporter extensions")
struct GLTFExporterExtensionsTests {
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

    private func readUInt32(_ data: Data, _ offset: Int) -> UInt32 {
        UInt32(data[offset])
            | UInt32(data[offset + 1]) << 8
            | UInt32(data[offset + 2]) << 16
            | UInt32(data[offset + 3]) << 24
    }

    private func glbJSON(_ data: Data) throws -> [String: Any] {
        let jsonLength = Int(readUInt32(data, 12))
        let jsonData = data.subdata(in: 20..<(20 + jsonLength))
        return try #require(
            try JSONSerialization.jsonObject(with: jsonData) as? [String: Any]
        )
    }

    private func glbBinary(_ data: Data) throws -> Data {
        let jsonLength = Int(readUInt32(data, 12))
        let binaryLength = Int(readUInt32(data, 20 + jsonLength))
        let binaryStart = 20 + jsonLength + 8
        return data.subdata(in: binaryStart..<(binaryStart + binaryLength))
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
        case "MAT4": itemSize = 16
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
                values.append(CGFloat(floatBits: readUInt32(buffer, offset)))
            }
        }
        return values
    }

    private func imageDimensions(_ data: Data) throws -> (Int, Int) {
        let source = try #require(CGImageSourceCreateWithData(data as CFData, nil))
        let image = try #require(CGImageSourceCreateImageAtIndex(source, 0, nil))
        return (image.width, image.height)
    }

    private func pixelTexture(width: Int = 2, height: Int = 2, colorSpace: ColorSpace = SRGBColorSpace) -> DataTexture {
        let count = width * height * 4
        let bytes = (0..<count).map { UInt8(truncatingIfNeeded: ($0 * 37 + 11) % 256) }
        return DataTexture(
            data: Data(bytes),
            width: width,
            height: height,
            format: RGBAFormat,
            type: UnsignedByteType,
            colorSpace: colorSpace,
        )
    }

    @Test("skins export joints and inverse bind matrices in JSON and GLB")
    func skins() async throws {
        let geometry = triangleGeometry()
        geometry.setAttribute(
            "skinIndex",
            Uint16BufferAttribute([0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0], 4),
        )
        geometry.setAttribute(
            "skinWeight",
            Float32BufferAttribute([1, 0, 0, 0, 0.5, 0.5, 0, 0, 0.25, 0.75, 0, 0], 4),
        )
        let root = Bone()
        root.name = "root"
        root.position.set(0, 1, 0)
        let child = Bone()
        child.name = "child"
        child.position.set(0, 2, 0)
        root.add(child)

        var inverse0 = Matrix4()
        inverse0.makeTranslation(0, -1, 0)
        var inverse1 = Matrix4()
        inverse1.makeTranslation(0, -3, 0)
        let skeleton = Skeleton([root, child], [inverse0, inverse1])

        let mesh = SkinnedMesh(geometry, MeshStandardMaterial())
        mesh.name = "rig"
        var bindMatrix = Matrix4()
        bindMatrix.makeTranslation(0.5, 0, 0)
        mesh.bind(skeleton, bindMatrix)

        let scene = Scene()
        scene.add(mesh, root)

        let json = try jsonDictionary(try await GLTFExporter().parseAsync(scene))
        let nodes = try array(json, "nodes")
        let nodeIndex = { (name: String) throws -> Int in
            try #require(nodes.firstIndex { $0["name"] as? String == name })
        }
        let meshNode = try nodeIndex("rig")
        let rootNode = try nodeIndex("root")
        let childNode = try nodeIndex("child")
        #expect(nodes[meshNode]["skin"] as? Int == 0)

        let skins = try array(json, "skins")
        #expect(skins.count == 1)
        #expect(skins[0]["joints"] as? [Int] == [rootNode, childNode])
        #expect(skins[0]["skeleton"] as? Int == rootNode)
        let accessors = try array(json, "accessors")
        let inverseIndex = try #require(skins[0]["inverseBindMatrices"] as? Int)
        #expect(accessors[inverseIndex]["type"] as? String == "MAT4")
        #expect(accessors[inverseIndex]["count"] as? Int == 2)

        let buffers = try array(json, "buffers")
        let buffer = try decodeDataURI(
            try #require(buffers[0]["uri"] as? String),
            prefix: "data:application/octet-stream;base64,",
        )
        let inverseValues = try readFloat32Accessor(json, buffer, accessorIndex: inverseIndex)
        var expected: [CGFloat] = []
        for inverse in [inverse0, inverse1] {
            var matrix = inverse
            matrix.multiply(bindMatrix)
            expected.append(contentsOf: matrix.toArray())
        }
        #expect(inverseValues.count == 32)
        for (lhs, rhs) in zip(inverseValues, expected) {
            #expect(abs(lhs - rhs) < 0.0001)
        }

        let meshes = try array(json, "meshes")
        let attributes = try #require(
            (meshes[0]["primitives"] as? [[String: Any]])?.first?["attributes"] as? [String: Int]
        )
        #expect(attributes["JOINTS_0"] != nil)
        #expect(attributes["WEIGHTS_0"] != nil)
        let jointsAccessor = try #require(attributes["JOINTS_0"])
        #expect(accessors[jointsAccessor]["type"] as? String == "VEC4")
        #expect(accessors[jointsAccessor]["componentType"] as? Int == 5123)

        let glb = try #require(
            try await GLTFExporter().parseAsync(
                scene,
                GLTFExporter.Options(binary: true),
            ) as? Data
        )
        let glbObject = try glbJSON(glb)
        let glbSkins = try array(glbObject, "skins")
        #expect(glbSkins.count == 1)
        #expect(glbSkins[0]["joints"] as? [Int] == [rootNode, childNode])
        let glbNodes = try array(glbObject, "nodes")
        #expect(glbNodes[meshNode]["skin"] as? Int == 0)
    }

    @Test("morph targets export relative accessors, weights, and target names")
    func morphTargets() async throws {
        let geometry = triangleGeometry()
        geometry.morphAttributes["position"] = [
            Float32BufferAttribute([0, 0, 0, 2, 0, 0, 0, 1, 0], 3),
            Float32BufferAttribute([0, 0, 0, 1, 0, 0, 0, 2, 0], 3),
        ]
        geometry.morphAttributes["normal"] = [
            Float32BufferAttribute([0, 0, 1, 0, 1, 1, 0, 0, 1], 3)
        ]
        let material = MeshBasicMaterial()
        let mesh = Mesh(geometry, material)
        mesh.name = "face"
        mesh.morphTargetInfluences = [0.25, 0.75]
        mesh.morphTargetDictionary = ["wide": 0, "tall": 1]
        let scene = Scene()
        scene.add(mesh)

        let json = try jsonDictionary(try await GLTFExporter().parseAsync(scene))
        let meshes = try array(json, "meshes")
        #expect(numbers(meshes[0]["weights"]) == [0.25, 0.75])
        let extras = try #require(meshes[0]["extras"] as? [String: Any])
        #expect(extras["targetNames"] as? [String] == ["wide", "tall"])
        let primitive = try #require((meshes[0]["primitives"] as? [[String: Any]])?.first)
        let attributes = try #require(primitive["attributes"] as? [String: Any])
        #expect(attributes["POSITION"] != nil)
        #expect(attributes["NORMAL"] != nil)
        #expect(attributes["TEXCOORD_0"] != nil)
        #expect(attributes.keys.allSatisfy { !$0.hasPrefix("morph") })

        let targets = try #require(primitive["targets"] as? [[String: Any]])
        #expect(targets.count == 2)
        #expect(targets[0]["POSITION"] != nil)
        #expect(targets[0]["NORMAL"] != nil)
        #expect(targets[1]["POSITION"] != nil)
        #expect(targets[1]["NORMAL"] == nil)

        let buffers = try array(json, "buffers")
        let buffer = try decodeDataURI(
            try #require(buffers[0]["uri"] as? String),
            prefix: "data:application/octet-stream;base64,",
        )
        let firstPosition = try #require(targets[0]["POSITION"] as? Int)
        let firstNormal = try #require(targets[0]["NORMAL"] as? Int)
        let secondPosition = try #require(targets[1]["POSITION"] as? Int)
        let positions = try readFloat32Accessor(json, buffer, accessorIndex: firstPosition)
        #expect(positions == [0, 0, 0, 1, 0, 0, 0, 0, 0])
        let normals = try readFloat32Accessor(json, buffer, accessorIndex: firstNormal)
        #expect(normals == [0, 0, 0, 0, 1, 0, 0, 0, 0])
        let secondPositions = try readFloat32Accessor(json, buffer, accessorIndex: secondPosition)
        #expect(secondPositions == [0, 0, 0, 0, 0, 0, 0, 1, 0])

        let glb = try #require(
            try await GLTFExporter().parseAsync(
                scene,
                GLTFExporter.Options(binary: true),
            ) as? Data
        )
        let glbObject = try glbJSON(glb)
        let glbMeshes = try array(glbObject, "meshes")
        #expect(numbers(glbMeshes[0]["weights"]) == [0.25, 0.75])
        let glbPrimitives = try #require(glbMeshes[0]["primitives"] as? [[String: Any]])
        let glbTargets = try #require(glbPrimitives[0]["targets"] as? [[String: Any]])
        #expect(glbTargets.count == 2)
        let glbBuffer = try glbBinary(glb)
        let glbPositions = try readFloat32Accessor(
            glbObject,
            glbBuffer,
            accessorIndex: try #require(glbTargets[0]["POSITION"] as? Int),
        )
        #expect(glbPositions == [0, 0, 0, 1, 0, 0, 0, 0, 0])

        let relativeGeometry = triangleGeometry()
        relativeGeometry.morphTargetsRelative = true
        relativeGeometry.morphAttributes["position"] = [
            Float32BufferAttribute([0, 0, 0, 0, 2, 0, 0, 0, 0], 3)
        ]
        let relativeMesh = Mesh(relativeGeometry, MeshBasicMaterial())
        relativeMesh.name = "relative"
        relativeMesh.morphTargetInfluences = [1]
        let relativeScene = Scene()
        relativeScene.add(relativeMesh)
        let relativeJSON = try jsonDictionary(try await GLTFExporter().parseAsync(relativeScene))
        let relativeMeshes = try array(relativeJSON, "meshes")
        let relativePrimitives = try #require(relativeMeshes[0]["primitives"] as? [[String: Any]])
        let relativePrimitive = relativePrimitives[0]
        let relativeTargets = try #require(relativePrimitive["targets"] as? [[String: Any]])
        let relativeAccessor = try #require(relativeTargets[0]["POSITION"] as? Int)
        let relativeBuffers = try array(relativeJSON, "buffers")
        let relativeBuffer = try decodeDataURI(
            try #require(relativeBuffers[0]["uri"] as? String),
            prefix: "data:application/octet-stream;base64,",
        )
        let relativePositions = try readFloat32Accessor(
            relativeJSON,
            relativeBuffer,
            accessorIndex: relativeAccessor,
        )
        #expect(relativePositions == [0, 0, 0, 0, 2, 0, 0, 0, 0])
    }

    @Test("multiple animation clips, merged morph tracks, and bone tracks")
    func multipleAnimations() async throws {
        let geometry = triangleGeometry()
        geometry.morphAttributes["position"] = [
            Float32BufferAttribute([0, 0, 0, 1, 0, 0, 0, 1, 0], 3),
            Float32BufferAttribute([0, 0, 0, 1, 0, 0, 0, 1, 0], 3),
        ]
        let mesh = Mesh(geometry, MeshBasicMaterial())
        mesh.name = "face"
        mesh.morphTargetInfluences = [0, 0]
        mesh.morphTargetDictionary = ["wide": 0, "tall": 1]
        let bone = Bone()
        bone.name = "root"
        bone.position.set(0, 1, 0)
        let scene = Scene()
        scene.add(mesh, bone)

        let move = AnimationClip(
            "Move",
            1,
            [
                VectorKeyframeTrack("face.position", [0, 1], [0, 0, 0, 1, 2, 3]),
                QuaternionKeyframeTrack(
                    "face.quaternion",
                    [0, 1],
                    [0, 0, 0, 1, 0, 0, 0.7071068, 0.7071068],
                ),
            ],
        )
        let morph = AnimationClip(
            "Morph",
            1,
            [
                VectorKeyframeTrack("root.position", [0, 1], [0, 1, 0, 0, 2, 0]),
                NumberKeyframeTrack("face.morphTargetInfluences[wide]", [0, 1], [0, 1]),
                NumberKeyframeTrack("face.morphTargetInfluences[tall]", [0, 1], [0, 0.5]),
            ],
        )
        let options = GLTFExporter.Options(animations: [move, morph])
        let json = try jsonDictionary(try await GLTFExporter().parseAsync(scene, options))
        let animations = try array(json, "animations")
        #expect(animations.count == 2)
        #expect(animations[0]["name"] as? String == "Move")
        #expect(animations[1]["name"] as? String == "Morph")

        let nodes = try array(json, "nodes")
        let faceNode = try #require(nodes.firstIndex { $0["name"] as? String == "face" })
        let rootNode = try #require(nodes.firstIndex { $0["name"] as? String == "root" })
        #expect(nodes[faceNode]["matrix"] == nil)
        #expect(nodes[rootNode]["matrix"] == nil)

        let moveChannels = try #require(animations[0]["channels"] as? [[String: Any]])
        #expect(moveChannels.count == 2)
        let movePaths = moveChannels.compactMap { ($0["target"] as? [String: Any])?["path"] as? String }
        #expect(Set(movePaths) == ["translation", "rotation"])
        for channel in moveChannels {
            let target = try #require(channel["target"] as? [String: Any])
            #expect(target["node"] as? Int == faceNode)
        }

        let morphChannels = try #require(animations[1]["channels"] as? [[String: Any]])
        #expect(morphChannels.count == 2)
        let morphSamplers = try #require(animations[1]["samplers"] as? [[String: Any]])
        let weightsChannel = try #require(
            morphChannels.first {
                (($0["target"] as? [String: Any])?["path"] as? String) == "weights"
            }
        )
        let translationChannel = try #require(
            morphChannels.first {
                (($0["target"] as? [String: Any])?["path"] as? String) == "translation"
            }
        )
        #expect((translationChannel["target"] as? [String: Any])?["node"] as? Int == rootNode)
        let weightsTarget = try #require(weightsChannel["target"] as? [String: Any])
        #expect(weightsTarget["node"] as? Int == faceNode)
        let weightsSamplerIndex = try #require(weightsChannel["sampler"] as? Int)
        let weightsSampler = morphSamplers[weightsSamplerIndex]
        let outputAccessor = try #require(weightsSampler["output"] as? Int)
        let accessors = try array(json, "accessors")
        #expect(accessors[outputAccessor]["type"] as? String == "SCALAR")
        #expect(accessors[outputAccessor]["count"] as? Int == 4)
        let buffers = try array(json, "buffers")
        let buffer = try decodeDataURI(
            try #require(buffers[0]["uri"] as? String),
            prefix: "data:application/octet-stream;base64,",
        )
        let weights = try readFloat32Accessor(json, buffer, accessorIndex: outputAccessor)
        #expect(weights == [0, 0, 1, 0.5])
    }

    @Test("physical material clearcoat, transmission, and emissive strength")
    func physicalMaterialExtensions() async throws {
        let coatMap = pixelTexture()
        coatMap.name = "coat"
        let normalMap = pixelTexture(height: 1, colorSpace: NoColorSpace)
        normalMap.name = "normal"
        let material = MeshPhysicalMaterial()
        material.clearcoat = 0.8
        material.clearcoatRoughness = 0.3
        material.clearcoatMap = coatMap
        material.clearcoatRoughnessMap = coatMap
        material.clearcoatNormalMap = normalMap
        material.clearcoatNormalScale = Vector2(1.5, 1.5)
        material.transmission = 0.4
        material.transmissionMap = coatMap
        material.emissive = Color(1, 0, 0)
        material.emissiveIntensity = 3
        let mesh = Mesh(triangleGeometry(), material)
        let scene = Scene()
        scene.add(mesh)

        let json = try jsonDictionary(try await GLTFExporter().parseAsync(scene))
        let extensionsUsed = try #require(json["extensionsUsed"] as? [String])
        #expect(extensionsUsed.contains("KHR_materials_clearcoat"))
        #expect(extensionsUsed.contains("KHR_materials_transmission"))
        #expect(extensionsUsed.contains("KHR_materials_emissive_strength"))
        let materials = try array(json, "materials")
        let materialDef = materials[0]
        #expect(numbers(materialDef["emissiveFactor"]) == [1, 0, 0])
        let extensions = try #require(materialDef["extensions"] as? [String: Any])
        let clearcoat = try #require(extensions["KHR_materials_clearcoat"] as? [String: Any])
        #expect(abs(number(clearcoat["clearcoatFactor"]) - 0.8) < 0.0001)
        #expect(abs(number(clearcoat["clearcoatRoughnessFactor"]) - 0.3) < 0.0001)
        let clearcoatTexture = try #require(clearcoat["clearcoatTexture"] as? [String: Any])
        let clearcoatRoughness = try #require(clearcoat["clearcoatRoughnessTexture"] as? [String: Any])
        let clearcoatNormal = try #require(clearcoat["clearcoatNormalTexture"] as? [String: Any])
        #expect(clearcoatTexture["index"] as? Int == 0)
        #expect(clearcoatRoughness["index"] as? Int == 0)
        #expect(clearcoatNormal["index"] as? Int == 1)
        #expect(abs(number(clearcoatNormal["scale"]) - 1.5) < 0.0001)
        #expect(clearcoatTexture["texCoord"] as? Int == 0)

        let transmission = try #require(extensions["KHR_materials_transmission"] as? [String: Any])
        #expect(abs(number(transmission["transmissionFactor"]) - 0.4) < 0.0001)
        let transmissionTexture = try #require(transmission["transmissionTexture"] as? [String: Any])
        #expect(transmissionTexture["index"] as? Int == 0)

        let emissiveStrength = try #require(extensions["KHR_materials_emissive_strength"] as? [String: Any])
        #expect(number(emissiveStrength["emissiveStrength"]) == 3)
        #expect(try array(json, "images").count == 2)
        #expect(try array(json, "textures").count == 2)

        let plainMaterial = MeshPhysicalMaterial()
        let plainMesh = Mesh(triangleGeometry(), plainMaterial)
        let plainScene = Scene()
        plainScene.add(plainMesh)
        let plainJSON = try jsonDictionary(try await GLTFExporter().parseAsync(plainScene))
        let plainMaterials = try array(plainJSON, "materials")
        #expect(plainMaterials[0]["extensions"] == nil)
        #expect(plainJSON["extensionsUsed"] == nil)
    }

    @Test("JPEG textures export with matching MIME type and bytes")
    func jpegTextures() async throws {
        let texture = pixelTexture()
        texture.userData["mimeType"] = "image/jpeg"
        let material = MeshStandardMaterial(parameters: .init(map: texture))
        let scene = Scene()
        scene.add(Mesh(triangleGeometry(), material))

        let json = try jsonDictionary(try await GLTFExporter().parseAsync(scene))
        let images = try array(json, "images")
        #expect(images.count == 1)
        #expect(images[0]["mimeType"] as? String == "image/jpeg")
        let uri = try #require(images[0]["uri"] as? String)
        let jpeg = try decodeDataURI(uri, prefix: "data:image/jpeg;base64,")
        #expect(Array(jpeg.prefix(3)) == [0xFF, 0xD8, 0xFF])
        #expect(try imageDimensions(jpeg) == (2, 2))
        let textures = try array(json, "textures")
        #expect(textures[0]["source"] as? Int == 0)
        #expect((json["extensionsUsed"] as? [String])?.contains("EXT_texture_webp") != true)

        let glb = try #require(
            try await GLTFExporter().parseAsync(
                scene,
                GLTFExporter.Options(binary: true),
            ) as? Data
        )
        let glbObject = try glbJSON(glb)
        let glbImages = try array(glbObject, "images")
        #expect(glbImages[0]["mimeType"] as? String == "image/jpeg")
        let bufferViewIndex = try #require(glbImages[0]["bufferView"] as? Int)
        let bufferViews = try array(glbObject, "bufferViews")
        let view = bufferViews[bufferViewIndex]
        let offset = try #require(view["byteOffset"] as? Int)
        let length = try #require(view["byteLength"] as? Int)
        #expect(length % 4 == 0)
        let binary = try glbBinary(glb)
        let glbImageData = binary.subdata(in: offset..<(offset + length))
        #expect(Array(glbImageData.prefix(3)) == [0xFF, 0xD8, 0xFF])
    }

    @Test("WebP textures use EXT_texture_webp when ImageIO can encode them")
    func webpTextures() async throws {
        let supported =
            (CGImageDestinationCopyTypeIdentifiers() as? [String])?
            .contains("org.webmproject.webp") ?? false
        let texture = pixelTexture()
        texture.userData["mimeType"] = "image/webp"
        texture.name = "webp"
        let material = MeshStandardMaterial(parameters: .init(map: texture))
        let scene = Scene()
        scene.add(Mesh(triangleGeometry(), material))

        if supported {
            let json = try jsonDictionary(try await GLTFExporter().parseAsync(scene))
            let images = try array(json, "images")
            #expect(images[0]["mimeType"] as? String == "image/webp")
            let uri = try #require(images[0]["uri"] as? String)
            let webp = try decodeDataURI(uri, prefix: "data:image/webp;base64,")
            #expect(String(decoding: webp.prefix(4), as: UTF8.self) == "RIFF")
            #expect(String(decoding: webp[8..<12], as: UTF8.self) == "WEBP")
            let textures = try array(json, "textures")
            #expect(textures[0]["source"] == nil)
            let extensionDef = try #require(
                (textures[0]["extensions"] as? [String: Any])?["EXT_texture_webp"] as? [String: Any]
            )
            #expect(extensionDef["source"] as? Int == 0)
            #expect((json["extensionsUsed"] as? [String])?.contains("EXT_texture_webp") == true)
            #expect((json["extensionsRequired"] as? [String])?.contains("EXT_texture_webp") == true)
        } else {
            var didThrow = false
            do {
                _ = try await GLTFExporter().parseAsync(scene)
            } catch {
                didThrow = true
            }
            #expect(didThrow)
        }
    }
}
