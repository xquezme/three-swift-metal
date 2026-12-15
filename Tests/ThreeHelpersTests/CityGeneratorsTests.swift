import CoreGraphics
import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMath
import ThreeObjects

@MainActor
@Suite("City generators")
struct CityGeneratorsTests {
    @Test("Builds instanced props from merged parts")
    func buildsGenerators() {
        var matrix = Matrix4()
        matrix.makeTranslation(1, 0, 2)
        let generators: [InstancedMeshGenerator] = [
            BenchGenerator(), HydrantGenerator(), StreetlightGenerator(), TrafficlightGenerator(), TrashcanGenerator(),
        ]
        for generator in generators {
            let mesh = generator.build([matrix])
            #expect(mesh.count == 1)
            #expect(mesh.name.isEmpty == false)
            #expect(mesh.geometry.index != nil)
            #expect(mesh.geometry.attributes["partId"] != nil)
            #expect(mesh.material.vertexColors == true)
            #expect(mesh.visible)
            generator.dispose()
            #expect(generator.mesh == nil)
        }
        let bench = BenchGenerator(parameters: ["length": CGFloat(2.4)])
        let empty = bench.build([])
        #expect(empty.count == 0)
        #expect(empty.visible == false)
        _ = bench.build([matrix, matrix])
        #expect(bench.mesh?.count == 2)
        bench.dispose()
        #expect(BenchGenerator.defaults["length"] == 1.8)
        #expect(HydrantGenerator.defaults["radius"] == 0.13)
        #expect(StreetlightGenerator.defaults["height"] == 9)
        #expect(TrafficlightGenerator.defaults["reach"] == 5.5)
        #expect(TrashcanGenerator.defaults["height"] == 0.8)
    }

    @Test("Part helper tags vertices and indexes geometry")
    func partHelper() {
        let geometry = CityGeneratorUtils.part(BoxGeometry(1, 1, 1), 3)
        let partId = geometry.attributes["partId"] as? BufferAttribute
        #expect(partId?.count == geometry.attributes["position"]?.count)
        #expect(partId?.getX(0) == 3)
        #expect(geometry.index != nil)
    }
    @Test("Builds sidewalk and street tree instances")
    func buildsSidewalkAndTrees() {
        var matrix = Matrix4()
        matrix.makeTranslation(2, 0, 3)
        let sidewalk = SidewalkGenerator()
        let group = sidewalk.build([matrix])
        #expect(group.name == "Sidewalk")
        #expect(group.children.count == 2)
        let sidewalkMeshes = group.children.compactMap { $0 as? InstancedMesh }
        #expect(sidewalkMeshes.count == 2)
        #expect(sidewalkMeshes.allSatisfy { $0.count == 1 && !$0.castShadow })
        #expect(sidewalkMeshes.first?.geometry.attributes["position"] != nil)
        sidewalk.dispose()
        #expect(sidewalk.mesh == nil)
        #expect(SidewalkGenerator.defaults["width"] == 90)

        let trees = StreetTreeGenerator()
        let mesh = trees.build([matrix])
        #expect(mesh.name == "StreetTrees")
        #expect(mesh.count == 1)
        #expect(mesh.geometry.attributes["partId"] != nil)
        #expect(mesh.geometry.attributes["color"] != nil)
        #expect(mesh.material.vertexColors == true)
        trees.dispose()
        #expect(StreetTreeGenerator.defaults["trunkHeight"] == 2.6)
    }
}
