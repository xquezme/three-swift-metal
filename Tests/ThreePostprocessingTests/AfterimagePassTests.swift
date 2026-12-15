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
    @Suite("AfterimagePass")
    struct AfterimagePassTests {
        @Test("AfterimagePass defaults mirror Three.js")
        func defaults() {
            let pass = AfterimagePass()
            #expect(pass.damp == 0.96)
            #expect(pass.uniforms["damp"]?.value as? CGFloat == 0.96)
            #expect(pass.uniforms["tOld"] != nil)
            #expect(pass.uniforms["tNew"] != nil)
            #expect(pass.needsSwap)
            #expect(!pass.clear)
            pass.damp = 0.5
            #expect(pass.uniforms["damp"]?.value as? CGFloat == 0.5)
        }

        @Test("AfterimagePass blends the previous frame into the current frame")
        func blending() throws {
            let renderer = try makeTestRenderer(width: 64, height: 64)
            let scene = Scene()
            let material = MeshBasicMaterial(parameters: .init(color: 0xff0000))
            let mesh = Mesh(PlaneGeometry(4, 4), material)
            scene.add(mesh)
            let camera = makeTestOrthoCamera(left: -2, right: 2, top: 2, bottom: -2)

            let composer = try EffectComposer(renderer: renderer)
            composer.renderToScreen = false
            composer.addPass(RenderPass(scene: scene, camera: camera))
            let pass = AfterimagePass(damp: 0.9)
            composer.addPass(pass)
            composer.render(deltaTime: 0)
            let first = try renderer.readRenderTargetPixels(composer.readBuffer)
            #expect(testPixel(first, 32, 32) == [255, 0, 0, 255])

            material.color.setRGB(0, 0, 1)
            composer.render(deltaTime: 0)
            let second = try renderer.readRenderTargetPixels(composer.readBuffer)
            let pixel = testPixel(second, 32, 32)
            #expect(pixel[0] > 100)
            #expect(pixel[1] == 0)
            #expect(pixel[2] == 255)
            #expect(pixel[3] == 255)

            composer.render(deltaTime: 0)
            let third = try renderer.readRenderTargetPixels(composer.readBuffer)
            let thirdPixel = testPixel(third, 32, 32)
            #expect(Int(thirdPixel[0]) < Int(pixel[0]))

            let deterministicRenderer = try makeTestRenderer(width: 64, height: 64)
            let deterministicScene = Scene()
            let deterministicMaterial = MeshBasicMaterial(parameters: .init(color: 0xff0000))
            deterministicScene.add(Mesh(PlaneGeometry(4, 4), deterministicMaterial))
            let deterministicComposer = try EffectComposer(renderer: deterministicRenderer)
            deterministicComposer.renderToScreen = false
            deterministicComposer.addPass(RenderPass(scene: deterministicScene, camera: camera))
            deterministicComposer.addPass(AfterimagePass(damp: 0.9))
            deterministicComposer.render(deltaTime: 0)
            deterministicMaterial.color.setRGB(0, 0, 1)
            deterministicComposer.render(deltaTime: 0)
            let deterministic = try deterministicRenderer.readRenderTargetPixels(deterministicComposer.readBuffer)
            #expect(deterministic.pixels == second.pixels)
        }

        @Test("AfterimagePass resizes, chains, and disposes")
        func resizeChainDispose() throws {
            let renderer = try makeTestRenderer(width: 64, height: 64)
            let scene = makeTestSolidScene(Color(1, 0.5, 0))
            let composer = try EffectComposer(renderer: renderer)
            composer.renderToScreen = false
            composer.addPass(
                RenderPass(scene: scene, camera: makeTestOrthoCamera(left: -2, right: 2, top: 2, bottom: -2))
            )
            let pass = AfterimagePass(damp: 1)
            composer.addPass(pass)
            composer.addPass(FilmPass(intensity: 0.25))
            composer.render(deltaTime: 0)
            let chained = try renderer.readRenderTargetPixels(composer.readBuffer)
            #expect(chained.width == 64)

            composer.setSize(width: 32, height: 32)
            composer.render(deltaTime: 0)
            let resized = try renderer.readRenderTargetPixels(composer.readBuffer)
            #expect(resized.width == 32)
            #expect(resized.height == 32)

            var compDisposed = false
            var copyDisposed = false
            pass.compFsMaterial.addEventListener("dispose") { _ in compDisposed = true }
            pass.copyFsMaterial.addEventListener("dispose") { _ in copyDisposed = true }
            pass.dispose()
            #expect(compDisposed)
            #expect(copyDisposed)
        }
    }
#endif
