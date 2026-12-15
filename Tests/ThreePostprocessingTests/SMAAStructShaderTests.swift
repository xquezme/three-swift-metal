import Testing
import ThreeCore
import ThreePostprocessing

@MainActor
@Suite("SMAA struct shaders")
struct SMAAStructShaderTests {
    @Test("SMAA shader definitions expose defaults")
    func smaaDefaults() {
        let edges = SMAAEdgesShader()
        #expect(edges.name == "SMAAEdgesShader")
        #expect(edges.uniforms.count == 2)
        #expect(edges.fragmentShader.contains("tDiffuse"))
        #expect(edges.shader.name == "SMAAEdgesShader")
        let weights = SMAAWeightsShader()
        #expect(weights.name == "SMAAWeightsShader")
        #expect(weights.uniforms.count == 4)
        let blend = SMAABlendShader()
        #expect(blend.name == "SMAABlendShader")
        #expect(blend.uniforms.count == 3)
        #expect(blend.vertexShader.contains("gl_Position"))
    }
}
