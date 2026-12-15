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

    @MainActor
    @Suite("SSAARenderPass")
    struct SSAARenderPassTests {
        @Test("Exposes Three.js defaults")
        func defaults() {
            let scene = Scene()
            let camera = PerspectiveCamera()
            let pass = SSAARenderPass(scene: scene, camera: camera)
            #expect(pass.scene === scene)
            #expect(pass.camera === camera)
            #expect(pass.sampleLevel == 4)
            #expect(pass.unbiased)
            #expect(!pass.stencilBuffer)
            #expect(pass.clearAlpha == 0)
            #expect(pass.needsSwap)
            pass.setSize(width: 32, height: 32)
            pass.dispose()
        }

        @Test("Accumulates jittered samples into the composer output")
        func rendersAccumulatedScene() async throws {
            let renderer = try makeTestRenderer(width: 64, height: 64)
            let scene = makeTestSolidScene(Color(1, 0, 0))
            let camera = makeTestOrthoCamera()
            let composer = try EffectComposer(renderer: renderer)
            let pass = SSAARenderPass(scene: scene, camera: camera)
            pass.sampleLevel = 0
            composer.addPass(pass)
            composer.render(deltaTime: 0)

            let single = testPixel(try await renderer.readPixels(), 32, 32)
            #expect(single[0] >= 250)
            #expect(single[1] <= 5)
            #expect(single[2] <= 5)
            #expect(single[3] >= 250)

            pass.sampleLevel = 2
            composer.render(deltaTime: 0)
            let fourSamples = testPixel(try await renderer.readPixels(), 32, 32)
            #expect(fourSamples[0] >= 250, "fourSamples \(fourSamples)")
            #expect(fourSamples[1] <= 5, "fourSamples \(fourSamples)")
            #expect(fourSamples[2] <= 5, "fourSamples \(fourSamples)")
            composer.dispose()
        }

        @Test("Preserves an enabled camera view offset")
        func preservesViewOffset() async throws {
            let renderer = try makeTestRenderer(width: 64, height: 64)
            let scene = makeTestSolidScene()
            let camera = makeTestOrthoCamera()
            camera.setViewOffset(64, 64, 2, 3, 32, 32)
            let pass = SSAARenderPass(scene: scene, camera: camera)
            pass.sampleLevel = 1
            let composer = try EffectComposer(renderer: renderer)
            composer.addPass(pass)
            composer.render(deltaTime: 0)

            let view = try #require(camera.view)
            #expect(view.enabled)
            #expect(view.fullWidth == 64)
            #expect(view.fullHeight == 64)
            #expect(view.offsetX == 2)
            #expect(view.offsetY == 3)
            #expect(view.width == 32)
            #expect(view.height == 32)
            composer.dispose()
        }
    }
#endif
