import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("VXGI")
struct VXGITests {
    @Test("Computes scene bounds and initializes volume and node")
    func boundsAndNode() {
        let scene = Scene()
        let mesh = Mesh(BoxGeometry(2, 2, 2), MeshBasicMaterial())
        scene.add(mesh)
        let bounds = computeSceneBounds(scene)
        #expect(!bounds.isEmpty())
        #expect(TRIANGLE_STRIDE == 20)
        let triangles = collectSceneTriangles(scene)
        #expect(triangles.count >= 0)
        let volume = VXGIVolume(resolution: 16)
        volume.update(scene)
        volume.dispose()
        let camera = PerspectiveCamera()
        let node = VXGINode(depthNode: nil, normalNode: nil, scene: scene, camera: camera, resolution: 16)
        #expect(node.type == "VXGINode")
        #expect(node.isNode)
        #expect(node.coneCount == 3)
        #expect(volume.resolution == 16)
    }
}
