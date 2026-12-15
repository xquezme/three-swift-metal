import Testing
import ThreeCore
import ThreePostprocessing

@MainActor
@Suite("Volume render shader")
struct VolumeRenderShaderTests {
    @Test("Volume shader defaults")
    func volumeDefaults() {
        let shader = VolumeRenderShader1()
        #expect(shader.name == "VolumeRenderShader1")
        #expect(shader.uniforms.count == 6)
        #expect(shader.uniforms["u_data"] != nil)
        #expect(shader.fragmentShader.contains("u_cmdata"))
        #expect(shader.shader.name == "VolumeRenderShader1")
    }
}
