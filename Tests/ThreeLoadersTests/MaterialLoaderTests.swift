import Foundation
import Testing
import ThreeCore
import ThreeLoaders
import ThreeMaterials
import ThreeMath
import ThreeTextures

private final class CustomLoaderTestMaterial: Material {
    public required init() {
        super.init()
        type = "CustomLoaderTestMaterial"
    }
}

@MainActor
@Suite("MaterialLoader")
struct MaterialLoaderTests {
    @Test("Extending")
    func extending() {
        let object = MaterialLoader()
        let base: Loader = object
        #expect(base === object)
    }

    @Test("textures")
    func textures() {
        let actual = MaterialLoader().textures
        let expected: [String: Texture] = [:]
        #expect(actual.count == expected.count)
    }

    @Test("Instancing")
    func instancing() {
        let object = MaterialLoader()
        #expect(object.priority == "auto")
        #expect(object.path == "")
    }

    @Test("parse round-trip")
    func parseRoundTrip() {
        let texture = Texture()
        texture.name = "map"
        let source = MeshStandardMaterial()
        source.name = "standard"
        source.color.setHex(0x00ff00)
        source.roughness = 0.4
        source.metalness = 0.6
        source.opacity = 0.5
        source.transparent = true
        source.map = texture
        let json = source.toJSON()
        let textures = [texture.uuid: texture]

        let loader = MaterialLoader().setTextures(textures)
        let material = loader.parse(json)
        guard let standard = material as? MeshStandardMaterial else {
            Issue.record("Expected MeshStandardMaterial")
            return
        }
        #expect(standard.uuid == source.uuid)
        #expect(standard.name == "standard")
        #expect(standard.color == Color(0x00ff00))
        #expect(standard.roughness == 0.4)
        #expect(standard.metalness == 0.6)
        #expect(standard.opacity == 0.5)
        #expect(standard.transparent == true)
        #expect(standard.map === texture)
        #expect(standard.type == "MeshStandardMaterial")
    }

    @Test("createMaterialFromType and registerMaterial")
    func createAndRegister() {
        let basic = MaterialLoader.createMaterialFromType("MeshBasicMaterial")
        #expect(basic is MeshBasicMaterial)
        let unknown = MaterialLoader.createMaterialFromType("UnknownMaterial")
        #expect(type(of: unknown) == Material.self)

        MaterialLoader.registerMaterial("CustomLoaderTestMaterial", CustomLoaderTestMaterial.self)
        let custom = MaterialLoader.createMaterialFromType("CustomLoaderTestMaterial")
        #expect(custom is CustomLoaderTestMaterial)
        let parsed = MaterialLoader().parse(["type": "CustomLoaderTestMaterial"])
        #expect(parsed is CustomLoaderTestMaterial)
    }

    @Test("load material JSON")
    func loadMaterialJSON() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let source = MeshBasicMaterial()
        source.color.setHex(0x123456)
        source.opacity = 0.25
        source.transparent = true
        let data = try JSONSerialization.data(withJSONObject: source.toJSON())
        let url = try writeTemporaryFile(name: "material.json", data: data, in: directory)

        let loader = MaterialLoader()
        let loaded = try await loader.loadAsync(url.path) as? MeshBasicMaterial
        #expect(loaded?.uuid == source.uuid)
        #expect(loaded?.color == Color(0x123456))
        #expect(loaded?.opacity == 0.25)
        #expect(loaded?.transparent == true)
    }

    @Test("load error")
    func loadError() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "broken.json", data: Data("not json".utf8), in: directory)

        let loader = MaterialLoader()
        await #expect(throws: LoaderError.self) {
            _ = try await loader.loadAsync(url.path)
        }
    }
}
