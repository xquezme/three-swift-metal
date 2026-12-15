import CoreGraphics
import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("Vertex attribute helpers")
struct VertexAttributeHelperTests {
    private func makeNormalMesh() -> Mesh {
        let geometry = BoxGeometry()
        let material = MeshBasicMaterial(parameters: .init(color: 0xffffff))
        let mesh = Mesh(geometry, material)
        mesh.position.set(1, 2, 3)
        return mesh
    }

    @Test("VertexNormalsHelper builds normal segments")
    func normalsHelper() {
        let mesh = makeNormalMesh()
        let helper = VertexNormalsHelper(mesh, 2, 0xff0000)
        #expect(helper.type == "VertexNormalsHelper")
        #expect(helper.isVertexNormalsHelper)
        #expect(helper.object === mesh)
        #expect(helper.size == 2)
        #expect(geometryAttributeValues(helper.geometry, "position").count == 24 * 2 * 3)
        helper.update()
        helper.dispose()
        let defaults = VertexNormalsHelper()
        #expect(defaults.size == 1)
    }

    @Test("VertexTangentsHelper builds tangent segments")
    func tangentsHelper() {
        let geometry = BoxGeometry()
        var tangents = [CGFloat](
            repeating: 0,
            count: (geometry.getAttribute("position") as! BufferAttribute).count * 4,
        )
        for i in 0..<(geometry.getAttribute("position") as! BufferAttribute).count {
            let offset = i * 4
            tangents[offset] = 1
            tangents[offset + 1] = 0
            tangents[offset + 2] = 0
            tangents[offset + 3] = 1
        }
        geometry.setAttribute("tangent", Float32BufferAttribute(tangents, 4))
        let material = MeshBasicMaterial(parameters: .init(color: 0xffffff))
        let mesh = Mesh(geometry, material)
        let helper = VertexTangentsHelper(mesh, 1, 0x00ffff)
        #expect(helper.type == "VertexTangentsHelper")
        #expect(helper.object === mesh)
        #expect(geometryAttributeValues(helper.geometry, "position").count == 24 * 2 * 3)
        helper.update()
        helper.dispose()
        let defaults = VertexTangentsHelper()
        #expect(defaults.size == 1)
    }
}
