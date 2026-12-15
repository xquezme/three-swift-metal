import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeMath
import ThreeNodes

@MainActor
@Suite("TSLDisplayColorNodes")
struct TSLDisplayColorTests {
    @Test("Sepia, circle, and bleach nodes build")
    func colorNodes() throws {
        let color = vec4(vec3(float(0.5)), float(1))
        let m1 = NodeMaterial()
        m1.colorNode = sepia(color).xyz
        #expect(try !m1.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).source.isEmpty)

        let c = circle(float(1), float(0.5), uv())
        let m2 = NodeMaterial()
        m2.colorNode = vec3(c)
        let p2 = try m2.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(!p2.source.isEmpty)

        let m3 = NodeMaterial()
        m3.colorNode = bleach(color).xyz
        let p3 = try m3.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(!p3.source.isEmpty)
    }
}
