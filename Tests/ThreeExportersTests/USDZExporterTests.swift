import CoreGraphics
import Foundation
import ImageIO
import Testing
import ThreeAnimation
import ThreeCodecs
import ThreeCore
import ThreeExporters
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

@MainActor
@Suite("USDZExporter")
struct USDZExporterTests {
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

    private func usdaEntry(_ archive: ZipArchive) throws -> (usda: String, data: Data) {
        let data = try archive.data(for: "model.usda")
        return (String(decoding: data, as: UTF8.self), data)
    }

    private func readUInt16(_ data: Data, _ offset: Int) -> UInt16 {
        UInt16(data[offset]) | (UInt16(data[offset + 1]) << 8)
    }

    private func readUInt32(_ data: Data, _ offset: Int) -> UInt32 {
        UInt32(data[offset])
            | UInt32(data[offset + 1]) << 8
            | UInt32(data[offset + 2]) << 16
            | UInt32(data[offset + 3]) << 24
    }

    private func localHeaderOffsets(_ data: Data) -> [Int: String] {
        var result: [Int: String] = [:]
        var offset = 0
        let bytes = [UInt8](data)
        while offset + 30 <= bytes.count {
            guard readUInt32(data, offset) == 0x0403_4B50 else {
                offset += 1
                continue
            }
            let nameLength = Int(readUInt16(data, offset + 26))
            let extraLength = Int(readUInt16(data, offset + 28))
            let size = Int(readUInt32(data, offset + 18))
            guard offset + 30 + nameLength <= bytes.count else { break }
            let name = String(decoding: bytes[(offset + 30)..<(offset + 30 + nameLength)], as: UTF8.self)
            result[offset] = name
            offset += 30 + nameLength + extraLength + size
        }
        return result
    }

    private func imageDimensions(_ data: Data) throws -> (Int, Int) {
        let source = try #require(CGImageSourceCreateWithData(data as CFData, nil))
        let image = try #require(CGImageSourceCreateImageAtIndex(source, 0, nil))
        return (image.width, image.height)
    }

    @Test("basic scene produces aligned stored USDZ with USDA structure")
    func basicScene() async throws {
        let geometry = triangleGeometry()
        let material = MeshStandardMaterial(
            parameters: .init(
                color: Color(0x00ff00),
                roughness: 0.5,
                metalness: 0.8,
            )
        )
        let mesh = Mesh(geometry, material)
        mesh.name = "box"
        mesh.position.set(1, 2, 3)
        let scene = Scene()
        scene.add(mesh)
        scene.updateMatrixWorld(true)

        let data = try await USDZExporter().parseAsync(scene)
        let archive = try ZipArchive(data: data)
        #expect(archive.entries.first?.path == "model.usda")
        #expect(archive.entries.allSatisfy { $0.compressionMethod == 0 })
        #expect(archive.entries.allSatisfy { $0.uncompressedSize == $0.compressedSize })
        #expect(data.prefix(4) == Data([0x50, 0x4B, 0x03, 0x04]))
        #expect(readUInt16(data, 8) == 0)

        let offsets = localHeaderOffsets(data)
        #expect(offsets.count == archive.entries.count)
        for entry in archive.entries {
            let header = try #require(offsets.first { $0.value == entry.path }?.key)
            let nameLength = Int(readUInt16(data, header + 26))
            let extraLength = Int(readUInt16(data, header + 28))
            let dataOffset = header + 30 + nameLength + extraLength
            #expect(dataOffset % 64 == 0)
            #expect(readUInt16(data, header + 30 + nameLength) == 0x1986)
            #expect(extraLength >= 4)
        }

        let (usda, _) = try usdaEntry(archive)
        #expect(usda.hasPrefix("#usda 1.0\n"))
        #expect(usda.contains("defaultPrim = \"Root\""))
        #expect(usda.contains("metersPerUnit = 1"))
        #expect(usda.contains("upAxis = \"Y\""))
        #expect(usda.contains("string creator = \"Three.js USDZExporter\""))
        #expect(usda.contains("def Xform \"Root\""))
        #expect(usda.contains("def Scope \"Scenes\""))
        #expect(usda.contains("kind = \"sceneLibrary\""))
        #expect(usda.contains("def Xform \"Scene\""))
        #expect(usda.contains("token preliminary:anchoring:type = \"plane\""))
        #expect(usda.contains("token preliminary:planeAnchoring:alignment = \"horizontal\""))
        #expect(usda.contains("def Xform \"box\""))
        #expect(
            usda.contains("matrix4d xformOp:transform = ( (1, 0, 0, 0), (0, 1, 0, 0), (0, 0, 1, 0), (1, 2, 3, 1) )")
        )
        #expect(usda.contains("uniform token[] xformOpOrder = [\"xformOp:transform\"]"))
        #expect(usda.contains("prepend references = @./geometries/Geometry_\(geometry.id).usda@</Geometry>"))
        #expect(usda.contains("prepend apiSchemas = [\"MaterialBindingAPI\"]"))
        #expect(usda.contains("rel material:binding = </Materials/Material_\(material.id)>"))

