import Testing
import ThreePostprocessing

@MainActor
@Suite("VelocityShader")
struct VelocityShaderTests {
    @Test("Defines velocity matrices and shader stages")
    func definesShader() {
        let shader = VelocityShader()
        #expect(shader.uniforms["modelMatrixPrev"] != nil)
        #expect(shader.uniforms["currentProjectionViewMatrix"] != nil)
        #expect(shader.uniforms["previousProjectionViewMatrix"] != nil)
        #expect(!shader.vertexShader.isEmpty)
        #expect(!shader.fragmentShader.isEmpty)
    }
}
