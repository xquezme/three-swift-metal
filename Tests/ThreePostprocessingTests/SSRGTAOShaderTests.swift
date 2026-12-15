import Testing
import ThreeCore
import ThreePostprocessing
import ThreeTextures

@MainActor
@Suite("SSR and GTAO shaders")
struct SSRGTAOShaderTests {
    @Test("SSR shader family defaults")
    func ssrDefaults() {
        let ssr = SSRShader()
        #expect(ssr.name == "SSRShader")
        #expect(ssr.defines["MAX_STEP"] == "0")
        #expect(ssr.defines["FRESNEL"] == "true")
        #expect(ssr.uniforms.count == 13)
        #expect(ssr.fragmentShader.contains("tDiffuse"))
        #expect(ssr.shader.name == "SSRShader")
        let depth = SSRDepthShader()
        #expect(depth.name == "SSRDepthShader")
        #expect(depth.uniforms.count == 3)
        #expect(depth.defines["PERSPECTIVE_CAMERA"] == "1")
        let blur = SSRBlurShader()
        #expect(blur.name == "SSRBlurShader")
        #expect(blur.uniforms.count == 3)
        #expect(blur.fragmentShader.contains("coeCenter"))
    }

    @Test("GTAO shader family defaults and noise")
    func gtaoDefaults() {
        let gtao = GTAOShader()
        #expect(gtao.name == "GTAOShader")
        #expect(gtao.defines["SAMPLES"] == "16")
        #expect(gtao.uniforms.count == 16)
        #expect(gtao.fragmentShader.contains("tDepth"))
        #expect(gtao.shader.name == "GTAOShader")
        #expect(GTAODepthShader().name == "GTAODepthShader")
        #expect(GTAOBlendShader().name == "GTAOBlendShader")
        let noise = generateMagicSquareNoise(size: 4)
        #expect(noise.width == 5)
        #expect(noise.height == 5)
        #expect(noise.wrapS == RepeatWrapping)
        #expect(noise.wrapT == RepeatWrapping)
    }
}
