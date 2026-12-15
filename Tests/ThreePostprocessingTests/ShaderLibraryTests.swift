import CoreGraphics
import Testing
import ThreeCore
import ThreeMath
import ThreePostprocessing

@MainActor
@Suite("Postprocessing shader library")
struct ShaderLibraryTests {
    @Test("Basic and brightness contrast shaders")
    func basicAndBrightness() {
        let basic = BasicShader()
        #expect(basic.name == "BasicShader")
        #expect(basic.uniforms.isEmpty)
        #expect(basic.fragmentShader.contains("gl_FragColor"))
        #expect(ShaderPass.Shader.basic.name == "BasicShader")

        let brightness = BrightnessContrastShader()
        #expect(brightness.name == "BrightnessContrastShader")
        #expect(brightness.uniforms["brightness"]?.value as? CGFloat == 0)
        #expect(brightness.uniforms["contrast"]?.value as? CGFloat == 0)
        #expect(brightness.uniforms["tDiffuse"] != nil)
        #expect(brightness.shader.name == "BrightnessContrastShader")
    }

    @Test("Hue saturation and sepia shaders")
    func hueAndSepia() {
        let hue = HueSaturationShader()
        #expect(hue.uniforms["hue"]?.value as? CGFloat == 0)
        #expect(hue.uniforms["saturation"]?.value as? CGFloat == 0)
        #expect(hue.fragmentShader.contains("weights"))
        #expect(ShaderPass.Shader.hueSaturation.name == "HueSaturationShader")
        let sepia = SepiaShader()
        #expect(sepia.uniforms["amount"]?.value as? CGFloat == 1)
        #expect(sepia.shader.uniforms["amount"]?.value as? CGFloat == 1)
    }

    @Test("Kaleido and luminosity shaders")
    func kaleidoAndLuminosity() {
        let kaleido = KaleidoShader()
        #expect(kaleido.uniforms["sides"]?.value as? CGFloat == 6)
        #expect(kaleido.uniforms["angle"]?.value as? CGFloat == 0)
        #expect(kaleido.shader.fragmentShader.contains("atan"))
        let luminosity = LuminosityShader()
        #expect(luminosity.uniforms.count == 1)
        #expect(luminosity.fragmentShader.contains("luminance"))
        #expect(ShaderPass.Shader.luminosity.name == "LuminosityShader")
        #expect(ShaderPass.Shader.kaleido.name == "KaleidoShader")
    }

    @Test("Bleach bypass and blend shaders")
    func bleachAndBlend() {
        let bleach = BleachBypassShader()
        #expect(bleach.uniforms["opacity"]?.value as? CGFloat == 1)
        #expect(bleach.fragmentShader.contains("luminance"))
        #expect(ShaderPass.Shader.bleachBypass.name == "BleachBypassShader")
        let blend = BlendShader()
        #expect(blend.uniforms["mixRatio"]?.value as? CGFloat == 0.5)
        #expect(blend.uniforms["opacity"]?.value as? CGFloat == 1)
        #expect(blend.uniforms["tDiffuse1"] != nil)
        #expect(blend.uniforms["tDiffuse2"] != nil)
        #expect(ShaderPass.Shader.blend.name == "BlendShader")
    }

    @Test("Colorify, exposure, and mirror shaders")
    func colorifyExposureMirror() {
        let colorify = ColorifyShader()
        #expect((colorify.uniforms["color"]?.value as? Color) != nil)
        #expect(colorify.shader.name == "ColorifyShader")
        let exposure = ExposureShader()
        #expect(exposure.uniforms["exposure"]?.value as? CGFloat == 1)
        #expect(ShaderPass.Shader.exposure.name == "ExposureShader")
        let mirror = MirrorShader()
        #expect(mirror.uniforms["side"]?.value as? Int == 1)
        #expect(mirror.fragmentShader.contains("side"))
    }

    @Test("Horizontal and vertical blur shaders")
    func blurShaders() {
        let horizontal = HorizontalBlurShader()
        #expect(abs((horizontal.uniforms["h"]?.value as? CGFloat ?? 0) - 1.0 / 512.0) < 1e-7)
        #expect(horizontal.uniforms.count == 2)
        #expect(ShaderPass.Shader.horizontalBlur.name == "HorizontalBlurShader")
        let vertical = VerticalBlurShader()
        #expect(abs((vertical.uniforms["v"]?.value as? CGFloat ?? 0) - 1.0 / 512.0) < 1e-7)
        #expect(ShaderPass.Shader.verticalBlur.name == "VerticalBlurShader")
        let unpack = UnpackDepthRGBAShader()
        #expect(unpack.uniforms["opacity"]?.value as? CGFloat == 1)
        #expect(unpack.fragmentShader.contains("USE_REVERSED_DEPTH_BUFFER"))
        #expect(ShaderPass.Shader.unpackDepthRGBA.name == "UnpackDepthRGBAShader")
    }

