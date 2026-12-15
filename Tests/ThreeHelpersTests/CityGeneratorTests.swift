import Testing
import ThreeCore
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("CityGenerator")
struct CityGeneratorTests {
    @Test("Builds city blocks, towers, and proxy")
    func city() {
        var options = CityGenerator.Options()
        options.seed = 9
        options.street = 10
        options.lot = 14
        options.lotsX = 1
        options.lotsZ = 1
        options.blocksX = 1
        options.blocksZ = 1
        options.sidewalkWidth = 2
        let city = CityGenerator(parameters: options)
        #expect(city.layout.blockW == 14)
        #expect(city.layout.blockD == 14)
        #expect(city.layout.cityW == 14)
        #expect(city.layout.innerLotX == 10)
        let group = city.build()
        #expect(group.name == "City")
        #expect(city.towers.count == 1)
        #expect(city.generators.count == 1)
        #expect(group.children.contains { $0.name == "Road" })
        #expect(group.children.contains { $0.name == "Sidewalk" })
        #expect(group.children.contains { $0.name == "Skyscraper" })
        let proxy = city.buildProxy()
        #expect(proxy.name == "CityProxy")
        #expect(proxy.count == 1)
        #expect(proxy.material is MeshStandardMaterial)
        let buildingMaterial = createBuildingMaterial(layout: city.layout, seed: 9)
        #expect(buildingMaterial.name == "CityBuildingMaterial")
        let roadMaterial = createRoadMaterial(layout: city.layout)
        #expect(roadMaterial.name == "CityRoadMaterial")
        city.dispose()
        #expect(city.group == nil && city.towers.isEmpty && city.generators.isEmpty)
    }
}
