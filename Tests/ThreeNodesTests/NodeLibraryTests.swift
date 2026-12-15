import Testing
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeNodes
import ThreeTextures

/// Tests NodeLibrary material lookup, registration, and conversion.
@MainActor
@Suite("NodeLibrary")
struct NodeLibraryTests {
    @Test("fromMaterial returns node materials and instances unchanged")
    func fromMaterialReturnsNodeMaterials() {
        let library = NodeLibrary()
        let base = NodeMaterial()
        #expect(library.fromMaterial(base) === base)

        let instance = NodeMaterialInstance(base)
        #expect(library.fromMaterial(instance) === instance)
    }

    @Test("fromMaterial creates and copies a registered node material")
    func fromMaterialConvertsMeshBasicMaterial() throws {
        let library = NodeLibrary()
        library.addMaterial(MeshBasicNodeMaterial.self, materialClassType: "MeshBasicMaterial")

        let source = MeshBasicMaterial()
        source.color.setHex(0x00ff00)
        source.opacity = 0.5
        source.transparent = true
        source.defines = ["TEST_DEFINE": "1"]

        let converted = try #require(library.fromMaterial(source) as? MeshBasicNodeMaterial)
        #expect(converted !== source)
        #expect(converted.type == "MeshBasicNodeMaterial")
        #expect(converted.color == source.color)
        #expect(converted.opacity == 0.5)
        #expect(converted.transparent)
        #expect(converted.defines["TEST_DEFINE"] == "1")
        #expect(library.getMaterialNodeClass("MeshBasicMaterial") == MeshBasicNodeMaterial.self)
    }

    @Test("fromMaterial returns nil for an unregistered material type")
    func fromMaterialRejectsUnregisteredMaterial() {
        let library = NodeLibrary()
        #expect(library.getMaterialNodeClass("MeshBasicMaterial") == nil)
        #expect(library.fromMaterial(MeshBasicMaterial()) == nil)
        #expect(library.fromMaterial(Material()) == nil)
    }

    @Test("addMaterial ignores duplicate registrations")
    func addMaterialIgnoresDuplicates() {
        let library = NodeLibrary()
        library.addMaterial(MeshBasicNodeMaterial.self, materialClassType: "MeshBasicMaterial")
        library.addMaterial(NodeMaterial.self, materialClassType: "MeshBasicMaterial")
        #expect(library.getMaterialNodeClass("MeshBasicMaterial") == MeshBasicNodeMaterial.self)
    }

    @Test("tone mapping nodes register by constant")
    func toneMappingRegistration() {
        let library = NodeLibrary()
        library.addToneMapping({ color, _ in color }, 4)
        #expect(library.getToneMappingFunction(4) != nil)
        #expect(library.getToneMappingFunction(99) == nil)
    }
}
