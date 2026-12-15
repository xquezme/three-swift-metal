import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeLoaders
import ThreeMaterials
import ThreeMath
import ThreeTextures

private let mtlFixture = """
    # test material library
    newmtl TestMaterial
    Ka 0.1 0.2 0.3
    Kd 0.5 0.25 0.75
    Ks 1 1 1
    Ke 0.2 0.1 0
    Ns 120
    d 0.4
    map_Kd -s 2 3 1 -o 0.5 0.25 0 textures/diffuse.png
    map_Ks textures/specular.png
    map_Ke textures/emissive.png
    norm textures/normal.png
    map_Bump -bm 0.5 textures/bump.png
    map_d textures/alpha.png
    disp -mm 2 0.5 textures/disp.png
    newmtl AlphaMaterial
    Kd 0.5 0.5 0.5
    d 0.6
    """

private final class RecordingMaterialCreator: MaterialCreator {
    var requestedURLs: [String] = []

    override func loadTexture(
        _ url: String,
        mapping: TextureMapping? = nil,
        onLoad: ((Texture) -> Void)? = nil,
        onProgress: ((Loader.Progress) -> Void)? = nil,
        onError: ((Error) -> Void)? = nil,
    ) -> Texture {
        requestedURLs.append(url)
        return Texture()
    }
}

private func srgbColor(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat) -> Color {
    var color = Color()
    color.setRGB(red, green, blue, SRGBColorSpace)
    return color
}

@MainActor
@Suite("MTLLoader")
struct MTLLoaderTests {
    @Test("Extending")
    func extending() {
        let object = MTLLoader()
        let base: Loader = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = MTLLoader()
        #expect(object.priority == "auto")
        #expect(object.path == "")
        #expect(object.materialOptions.side == FrontSide)
        #expect(object.materialOptions.wrap == RepeatWrapping)
        #expect(object.materialOptions.normalizeRGB == false)
        #expect(object.materialOptions.ignoreZeroRGBs == false)
    }

    @Test("parse material creator")
    func parseCreator() throws {
        let loader = MTLLoader()
        let creator = loader.parse(mtlFixture, "models/")
        #expect(creator.baseUrl == "models/")
        #expect(creator.materialsInfo.keys.sorted() == ["AlphaMaterial", "TestMaterial"])
        #expect(creator.materialsInfo["TestMaterial"]?["kd"] as? [CGFloat] == [0.5, 0.25, 0.75])
        #expect(
            creator.materialsInfo["TestMaterial"]?["map_kd"] as? String == "-s 2 3 1 -o 0.5 0.25 0 textures/diffuse.png"
        )

        let material = try #require(creator.create("TestMaterial") as? MeshPhongMaterial)
        #expect(material.name == "TestMaterial")
        #expect(material.side == FrontSide)
        #expect(material.color == srgbColor(0.5, 0.25, 0.75))
        #expect(material.specular == srgbColor(1, 1, 1))
        #expect(material.emissive == srgbColor(0.2, 0.1, 0))
        #expect(material.shininess == 120)
        #expect(abs(material.opacity - 0.4) < 0.0001)
        #expect(material.transparent == true)
        #expect(material.bumpScale == 0.5)
        #expect(material.displacementScale == 0.5)
        #expect(material.displacementBias == 2)

        let map = try #require(material.map)
        #expect(map.repeat == Vector2(2, 3))
        #expect(map.offset == Vector2(0.5, 0.25))
        #expect(map.wrapS == RepeatWrapping)
        #expect(map.wrapT == RepeatWrapping)
        #expect(map.colorSpace == SRGBColorSpace)
        #expect(material.specularMap != nil)
        #expect(material.emissiveMap?.colorSpace == SRGBColorSpace)
        #expect(material.normalMap != nil)
        #expect(material.bumpMap != nil)
        #expect(material.alphaMap != nil)
        #expect(material.displacementMap != nil)
        #expect(material.side == FrontSide)

