#if canImport(Metal)
    import Metal
    import Testing
    @testable import ThreeRenderMetal
    import ThreeCore
    import ThreeMath
    import ThreeTextures

    @MainActor
    @Suite("Renderer API compatibility")
    struct RendererAPICompatibilityTests {
        @Test("Shader chunk and library registries")
        func shaderRegistries() {
            #expect(!ShaderChunk.chunks.isEmpty)
            #expect(ShaderChunk["common"] != nil)
            #expect(ShaderLib.basic.vertexShader.contains("basic_vert"))
            #expect(
                ShaderLib.standard.fragmentShader.contains("standard_frag")
                    || ShaderLib.standard.fragmentShader.contains("physical_frag")
            )
            #expect(ShaderLib.entries["phong"] != nil)
            #expect(ShaderLib.entries["sprite"] != nil)
        }

        @Test("WebGLUtils converts texture types")
        func webGLUtils() {
            let utils = WebGLUtils()
            #expect(utils.convert(UnsignedByteType, SRGBColorSpace) == .rgba8Unorm_srgb)
            #expect(utils.convert(UnsignedByteType, LinearSRGBColorSpace) == .rgba8Unorm)
            #expect(utils.convert(HalfFloatType) == .rgba16Float)
            #expect(utils.convert(FloatType) == .rgba32Float)
            #expect(utils.convert(ByteType) == nil)
        }

        @Test("WebGLCubeRenderTarget exposes cube texture surface")
        func webGLCubeRenderTarget() throws {
            let target = WebGLCubeRenderTarget(128)
            #expect(target.isWebGLCubeRenderTarget)
            #expect(target.width == 128)
            #expect(target.height == 128)
            #expect(target.texture.isRenderTargetTexture)
            #expect(target.texture.isCubeTexture)
            #expect(target.texture.images.count == 6)
            #expect(target.texture.generateMipmaps == false)
            let optionsTarget = WebGLCubeRenderTarget(1, .init(magFilter: NearestFilter))
            #expect(optionsTarget.width == 1 && optionsTarget.height == 1)
            #expect(optionsTarget.texture.magFilter == NearestFilter)
            target.dispose()
            optionsTarget.dispose()
            _ = MTLCreateSystemDefaultDevice()
        }
    }
#endif
