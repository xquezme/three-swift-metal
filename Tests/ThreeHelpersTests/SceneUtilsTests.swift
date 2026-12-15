import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeObjects

@MainActor
@Suite("SceneUtils")
struct SceneUtilsTests {
    @Test("Creates a multi-material group and traverses scenes")
    func createsGroup() {
        let material = MeshBasicMaterial()
        let group = SceneUtils.createMultiMaterialObject(BoxGeometry(), [material, material])
        #expect(group.children.count == 2)
        #expect(SceneUtils.traverseGenerator(group).count == 3)
        let value = SceneUtils.reduceVertices(group, initialValue: 0) { total, _ in total + 1 }
        #expect(value == 48)
    }
}