        let geometryPath = "geometries/Geometry_\(geometry.id).usda"
        let geometryUSDA = String(decoding: try archive.data(for: geometryPath), as: UTF8.self)
        #expect(geometryUSDA.hasPrefix("#usda 1.0\n"))
        #expect(geometryUSDA.contains("def \"Geometry\""))
        #expect(geometryUSDA.contains("def Mesh \"Geometry\""))
        #expect(geometryUSDA.contains("int[] faceVertexCounts = [3]"))
        #expect(geometryUSDA.contains("int[] faceVertexIndices = [0, 1, 2]"))
        #expect(geometryUSDA.contains("point3f[] points = [(0, 0, 0), (1, 0, 0), (0, 1, 0)]"))
        #expect(geometryUSDA.contains("normal3f[] normals = [(0, 0, 1), (0, 0, 1), (0, 0, 1)]"))
        #expect(geometryUSDA.contains("interpolation = \"vertex\""))
        #expect(geometryUSDA.contains("texCoord2f[] primvars:st = [(0, 1), (1, 1), (0, 0)]"))
        #expect(geometryUSDA.contains("uniform token subdivisionScheme = \"none\""))

        #expect(usda.contains("def \"Materials\""))
        #expect(usda.contains("def Material \"Material_\(material.id)\""))
        #expect(usda.contains("uniform token info:id = \"UsdPreviewSurface\""))
        #expect(usda.contains("color3f inputs:diffuseColor = (0, 1, 0)"))
        #expect(usda.contains("float inputs:roughness = 0.5"))
        #expect(usda.contains("float inputs:metallic = 0.8"))
        #expect(usda.contains("float inputs:opacity = 1"))
        #expect(usda.contains("int inputs:useSpecularWorkflow = 0"))
        #expect(
            usda.contains(
                "token outputs:surface.connect = </Materials/Material_\(material.id)/PreviewSurface.outputs:surface>"
            )
        )
        #expect(!usda.contains("startTimeCode"))
    }

    @Test("textured mesh with camera and lights exports preview surface shaders")
    func texturedSceneWithCameraAndLights() async throws {
        let pixels = Data([
            255, 0, 0, 255, 0, 255, 0, 128,
            0, 0, 255, 64, 255, 255, 255, 255,
        ])
        let albedo = DataTexture(
            data: pixels,
            width: 2,
            height: 2,
            format: RGBAFormat,
            type: UnsignedByteType,
            colorSpace: SRGBColorSpace,
        )
        albedo.name = "albedo"
        albedo.wrapS = RepeatWrapping
        albedo.wrapT = MirroredRepeatWrapping
        albedo.channel = 1
        albedo.offset.set(0.25, 0.5)
        albedo.repeat.set(2, 0.5)
        albedo.rotation = 0.25

        let normalPixels = Data([128, 128, 255, 255, 255, 128, 128, 255])
        let normalMap = DataTexture(
            data: normalPixels,
            width: 2,
            height: 1,
            format: RGBAFormat,
            type: UnsignedByteType,
            colorSpace: NoColorSpace,
        )
        normalMap.userData["mimeType"] = "image/jpeg"

        let material = MeshStandardMaterial(
            parameters: .init(
                name: "painted",
                opacity: 0.75,
                transparent: true,
                color: Color(0xffffff),
                roughness: 0.4,
                metalness: 0.7,
                map: albedo,
                aoMap: albedo,
                aoMapIntensity: 0.5,
                emissive: Color(0.2, 0.4, 0.6),
                normalMap: normalMap,
                normalScale: Vector2(2, 0.5),
            )
        )
        let geometry = triangleGeometry()
        geometry.setAttribute(
            "uv1",
            Float32BufferAttribute([0, 0.5, 1, 0.5, 0, 0.5], 2),
        )
        let mesh = Mesh(geometry, material)
        mesh.name = "surface"
        let camera = PerspectiveCamera(60, 1.5, 0.1, 100)
        camera.name = "Main Camera!"
        camera.position.set(0, 2, 5)
        camera.focus = 25
        let directional = DirectionalLight(0xff0000, 2)
        directional.name = "sun"
        let spotlight = SpotLight(0x0000ff, 4, 20, 0.5, 0.25)
        spotlight.name = "spot"
        let point = PointLight(0x00ff00, 3, 10)
        point.name = "bulb"
        let ambient = AmbientLight(0x999999)
        ambient.name = "fill"

        let scene = Scene()
        scene.add(mesh, camera, directional, spotlight, point, ambient)

        let data = try await USDZExporter().parseAsync(scene)
        let archive = try ZipArchive(data: data)
        let (usda, _) = try usdaEntry(archive)

        #expect(usda.contains("def Camera \"MainCamera\""))
        #expect(usda.contains("token projection = \"perspective\""))
        #expect(usda.contains("float2 clippingRange = (0.1, 100)"))
        #expect(usda.contains("float horizontalAperture = 35"))
        #expect(usda.contains("float focalLength ="))
        #expect(usda.contains("float focusDistance = 25"))
        #expect(usda.contains("def DistantLight \"sun\""))
        #expect(usda.contains("float inputs:intensity = 2"))
        #expect(usda.contains("color3f inputs:color = (1, 0, 0)"))
        #expect(usda.contains("def SphereLight \"spot\""))
        #expect(usda.contains("float inputs:shaping:cone:angle = 28.64789"))
        #expect(usda.contains("float inputs:shaping:cone:softness = 0.25"))
        #expect(usda.contains("def Xform \"fill\""))

        #expect(usda.contains("uniform token info:id = \"UsdUVTexture\""))
        #expect(usda.contains("uniform token info:id = \"UsdTransform2d\""))
        #expect(usda.contains("uniform token info:id = \"UsdPrimvarReader_float2\""))
        #expect(usda.contains("inputs:varname = \"st1\""))
        #expect(usda.contains("inputs:rotation = 14.32394"))
        let geometryPath = "geometries/Geometry_\(mesh.geometry.id).usda"
        let geometryUSDA = String(decoding: try archive.data(for: geometryPath), as: UTF8.self)
        #expect(geometryUSDA.contains("def Mesh \"Geometry\""))
        #expect(geometryUSDA.contains("primvars:st1"))
        #expect(geometryUSDA.contains("texCoord2f[] primvars:st1 = [(0, 0.5), (1, 0.5), (0, 0.5)]"))
        #expect(usda.contains("float inputs:roughness = 0.4"))
        #expect(usda.contains("float inputs:metallic = 0.7"))
        #expect(usda.contains("color3f inputs:emissiveColor = (0.2, 0.4, 0.6)"))
        #expect(usda.contains("float inputs:opacity.connect ="))
        #expect(usda.contains("normal3f inputs:normal.connect ="))
        #expect(usda.contains("float inputs:occlusion.connect ="))
        #expect(usda.contains("color3f inputs:diffuseColor.connect ="))
        #expect(usda.contains("float4 inputs:scale = (1, 1, 1, 0.75)"))
        #expect(usda.contains("float4 inputs:scale = (4, 4, 2, 1)"))
        #expect(usda.contains("float4 inputs:bias = (-2, -2, -1, 0)"))
        #expect(usda.contains("token inputs:sourceColorSpace = \"sRGB\""))
        #expect(usda.contains("token inputs:sourceColorSpace = \"raw\""))
        #expect(usda.contains("token inputs:wrapS = \"repeat\""))
        #expect(usda.contains("token inputs:wrapT = \"mirror\""))
        #expect(!usda.contains("inputs:opacity = 0.75"))

        let textureEntries = archive.entries.filter { $0.path.hasPrefix("textures/") }
        #expect(textureEntries.count == 2)
        let pngEntry = try #require(textureEntries.first { $0.path.hasSuffix(".png") })
        let jpgEntry = try #require(textureEntries.first { $0.path.hasSuffix(".jpg") })
        #expect(pngEntry.path == "textures/Texture_\(albedo.source.id)_false.png")
        #expect(jpgEntry.path == "textures/Texture_\(normalMap.source.id)_false.jpg")
        #expect(try imageDimensions(try archive.data(for: pngEntry.path)) == (2, 2))
        #expect(try imageDimensions(try archive.data(for: jpgEntry.path)) == (2, 1))
    }

    @Test("onlyVisible and anchoring options")
    func visibilityAndAnchoring() async throws {
        let geometry = triangleGeometry()
        let material = MeshStandardMaterial()
        let first = Mesh(geometry, material)
        first.name = "box1"
        let second = Mesh(geometry, material)
        second.name = "box2"
        second.visible = false
        let scene = Scene()
        scene.add(first, second)

        let visibleOnly = try await USDZExporter().parseAsync(scene)
        let visibleUSDA = try usdaEntry(try ZipArchive(data: visibleOnly)).usda
        #expect(visibleUSDA.contains("def Xform \"box1\""))
        #expect(!visibleUSDA.contains("def Xform \"box2\""))

        var options = USDZExporter.Options()
        options.onlyVisible = false
        options.includeAnchoringProperties = false
        let all = try await USDZExporter().parseAsync(scene, options)
        let allUSDA = try usdaEntry(try ZipArchive(data: all)).usda
        #expect(allUSDA.contains("def Xform \"box1\""))
        #expect(allUSDA.contains("def Xform \"box2\""))
        #expect(!allUSDA.contains("preliminary:anchoring:type"))
        #expect(!allUSDA.contains("preliminary:planeAnchoring:alignment"))

        var customAR = USDZExporter.Options()
        customAR.ar.anchoring.type = "face"
        customAR.ar.planeAnchoring.alignment = "vertical"
        let anchored = try await USDZExporter().parseAsync(scene, customAR)
        let anchoredUSDA = try usdaEntry(try ZipArchive(data: anchored)).usda
        #expect(anchoredUSDA.contains("token preliminary:anchoring:type = \"face\""))
        #expect(anchoredUSDA.contains("token preliminary:planeAnchoring:alignment = \"vertical\""))
    }

    @Test("animations emit time samples and pivots emit pivot ops")
    func animationsAndPivots() async throws {
        let mesh = Mesh(triangleGeometry(), MeshStandardMaterial())
        mesh.name = "cube"
        mesh.position.set(1, 2, 3)
        let pivotMesh = Mesh(triangleGeometry(), MeshStandardMaterial())
        pivotMesh.name = "pivot"
        pivotMesh.pivot = Vector3(0.5, 0, 0)
        pivotMesh.position.set(1, 0, 0)
        let scene = Scene()
        scene.add(mesh, pivotMesh)

        let positionTrack = VectorKeyframeTrack("cube.position", [0, 1], [0, 0, 0, 1, 2, 3])
        let rotationTrack = QuaternionKeyframeTrack(
            "cube.quaternion",
            [0, 1],
            [0, 0, 0, 1, 0, 0, 0.7071068, 0.7071068],
        )
        let scaleTrack = VectorKeyframeTrack("cube.scale", [0, 1], [1, 1, 1, 2, 2, 2])
        let clip = AnimationClip("Move", 1.5, [positionTrack, rotationTrack, scaleTrack])
        var options = USDZExporter.Options(animations: [clip])
        options.animationFrameRate = 30
        options.onlyVisible = false

        let data = try await USDZExporter().parseAsync(scene, options)
        let usda = try usdaEntry(try ZipArchive(data: data)).usda
        #expect(usda.contains("startTimeCode = 0"))
        #expect(usda.contains("endTimeCode = 45"))
        #expect(usda.contains("timeCodesPerSecond = 30"))
        #expect(usda.contains("framesPerSecond = 30"))
        #expect(usda.contains("float3 xformOp:translate.timeSamples = {"))
        #expect(usda.contains("0: (0, 0, 0),"))
        #expect(usda.contains("30: (1, 2, 3),"))
        #expect(usda.contains("quatf xformOp:orient.timeSamples = {"))
        #expect(usda.contains("0: (1, 0, 0, 0),"))
        #expect(usda.contains("30: (0.7071068, 0, 0, 0.7071068),"))
        #expect(usda.contains("float3 xformOp:scale.timeSamples = {"))
        #expect(
            usda.contains(
                "uniform token[] xformOpOrder = [\"xformOp:translate\", \"xformOp:orient\", \"xformOp:scale\"]"
            )
        )
        #expect(usda.contains("float3 xformOp:translate:pivot = (0.5, 0, 0)"))
        #expect(usda.contains("\"!invert!xformOp:translate:pivot\""))
        #expect(usda.contains("float3 xformOp:translate = (1, 0, 0)"))
    }

    @Test("multi-material geometry emits GeomSubset nodes")
    func multiMaterial() async throws {
        let geometry = BufferGeometry()
        geometry.setAttribute(
            "position",
            Float32BufferAttribute([0, 0, 0, 1, 0, 0, 0, 1, 0, 2, 0, 0, 3, 0, 0, 2, 1, 0], 3),
        )
        geometry.setIndex([0, 1, 2, 3, 4, 5])
        geometry.addGroup(0, 3, 0)
        geometry.addGroup(3, 3, 1)
        let red = MeshStandardMaterial(parameters: .init(color: Color(1, 0, 0)))
        let blue = MeshStandardMaterial(parameters: .init(color: Color(0, 0, 1)))
        let mesh = Mesh(geometry, [red, blue])
        mesh.name = "two"
        let scene = Scene()
        scene.add(mesh)

        let data = try await USDZExporter().parseAsync(scene)
        let archive = try ZipArchive(data: data)
        let usda = try usdaEntry(archive).usda
        #expect(!archive.entries.contains { $0.path.hasPrefix("geometries/") })
        #expect(usda.contains("def Mesh \"Geometry\""))
        #expect(usda.contains("def GeomSubset \"subset_0\""))
        #expect(usda.contains("def GeomSubset \"subset_1\""))
        #expect(usda.contains("int[] indices = [0]"))
        #expect(usda.contains("int[] indices = [1]"))
        #expect(usda.contains("rel material:binding = </Materials/Material_\(red.id)>"))
        #expect(usda.contains("rel material:binding = </Materials/Material_\(blue.id)>"))
    }

    @Test("maxTextureSize and quickLookCompatible adjust embedded textures")
    func textureOptions() async throws {
        let pixels = Data(repeating: 128, count: 4 * 4 * 4)
        let texture = DataTexture(
            data: pixels,
            width: 4,
            height: 4,
            format: RGBAFormat,
            type: UnsignedByteType,
            colorSpace: SRGBColorSpace,
        )
        texture.wrapS = RepeatWrapping
        texture.wrapT = RepeatWrapping
        texture.offset.set(0.5, 0)
        texture.repeat.set(2, 2)
        texture.rotation = 0.25
        let material = MeshStandardMaterial(parameters: .init(map: texture))
        let mesh = Mesh(triangleGeometry(), material)
        let scene = Scene()
        scene.add(mesh)

        var options = USDZExporter.Options(maxTextureSize: 2, quickLookCompatible: true)
        options.ar = USDZExporter.AR()
        let data = try await USDZExporter().parseAsync(scene, options)
        let archive = try ZipArchive(data: data)
        let usda = try usdaEntry(archive).usda
        #expect(usda.contains("float2 inputs:scale = (2, 2)"))
        #expect(usda.contains("float2 inputs:translation = (0.373702, -0.5310876)"))
        let textureEntry = try #require(archive.entries.first { $0.path.hasPrefix("textures/") })
        #expect(try imageDimensions(try archive.data(for: textureEntry.path)) == (2, 2))
    }

    @Test("parse callbacks and typed errors")
    func callbacksAndErrors() async throws {
        let mesh = Mesh(triangleGeometry(), MeshStandardMaterial())
        let scene = Scene()
        scene.add(mesh)

        var delivered: Data?
        var failure: Error?
        USDZExporter().parse(
            scene,
            onDone: { delivered = $0 },
            onError: { failure = $0 },
        )
        #expect(delivered != nil)
        #expect(failure == nil)

        let compressed = CompressedTexture([], 2, 2, RGBAFormat, UnsignedByteType)
        let compressedMaterial = MeshStandardMaterial(parameters: .init(map: compressed))
        let compressedScene = Scene()
        compressedScene.add(Mesh(triangleGeometry(), compressedMaterial))
        await #expect(throws: USDZExportError.compressedTextureRequiresTextureUtils) {
            _ = try await USDZExporter().parseAsync(compressedScene)
        }

        var callbackFailure: Error?
        USDZExporter().parse(
            compressedScene,
            onDone: { _ in },
            onError: { callbackFailure = $0 },
        )
        #expect(callbackFailure as? USDZExportError == .compressedTextureRequiresTextureUtils)

        let exporter = USDZExporter()
        exporter.setTextureUtils(StubTextureUtils())
        let data = try await exporter.parseAsync(compressedScene)
        #expect(try ZipArchive(data: data).contains("model.usda"))

        let invalidTexture = Texture(.dimensions(ImageDimensions(width: 2, height: 2, depth: 0)))
        let invalidMaterial = MeshStandardMaterial(parameters: .init(map: invalidTexture))
        let invalidScene = Scene()
        invalidScene.add(Mesh(triangleGeometry(), invalidMaterial))
        await #expect(throws: USDZExportError.unsupportedTextureImage) {
            _ = try await USDZExporter().parseAsync(invalidScene)
        }

        let noImageTexture = Texture()
        let noImageMaterial = MeshStandardMaterial(parameters: .init(map: noImageTexture))
        let noImageScene = Scene()
        noImageScene.add(Mesh(triangleGeometry(), noImageMaterial))
        await #expect(throws: USDZExportError.invalidImageData) {
            _ = try await USDZExporter().parseAsync(noImageScene)
        }

        let rgTexture = DataTexture(
            data: Data(repeating: 128, count: 4),
            width: 2,
            height: 1,
            format: RGFormat,
            type: UnsignedByteType,
        )
        let rgMaterial = MeshStandardMaterial(parameters: .init(map: rgTexture))
        let rgScene = Scene()
        rgScene.add(Mesh(triangleGeometry(), rgMaterial))
        await #expect(throws: USDZExportError.unsupportedTextureFormat) {
            _ = try await USDZExporter().parseAsync(rgScene)
        }

        let emptyExporter = USDZExporter()
        emptyExporter.setTextureUtils(EmptyTextureUtils())
        await #expect(throws: USDZExportError.invalidDecompressedTexture) {
            _ = try await emptyExporter.parseAsync(compressedScene)
        }
    }
}

@MainActor
private final class StubTextureUtils: USDZTextureUtils {
    func decompress(_ texture: CompressedTexture) throws -> Texture {
        let pixels = Data(repeating: 255, count: 4 * 4 * 4)
        return Texture(.data(pixels, width: 2, height: 2, depth: 0))
    }
}

@MainActor
private final class EmptyTextureUtils: USDZTextureUtils {
    func decompress(_ texture: CompressedTexture) throws -> Texture {
        Texture()
    }
}