    @Test("ACES, DOF mipmap, and normal map shaders")
    func acesDofNormal() {
        let aces = ACESFilmicToneMappingShader()
        #expect(aces.uniforms["exposure"]?.value as? CGFloat == 1)
        #expect(aces.fragmentShader.contains("ACESFilmicToneMapping"))
        #expect(ShaderPass.Shader.acesFilmicToneMapping.name == "ACESFilmicToneMappingShader")
        let dof = DOFMipMapShader()
        #expect(dof.uniforms["focus"]?.value as? CGFloat == 1)
        #expect(dof.uniforms["tColor"] != nil && dof.uniforms["tDepth"] != nil)
        #expect(ShaderPass.Shader.dofMipMap.name == "DOFMipMapShader")
        let normal = NormalMapShader()
        #expect(normal.uniforms["resolution"]?.value is Vector2)
        #expect(normal.uniforms["height"]?.value as? CGFloat == 0.05)
        #expect(normal.shader.name == "NormalMapShader")
    }

    @Test("Digital glitch and triangle blur shaders")
    func glitchAndTriangleBlur() {
        let glitch = DigitalGlitch()
        #expect(glitch.uniforms["byp"]?.value as? Int == 0)
        #expect(glitch.uniforms["amount"]?.value as? CGFloat == 0.08)
        #expect(glitch.uniforms["tDisp"] != nil)
        #expect(ShaderPass.Shader.digitalGlitch.name == "DigitalGlitch")
        let blur = TriangleBlurShader()
        #expect(blur.uniforms["delta"]?.value is Vector2)
        #expect(blur.uniforms["texture"] != nil)
        #expect(blur.fragmentShader.contains("ITERATIONS"))
        #expect(ShaderPass.Shader.triangleBlur.name == "TriangleBlurShader")
    }

    @Test("Water refraction shader")
    func waterRefraction() {
        let water = WaterRefractionShader()
        #expect(water.uniforms["time"]?.value as? CGFloat == 0)
        #expect(water.uniforms["textureMatrix"]?.value is Matrix4)
        #expect(water.uniforms["tDudv"] != nil)
        #expect(water.fragmentShader.contains("blendOverlay"))
        #expect(water.vertexShader.contains("textureMatrix"))
        #expect(ShaderPass.Shader.waterRefraction.name == "WaterRefractionShader")
    }

    @Test("Focus, Frei-Chen, and depth-limited blur shaders")
    func focusFreiChenDepthBlur() {
        let focus = FocusShader()
        #expect(focus.uniforms["screenWidth"]?.value as? CGFloat == 1024)
        #expect(focus.uniforms["sampleDistance"]?.value as? CGFloat == 0.94)
        #expect(focus.fragmentShader.contains("sampleSize"))
        #expect(ShaderPass.Shader.focus.name == "FocusShader")
        let frei = FreiChenShader()
        #expect(frei.uniforms["aspect"]?.value is Vector2)
        #expect(frei.fragmentShader.contains("G[9]"))
        #expect(ShaderPass.Shader.freiChen.name == "FreiChenShader")
        let blur = DepthLimitedBlurShader()
        #expect(blur.defines["KERNEL_RADIUS"] == "4")
        #expect(blur.uniforms["cameraNear"]?.value as? CGFloat == 10)
        #expect(blur.fragmentShader.contains("depthCutoff"))
        #expect(ShaderPass.Shader.depthLimitedBlur.name == "DepthLimitedBlurShader")
    }

    @Test("Blur shader utilities")
    func blurShaderUtils() {
        let weights = BlurShaderUtils.createSampleWeights(4, 1)
        #expect(weights.count == 5)
        #expect(abs(weights[0] - 0.3989423) < 1e-5)
        let offsets = BlurShaderUtils.createSampleOffsets(2, Vector2(1, 0))
        #expect(offsets.count == 3)
        #expect(offsets[2].x == 2)
        var shader = ShaderPass.Shader.depthLimitedBlur
        BlurShaderUtils.configure(&shader, 2, 1, Vector2(1, 0))
        #expect(shader.defines["KERNEL_RADIUS"] == "2")
        #expect((shader.uniforms["sampleWeights"]?.value as? [CGFloat])?.count == 3)
        #expect((shader.uniforms["sampleUvOffsets"]?.value as? [Vector2])?.count == 3)
    }
}
