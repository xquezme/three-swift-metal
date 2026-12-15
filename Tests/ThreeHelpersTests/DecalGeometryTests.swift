import CoreGraphics
import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("DecalGeometry")
struct DecalGeometryTests {
    @Test("Projects a decal onto a plane")
    func projectsOntoPlane() {
        let mesh = Mesh(PlaneGeometry(2, 2), MeshBasicMaterial())
        mesh.updateMatrixWorld()
        let geometry = DecalGeometry(
            mesh,
            Vector3(0, 0, 0),
            Euler(0, 0, 0),
            Vector3(1, 1, 1),
        )
        #expect(geometry.isDecalGeometry)
        #expect(geometry.type == "DecalGeometry")
        let position = geometry.getAttribute("position") as? BufferAttribute
        let uv = geometry.getAttribute("uv") as? BufferAttribute
        let normal = geometry.getAttribute("normal") as? BufferAttribute
        #expect(position?.count == 24)
        #expect(uv?.count == 24)
        #expect(normal?.count == 24)
        #expect(abs((position?.getX(0) ?? 0) + 0.5) < 1e-5)
        #expect(abs((position?.getY(0) ?? 0) + 1.0 / 3.0) < 1e-5)
        #expect(abs((position?.getZ(0) ?? 0)) < 1e-5)
        #expect(abs((position?.getX(1) ?? 0) - 0.125) < 1e-5)
        #expect(abs((position?.getY(1) ?? 0) - 0.5) < 1e-5)
        #expect(abs((uv?.getX(0) ?? -1) - 0) < 1e-5)
        #expect(abs((uv?.getY(0) ?? -1) - 0.16666667) < 1e-5)
        #expect(abs((uv?.getX(1) ?? -1) - 0.625) < 1e-5)
        #expect(abs((uv?.getY(1) ?? -1) - 1) < 1e-5)
        for index in 0..<(normal?.count ?? 0) {
            #expect(abs((normal?.getX(index) ?? 0)) < 1e-6)
            #expect(abs((normal?.getY(index) ?? 0)) < 1e-6)
            #expect(abs((normal?.getZ(index) ?? 1) - 1) < 1e-6)
        }
    }

    @Test("Omits normals when the source geometry has none")
    func omitsNormals() {
        let source = PlaneGeometry(2, 2)
        source.deleteAttribute("normal")
        let mesh = Mesh(source, MeshBasicMaterial())
        mesh.updateMatrixWorld()
        let geometry = DecalGeometry(mesh, Vector3(), Euler(), Vector3(1, 1, 1))
        #expect(geometry.getAttribute("position")?.count == 24)
        #expect(geometry.getAttribute("normal") == nil)
    }

    @Test("Uses the mesh world matrix and projector transform")
    func transforms() {
        let mesh = Mesh(PlaneGeometry(2, 2), MeshBasicMaterial())
        mesh.position.set(0, 0, 1)
        mesh.updateMatrixWorld()
        let geometry = DecalGeometry(
            mesh,
            Vector3(0, 0, 1),
            Euler(0, 0, 0),
            Vector3(1, 1, 2),
        )
        let position = geometry.getAttribute("position") as? BufferAttribute
        let count = position?.count ?? 0
        #expect(count > 0)
        for index in 0..<count {
            #expect(abs((position?.getZ(index) ?? 0) - 1) < 1e-4)
        }
        let rotated = DecalGeometry(
            mesh,
            Vector3(0, 0, 1),
            Euler(0, CGFloat.pi / 2, 0),
            Vector3(1, 1, 2),
        )
        #expect((rotated.getAttribute("position")?.count ?? 0) > 0)
    }

    @Test("Decal vertex clones values")
    func decalVertex() {
        let vertex = DecalVertex(Vector3(1, 2, 3), Vector3(0, 1, 0))
        let clone = vertex.clone()
        #expect(clone == vertex)
        #expect(clone.position.x == 1)
        #expect(clone.normal?.y == 1)
        let plain = DecalVertex(Vector3(4, 5, 6))
        #expect(plain.normal == nil)
        #expect(plain.clone() == plain)
    }
}
