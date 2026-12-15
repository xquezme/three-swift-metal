import CoreGraphics
import Testing
import ThreeCore
import ThreePostprocessing
import ThreeTextures

@MainActor
@Suite("SSAOShader")
struct SSAOShaderTests {
    @Test("Defines uniforms and shader defaults")
    func ssaoDefaults() {
        let shader = SSAOShader()
        #expect(shader.name == "SSAOShader")
        #expect(shader.defines["PERSPECTIVE_CAMERA"] == "1")
        #expect(shader.defines["KERNEL_SIZE"] == "32")
        let expectedKeys = [
            "tNormal", "tDepth", "tNoise", "kernel", "cameraNear", "cameraFar",
            "resolution", "cameraProjectionMatrix", "cameraInverseProjectionMatrix",
            "kernelRadius", "minDistance", "maxDistance",
        ]
        for key in expectedKeys {
            #expect(shader.uniforms[key] != nil)
        }
        #expect((shader.uniforms["kernelRadius"]?.value as? CGFloat) == 8)
        #expect((shader.uniforms["minDistance"]?.value as? CGFloat) == 0.005)
        #expect((shader.uniforms["maxDistance"]?.value as? CGFloat) == 0.05)
        #expect(shader.vertexShader.contains("vUv = uv;"))
        #expect(shader.fragmentShader.contains("#include <packing>"))
        #expect(shader.fragmentShader.contains("getViewPosition"))
        #expect(shader.fragmentShader.contains("mat3 kernelMatrix = mat3( tangent, bitangent, viewNormal );"))
    }

    @Test("Defines depth and blur shader defaults")
    func depthAndBlurDefaults() {
        let depth = SSAODepthShader()
        #expect(depth.name == "SSAODepthShader")
        #expect(depth.defines == ["PERSPECTIVE_CAMERA": "1"])
        #expect(depth.uniforms["tDepth"] != nil)
        #expect(depth.uniforms["cameraNear"] != nil)
        #expect(depth.uniforms["cameraFar"] != nil)
        #expect(depth.fragmentShader.contains("getLinearDepth"))
        let blur = SSAOBlurShader()
        #expect(blur.name == "SSAOBlurShader")
        #expect(blur.defines.isEmpty)
        #expect(blur.uniforms["tDiffuse"] != nil)
        #expect(blur.uniforms["resolution"] != nil)
        #expect(blur.fragmentShader.contains("5.0 * 5.0"))
    }

    @Test("Wraps shader definitions for ShaderPass")
    func shaderPassWrapping() {
        let pass = ShaderPass(shader: SSAOShader().shader)
        #expect(pass.textureID == "tDiffuse")
        #expect(pass.material.defines["KERNEL_SIZE"] == "32")
        let depth = SSAODepthShader().shader
        #expect(depth.name == "SSAODepthShader")
        let blur = ShaderPass.Shader.ssaoBlur
        #expect(blur.name == "SSAOBlurShader")
        #expect(ShaderPass.Shader.ssao.name == "SSAOShader")
        #expect(ShaderPass.Shader.ssaoDepth.name == "SSAODepthShader")
    }
}
