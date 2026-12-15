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
    private func makeUnrealBloomScene(color: Color = Color(1, 1, 1)) -> Scene {
        let scene = Scene()
        scene.background = Color(0, 0, 0)
        let material = MeshBasicMaterial(parameters: .init(color: color))
        let plane = Mesh(PlaneGeometry(0.5, 0.5), material)
        scene.add(plane)
        return scene
    }

    @MainActor
    @Suite("UnrealBloomPass")
    struct UnrealBloomPassTests {
        @Test("UnrealBloomPass exposes mip targets and materials")
        func apiSurface() {
            let resolution = Vector2(100, 80)
            let pass = UnrealBloomPass(resolution: resolution, strength: 1.5, radius: 0.4, threshold: 0.85)
            #expect(!pass.needsSwap)
            #expect(pass.nMips == 5)
            #expect(pass.strength == 1.5)
            #expect(pass.radius == 0.4)
            #expect(pass.threshold == 0.85)
            #expect(pass.resolution == resolution)
            #expect(pass.renderTargetsHorizontal.count == 5)
            #expect(pass.renderTargetsVertical.count == 5)
            #expect(pass.separableBlurMaterials.count == 5)
            #expect(pass.renderTargetBright.width == 50)
            #expect(pass.renderTargetBright.height == 40)
            #expect(pass.renderTargetBright.texture.name == "UnrealBloomPass.bright")
            #expect(pass.renderTargetsHorizontal[0].width == 50)
            #expect(pass.renderTargetsHorizontal[0].texture.name == "UnrealBloomPass.h0")
            #expect(pass.renderTargetsVertical[4].texture.name == "UnrealBloomPass.v4")
            #expect(pass.renderTargetsHorizontal[1].width == 25)
            #expect(pass.renderTargetsHorizontal[2].height == 10)
            #expect(pass.materialHighPassFilter.name == "LuminosityHighPassShader")
            #expect(pass.highPassUniforms["luminosityThreshold"]?.value as? CGFloat == 0.85)
            #expect(pass.highPassUniforms["smoothWidth"]?.value as? CGFloat == 0.01)
            #expect(pass.bloomFactors == [1.0, 0.8, 0.6, 0.4, 0.2])
            #expect(pass.bloomTintColors.count == 5)
            #expect(pass.copyUniforms["opacity"]?.value as? CGFloat == 1)
            #expect(pass.blendMaterial.name == "CopyShader")
            #expect(UnrealBloomPass.BlurDirectionX == Vector2(1, 0))
            #expect(UnrealBloomPass.BlurDirectionY == Vector2(0, 1))
            let shader = ShaderPass.Shader.luminosityHighPass
            #expect(shader.name == "LuminosityHighPassShader")
            #expect(shader.uniforms["defaultColor"] != nil)
        }

        @Test("UnrealBloomPass threshold controls the bright pass")
        func threshold() throws {
            let renderer = try makeTestRenderer(width: 64, height: 64)
            let composer = try EffectComposer(renderer: renderer)
            composer.renderToScreen = false
            composer.addPass(
                RenderPass(
                    scene: makeUnrealBloomScene(),
                    camera: makeTestOrthoCamera(left: -1, right: 1, top: 1, bottom: -1),
                )
            )
            let pass = UnrealBloomPass(resolution: Vector2(64, 64), strength: 1, radius: 0.5, threshold: 0.8)
            composer.addPass(pass)
            composer.render(deltaTime: 0)
            let bright = try renderer.readRenderTargetPixels(composer.readBuffer)
            let neighbor = testPixel(bright, 32, 18)
            #expect(neighbor[0] > 0)
            #expect(testPixel(bright, 32, 32)[0] == 255)

            pass.threshold = 2
            composer.render(deltaTime: 0)
            let thresholded = try renderer.readRenderTargetPixels(composer.readBuffer)
            #expect(testPixel(thresholded, 32, 18) == [0, 0, 0, 255])

            let dimRenderer = try makeTestRenderer(width: 64, height: 64)
            let dimComposer = try EffectComposer(renderer: dimRenderer)
            dimComposer.renderToScreen = false
            dimComposer.addPass(
                RenderPass(
                    scene: makeUnrealBloomScene(color: Color(0.2, 0.2, 0.2)),
                    camera: makeTestOrthoCamera(left: -1, right: 1, top: 1, bottom: -1),
                )
            )
            dimComposer.addPass(
                UnrealBloomPass(resolution: Vector2(64, 64), strength: 1, radius: 0.5, threshold: 0.8)
            )
            dimComposer.render(deltaTime: 0)
            let dim = try dimRenderer.readRenderTargetPixels(dimComposer.readBuffer)
            #expect(testPixel(dim, 32, 18) == [0, 0, 0, 255])
        }

        @Test("UnrealBloomPass spreads light, is deterministic, resizes, and disposes")
        func spreadResizeDispose() async throws {
            let renderer = try makeTestRenderer(width: 64, height: 64)
            let scene = makeUnrealBloomScene()
            let composer = try EffectComposer(renderer: renderer)
            let pass = UnrealBloomPass(resolution: Vector2(256, 256), strength: 1, radius: 0.4, threshold: 0)
            composer.addPass(
                RenderPass(scene: scene, camera: makeTestOrthoCamera(left: -1, right: 1, top: 1, bottom: -1))
            )
            composer.addPass(pass)
            composer.render(deltaTime: 0)
            let screen = try await renderer.readPixels()
            let center = testPixel(screen, 32, 32)
            let neighbor = testPixel(screen, 32, 16)
            #expect(center[0] == 255)
            #expect(neighbor[0] > 0)
            #expect(screen.width == 64)

            do {
                let tintedRenderer = try makeTestRenderer(width: 64, height: 64)
                let tintedComposer = try EffectComposer(renderer: tintedRenderer)
                tintedComposer.renderToScreen = false
                tintedComposer.addPass(
                    RenderPass(
                        scene: makeUnrealBloomScene(color: Color(0.2, 0.2, 1)),
                        camera: makeTestOrthoCamera(left: -1, right: 1, top: 1, bottom: -1),
                    )
                )
                let tinted = UnrealBloomPass(resolution: Vector2(64, 64), strength: 1, radius: 0, threshold: 0.02)
                tinted.bloomTintColors[0] = Vector3(1, 0, 0)
                tinted.bloomTintColors[1] = Vector3(0, 0, 0)
                tinted.bloomTintColors[2] = Vector3(0, 0, 0)
                tinted.bloomTintColors[3] = Vector3(0, 0, 0)
                tinted.bloomTintColors[4] = Vector3(0, 0, 0)
                tintedComposer.addPass(tinted)
                tintedComposer.render(deltaTime: 0)
                let tintedReadback = try tintedRenderer.readRenderTargetPixels(tintedComposer.readBuffer)
                let pixel = testPixel(tintedReadback, 32, 22)
                #expect(pixel[0] > 0)
                #expect(pixel[2] == 0)
            }

            composer.render(deltaTime: 0)
            let repeated = try await renderer.readPixels()
            #expect(repeated.pixels == screen.pixels)

            composer.setSize(width: 32, height: 32)
            composer.render(deltaTime: 0)
            #expect(pass.renderTargetBright.width == 16)
            #expect(pass.renderTargetBright.height == 16)
            #expect(pass.renderTargetsHorizontal[0].width == 16)
            let resized = try await renderer.readPixels()
            #expect(resized.width == 64)

            var highPassDisposed = false
            var compositeDisposed = false
            var blendDisposed = false
            var blurDisposed = false
            pass.materialHighPassFilter.addEventListener("dispose") { _ in highPassDisposed = true }
            pass.compositeMaterial.addEventListener("dispose") { _ in compositeDisposed = true }
            pass.blendMaterial.addEventListener("dispose") { _ in blendDisposed = true }
            pass.separableBlurMaterials[0].addEventListener("dispose") { _ in blurDisposed = true }
            pass.dispose()
            #expect(highPassDisposed)
            #expect(compositeDisposed)
            #expect(blendDisposed)
            #expect(blurDisposed)
        }
    }
#endif
