import Testing
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeNodes

@MainActor
@Suite("BumpNormal")
struct BumpNormalTests {
    @Test("Emits screen-space derivative bump normal shader code")
    func emission() throws {
        let height = positionWorld().y
        let normal = bumpNormal(height)
        let material = MeshBasicNodeMaterial()
        material.colorNode = normal
        material.fragmentNode = vec4(normal, 1)
        let program = try material.buildShaderProgram()
        #expect(program.errors.isEmpty)
        #expect(program.source.contains("dfdx"))
        #expect(program.source.contains("dfdy"))
        #expect(program.source.contains("cross"))
        #expect(program.source.contains("dot"))
        #expect(program.source.contains("sign"))
        #expect(program.source.contains("abs"))
        #expect(program.source.contains("normalize"))
        #expect(program.source.contains("nViewPosition"))
        #expect(program.source.contains("nNormalView"))
    }
}
