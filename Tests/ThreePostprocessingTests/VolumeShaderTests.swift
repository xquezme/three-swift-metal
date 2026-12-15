import Testing
import ThreePostprocessing

@MainActor
@Suite("VolumeShader")
struct VolumeShaderTests {
    @Test("Defines volume render shader")
    func definesShader() {
        let shader = VolumeShader.volumeRenderShader1
        #expect(shader.uniforms["u_data"] != nil)
        #expect(!shader.vertexShader.isEmpty)
        #expect(!shader.fragmentShader.isEmpty)
    }
}
