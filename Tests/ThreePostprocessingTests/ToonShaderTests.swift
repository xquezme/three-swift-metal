import Testing
import ThreeCore
import ThreePostprocessing

@MainActor
@Suite("Toon shaders")
struct ToonShaderTests {
    @Test("Exposes uniforms and shader wrappers")
    func defaults() {
        let shader1 = ToonShader1()
        #expect(shader1.name == "ToonShader1")
        #expect(shader1.uniforms.count == 4)
        #expect(shader1.uniforms["uDirLightPos"] != nil)
        #expect(shader1.shader.fragmentShader.contains("uBaseColor"))
        #expect(shader1.fragmentShader.contains("colorspace_fragment"))

        let shader2 = ToonShader2()
        #expect(shader2.uniforms.count == 8)
        #expect(shader2.uniforms["uLineColor1"] != nil)
        #expect(shader2.fragmentShader.contains("uLineColor2"))

        let hatching = ToonShaderHatching()
        #expect(hatching.uniforms.count == 8)
        #expect(hatching.fragmentShader.contains("gl_FragCoord"))
        #expect(hatching.shader.vertexShader.contains("vNormal"))

        let dotted = ToonShaderDotted()
        #expect(dotted.uniforms.count == 5)
        #expect(dotted.uniforms["uLineColor1"] != nil)
        #expect(dotted.fragmentShader.contains("4.001"))
    }
}
