import Testing
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeObjects

@MainActor
@Suite("ColorEnvironment")
struct ColorEnvironmentTests {
    @Test("Creates a named scene with a colored back-side sphere")
    func defaults() {
        let environment = ColorEnvironment(0xff0000)
        #expect(environment.name == "ColorEnvironment")
        #expect(environment.children.count == 1)
        let mesh = environment.children[0] as! Mesh
        #expect(mesh.geometry is SphereGeometry)
        let material = mesh.material as! MeshBasicMaterial
        #expect(material.color.getHex() == 0xff0000)
        #expect(material.side == BackSide)
        environment.dispose()
    }
}
