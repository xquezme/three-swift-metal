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
    private func makeBloomScene() -> Scene {
        let scene = Scene()
        scene.background = Color(0, 0, 0)
        let material = MeshBasicMaterial(parameters: .init(color: 0xffffff))
        let plane = Mesh(PlaneGeometry(0.5, 0.5), material)
        scene.add(plane)
        return scene
    }

    @MainActor
    @Suite("BloomPass")
    struct BloomPassTests {
        @Test("BloomPass exposes convolution and combine materials")
        func apiSurface() {
            let pass = BloomPass(strength: 0.75, kernelSize: 25, sigma: 4)
            #expect(!pass.needsSwap)
            #expect(pass.materialConvolution.name == "ConvolutionShader")
            #expect(pass.materialCombine.name == "CombineShader")
            #expect(pass.combineUniforms["strength"]?.value as? CGFloat == 0.75)
            #expect(pass.convolutionUniforms["uImageIncrement"]?.value as? Vector2 == BloomPass.blurX)
            #expect(pass.convolutionUniforms["tDiffuse"] != nil)
            #expect(pass.convolutionUniforms["cKernel"] != nil)
            #expect(BloomPass.blurX.x == 0.001953125)
            #expect(BloomPass.blurY.y == 0.001953125)
            let shader = ShaderPass.Shader.convolution
            #expect(shader.name == "ConvolutionShader")
            #expect(shader.uniforms["uImageIncrement"] != nil)
            #expect(shader.defines["KERNEL_SIZE_INT"] == "25")
        }

        @Test("BloomPass spreads bright pixels into dark neighbors")
        func bloomSpread() throws {
            let renderer = try makeTestRenderer(width: 64, height: 64)
            let scene = makeBloomScene()
            let composer = try EffectComposer(renderer: renderer)
            composer.renderToScreen = false
            composer.addPass(
                RenderPass(scene: scene, camera: makeTestOrthoCamera(left: -1, right: 1, top: 1, bottom: -1))
            )
            let baseRenderer = try makeTestRenderer(width: 64, height: 64)
            let baseComposer = try EffectComposer(renderer: baseRenderer)
            baseComposer.renderToScreen = false
            baseComposer.addPass(
                RenderPass(
                    scene: makeBloomScene(),
                    camera: makeTestOrthoCamera(left: -1, right: 1, top: 1, bottom: -1),
                )
            )
            baseComposer.addPass(ShaderPass(shader: .copy))
            baseComposer.render(deltaTime: 0)
            let baseline = try baseRenderer.readRenderTargetPixels(baseComposer.readBuffer)
            #expect(testPixel(baseline, 32, 22) == [0, 0, 0, 255])

            let pass = BloomPass(strength: 1, kernelSize: 25, sigma: 4)
            composer.addPass(pass)
            composer.render(deltaTime: 0)
            let readback = try renderer.readRenderTargetPixels(composer.readBuffer)
            #expect(testPixel(readback, 32, 32)[0] == 255)
            let neighbor = testPixel(readback, 32, 23)
            #expect(neighbor[0] > 0)
            #expect(neighbor[1] > 0)
            #expect(neighbor[2] > 0)
            #expect(neighbor[3] == 255)

            composer.render(deltaTime: 0)
            let repeated = try renderer.readRenderTargetPixels(composer.readBuffer)
            #expect(repeated.pixels == readback.pixels)
        }

        @Test("BloomPass renders to screen, resizes, and disposes")
        func bloomScreenResizeDispose() async throws {
            let renderer = try makeTestRenderer(width: 64, height: 64)
            let scene = makeBloomScene()
            let composer = try EffectComposer(renderer: renderer)
            let pass = BloomPass(strength: 0.5)
            composer.addPass(
                RenderPass(scene: scene, camera: makeTestOrthoCamera(left: -1, right: 1, top: 1, bottom: -1))
            )
            composer.addPass(pass)
            composer.render(deltaTime: 0)
            let screen = try await renderer.readPixels()
            #expect(screen.width == 64)
            #expect(testPixel(screen, 32, 32)[0] > 0)

            composer.setSize(width: 32, height: 32)
            composer.renderToScreen = false
            composer.render(deltaTime: 0)
            let resized = try renderer.readRenderTargetPixels(composer.readBuffer)
            #expect(resized.width == 32)
            #expect(resized.height == 32)

            var convolutionDisposed = false
            var combineDisposed = false
            pass.materialConvolution.addEventListener("dispose") { _ in convolutionDisposed = true }
            pass.materialCombine.addEventListener("dispose") { _ in combineDisposed = true }
            pass.dispose()
            #expect(convolutionDisposed)
            #expect(combineDisposed)
        }
    }
#endif
