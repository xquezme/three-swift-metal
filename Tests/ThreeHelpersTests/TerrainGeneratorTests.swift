import Testing
import ThreeCore
import ThreeHelpers
import ThreeMath
import ThreeObjects

@MainActor
@Suite("TerrainGenerator")
struct TerrainGeneratorTests {
    @Test("Builds deterministic terrain and samples heights")
    func terrain() {
        let generator = TerrainGenerator(
            parameters: {
                var p = TerrainGenerator.Options()
                p.seed = 7
                p.size = 40
                p.segments = 16
                p.talusPasses = 2
                p.octaves = 2
                return p
            }()
        )
        let group = generator.build()
        #expect(group.name == "Terrain")
        #expect(group.children.count == 1)
        let mesh = group.children.first as? Mesh
        #expect(mesh != nil)
        let position = mesh?.geometry.attributes["position"]
        let normal = mesh?.geometry.attributes["normal"]
        let index = mesh?.geometry.index
        #expect(position?.count == 17 * 17)
        #expect(normal?.count == 17 * 17)
        #expect(index?.count == 16 * 16 * 6)
        #expect(generator.gridSize == 17)
        #expect(generator.minY <= generator.maxY)
        let centerHeight = generator.sampleHeight(0, 0)
        #expect(centerHeight.isFinite)
        let slope = generator.sampleSlope(0, 0)
        #expect(slope > 0 && slope <= 1.0001)
        let again = TerrainGenerator(parameters: generator.parameters)
        _ = again.build()
        #expect(again.minY == generator.minY && again.maxY == generator.maxY)
        #expect(again.sampleHeight(0, 0) == centerHeight)
        generator.dispose()
        #expect(generator.geometry == nil && generator.group == nil)
        #expect(generator.sampleHeight(0, 0) == centerHeight)
    }
}
