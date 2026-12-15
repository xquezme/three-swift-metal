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
    @Suite("OutputPass and FXAAPass")
    struct OutputAndFXAAPassTests {
        @Test("OutputPass exposes the output shader uniforms")
        func outputAPI() {
            let pass = OutputPass()
            #expect(pass.material.name == "OutputShader")
            #expect(pass.uniforms["tDiffuse"] != nil)
            #expect(pass.uniforms["toneMappingExposure"]?.value as? CGFloat == 1)
            #expect(pass.needsSwap)
            #expect(!pass.clear)
        }

        @Test("OutputPass preserves sRGB output and applies transfer to linear targets")
        func outputTransfer() async throws {
            let renderer = try makeTestRenderer(width: 64, height: 64)
            let scene = makeTestSolidScene(Color(0.25, 0.5, 0.75))
            let composer = try EffectComposer(renderer: renderer)
            composer.addPass(
                RenderPass(scene: scene, camera: makeTestOrthoCamera(left: -2, right: 2, top: 2, bottom: -2))
            )
            let output = OutputPass()
            composer.addPass(output)

            composer.render(deltaTime: 0)
            let toScreen = try await renderer.readPixels()
            #expect(output.renderToScreen)
            #expect(output.material.defines["SRGB_TRANSFER"] == nil)
            #expect(
                testPixel(toScreen, 32, 32)
                    == [testSRGBByte(0.25), testSRGBByte(0.5), testSRGBByte(0.75), 255].map(UInt8.init)
            )

            composer.renderToScreen = false
            composer.render(deltaTime: 0)
            let toBuffer = try renderer.readRenderTargetPixels(composer.readBuffer)
            #expect(testPixel(toBuffer, 32, 32) == testPixel(toScreen, 32, 32))

            let linearRenderer = try makeTestRenderer(width: 64, height: 64)
            let linearTemplate = try MetalRenderTarget(
                width: 64,
                height: 64,
                pixelFormat: .rgba8Unorm,
                depthFormat: .depth32Float,
            )
            let linearComposer = try EffectComposer(renderer: linearRenderer, renderTarget: linearTemplate)
            linearComposer.renderToScreen = false
            linearComposer.addPass(
                RenderPass(scene: scene, camera: makeTestOrthoCamera(left: -2, right: 2, top: 2, bottom: -2))
            )
            let linearOutput = OutputPass()
            linearComposer.addPass(linearOutput)
            linearComposer.render(deltaTime: 0)
            #expect(linearOutput.material.defines["SRGB_TRANSFER"] != nil)
            let readback = try linearRenderer.readRenderTargetPixels(linearComposer.readBuffer)
            let pixel = testPixel(readback, 32, 32)
            let expectedRed = Int((LinearToSRGB(LinearToSRGB(0.25)) * 255).rounded())
            #expect(abs(Int(pixel[0]) - expectedRed) <= 2)
            #expect(pixel[3] == 255)
        }

        @Test("OutputPass resize and dispose are deterministic")
        func outputResizeDispose() throws {
            let renderer = try makeTestRenderer(width: 64, height: 64)
            let scene = makeTestSolidScene(Color(0.25, 0.5, 0.75))
            let composer = try EffectComposer(renderer: renderer)
            composer.renderToScreen = false
            composer.addPass(
                RenderPass(scene: scene, camera: makeTestOrthoCamera(left: -2, right: 2, top: 2, bottom: -2))
            )
            let output = OutputPass()
            composer.addPass(output)
            composer.render(deltaTime: 0)
            let first = try renderer.readRenderTargetPixels(composer.readBuffer)
            composer.render(deltaTime: 0)
            let second = try renderer.readRenderTargetPixels(composer.readBuffer)
            #expect(first.pixels == second.pixels)

            var disposed = false
            output.material.addEventListener("dispose") { _ in disposed = true }
            composer.setSize(width: 32, height: 32)
            composer.render(deltaTime: 0)
            let resized = try renderer.readRenderTargetPixels(composer.readBuffer)
            #expect(resized.width == 32)
            output.dispose()
            #expect(disposed)
        }

        @Test("FXAAPass sets reciprocal resolution and smooths edges")
        func fxaa() throws {
            let pass = FXAAPass()
            #expect(pass.material.name == "FXAAShader")
            let initial = pass.uniforms["resolution"]?.value as? Vector2
            #expect(initial?.x == CGFloat(1.0 / 1024.0))
            #expect(initial?.y == CGFloat(1.0 / 512.0))
            pass.setSize(width: 64, height: 32)
            let sized = pass.uniforms["resolution"]?.value as? Vector2
            #expect(sized?.x == CGFloat(1.0 / 64.0))
            #expect(sized?.y == CGFloat(1.0 / 32.0))

            let renderer = try makeTestRenderer(width: 64, height: 64)
            let scene = makeTestToneScene()
            let composer = try EffectComposer(renderer: renderer)
            composer.renderToScreen = false
            composer.addPass(
                RenderPass(scene: scene, camera: makeTestOrthoCamera(left: -2, right: 2, top: 2, bottom: -2))
            )
            composer.addPass(pass)
            composer.render(deltaTime: 0)
            let fxaa = try renderer.readRenderTargetPixels(composer.readBuffer)

            let baselineRenderer = try makeTestRenderer(width: 64, height: 64)
            let baselineComposer = try EffectComposer(renderer: baselineRenderer)
            baselineComposer.renderToScreen = false
            baselineComposer.addPass(
                RenderPass(
                    scene: makeTestToneScene(),
                    camera: makeTestOrthoCamera(left: -2, right: 2, top: 2, bottom: -2),
                )
            )
            baselineComposer.addPass(ShaderPass(shader: .copy))
            baselineComposer.render(deltaTime: 0)
            let baseline = try baselineRenderer.readRenderTargetPixels(baselineComposer.readBuffer)

            var changed = 0
            for y in 26..<38 {
                for x in 20..<44 {
                    if testPixel(fxaa, x, y) != testPixel(baseline, x, y) {
                        changed += 1
                    }
                }
            }
            #expect(changed > 0)
            #expect(testPixel(fxaa, 32, 4) == testPixel(baseline, 32, 4))
            #expect(testPixel(fxaa, 32, 60) == testPixel(baseline, 32, 60))

            composer.render(deltaTime: 0)
            let repeated = try renderer.readRenderTargetPixels(composer.readBuffer)
            #expect(repeated.pixels == fxaa.pixels)

            var disposed = false
            pass.material.addEventListener("dispose") { _ in disposed = true }
            pass.dispose()
            #expect(disposed)
        }
    }
#endif
