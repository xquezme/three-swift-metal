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
    @Suite("ShaderPass")
    struct ShaderPassTests {
        @Test("ShaderPass exposes textureID, material, uniforms, and fsQuad")
        func apiSurface() {
            let pass = ShaderPass(shader: ShaderPass.Shader.copy)
            #expect(pass.textureID == "tDiffuse")
            #expect(pass.material.name == "CopyShader")
            #expect(pass.material.uniforms["opacity"] != nil)
            #expect(pass.material.uniforms["tDiffuse"] != nil)
            #expect(pass.uniforms["opacity"] === pass.material.uniforms["opacity"])
            #expect(pass.uniforms["tDiffuse"] === pass.material.uniforms["tDiffuse"])
            #expect(pass.fsQuad.material === pass.material)
            #expect(pass.enabled)
            #expect(pass.needsSwap)
            #expect(!pass.clear)

            let replacement = Uniform(CGFloat(0.25))
            pass.uniforms["opacity"] = replacement
            #expect(pass.material.uniforms["opacity"] === replacement)

            let custom = ShaderPass.Shader(
                uniforms: ["amount": Uniform(CGFloat(1))],
                fragmentShader: "void main() { gl_FragColor = vec4(1.0); }",
            )
            let customPass = ShaderPass(shader: custom)
            #expect(customPass.material.uniforms["tDiffuse"] != nil)
            #expect(customPass.material.uniforms["amount"] != nil)
        }

        @Test("ShaderPass setSize updates a resolution Vector2 uniform")
        func setSizeResolution() {
            let pass = ShaderPass(
                shader: ShaderPass.Shader(
                    uniforms: ["resolution": Uniform(Vector2())],
                    fragmentShader: "void main() { gl_FragColor = vec4(1.0); }",
                )
            )
            pass.setSize(width: 80, height: 40)
            let resolution = pass.uniforms["resolution"]?.value as? Vector2
            #expect(resolution?.x == 80)
            #expect(resolution?.y == 40)
            pass.setSize(width: 16, height: 12)
            let updated = pass.uniforms["resolution"]?.value as? Vector2
            #expect(updated?.x == 16)
            #expect(updated?.y == 12)
        }

        @Test("Invert ShaderPass transforms scene colors on the canvas")
        func invertToScreen() async throws {
            let renderer = try makeTestRenderer(width: 64, height: 64)
            let scene = makeTestBoxScene(background: Color(0, 0, 1))
            let pass = ShaderPass(
                shader: ShaderPass.Shader(
                    name: "InvertShader",
                    fragmentShader: testInvertFragmentShader,
                )
            )
            let composer = try EffectComposer(renderer: renderer)
            composer.addPass(RenderPass(scene: scene, camera: makeTestOrthoCamera()))
            composer.addPass(pass)

            composer.render(deltaTime: 0)

            let readback = try await renderer.readPixels()
            #expect(testPixel(readback, 32, 32) == [0, 255, 255, 255])
            #expect(testPixel(readback, 3, 3) == [255, 255, 0, 255])
            #expect(pass.renderToScreen)
            let bound = pass.material.uniforms["tDiffuse"]?.value as? Texture
            #expect(bound?.isRenderTargetTexture == true)
        }

        @Test("ShaderPass writes its result to the read buffer after swapping")
        func invertToBuffer() throws {
            let renderer = try makeTestRenderer(width: 64, height: 64)
            let scene = makeTestBoxScene(background: Color(0, 0, 1))
            let composer = try EffectComposer(renderer: renderer)
            composer.renderToScreen = false
            let pass = ShaderPass(
                shader: ShaderPass.Shader(
                    name: "InvertShader",
                    fragmentShader: testInvertFragmentShader,
                )
            )
            composer.addPass(RenderPass(scene: scene, camera: makeTestOrthoCamera()))
            composer.addPass(pass)

            composer.render(deltaTime: 0)

            #expect(composer.readBuffer === composer.renderTarget1)
            #expect(composer.writeBuffer === composer.renderTarget2)
            #expect(!pass.renderToScreen)
            let readback = try renderer.readRenderTargetPixels(composer.readBuffer)
            #expect(testPixel(readback, 32, 32) == [0, 255, 255, 255])
            #expect(testPixel(readback, 3, 3) == [255, 255, 0, 255])
        }

        @Test("Grayscale ShaderPass uses a float uniform in the transpiler subset")
        func grayscaleAmount() throws {
            let renderer = try makeTestRenderer(width: 64, height: 64)
            let scene = makeTestBoxScene(background: Color(0, 1, 0))
            let amount = Uniform(CGFloat(1))
            let pass = ShaderPass(
                shader: ShaderPass.Shader(
                    name: "GrayscaleShader",
                    uniforms: [
                        "tDiffuse": Uniform(Texture()),
                        "amount": amount,
                    ],
                    fragmentShader: testGrayscaleFragmentShader,
                )
            )
            let composer = try EffectComposer(renderer: renderer)
            composer.renderToScreen = false
            composer.addPass(RenderPass(scene: scene, camera: makeTestOrthoCamera()))
            composer.addPass(pass)

            composer.render(deltaTime: 0)
            let readback = try renderer.readRenderTargetPixels(composer.readBuffer)
            let meshGray = testSRGBByte(0.299)
            let backgroundGray = testSRGBByte(0.587)
            let center = testPixel(readback, 32, 32)
            let corner = testPixel(readback, 3, 3)
            for channel in 0..<3 {
                #expect(abs(Int(center[channel]) - meshGray) <= 2)
                #expect(abs(Int(corner[channel]) - backgroundGray) <= 2)
            }
            #expect(center[3] == 255)
            #expect(corner[3] == 255)

            pass.uniforms["amount"]?.value = CGFloat(0)
            composer.render(deltaTime: 0)
            let identity = try renderer.readRenderTargetPixels(composer.readBuffer)
            #expect(testPixel(identity, 32, 32) == [255, 0, 0, 255])
            #expect(testPixel(identity, 3, 3) == [0, 255, 0, 255])
        }

        @Test("Chained ShaderPasses compose invert and channel swap")
        func chainedPasses() throws {
            let renderer = try makeTestRenderer(width: 64, height: 64)
            let scene = makeTestBoxScene(background: Color(0, 0, 1))
            let invert = ShaderPass(
                shader: ShaderPass.Shader(
                    name: "InvertShader",
                    fragmentShader: testInvertFragmentShader,
                )
            )
            let swap = ShaderPass(
                shader: ShaderPass.Shader(
                    name: "SwapRedBlueShader",
                    fragmentShader: testSwapRedBlueFragmentShader,
                )
            )
            let composer = try EffectComposer(renderer: renderer)
            composer.renderToScreen = false
            composer.addPass(RenderPass(scene: scene, camera: makeTestOrthoCamera()))
            composer.addPass(invert)
            composer.addPass(swap)

            composer.render(deltaTime: 0)

            #expect(composer.readBuffer === composer.renderTarget2)
            #expect(composer.writeBuffer === composer.renderTarget1)
            #expect(!invert.renderToScreen)
            #expect(!swap.renderToScreen)
            let readback = try renderer.readRenderTargetPixels(composer.readBuffer)
            #expect(testPixel(readback, 32, 32) == [255, 255, 0, 255])
            #expect(testPixel(readback, 3, 3) == [0, 255, 255, 255])
        }

        @Test("CopyShader pass preserves the scene upright")
        func copyIdentity() async throws {
            let renderer = try makeTestRenderer(width: 64, height: 64)
            let scene = makeTestToneScene()
            let pass = ShaderPass(shader: .copy)
            let composer = try EffectComposer(renderer: renderer)
            composer.addPass(RenderPass(scene: scene, camera: makeTestOrthoCamera()))
            composer.addPass(pass)

            composer.render(deltaTime: 0)

            let readback = try await renderer.readPixels()
            #expect(testPixel(readback, 32, 8) == [255, 0, 0, 255])
            #expect(testPixel(readback, 32, 55) == [0, 0, 255, 255])
            #expect(pass.renderToScreen)
        }

        @Test("CopyShader opacity scales the copied texel")
        func copyOpacity() async throws {
            let renderer = try makeTestRenderer(width: 64, height: 64)
            let scene = makeTestSolidScene(Color(1, 0, 0))
            let pass = ShaderPass(shader: .copy)
            pass.uniforms["opacity"]?.value = CGFloat(0.5)
            let composer = try EffectComposer(renderer: renderer)
            composer.addPass(
                RenderPass(scene: scene, camera: makeTestOrthoCamera(left: -1, right: 1, top: 1, bottom: -1))
            )
            composer.addPass(pass)

            composer.render(deltaTime: 0)

            let readback = try await renderer.readPixels()
            let pixel = testPixel(readback, 32, 32)
            #expect(abs(Int(pixel[0]) - testSRGBByte(0.5)) <= 1)
            #expect(pixel[1] == 0)
            #expect(pixel[2] == 0)
            #expect(abs(Int(pixel[3]) - 128) <= 1)
        }

        @Test("A custom textureID binds the read buffer to a differently named sampler")
        func customTextureID() throws {
            let renderer = try makeTestRenderer(width: 64, height: 64)
            let scene = makeTestBoxScene(background: Color(0, 0, 1))
            let shader = ShaderPass.Shader(
                name: "CustomSamplerShader",
                uniforms: ["scene": Uniform(Texture())],
                fragmentShader: """
                    uniform sampler2D scene;
                    varying vec2 vUv;
                    void main() {
                        vec4 c = texture2D(scene, vUv);
                        gl_FragColor = vec4(1.0 - c.r, 1.0 - c.g, 1.0 - c.b, c.a);
                    }
                    """,
            )
            let pass = ShaderPass(shader: shader, textureID: "scene")
            #expect(pass.textureID == "scene")
            #expect(pass.material.uniforms["scene"] != nil)
            let composer = try EffectComposer(renderer: renderer)
            composer.renderToScreen = false
            composer.addPass(RenderPass(scene: scene, camera: makeTestOrthoCamera()))
            composer.addPass(pass)

            composer.render(deltaTime: 0)

            let readback = try renderer.readRenderTargetPixels(composer.readBuffer)
            #expect(testPixel(readback, 32, 32) == [0, 255, 255, 255])
            #expect(testPixel(readback, 3, 3) == [255, 255, 0, 255])
        }

        @Test("ShaderPass dispose disposes its material")
        func dispose() {
            let pass = ShaderPass(shader: .copy)
            var disposed = false
            pass.material.addEventListener("dispose") { _ in
                disposed = true
            }
            pass.dispose()
            #expect(disposed)
        }
    }
#endif
