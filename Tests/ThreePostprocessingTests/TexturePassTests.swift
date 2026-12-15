#if canImport(Metal)
    import Metal
    import Testing
    import ThreeCore
    import ThreeMaterials
    import ThreeMath
    import ThreeObjects
    import ThreePostprocessing
    import ThreeRenderMetal
    import ThreeTextures

    @MainActor
    @Suite("TexturePass")
    struct TexturePassTests {
        @Test("TexturePass defaults and material wiring")
        func defaults() {
            let pass = TexturePass()
            #expect(pass.map == nil)
            #expect(pass.opacity == 1)
            #expect(!pass.premultiplyAlpha)
            #expect(!pass.needsSwap)
            #expect(!pass.clear)
            #expect(pass.enabled)
            #expect(pass.material.map == nil)
            #expect(!pass.material.depthTest)
            #expect(!pass.material.depthWrite)
            #expect(!pass.material.transparent)
            #expect(pass.fsQuad.material === pass.material)
        }

        @Test("TexturePass renders an image texture upright across the screen")
        func imageTexture() async throws {
            let renderer = try makeTestRenderer(width: 64, height: 64)
            let texture = makeTestQuadrantTexture()
            let pass = TexturePass(map: texture)
            let composer = try EffectComposer(renderer: renderer)
            composer.addPass(pass)

            composer.render(deltaTime: 0)

            let readback = try await renderer.readPixels()
            #expect(testPixel(readback, 16, 16) == [255, 0, 0, 255])
            #expect(testPixel(readback, 48, 16) == [0, 255, 0, 255])
            #expect(testPixel(readback, 16, 48) == [0, 0, 255, 255])
            #expect(testPixel(readback, 48, 48) == [255, 255, 0, 255])
            #expect(pass.renderToScreen)
        }

        @Test("TexturePass samples a render target texture upright")
        func renderTargetTexture() async throws {
            let renderer = try makeTestRenderer(width: 64, height: 64)
            let target = try MetalRenderTarget(width: 32, height: 32)
            renderer.setRenderTarget(target)
            renderer.render(makeTestToneScene(), makeTestOrthoCamera())
            renderer.setRenderTarget(nil)
            #expect(target.texture.isRenderTargetTexture)

            let pass = TexturePass(map: target.texture)
            let composer = try EffectComposer(renderer: renderer)
            composer.addPass(pass)
            composer.render(deltaTime: 0)

            let readback = try await renderer.readPixels()
            #expect(testPixel(readback, 32, 8) == [255, 0, 0, 255])
            #expect(testPixel(readback, 32, 55) == [0, 0, 255, 255])
        }

        @Test("TexturePass opacity blends the texture over the destination")
        func opacityBlending() async throws {
            let renderer = try makeTestRenderer(width: 64, height: 64)
            renderer.setClearColor(Color(0, 0, 1), alpha: 1)
            let pass = TexturePass(map: makeTestQuadrantTexture(), opacity: 0.5)
            let composer = try EffectComposer(renderer: renderer)
            composer.addPass(pass)

            composer.render(deltaTime: 0)

            let readback = try await renderer.readPixels()
            let pixel = testPixel(readback, 16, 16)
            let expected = testSRGBByte(0.5)
            #expect(abs(Int(pixel[0]) - expected) <= 2)
            #expect(pixel[1] == 0)
            #expect(abs(Int(pixel[2]) - expected) <= 2)
            #expect(pixel[3] == 255)
            #expect(pass.material.transparent)
        }

        @Test("TexturePass dispose disposes its material")
        func dispose() {
            let pass = TexturePass()
            var disposed = false
            pass.material.addEventListener("dispose") { _ in
                disposed = true
            }
            pass.dispose()
            #expect(disposed)
        }
    }
#endif
