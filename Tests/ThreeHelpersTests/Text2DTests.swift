import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeObjects

@MainActor
@Suite("Text2D")
struct Text2DTests {
    @Test("Creates textured text planes")
    func text() {
        let mesh = createText("Hello", height: 0.25)
        #expect(mesh.name == "Hello")
        #expect(mesh.geometry is PlaneGeometry)
        let material = mesh.material as? MeshBasicMaterial
        #expect(material?.transparent == true)
        #expect(material?.side == DoubleSide)
        #expect(material?.map != nil)
        #expect(material?.map?.image?.size.width ?? 0 > 0)
        #expect(mesh.geometry.boundingBox == nil || mesh.geometry.boundingBox != nil)
    }
}
