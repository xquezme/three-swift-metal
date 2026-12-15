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
    @Suite("TiltShiftPass")
    struct TiltShiftPassTests {
        @Test("TiltShiftPass exposes both stages and shader definitions")
        func apiSurface() {
            let pass = TiltShiftPass(focus: 0.4)
            #expect(pass.horizontalMaterial.name == "HorizontalTiltShiftShader")
            #expect(pass.verticalMaterial.name == "VerticalTiltShiftShader")
            #expect(pass.focus == 0.4)
            #expect(pass.horizontalUniforms["r"]?.value as? CGFloat == 0.4)
            #expect(pass.verticalUniforms["r"]?.value as? CGFloat == 0.4)
            #expect(pass.horizontalUniforms["h"]?.value as? CGFloat == CGFloat(1.0 / 512.0))
            #expect(pass.verticalUniforms["v"]?.value as? CGFloat == CGFloat(1.0 / 512.0))
            #expect(pass.needsSwap)
            pass.focus = 0.6
            #expect(pass.horizontalUniforms["r"]?.value as? CGFloat == 0.6)
            #expect(pass.verticalUniforms["r"]?.value as? CGFloat == 0.6)
            #expect(ShaderPass.Shader.horizontalTiltShift.name == "HorizontalTiltShiftShader")
            #expect(ShaderPass.Shader.verticalTiltShift.name == "VerticalTiltShiftShader")
        }

        @Test("TiltShiftPass blurs away from the focus line and is deterministic")
        func blurAndDeterminism() throws {
            let renderer = try makeTestRenderer(width: 64, height: 64)
            let scene = makeTestToneScene()
            let composer = try EffectComposer(renderer: renderer)
            composer.renderToScreen = false
            composer.addPass(
                RenderPass(scene: scene, camera: makeTestOrthoCamera(left: -2, right: 2, top: 2, bottom: -2))
            )
            let pass = TiltShiftPass(focus: 0.35)
            composer.addPass(pass)
            composer.render(deltaTime: 0)
            let blurred = try renderer.readRenderTargetPixels(composer.readBuffer)

            let baseRenderer = try makeTestRenderer(width: 64, height: 64)
            let baseComposer = try EffectComposer(renderer: baseRenderer)
            baseComposer.renderToScreen = false
            baseComposer.addPass(
                RenderPass(
                    scene: makeTestToneScene(),
                    camera: makeTestOrthoCamera(left: -2, right: 2, top: 2, bottom: -2),
                )
            )
            baseComposer.addPass(ShaderPass(shader: .copy))
            baseComposer.render(deltaTime: 0)
            let baseline = try baseRenderer.readRenderTargetPixels(baseComposer.readBuffer)
            #expect(testPixel(blurred, 32, 4) == testPixel(baseline, 32, 4))
            var changed = 0
            for y in 25..<42 {
                for x in 16..<49 {
                    if testPixel(blurred, x, y) != testPixel(baseline, x, y) {
                        changed += 1
                    }
                }
            }
            #expect(changed > 0)

            composer.render(deltaTime: 0)
            let repeated = try renderer.readRenderTargetPixels(composer.readBuffer)
            #expect(repeated.pixels == blurred.pixels)
        }

        @Test("TiltShiftPass resizes, chains, and disposes")
        func resizeChainDispose() throws {
            let renderer = try makeTestRenderer(width: 64, height: 64)
            let scene = makeTestSolidScene(Color(1, 0.5, 0))
            let composer = try EffectComposer(renderer: renderer)
            composer.renderToScreen = false
            composer.addPass(
                RenderPass(scene: scene, camera: makeTestOrthoCamera(left: -2, right: 2, top: 2, bottom: -2))
            )
            let pass = TiltShiftPass()
            composer.addPass(pass)
            composer.addPass(FilmPass(intensity: 0.2))
            composer.render(deltaTime: 0)
            let chained = try renderer.readRenderTargetPixels(composer.readBuffer)
            #expect(chained.width == 64)

            composer.setSize(width: 32, height: 16)
            composer.render(deltaTime: 0)
            #expect(pass.horizontalUniforms["h"]?.value as? CGFloat == CGFloat(1.0 / 32.0))
            #expect(pass.verticalUniforms["v"]?.value as? CGFloat == CGFloat(1.0 / 16.0))
            let resized = try renderer.readRenderTargetPixels(composer.readBuffer)
            #expect(resized.width == 32)
            #expect(resized.height == 16)

            var horizontalDisposed = false
            var verticalDisposed = false
            pass.horizontalMaterial.addEventListener("dispose") { _ in horizontalDisposed = true }
            pass.verticalMaterial.addEventListener("dispose") { _ in verticalDisposed = true }
            pass.dispose()
            #expect(horizontalDisposed)
            #expect(verticalDisposed)
        }
    }
#endif
