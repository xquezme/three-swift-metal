import Testing
import ThreeCore
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("ForestGenerator")
struct ForestGeneratorTests {
    @Test("Builds deterministic instanced forest on terrain")
    func forest() {
        var terrainOptions = TerrainGenerator.Options()
        terrainOptions.seed = 3
        terrainOptions.size = 200
        terrainOptions.segments = 8
        terrainOptions.talusPasses = 1
        terrainOptions.octaves = 1
        let terrain = TerrainGenerator(parameters: terrainOptions)
        _ = terrain.build()

        var options = ForestGenerator.Options()
        options.seed = 5
        options.count = 50
        options.altitudeMin = 0
        options.altitudeMax = 1
        options.minSlope = 0
        options.detail = 0
        let forest = ForestGenerator(parameters: options)
        let group = forest.build(terrain: terrain)
        #expect(group.name == "Forest")
        #expect(group.children.count == 1)
        let mesh = group.children.first as? InstancedMesh
        #expect(mesh != nil)
        #expect((mesh?.count ?? 0) > 0 && (mesh?.count ?? 0) <= 50)
        #expect(mesh?.geometry.attributes["cull"] != nil)
        #expect(mesh?.geometry.attributes["region"] != nil)
        #expect(mesh?.geometry.attributes["ao"] != nil)
        #expect(mesh?.geometry.attributes["normal"] != nil)
        #expect(forest.mesh === mesh)
        forest.setCameraPosition(Vector3(1, 2, 3))

        let material = createForestMaterial(from: 100, to: 200)
        #expect(material.roughness == 0.88)
        #expect(material.metalness == 0)

        let again = ForestGenerator(parameters: options)
        let againGroup = again.build(terrain: terrain)
        let againMesh = againGroup.children.first as? InstancedMesh
        #expect(againMesh?.count == mesh?.count)
        forest.dispose()
        #expect(forest.mesh == nil && forest.group == nil)
    }
}
