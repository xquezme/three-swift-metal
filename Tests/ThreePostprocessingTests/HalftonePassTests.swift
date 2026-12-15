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
    @Suite("HalftonePass")
    struct HalftonePassTests {
        @Test("HalftonePass defaults mirror Three.js")
        func defaults() {
            let pass = HalftonePass()
            #expect(pass.material.name == "HalftoneShader")
            #expect(pass.uniforms["shape"]?.value as? Int == 1)
            #expect(pass.uniforms["radius"]?.value as? CGFloat == 4)
            #expect(pass.uniforms["blending"]?.value as? CGFloat == 1)
            #expect(pass.uniforms["blendingMode"]?.value as? Int == 1)
            #expect(pass.uniforms["greyscale"]?.value as? Bool == false)
            #expect(pass.uniforms["disable"]?.value as? Bool == false)
            #expect(pass.uniforms["rotateR"]?.value as? CGFloat == CGFloat.pi / 12.0)
            #expect(pass.uniforms["rotateG"]?.value as? CGFloat == CGFloat.pi / 12.0 * 2.0)
            #expect(pass.uniforms["rotateB"]?.value as? CGFloat == CGFloat.pi / 12.0 * 3.0)
            let custom = HalftonePass(
                params: .init(
                    shape: 2,
                    radius: 3,
                    rotateR: 0.1,
                    rotateG: 0.2,
                    rotateB: 0.3,
                    scatter: 0.5,
                    width: 32,
                    height: 32,
                    blending: 0.5,
                    blendingMode: 3,
                    greyscale: true,
                    disable: false,
                )
            )
            #expect(custom.uniforms["shape"]?.value as? Int == 2)
            #expect(custom.uniforms["radius"]?.value as? CGFloat == 3)
            #expect(custom.uniforms["blendingMode"]?.value as? Int == 3)
            #expect(custom.uniforms["greyscale"]?.value as? Bool == true)
            #expect(ShaderPass.Shader.halftone.name == "HalftoneShader")
        }

        @Test("HalftonePass transforms pixels and respects disable and greyscale")
        func renders() throws {
            let renderer = try makeTestRenderer(width: 32, height: 32)
            let scene = makeTestSolidScene(Color(0.5, 0.5, 0.5))
            let composer = try EffectComposer(renderer: renderer)
            composer.renderToScreen = false
            composer.addPass(
                RenderPass(scene: scene, camera: makeTestOrthoCamera(left: -2, right: 2, top: 2, bottom: -2))
            )
            let pass = HalftonePass(params: .init(radius: 4))
            composer.addPass(pass)
            composer.render(deltaTime: 0)
            let halftone = try renderer.readRenderTargetPixels(composer.readBuffer)
            let width = pass.uniforms["width"]?.value as? CGFloat
            let height = pass.uniforms["height"]?.value as? CGFloat
            #expect(width == 32)
            #expect(height == 32)

            let baseRenderer = try makeTestRenderer(width: 32, height: 32)
            let baseComposer = try EffectComposer(renderer: baseRenderer)
            baseComposer.renderToScreen = false
            baseComposer.addPass(
                RenderPass(
                    scene: makeTestSolidScene(Color(0.5, 0.5, 0.5)),
                    camera: makeTestOrthoCamera(left: -2, right: 2, top: 2, bottom: -2),
                )
            )
            baseComposer.addPass(ShaderPass(shader: .copy))
            baseComposer.render(deltaTime: 0)
            let baseline = try baseRenderer.readRenderTargetPixels(baseComposer.readBuffer)
            #expect(halftone.pixels != baseline.pixels)

            composer.render(deltaTime: 0)
            let repeated = try renderer.readRenderTargetPixels(composer.readBuffer)
            #expect(repeated.pixels == halftone.pixels)

            pass.uniforms["disable"]?.value = true
            composer.render(deltaTime: 0)
            let disabled = try renderer.readRenderTargetPixels(composer.readBuffer)
            #expect(disabled.pixels == baseline.pixels)
            pass.uniforms["disable"]?.value = false

            pass.uniforms["greyscale"]?.value = true
            composer.render(deltaTime: 0)
            let grey = try renderer.readRenderTargetPixels(composer.readBuffer)
            let pixel = testPixel(grey, 16, 16)
            #expect(pixel[0] == pixel[1])
            #expect(pixel[1] == pixel[2])
        }

        @Test("HalftonePass resizes, chains, and disposes")
        func resizeChainDispose() throws {
            let renderer = try makeTestRenderer(width: 32, height: 32)
            let scene = makeTestSolidScene(Color(0.5, 0.5, 0.5))
            let composer = try EffectComposer(renderer: renderer)
            composer.renderToScreen = false
            composer.addPass(
                RenderPass(scene: scene, camera: makeTestOrthoCamera(left: -2, right: 2, top: 2, bottom: -2))
            )
            let pass = HalftonePass()
            composer.addPass(pass)
            composer.addPass(FilmPass(intensity: 0.1))
            composer.render(deltaTime: 0)
            let chained = try renderer.readRenderTargetPixels(composer.readBuffer)
            #expect(chained.width == 32)

            composer.setSize(width: 16, height: 8)
            composer.render(deltaTime: 0)
            #expect(pass.uniforms["width"]?.value as? CGFloat == 16)
            #expect(pass.uniforms["height"]?.value as? CGFloat == 8)
            let resized = try renderer.readRenderTargetPixels(composer.readBuffer)
            #expect(resized.width == 16)
            #expect(resized.height == 8)

            var disposed = false
            pass.material.addEventListener("dispose") { _ in disposed = true }
            pass.dispose()
            #expect(disposed)
        }
    }
#endif
