import Testing
import ThreeCore
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("CarGenerator")
struct CarGeneratorTests {
    @Test("Builds typed car instances and paint colors")
    func cars() {
        let generator = CarGenerator()
        #expect(CarGenerator.taxiColor == 0xF5C518)
        var matrix = Matrix4()
        matrix.makeTranslation(3, 0, 4)
        let entries: [CarGenerator.Car] = [
            .init(color: Color(0xF5C518), matrix: matrix),
            .init(color: Color(0xff0000)),
            .init(color: Color(0x00ff00)),
            .init(color: Color(0x0000ff)),
        ]
        let group = generator.build(entries)
        #expect(group.name == "Cars")
        let meshes = group.children.compactMap { $0 as? InstancedMesh }
        #expect(!meshes.isEmpty)
        #expect(meshes.reduce(0) { $0 + $1.count } == 4)
        #expect(meshes.allSatisfy { $0.name == "Car" })
        #expect(meshes.allSatisfy { $0.geometry.attributes["paintColor"] != nil })
        #expect(meshes.contains { $0.material is MeshStandardMaterial })
        #expect(generator.geometries.count == meshes.count)
        #expect(generator.materials.count == meshes.count)
        let rebuild = generator.build(entries)
        #expect(rebuild === group)
        generator.dispose()
        #expect(generator.mesh == nil)
    }
}
