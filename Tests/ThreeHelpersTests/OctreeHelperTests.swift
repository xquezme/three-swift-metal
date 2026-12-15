import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMath
import ThreeObjects

@MainActor
@Suite("OctreeHelper")
struct OctreeHelperTests {
    @Test("Builds box edge geometry for the octree")
    func buildsEdges() {
        let octree = Octree()
        octree.maxLevel = 1
        octree.fromGraphNode(Mesh(SphereGeometry(1, 8, 6)))
        let helper = OctreeHelper(octree: octree)
        let position = helper.geometry.getAttribute("position") as? BufferAttribute
        let count = position?.count ?? 0
        #expect(count > 0)
        #expect(count % 24 == 0)
        helper.dispose()
    }
}
