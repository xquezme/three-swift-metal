import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("Sculptor")
struct SculptorTests {
    @Test("Picks, strokes, tracks tools, and syncs geometry")
    func sculpt() throws {
        let geometry = BoxGeometry(2, 2, 2)
        geometry.computeVertexNormals()
        let material = MeshBasicMaterial()
        let mesh = Mesh(geometry, material)
        let scene = Scene()
        scene.add(mesh)
        let camera = PerspectiveCamera(50, 1, 0.1, 100)
        camera.position.set(0, 0, 5)
        try camera.lookAt(Vector3())
        camera.updateMatrixWorld()
        let sculptor = Sculptor(mesh: mesh, camera: camera)
        sculptor.setViewportRect(CGRect(x: 0, y: 0, width: 100, height: 100))
        #expect(sculptor.getTool() == "clay")
        #expect(sculptor.getSize() == 50)
        #expect(sculptor.getStrength() == 0.5)
        #expect(!sculptor.getNegative())
        #expect(sculptor.getDetail() == 0.75)
        #expect(sculptor.setSize(40).getSize() == 40)
        #expect(sculptor.setStrength(0.8).getStrength() == 0.8)
        #expect(sculptor.setNegative(true).getNegative())
        #expect(sculptor.setDetail(0.25).getDetail() == 0.25)
        #expect(sculptor.setDetail(0).getDetail() == 0)
        #expect(sculptor.setTool("brush").getTool() == "brush")

        var start = 0
        var change = 0
        var end = 0
        sculptor.addEventListener("start") { _ in start += 1 }
        sculptor.addEventListener("change") { _ in change += 1 }
        sculptor.addEventListener("end") { _ in end += 1 }

        let ray = Ray(Vector3(0, 0, 5), Vector3(0, 0, -1))
        #expect(sculptor.pickFromRay(ray, worldRadius: 1))
        #expect(sculptor.hasHit())
        var point = Vector3()
        var normal = Vector3()
        sculptor.getHitPoint(&point)
        sculptor.getHitNormal(&normal)
        #expect(abs(point.z - 1) < 0.01)
        #expect(abs(normal.z - 1) < 0.01)
        #expect(sculptor.getWorldRadius() > 0)

        let before = mesh.geometry.attributes["position"]?.array.toArray() ?? []
        #expect(sculptor.strokeFromRay(ray, worldRadius: 1))
        #expect(sculptor.isSculpting())
        let after = mesh.geometry.attributes["position"]?.array.toArray() ?? []
        #expect(before.count == after.count)
        sculptor.setTool("inflate")
        #expect(sculptor.strokeFromRay(ray, worldRadius: 1))
        sculptor.endStroke()
        sculptor.endStroke()
        #expect(!sculptor.isSculpting())
        #expect(start == 1)
        #expect(end == 1)
        #expect(change >= 2)
        #expect(sculptor.pickFromPointer(50, 50))

        let copy = sculptor.getGeometry()
        #expect(copy.attributes["position"]?.count == before.count / 3)
        #expect(copy.index != nil)
        sculptor.disconnect()
        #expect(!sculptor.hasHit())
        sculptor.dispose()
    }
}
