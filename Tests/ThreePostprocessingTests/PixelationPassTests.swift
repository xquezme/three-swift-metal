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

    @MainActor
    private func makePixelationScene() -> Scene {
        let scene = Scene()
        scene.background = Color(0, 0, 0)
        let red = MeshBasicMaterial(parameters: .init(color: 0xff0000))
        let plane = Mesh(PlaneGeometry(4, 1.8), red)
        plane.position.set(0, 1, 0)
        scene.add(plane)
        return scene
    }

    @MainActor
    @Suite("PixelationPass")
    struct PixelationPassTests {
        @Test("PixelationPass quantizes pixels into blocks")
        func pixelBlocks() throws {
            let renderer = try makeTestRenderer(width: 64, height: 64)
            let composer = try EffectComposer(renderer: renderer)
            composer.renderToScreen = false
            composer.addPass(
                RenderPass(
                    scene: makePixelationScene(),
                    camera: makeTestOrthoCamera(left: -2, right: 2, top: 2, bottom: -2),
                )
            )
            let pass = PixelationPass(pixelSize: 8)
            #expect(pass.pixelSize == 8)
            #expect(pass.material.name == "PixelationShader")
            composer.addPass(pass)
            composer.render(deltaTime: 0)
            let readback = try renderer.readRenderTargetPixels(composer.readBuffer)
            let resolution = pass.uniforms["resolution"]?.value as? Vector2
            #expect(resolution?.x == 64)
            #expect(resolution?.y == 64)
            let top = testPixel(readback, 32, 25)
            let bottom = testPixel(readback, 32, 31)
            #expect(top == bottom)
            #expect(top[0] == 255 || top[2] == 255)

            let baseRenderer = try makeTestRenderer(width: 64, height: 64)
            let baseComposer = try EffectComposer(renderer: baseRenderer)
            baseComposer.renderToScreen = false
            baseComposer.addPass(
                RenderPass(
                    scene: makePixelationScene(),
                    camera: makeTestOrthoCamera(left: -2, right: 2, top: 2, bottom: -2),
                )
            )
            baseComposer.addPass(ShaderPass(shader: .copy))
            baseComposer.render(deltaTime: 0)
            let baseline = try baseRenderer.readRenderTargetPixels(baseComposer.readBuffer)
            #expect(testPixel(baseline, 32, 25) != testPixel(baseline, 32, 31))

            composer.render(deltaTime: 0)
            let repeated = try renderer.readRenderTargetPixels(composer.readBuffer)
            #expect(repeated.pixels == readback.pixels)
        }

        @Test("PixelationPass resizes, chains, and disposes")
        func resizeChainDispose() throws {
            let renderer = try makeTestRenderer(width: 64, height: 64)
            let composer = try EffectComposer(renderer: renderer)
            composer.renderToScreen = false
            composer.addPass(
                RenderPass(
                    scene: makePixelationScene(),
                    camera: makeTestOrthoCamera(left: -2, right: 2, top: 2, bottom: -2),
                )
            )
            let pass = PixelationPass(pixelSize: 4)
            composer.addPass(pass)
            composer.addPass(FilmPass(intensity: 0.1))
            composer.render(deltaTime: 0)
            let chained = try renderer.readRenderTargetPixels(composer.readBuffer)
            #expect(chained.width == 64)

            composer.setSize(width: 32, height: 16)
            composer.render(deltaTime: 0)
            let resolution = pass.uniforms["resolution"]?.value as? Vector2
            #expect(resolution?.x == 32)
            #expect(resolution?.y == 16)
            let resized = try renderer.readRenderTargetPixels(composer.readBuffer)
            #expect(resized.width == 32)
            #expect(resized.height == 16)

            pass.pixelSize = 0
            #expect(pass.pixelSize == 1)

            var disposed = false
            pass.material.addEventListener("dispose") { _ in disposed = true }
            pass.dispose()
            #expect(disposed)
        }
    }
#endif
