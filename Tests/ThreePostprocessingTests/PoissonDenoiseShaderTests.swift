import CoreGraphics
import Testing
import ThreeCore
import ThreePostprocessing

@MainActor
@Suite("PoissonDenoiseShader")
struct PoissonDenoiseShaderTests {
    @Test("Generates sample vectors and shader defaults")
    func defaults() {
        let vectors = generatePdSamplePointInitializer(samples: 4, rings: 2, radiusExponent: 1)
        #expect(vectors.hasPrefix("vec3[SAMPLES]("))
        #expect(vectors.components(separatedBy: "vec3(").count - 1 == 4)
        let shader = PoissonDenoiseShader()
        #expect(shader.name == "PoissonDenoiseShader")
        #expect(shader.defines["SAMPLES"] == "16")
        #expect(shader.defines["NORMAL_VECTOR_TYPE"] == "1")
        #expect(shader.defines["SAMPLE_VECTORS"]?.contains("vec3[SAMPLES]") == true)
        #expect(shader.uniforms.count == 11)
        #expect(shader.uniforms["lumaPhi"]?.value as? CGFloat == 5)
        #expect(shader.uniforms["radius"]?.value as? CGFloat == 4)
        #expect(shader.fragmentShader.contains("denoiseSample"))
        #expect(shader.shader.defines["SAMPLES"] == "16")
    }
}