        let alpha = try #require(creator.create("AlphaMaterial") as? MeshPhongMaterial)
        #expect(abs(alpha.opacity - 0.6) < 0.0001)
        #expect(alpha.transparent == true)
    }

    @Test("material creator resolves resource paths")
    func resourcePath() throws {
        let creator = RecordingMaterialCreator(baseUrl: "assets/", options: .init())
        creator.setMaterials([
            "Resolved": [
                "kd": [CGFloat(1), 0, 0],
                "map_kd": "textures/diffuse.png",
                "map_bump": "-bm 2 textures/bump.png",
                "map_ke": "https://example.com/emissive.png",
            ]
        ])
        let material = try #require(creator.create("Resolved") as? MeshPhongMaterial)
        #expect(
            creator.requestedURLs.sorted() == [
                "assets/textures/bump.png",
                "assets/textures/diffuse.png",
                "https://example.com/emissive.png",
            ]
        )
        #expect(material.bumpScale == 2)
        #expect(material.map?.colorSpace == SRGBColorSpace)
        #expect(material.bumpMap?.colorSpace != SRGBColorSpace)

        let loader = MTLLoader().setResourcePath("override/")
        let parsed = loader.parse(mtlFixture, "original/")
        #expect(parsed.baseUrl == "override/")

        let pathLoader = MTLLoader()
        let pathParsed = pathLoader.parse(mtlFixture, "original/")
        #expect(pathParsed.baseUrl == "original/")
    }

    @Test("material options")
    func materialOptions() throws {
        var options = MTLLoader.MaterialOptions(
            side: DoubleSide,
            wrap: ClampToEdgeWrapping,
            normalizeRGB: true,
            ignoreZeroRGBs: true,
            invertTrProperty: true,
        )
        let loader = MTLLoader()
        #expect(loader.setMaterialOptions(options) === loader)
        let creator = RecordingMaterialCreator(baseUrl: "", options: options)
        creator.setMaterials([
            "Options": [
                "kd": [CGFloat(255), 0, 0],
                "ks": [CGFloat(0), 0, 0],
                "ke": [CGFloat(0), 0, 1],
                "tr": "0.25",
                "map_kd": "diffuse.png",
            ]
        ])
        let material = try #require(creator.create("Options") as? MeshPhongMaterial)
        #expect(material.side == DoubleSide)
        #expect(material.color == srgbColor(1, 0, 0))
        #expect(material.specular == MeshPhongMaterial().specular)
        #expect(material.emissive == srgbColor(0, 0, 1))
        #expect(abs(material.opacity - 0.25) < 0.0001)
        #expect(material.transparent == true)
        #expect(material.map?.wrapS == ClampToEdgeWrapping)
        #expect(material.map?.wrapT == ClampToEdgeWrapping)

        options.invertTrProperty = false
        let plainCreator = RecordingMaterialCreator(baseUrl: "", options: options)
        plainCreator.setMaterials(["Plain": ["tr": "0.25"]])
        let plain = try #require(plainCreator.create("Plain") as? MeshPhongMaterial)
        #expect(abs(plain.opacity - 0.75) < 0.0001)
        #expect(plain.transparent == true)
    }

    @Test("preload, getAsArray, getIndex, and caching")
    func creatorLookup() {
        let creator = RecordingMaterialCreator(baseUrl: "", options: .init())
        creator.setMaterials([
            "First": ["kd": [CGFloat(1), 0, 0]],
            "Second": ["kd": [CGFloat(0), 1, 0]],
        ])
        let first = creator.create("First")
        #expect(creator.create("First") === first)
        creator.preload()
        #expect(creator.materials.count == 2)

        let array = creator.getAsArray()
        #expect(array.count == 2)
        #expect(creator.getIndex("First") == 0)
        #expect(creator.getIndex("Second") == 1)
        #expect(creator.getIndex("Missing") == nil)
        #expect(array[0] === creator.create("First"))
        #expect(array[1] === creator.create("Second"))
    }

    @Test("parse preserves declaration order")
    func declarationOrder() {
        let text = """
            newmtl B
            Kd 1 1 1
            newmtl A
            Kd 0 0 0
            """
        let creator = MTLLoader().parse(text)
        let array = creator.getAsArray()
        #expect((array[0] as? MeshPhongMaterial)?.name == "B")
        #expect((array[1] as? MeshPhongMaterial)?.name == "A")
        #expect(creator.getIndex("A") == 1)
    }

    @Test("load asynchronously")
    func loadAsync() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "model.mtl", data: Data(mtlFixture.utf8), in: directory)

        let loader = MTLLoader()
        let creator = try await loader.loadAsync(url.path) as? MaterialCreator
        #expect(creator?.materialsInfo.count == 2)
        #expect(creator?.baseUrl == LoaderUtils.extractUrlBase(url.path))
        let material = creator?.create("TestMaterial") as? MeshPhongMaterial
        #expect(material != nil)
    }

    @Test("load error")
    func loadError() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let missing = directory.appendingPathComponent("missing.mtl").path
        let loader = MTLLoader()
        await #expect(throws: LoaderError.self) {
            _ = try await loader.loadAsync(missing)
        }
    }
}
