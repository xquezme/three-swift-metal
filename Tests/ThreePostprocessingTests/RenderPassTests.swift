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
    @Suite("RenderPass")
    struct RenderPassTests {
        @Test("RenderPass defaults mirror Three.js")
        func defaults() {
            let scene = Scene()
            let camera = PerspectiveCamera(60, 1, 0.1, 100)
            let pass = RenderPass(scene: scene, camera: camera)
            #expect(pass.isPass)
            #expect(pass.isRenderPass)
            #expect(pass.enabled)
            #expect(pass.clear)
            #expect(!pass.clearDepth)
            #expect(!pass.needsSwap)
            #expect(!pass.renderToScreen)
            #expect(pass.overrideMaterial == nil)
            #expect(pass.clearColor == nil)
            #expect(pass.clearAlpha == nil)
            #expect(pass.scene === scene)
            #expect(pass.camera === camera)
        }

        @Test("RenderPass renders a scene through the composer to the canvas")
        func rendersToScreen() async throws {
            let renderer = try makeTestRenderer(width: 64, height: 64)
            let scene = makeTestBoxScene()
            let camera = makeTestOrthoCamera()
            let composer = try EffectComposer(renderer: renderer)
            let pass = RenderPass(scene: scene, camera: camera)
            composer.addPass(pass)

            composer.render(deltaTime: 0)

            let readback = try await renderer.readPixels()
            #expect(testPixel(readback, 32, 32) == [255, 0, 0, 255])
            #expect(testPixel(readback, 3, 3) == [0, 255, 0, 255])
            #expect(pass.renderToScreen)
            #expect(renderer.renderTarget == nil)
        }

        @Test("RenderPass writes to the read buffer when not rendering to screen")
        func rendersToBuffer() throws {
            let renderer = try makeTestRenderer(width: 64, height: 64)
            let composer = try EffectComposer(renderer: renderer)
            composer.renderToScreen = false
            composer.addPass(RenderPass(scene: makeTestBoxScene(), camera: makeTestOrthoCamera()))
            #expect(composer.readBuffer === composer.renderTarget2)
            #expect(composer.writeBuffer === composer.renderTarget1)

            composer.render(deltaTime: 0)

            let readback = try renderer.readRenderTargetPixels(composer.readBuffer)
            #expect(testPixel(readback, 32, 32) == [255, 0, 0, 255])
            #expect(testPixel(readback, 3, 3) == [0, 255, 0, 255])
            #expect(composer.readBuffer === composer.renderTarget2)
            #expect(composer.writeBuffer === composer.renderTarget1)
        }

        @Test("RenderPass clear color and alpha override the renderer clear state")
        func clearColorAndAlpha() throws {
            let renderer = try makeTestRenderer(width: 32, height: 32)
            let scene = Scene()
            let camera = makeTestOrthoCamera()
            let composer = try EffectComposer(renderer: renderer)
            composer.renderToScreen = false
            let pass = RenderPass(
                scene: scene,
                camera: camera,
                clearColor: Color(1, 0, 0),
                clearAlpha: 0.5,
            )
            composer.addPass(pass)

            composer.render(deltaTime: 0)

            let readback = try renderer.readRenderTargetPixels(composer.readBuffer)
            let cleared = testPixel(readback, 16, 16)
            #expect(cleared[0] == 255)
            #expect(cleared[1] == 0)
            #expect(cleared[2] == 0)
            #expect(abs(Int(cleared[3]) - 128) <= 1)
            #expect(renderer.getClearColor().getHex() == 0x000000)
            #expect(renderer.getClearAlpha() == 1)
        }

        @Test("Scene background takes precedence over a RenderPass clear color")
        func backgroundOverridesClearColor() throws {
            let renderer = try makeTestRenderer(width: 32, height: 32)
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let composer = try EffectComposer(renderer: renderer)
            composer.renderToScreen = false
            composer.addPass(
                RenderPass(
                    scene: scene,
                    camera: makeTestOrthoCamera(),
                    clearColor: Color(1, 0, 0),
                    clearAlpha: 1,
                )
            )

            composer.render(deltaTime: 0)

            let readback = try renderer.readRenderTargetPixels(composer.readBuffer)
            #expect(testPixel(readback, 16, 16) == [0, 0, 255, 255])
        }

        @Test("RenderPass override material replaces mesh materials for one pass")
        func overrideMaterial() throws {
            let renderer = try makeTestRenderer(width: 64, height: 64)
            let scene = Scene()
            scene.background = Color(0, 1, 0)
            let redMaterial = MeshBasicMaterial(parameters: .init(color: 0xff0000))
            let mesh = Mesh(BoxGeometry(1, 1, 1), redMaterial)
            scene.add(mesh)
            let override = MeshBasicMaterial(parameters: .init(color: 0x0000ff))
            let composer = try EffectComposer(renderer: renderer)
            composer.renderToScreen = false
            composer.addPass(
                RenderPass(
                    scene: scene,
                    camera: makeTestOrthoCamera(),
                    overrideMaterial: override,
                )
            )

            composer.render(deltaTime: 0)

            let readback = try renderer.readRenderTargetPixels(composer.readBuffer)
            #expect(testPixel(readback, 32, 32) == [0, 0, 255, 255])
            #expect(testPixel(readback, 3, 3) == [0, 255, 0, 255])
            #expect(mesh.material === redMaterial)
            #expect(scene.overrideMaterial == nil)
        }

        @Test("RenderPass clearDepth clears depth before rendering")
        func clearDepth() throws {
            let renderer = try makeTestRenderer(width: 32, height: 32)
            let composer = try EffectComposer(renderer: renderer)
            composer.renderToScreen = false
            composer.addPass(
                RenderPass(
                    scene: makeTestBoxScene(),
                    camera: makeTestOrthoCamera(),
                    clearDepth: true,
                )
            )

            composer.render(deltaTime: 0)

            let readback = try renderer.readRenderTargetPixels(composer.readBuffer)
            #expect(testPixel(readback, 16, 16) == [255, 0, 0, 255])
            #expect(testPixel(readback, 2, 2) == [0, 255, 0, 255])
        }

        @Test("EffectComposer restores a pre-existing render target after a pass")
        func restoresActiveTarget() throws {
            let renderer = try makeTestRenderer(width: 32, height: 32)
            let otherTarget = try MetalRenderTarget(width: 16, height: 16)
            let composer = try EffectComposer(renderer: renderer)
            composer.addPass(
                RenderPass(
                    scene: makeTestSolidScene(),
                    camera: makeTestOrthoCamera(left: -1, right: 1, top: 1, bottom: -1),
                )
            )

            renderer.setRenderTarget(otherTarget)
            composer.render(deltaTime: 0)
            #expect(renderer.renderTarget === otherTarget)
        }

        @Test("RenderPass with clear disabled preserves the destination attachment")
        func clearFalsePreservesDestination() throws {
            let renderer = try makeTestRenderer(width: 4, height: 4)
            let target = try MetalRenderTarget(width: 4, height: 4)
            renderer.setRenderTarget(target)
            renderer.setClearColor(Color(1, 0, 0), alpha: 1)
            renderer.clear()
            renderer.setClearColor(Color(0, 0, 1), alpha: 1)
            let pass = RenderPass(scene: Scene(), camera: makeTestOrthoCamera(), clear: false)
            renderer.setRenderTarget(target)
            pass.render(renderer: renderer, writeBuffer: target, readBuffer: target, deltaTime: 0, maskActive: false)
            let readback = try renderer.readRenderTargetPixels(target)
            #expect(testPixel(readback, 2, 2) == [255, 0, 0, 255])
        }
    }
#endif
