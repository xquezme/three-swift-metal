import CoreGraphics
import Testing
import ThreeCore
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("PersonGenerator")
struct PersonGeneratorTests {
    @Test("Builds walk and stand person instances")
    func people() {
        let generator = PersonGenerator()
        #expect(PersonGenerator.defaults.height == 1.75)
        var placements: [Matrix4] = []
        for i in 0..<10 {
            var m = Matrix4()
            m.makeTranslation(CGFloat(i), 0, 0)
            placements.append(m)
        }
        let group = generator.build(placements)
        #expect(group.name == "People")
        let meshes = group.children.compactMap { $0 as? InstancedMesh }
        #expect(meshes.count == 2)
        #expect(meshes.reduce(0) { $0 + $1.count } == 10)
        #expect(meshes.allSatisfy { $0.name == "People" })
        #expect(meshes.allSatisfy { $0.geometry.attributes["personSeed"] != nil })
        #expect(meshes.allSatisfy { $0.geometry.attributes["partId"] != nil })
        #expect(generator.mesh === group)
        let rebuild = generator.build(placements)
        #expect(rebuild === group)
        generator.dispose()
        #expect(generator.mesh == nil && generator.material == nil && generator.geometries == nil)
    }
}
