import Testing
import ThreePostprocessing

@MainActor
@Suite("SMAAShader")
struct SMAAShaderTests {
    @Test("Defines edge, weight, and blend shaders")
    func definesShaders() {
        #expect(!SMAAShader.edges.vertexShader.isEmpty)
        #expect(!SMAAShader.weights.fragmentShader.isEmpty)
        #expect(!SMAAShader.blend.fragmentShader.isEmpty)
    }
}
