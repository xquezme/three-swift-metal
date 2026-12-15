#if canImport(Metal)
    import Metal
    import Testing
    import ThreeCore
    import ThreeMath
    @testable import ThreeRenderMetal

    @MainActor
    private func makeRenderer(width: Int = 16, height: Int = 16) throws -> MetalRenderer {
        _ = try #require(MTLCreateSystemDefaultDevice())
        return try MetalRenderer(offscreenWidth: width, offscreenHeight: height)
    }

    @MainActor
    private func expectInvalidTarget(
        _ error: MetalRenderError,
        contains text: String,
        sourceLocation: SourceLocation = #_sourceLocation,
    ) {
        guard case .invalidRenderTarget(let message) = error else {
            Issue.record("Unexpected error: \(error)", sourceLocation: sourceLocation)
            return
        }
        #expect(message.contains(text), sourceLocation: sourceLocation)
    }

    @MainActor
    @Suite("MetalRenderTarget")
    struct RenderTargetTests {
        @Test("Render target stores dimensions, formats, and textures")
        func properties() throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let target = try MetalRenderTarget(width: 64, height: 32)
            #expect(target.width == 64)
            #expect(target.height == 32)
            #expect(target.pixelFormat == .bgra8Unorm_srgb)
            #expect(target.depthFormat == .depth32Float)
            #expect(target.generateMipmaps == false)
            #expect(target.colorTexture != nil)
            #expect(target.colorTexture?.width == 64)
            #expect(target.colorTexture?.height == 32)
            #expect(target.colorTexture?.mipmapLevelCount == 1)
            #expect(target.colorTexture?.usage.contains(.renderTarget) == true)
            #expect(target.colorTexture?.usage.contains(.shaderRead) == true)
            #expect(target.depthTexture != nil)
            #expect(target.texture.width == 64)
            #expect(target.texture.height == 32)
            #expect(target.texture.isRenderTargetTexture == true)
            #expect(target.texture.flipY == false)
            #expect(target.texture.colorSpace == SRGBColorSpace)

            let noDepth = try MetalRenderTarget(width: 8, height: 8, depthFormat: .invalid)
            #expect(noDepth.depthFormat == .invalid)
            #expect(noDepth.depthTexture == nil)
            #expect(noDepth.colorTexture != nil)
        }

        @Test("Render target supports the renderer color formats")
        func pixelFormats() throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let formats: [MTLPixelFormat] = [
                .bgra8Unorm_srgb,
                .bgra8Unorm,
                .rgba8Unorm,
                .rgba8Unorm_srgb,
                .rgba16Float,
            ]
            for format in formats {
                let target = try MetalRenderTarget(width: 4, height: 4, pixelFormat: format)
                #expect(target.pixelFormat == format)
                #expect(target.colorTexture?.pixelFormat == format)
            }
            let linear = try MetalRenderTarget(width: 4, height: 4, pixelFormat: .rgba8Unorm)
            #expect(linear.texture.colorSpace == NoColorSpace)
        }

        @Test("Render target supports the renderer depth formats")
        func depthFormats() throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            for format in [MTLPixelFormat.depth32Float, .depth16Unorm, .depth32Float_stencil8] {
                let target = try MetalRenderTarget(width: 4, height: 4, depthFormat: format)
                #expect(target.depthFormat == format)
                #expect(target.depthTexture?.pixelFormat == format)
            }
        }

        @Test("Render target validates dimensions")
        func invalidDimensions() throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            do {
                _ = try MetalRenderTarget(width: 0, height: 64)
                Issue.record("Expected invalidRenderTarget error")
            } catch {
                expectInvalidTarget(error, contains: "positive")
            }
            do {
                _ = try MetalRenderTarget(width: 64, height: 0)
                Issue.record("Expected invalidRenderTarget error")
            } catch {
                expectInvalidTarget(error, contains: "positive")
            }
            do {
                _ = try MetalRenderTarget(width: -4, height: 4)
                Issue.record("Expected invalidRenderTarget error")
            } catch {
                expectInvalidTarget(error, contains: "positive")
            }
        }

        @Test("Render target rejects unsupported pixel formats")
        func invalidPixelFormat() throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            do {
                _ = try MetalRenderTarget(width: 4, height: 4, pixelFormat: .depth32Float)
                Issue.record("Expected invalidRenderTarget error")
            } catch {
                expectInvalidTarget(error, contains: "color pixel format")
            }
            do {
                _ = try MetalRenderTarget(width: 4, height: 4, depthFormat: .stencil8)
                Issue.record("Expected invalidRenderTarget error")
            } catch {
                expectInvalidTarget(error, contains: "depth pixel format")
            }
        }

        @Test("GenerateMipmaps allocates the full mip chain")
        func mipmaps() throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let target = try MetalRenderTarget(width: 16, height: 16, generateMipmaps: true)
            #expect(target.generateMipmaps)
            #expect(target.colorTexture?.mipmapLevelCount == 5)
            #expect(target.texture.generateMipmaps)
            #expect(target.texture.minFilter == .linearMipmapLinear)
        }

        @Test("Render target defaults to a single sample")
        func defaultSampleCount() throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let target = try MetalRenderTarget(width: 8, height: 8)
            #expect(target.sampleCount == 1)
            #expect(target.multisampleColorTexture == nil)
            #expect(target.colorTexture?.textureType == .type2D)
            #expect(target.colorTexture?.sampleCount == 1)
            #expect(target.depthTexture?.textureType == .type2D)
            #expect(target.depthTexture?.sampleCount == 1)
            let descriptor = try #require(
                target.makeRenderPassDescriptor(clearColor: MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1))
            )
            #expect(descriptor.colorAttachments[0].storeAction == .store)
            #expect(descriptor.colorAttachments[0].resolveTexture == nil)
        }

        @Test("Multisampled targets allocate multisample attachments and a resolve texture")
        func multisampleAttachments() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            guard device.supportsTextureSampleCount(4) else { return }
            let target = try MetalRenderTarget(width: 16, height: 12, sampleCount: 4)
            #expect(target.sampleCount == 4)
            #expect(target.colorTexture?.textureType == .type2D)
            #expect(target.colorTexture?.sampleCount == 1)
            #expect(target.colorTexture?.width == 16)
            #expect(target.colorTexture?.height == 12)
            #expect(target.colorTexture?.usage.contains(.renderTarget) == true)
            #expect(target.colorTexture?.usage.contains(.shaderRead) == true)
            let multisample = try #require(target.multisampleColorTexture)
            #expect(multisample.textureType == .type2DMultisample)
            #expect(multisample.sampleCount == 4)
            #expect(multisample.pixelFormat == .bgra8Unorm_srgb)
            #expect(multisample.usage.contains(.renderTarget) == true)
            let depth = try #require(target.depthTexture)
            #expect(depth.textureType == .type2DMultisample)
            #expect(depth.sampleCount == 4)
            #expect(depth.pixelFormat == .depth32Float)

            let descriptor = try #require(
                target.makeRenderPassDescriptor(
                    clearColor: MTLClearColor(red: 0.25, green: 0.5, blue: 0.75, alpha: 1)
                )
            )
            #expect(descriptor.colorAttachments[0].texture === multisample)
            #expect(descriptor.colorAttachments[0].resolveTexture === target.colorTexture)
            #expect(descriptor.colorAttachments[0].storeAction == .multisampleResolve)
            #expect(descriptor.colorAttachments[0].loadAction == .clear)
        }

        @Test("Multisampled targets preserve mipmaps and optional depth")
        func multisampleOptions() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            guard device.supportsTextureSampleCount(4) else { return }
            let mipmapped = try MetalRenderTarget(width: 16, height: 16, generateMipmaps: true, sampleCount: 4)
            #expect(mipmapped.colorTexture?.mipmapLevelCount == 5)
            #expect(mipmapped.multisampleColorTexture?.mipmapLevelCount == 1)
            let sampleCount = device.supportsTextureSampleCount(2) ? 2 : 4
            let depthless = try MetalRenderTarget(width: 8, height: 8, depthFormat: .invalid, sampleCount: sampleCount)
            #expect(depthless.depthTexture == nil)
            #expect(depthless.multisampleColorTexture?.sampleCount == sampleCount)
        }

        @Test("Render target supports every device-supported sample count")
        func supportedSampleCounts() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            for count in [1, 2, 4, 8] {
                if count == 1 || device.supportsTextureSampleCount(count) {
                    let target = try MetalRenderTarget(width: 4, height: 4, sampleCount: count)
                    #expect(target.sampleCount == count)
                    if count == 1 {
                        #expect(target.multisampleColorTexture == nil)
                    } else {
                        #expect(target.multisampleColorTexture?.sampleCount == count)
                        #expect(target.depthTexture?.sampleCount == count)
                    }
                } else {
                    do {
                        _ = try MetalRenderTarget(width: 4, height: 4, sampleCount: count)
                        Issue.record("Expected invalid render target error for sample count \(count)")
                    } catch {
                        expectInvalidTarget(error, contains: "sample count")
                    }
                }
            }
        }

        @Test("Render target rejects unsupported sample counts")
        func invalidSampleCount() throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            for count in [0, 3, 5, 16] {
                do {
                    _ = try MetalRenderTarget(width: 4, height: 4, sampleCount: count)
                    Issue.record("Expected invalid render target error for sample count \(count)")
                } catch {
                    expectInvalidTarget(error, contains: "sample count")
                }
            }
        }

        @Test("Dispose releases multisample textures")
        func disposeMultisample() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            guard device.supportsTextureSampleCount(4) else { return }
            let target = try MetalRenderTarget(width: 8, height: 8, sampleCount: 4)
            #expect(target.multisampleColorTexture != nil)
            target.dispose()
            #expect(target.colorTexture == nil)
            #expect(target.multisampleColorTexture == nil)
            #expect(target.depthTexture == nil)
        }

        @Test("Dispose releases textures and makes readback fail")
        func dispose() throws {
            let renderer = try makeRenderer()
            let target = try MetalRenderTarget(width: 8, height: 8)
            renderer.setRenderTarget(target)
            renderer.setClearColor(Color(1, 0, 0), alpha: 1)
            renderer.clear()
            #expect(try renderer.readRenderTargetPixels().pixels.prefix(4) == [255, 0, 0, 255])

            target.dispose()
            #expect(target.colorTexture == nil)
            #expect(target.depthTexture == nil)
            do {
                _ = try renderer.readRenderTargetPixels(target)
                Issue.record("Expected readbackFailed error")
            } catch let error as MetalRenderError {
                guard case .readbackFailed = error else {
                    Issue.record("Unexpected error: \(error)")
                    return
                }
            } catch {
                Issue.record("Unexpected error: \(error)")
            }
        }

        @Test("readRenderTargetPixels uses the active target or an explicit target")
        func readbackSelection() throws {
            let renderer = try makeRenderer()
            do {
                _ = try renderer.readRenderTargetPixels()
                Issue.record("Expected readbackFailed error without an active target")
            } catch let error as MetalRenderError {
                guard case .readbackFailed = error else {
                    Issue.record("Unexpected error: \(error)")
                    return
                }
            } catch {
                Issue.record("Unexpected error: \(error)")
            }

            let first = try MetalRenderTarget(width: 4, height: 4)
            let second = try MetalRenderTarget(width: 6, height: 2)
            renderer.setRenderTarget(first)
            renderer.setClearColor(Color(1, 0, 0), alpha: 1)
            renderer.clear()
            renderer.setRenderTarget(second)
            renderer.setClearColor(Color(0, 1, 0), alpha: 1)
            renderer.clear()

            let active = try renderer.readRenderTargetPixels()
            #expect(active.width == 6)
            #expect(active.height == 2)
            #expect(Array(active.pixels.prefix(4)) == [0, 255, 0, 255])

            let explicit = try renderer.readRenderTargetPixels(first)
            #expect(explicit.width == 4)
            #expect(explicit.height == 4)
            #expect(Array(explicit.pixels.prefix(4)) == [255, 0, 0, 255])
        }
    }
#endif
