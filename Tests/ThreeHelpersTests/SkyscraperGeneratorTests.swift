import Testing
import ThreeCore
import ThreeHelpers
import ThreeMaterials
import ThreeMath

@MainActor
@Suite("SkyscraperGenerator")
struct SkyscraperGeneratorTests {
    @Test("Builds tower geometry and building palette material")
    func towers() {
        #expect(buildingPalette.count == 17)
        let color = pickBuildingColor(35)
        #expect(buildingPalette.contains(color))
        #expect(pickBuildingColor(35) == color)

        var options = SkyscraperGenerator.Options()
        options.seed = 12
        options.totalHeight = 40
        options.floorHeight = 4
        options.width = 12
        options.depth = 10
        let generator = SkyscraperGenerator(parameters: options)
        let mesh = generator.build()
        #expect(mesh.name == "Skyscraper")
        #expect(mesh.geometry.attributes["position"] != nil)
        #expect(mesh.geometry.attributes["partId"] != nil)
        #expect(mesh.geometry.boundingBox != nil)
        #expect(mesh.geometry.boundingBox?.max.y ?? 0 >= 40)
        #expect(mesh.geometry.boundingBox?.min.y ?? -1 >= 0)
        #expect(mesh.material is MeshStandardMaterial)
        #expect(generator.mesh === mesh)
        let rebuilt = generator.rebuild()
        #expect(rebuilt !== mesh)
        #expect(rebuilt.name == "Skyscraper")
        generator.dispose()
        #expect(generator.mesh == nil)
        let customMaterial = createSkyscraperMaterial(buildingBase: Color(0x112233))
        #expect(customMaterial.color.getHex() == 0x112233)
    }
}
