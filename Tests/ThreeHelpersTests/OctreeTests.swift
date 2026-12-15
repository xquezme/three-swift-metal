import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("Octree")
struct OctreeTests {
    private func depth(_ octree: Octree) -> Int {
        var result = 0
        for subtree in octree.subTrees {
            result = max(result, 1 + depth(subtree))
        }
        return result
    }

    @Test("maxLevel applies to recursive splits")
    func maxLevel() {
        let octree = Octree()
        octree.maxLevel = 1
        octree.fromGraphNode(Mesh(SphereGeometry(2, 12, 8), MeshBasicMaterial()))
        #expect(depth(octree) == 2)
        let ray = Ray(Vector3(0, 0, 5), Vector3(0, 0, -1))
        let result = octree.rayIntersect(ray)
        #expect(result != nil)
        #expect(abs((result?.distance ?? 0) - 3) < 1e-5)
    }

    @Test("trianglesPerLeaf applies to recursive splits")
    func trianglesPerLeaf() {
        let octree = Octree()
        octree.trianglesPerLeaf = 32
        octree.fromGraphNode(Mesh(SphereGeometry(2, 12, 8), MeshBasicMaterial()))
        #expect(depth(octree) == 2)
        let result = octree.rayIntersect(Ray(Vector3(0, 0, 5), Vector3(0, 0, -1)))
        #expect(result != nil)
        #expect(abs((result?.distance ?? 0) - 3) < 1e-5)
    }
}
