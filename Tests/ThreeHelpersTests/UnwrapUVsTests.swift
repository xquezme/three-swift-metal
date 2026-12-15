import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("unwrapUVs")
struct UnwrapUVsTests {
    @Test("Generates packed atlas UVs for meshes")
    func unwrap() {
        let root = Group()
        let box = Mesh(BoxGeometry(2, 2, 2), MeshBasicMaterial())
        root.add(box)
        let nested = Group()
        nested.position.x = 4
        let box2 = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
        nested.add(box2)
        root.add(nested)
        root.updateMatrixWorld(true)
        let result = unwrapUVs(root, options: UnwrapUVsOptions(attribute: "uv1", resolution: 256, padding: 2))
        #expect(result != nil)
        #expect(result?.attribute == "uv1")
        #expect(result?.charts.count == 2)
        #expect(result?.meshes.count == 2)
        #expect(box.geometry.attributes["uv1"] != nil)
        #expect(box2.geometry.attributes["uv1"] != nil)
        let uv = box.geometry.attributes["uv1"] as? BufferAttribute
        #expect(uv?.count == box.geometry.attributes["position"]?.count)
        let values = uv?.array.toArray() ?? []
        #expect(values.allSatisfy { $0 >= 0 && $0 <= 1 })
        #expect(values.contains { $0 > 0 })
        #expect(unwrapUVs(root, options: UnwrapUVsOptions(resolution: 1)) == nil)
        let empty = unwrapUVs(Group())
        #expect(empty?.charts.isEmpty == true)
        let custom = unwrapUVs(root, options: UnwrapUVsOptions(attribute: "uv", padding: 0))
        #expect(custom?.charts.count == 2)
        #expect(box.geometry.attributes["uv"] != nil)
    }
}
