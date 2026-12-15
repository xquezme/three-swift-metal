#if canImport(Metal)
    import Metal
    import Testing
    import ThreeCore
    import ThreeGeometries
    import ThreeMaterials
    import ThreeMath
    import ThreeObjects
    import ThreePostprocessing
    import ThreeRenderMetal
    import ThreeTextures
    import CoreGraphics

    @MainActor
    private func renderedPixels(
        scene: Scene,
        pass: Pass,
        width: Int = 64,
        height: Int = 64,
        deltaTime: CGFloat = 0,
        configure: (EffectComposer) -> Void = { _ in },
    ) throws -> MetalReadback {
        let renderer = try makeTestRenderer(width: width, height: height)
        let composer = try EffectComposer(renderer: renderer)
        composer.renderToScreen = false
        composer.addPass(
            RenderPass(scene: scene, camera: makeTestOrthoCamera(left: -2, right: 2, top: 2, bottom: -2))
        )
        composer.addPass(pass)
        configure(composer)
        composer.render(deltaTime: deltaTime)
        return try renderer.readRenderTargetPixels(composer.readBuffer)
    }

    @MainActor
    private func baselinePixels(
        scene: Scene,
        width: Int = 64,
        height: Int = 64,
    ) throws -> MetalReadback {
        try renderedPixels(scene: scene, pass: ShaderPass(shader: .copy), width: width, height: height)
    }

    @MainActor
    @Suite("Shader pass effects")
    struct ShaderPassEffectTests {
        @Test("VignettePass darkens the corners and exposes its uniforms")
        func vignette() throws {
            let pass = VignettePass()
            #expect(pass.offset == 1)
            #expect(pass.darkness == 1)
            #expect(pass.uniforms["offset"] != nil)
            let scene = makeTestSolidScene(Color(1, 1, 1))
            let readback = try renderedPixels(scene: scene, pass: pass)
            #expect(testPixel(readback, 32, 32) == [255, 255, 255, 255])
            let corner = testPixel(readback, 2, 2)
            #expect(Int(corner[0]) < Int(testPixel(readback, 32, 32)[0]) - 20)
            #expect(corner[0] == corner[1])
            #expect(corner[1] == corner[2])
            #expect(corner[3] == 255)

            pass.darkness = 0.5
            let lighter = try renderedPixels(scene: scene, pass: pass)
            #expect(testPixel(lighter, 2, 2)[0] > corner[0])
        }

        @Test("GammaCorrectionPass applies the sRGB transfer function")
        func gammaCorrection() throws {
            let scene = makeTestSolidScene(Color(0.25, 0.25, 0.25))
            let baseline = try baselinePixels(scene: scene)
            let pass = GammaCorrectionPass()
            let readback = try renderedPixels(scene: scene, pass: pass)
            let baseValue = testPixel(baseline, 32, 32)
            let value = testPixel(readback, 32, 32)
            #expect(value[0] > baseValue[0])
            let expected = Int((LinearToSRGB(LinearToSRGB(0.25)) * 255).rounded())
            #expect(abs(Int(value[0]) - expected) <= 2)
            #expect(value[0] == value[1])
            #expect(value[1] == value[2])
            #expect(value[3] == 255)

            let repeatReadback = try renderedPixels(scene: scene, pass: GammaCorrectionPass())
            #expect(testPixel(repeatReadback, 32, 32) == value)
        }

        @Test("ColorCorrectionPass applies multiply, add, and power")
        func colorCorrection() throws {
            let scene = makeTestSolidScene(Color(1, 1, 1))
            let pass = ColorCorrectionPass()
            #expect(pass.powRGB.y == 2)
            #expect(pass.mulRGB.x == 1)
            #expect(pass.addRGB.z == 0)
            pass.powRGB = Vector3(1, 1, 1)
            pass.mulRGB = Vector3(0.5, 1, 1)
            let readback = try renderedPixels(scene: scene, pass: pass)
            let pixel = testPixel(readback, 32, 32)
            #expect(abs(Int(pixel[0]) - testSRGBByte(0.5)) <= 1)
            #expect(pixel[1] == 255)
            #expect(pixel[2] == 255)
            #expect(pixel[3] == 255)

            pass.powRGB = Vector3(2, 2, 2)
            pass.mulRGB = Vector3(1, 1, 1)
            pass.addRGB = Vector3(0, 0, 0)
            let powered = try renderedPixels(scene: scene, pass: pass)
            #expect(testPixel(powered, 32, 32) == [255, 255, 255, 255])
        }

        @Test("RGBShiftPass separates channels around edges")
        func rgbShift() throws {
            let scene = makeTestToneScene()
            let baseline = try baselinePixels(scene: scene)
            let pass = RGBShiftPass()
            #expect(pass.amount == 0.005)
            #expect(pass.angle == 0)
            pass.amount = 0.2
            pass.angle = CGFloat.pi / 2
            let readback = try renderedPixels(scene: scene, pass: pass)
            var changed = 0
            for y in 24..<40 {
                for x in 28..<36 {
                    if testPixel(readback, x, y) != testPixel(baseline, x, y) {
                        changed += 1
                    }
                }
            }
            #expect(changed > 0)
            #expect(testPixel(readback, 32, 4) == [255, 0, 0, 255])
            #expect(testPixel(readback, 32, 60) == [0, 0, 255, 255])

            let repeatReadback = try renderedPixels(scene: scene, pass: RGBShiftPass())
            let deterministic = try renderedPixels(scene: scene, pass: RGBShiftPass())
            #expect(repeatReadback.pixels == deterministic.pixels)
        }

        @Test("TechnicolorPass averages green and blue")
        func technicolor() throws {
            let scene = makeTestSolidScene(Color(1, 1, 0))
            let pass = TechnicolorPass()
            let readback = try renderedPixels(scene: scene, pass: pass)
            let pixel = testPixel(readback, 32, 32)
            let expected = testSRGBByte(0.5)
            #expect(pixel[0] == 255)
            #expect(abs(Int(pixel[1]) - expected) <= 1)
            #expect(abs(Int(pixel[2]) - expected) <= 1)
            #expect(pixel[3] == 255)
        }

        @Test("DotScreenPass draws a rotated dot pattern using the buffer size")
        func dotScreen() throws {
            let scene = makeTestSolidScene(Color(0.5, 0.5, 0.5))
            let pass = DotScreenPass(center: Vector2(0.5, 0.5), angle: 0.5, scale: 0.25)
            let readback = try renderedPixels(scene: scene, pass: pass)
            let size = pass.uniforms["tSize"]?.value as? Vector2
            #expect(size?.x == 64)
            #expect(size?.y == 64)
            #expect(pass.uniforms["angle"]?.value as? CGFloat == 0.5)
            #expect(pass.uniforms["scale"]?.value as? CGFloat == 0.25)
            let first = testPixel(readback, 10, 10)
            let second = testPixel(readback, 32, 32)
            #expect(first != second)
            #expect(first[0] == first[1])
            #expect(first[1] == first[2])
            #expect(first[3] == 255)

            let repeatReadback = try renderedPixels(
                scene: scene,
                pass: DotScreenPass(center: Vector2(0.5, 0.5), angle: 0.5, scale: 0.25),
            )
            #expect(repeatReadback.pixels == readback.pixels)
        }

        @Test("FilmPass adds animated grain and advances time")
        func film() throws {
            let scene = makeTestSolidScene(Color(0.5, 0.25, 0.25))
            let baseline = try baselinePixels(scene: scene)
            let pass = FilmPass(intensity: 1, grayscale: false)
            #expect(pass.uniforms["intensity"]?.value as? CGFloat == 1)
            #expect(pass.uniforms["grayscale"]?.value as? Bool == false)
            let readback = try renderedPixels(scene: scene, pass: pass, deltaTime: 0)
            #expect(pass.uniforms["time"]?.value as? CGFloat == 0)
            #expect(testPixel(readback, 32, 32) != testPixel(baseline, 32, 32))
            #expect(testPixel(readback, 10, 10) != testPixel(readback, 32, 32))

            let advanced = try renderedPixels(scene: scene, pass: pass, deltaTime: 0.5)
            #expect(pass.uniforms["time"]?.value as? CGFloat == 0.5)
            #expect(testPixel(advanced, 32, 32) != testPixel(readback, 32, 32))

            pass.uniforms["time"]?.value = CGFloat(0)
            let grayscale = FilmPass(intensity: 1, grayscale: true)
            let gray = try renderedPixels(scene: scene, pass: grayscale)
            let pixel = testPixel(gray, 32, 32)
            #expect(pixel[0] == pixel[1])
            #expect(pixel[1] == pixel[2])
        }

        @Test("SobelPass responds at edges and stays black in flat regions")
        func sobel() throws {
            let scene = makeTestToneScene()
            let pass = SobelPass()
            #expect(pass.uniforms["resolution"] != nil)
            let readback = try renderedPixels(scene: scene, pass: pass)
            let resolution = pass.uniforms["resolution"]?.value as? Vector2
            #expect(resolution?.x == 64)
            #expect(resolution?.y == 64)
            #expect(testPixel(readback, 3, 3) == [0, 0, 0, 255])
            var maximum = 0
            for y in 26..<38 {
                for x in 10..<54 {
                    let value = Int(testPixel(readback, x, y)[0])
                    maximum = max(maximum, value)
                }
            }
            #expect(maximum > 40)
            #expect(testPixel(readback, 32, 4) == [0, 0, 0, 255])
        }
    }
#endif
