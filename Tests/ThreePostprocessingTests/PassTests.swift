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
    @Suite("Pass and FullScreenQuad")
    struct PassTests {
        @Test("Pass exposes Three.js defaults and no-op hooks")
        func defaults() throws {
            let pass = Pass()
            #expect(pass.isPass)
            #expect(pass.enabled)
            #expect(pass.needsSwap)
            #expect(!pass.clear)
            #expect(!pass.renderToScreen)

            pass.setSize(width: 32, height: 16)
            let renderer = try makeTestRenderer()
            let readBuffer = try MetalRenderTarget(width: 8, height: 8)
            let writeBuffer = try MetalRenderTarget(width: 8, height: 8)
            pass.render(
                renderer: renderer,
                writeBuffer: writeBuffer,
                readBuffer: readBuffer,
                deltaTime: 0.016,
                maskActive: false,
            )
            #expect(renderer.renderTarget == nil)
            pass.dispose()
        }

        @Test("FullScreenQuad renders and swaps materials")
        func fullScreenQuad() throws {
            let renderer = try makeTestRenderer(width: 32, height: 32)
            let target = try MetalRenderTarget(width: 32, height: 32)
            let red = MeshBasicMaterial(parameters: .init(color: 0xff0000))
            let quad = FullScreenQuad(material: red)
            #expect(quad.material === red)

            renderer.setRenderTarget(target)
            quad.render(renderer)
            let redReadback = try renderer.readRenderTargetPixels()
            #expect(testPixel(redReadback, 16, 16) == [255, 0, 0, 255])
            #expect(testPixel(redReadback, 1, 1) == [255, 0, 0, 255])

            let blue = MeshBasicMaterial(parameters: .init(color: 0x0000ff))
            quad.material = blue
            quad.render(renderer)
            let blueReadback = try renderer.readRenderTargetPixels()
            #expect(testPixel(blueReadback, 16, 16) == [0, 0, 255, 255])
            #expect(testPixel(blueReadback, 30, 30) == [0, 0, 255, 255])
            quad.dispose()
        }

        @Test("CopyShader definition carries tDiffuse, opacity, and copy GLSL")
        func copyShaderDefinition() {
            let definition = CopyShader()
            #expect(definition.name == "CopyShader")
            #expect(definition.uniforms["opacity"]?.value as? CGFloat == 1)
            #expect(definition.uniforms["tDiffuse"]?.value is Texture)
            #expect(definition.vertexShader.contains("vUv = uv;"))
            #expect(
                definition.vertexShader.contains(
                    "gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);"
                )
            )
            #expect(definition.fragmentShader.contains("texture2D(tDiffuse, vUv)"))
            #expect(definition.fragmentShader.contains("opacity * texel"))

            let first = ShaderPass.Shader.copy
            let second = ShaderPass.Shader.copy
            #expect(first.name == "CopyShader")
            #expect(first.uniforms["opacity"] !== second.uniforms["opacity"])
        }
    }
#endif
