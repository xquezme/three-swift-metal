import Testing
import ThreeCore
import ThreeHelpers
import ThreeMaterials

@MainActor
@Suite("CSMShader")
struct CSMShaderTests {
    @Test("Exposes cascade chunks, defines, and light material")
    func shader() {
        #expect(CSMShader.lightsFragment.contains("CSM_cascades"))
        #expect(CSMShader.shader["USE_CSM"] == "1")
        #expect(CSMShader.shader["CSM_CASCADES"] == "3")
        let material = CSMShader.lightMaterial(["CSM_CASCADES": "4"])
        #expect(material.name == "CSMShader.lightMaterial")
        #expect(material.defines["CSM_CASCADES"] == "4")
        #expect(material.defines["USE_CSM"] == "1")
        #expect(material.uniforms["diffuse"] != nil)
        #expect(material.vertexShader.contains("gl_Position"))
        #expect(material.fragmentShader.contains("diffuse"))
    }
}
