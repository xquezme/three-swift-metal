import Testing
import ThreeCore
import ThreeHelpers
import ThreeMaterials
import ThreeMath

@MainActor
@Suite("TreeGenerator")
struct TreeGeneratorTests {
    @Test("Builds deterministic tree geometry")
    func trees() {
        let generator = TreeGenerator()
        let tree = generator.setSeed(1).setLevels(2).build()
        #expect(tree.name == "Tree")
        let position = tree.geometry.attributes["position"]
        let normal = tree.geometry.attributes["normal"]
        let index = tree.geometry.index
        #expect((position?.count ?? 0) > 0)
        #expect(position?.count == normal?.count)
        #expect((index?.count ?? 0) % 3 == 0)
        #expect(tree.geometry.boundingSphere != nil)
        #expect(tree.material is MeshStandardMaterial)
        if let material = tree.material as? MeshStandardMaterial {
            #expect(material.roughness == 0.95)
            #expect(material.metalness == 0)
        }

        let again = TreeGenerator().setSeed(1).setLevels(2).build()
        #expect(again.geometry.attributes["position"]?.array.toArray() == position?.array.toArray())
        let different = TreeGenerator().setSeed(2).setLevels(2).build()
        #expect(different.geometry.attributes["position"]?.array.toArray() != position?.array.toArray())

        let customMaterial = createTreeMaterial(TreeMaterialParameters(barkColor: Color(0x123456)))
        #expect(customMaterial.roughness == 0.95)
        #expect(customMaterial.color.getHex() == 0x123456)
        let scheduled = TreeGenerator(material: customMaterial).setLevels(1).setTrunkLength(4).setTrunkRadius(0.3)
            .setRadialSegments(4).build()
        #expect(scheduled.material === customMaterial)
        #expect(scheduled.geometry.attributes["position"]!.count > 0)
    }
}
