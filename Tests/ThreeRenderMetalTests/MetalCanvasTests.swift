#if canImport(Metal)
    import CoreGraphics
    import Metal
    import QuartzCore
    import Testing
    @testable import ThreeRenderMetal

    @MainActor
    @Suite("OffscreenMetalCanvas")
    struct OffscreenMetalCanvasTests {
        private func makeCanvas(
            width: Int = 4,
            height: Int = 4,
            pixelFormat: MTLPixelFormat = .bgra8Unorm_srgb,
            storageMode: MTLStorageMode = .private,
        ) throws -> (any MTLDevice, OffscreenMetalCanvas) {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let canvas = try OffscreenMetalCanvas(
                device: device,
                width: width,
                height: height,
                pixelFormat: pixelFormat,
                storageMode: storageMode,
            )
            return (device, canvas)
        }

        @Test("Default render target properties")
        func defaults() throws {
            let (_, canvas) = try makeCanvas(width: 8, height: 4)
            #expect(canvas.width == 8)
            #expect(canvas.height == 4)
            #expect(canvas.drawableSize == CGSize(width: 8, height: 4))
            #expect(canvas.pixelFormat == .bgra8Unorm_srgb)
            #expect(canvas.storageMode == .private)
            #expect(canvas.texture.width == 8)
            #expect(canvas.texture.height == 4)
            #expect(canvas.texture.pixelFormat == .bgra8Unorm_srgb)
            #expect(canvas.texture.usage == .renderTarget)
            #expect(canvas.texture.storageMode == .private)
        }

        @Test("Rejects non-positive dimensions")
        func rejectsEmptySize() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            #expect(throws: MetalRenderError.self) {
                _ = try OffscreenMetalCanvas(device: device, width: 0, height: 4)
            }
            #expect(throws: MetalRenderError.self) {
                _ = try OffscreenMetalCanvas(device: device, width: 4, height: -1)
            }
        }

        @Test("Render pass descriptor targets the canvas texture")
        func renderPassDescriptor() throws {
            let (_, canvas) = try makeCanvas()
            let clearColor = MTLClearColor(red: 0.25, green: 0.5, blue: 0.75, alpha: 1)
            let descriptor = try #require(canvas.makeRenderPassDescriptor(clearColor: clearColor))
            let attachment = try #require(descriptor.colorAttachments[0])
            #expect(attachment.texture === canvas.texture)
            #expect(attachment.loadAction == .clear)
            #expect(attachment.storeAction == .store)
            #expect(attachment.clearColor.red == 0.25)
            #expect(attachment.clearColor.green == 0.5)
            #expect(attachment.clearColor.blue == 0.75)
            #expect(attachment.clearColor.alpha == 1)
        }

        @Test("Resizing recreates the texture")
        func resizing() throws {
            let (_, canvas) = try makeCanvas(width: 4, height: 4)
            let originalTexture = canvas.texture
            canvas.drawableSize = CGSize(width: 16, height: 8)
            #expect(canvas.width == 16)
            #expect(canvas.height == 8)
            #expect(canvas.texture.width == 16)
            #expect(canvas.texture.height == 8)
            #expect(canvas.texture !== originalTexture)
            #expect(canvas.pixelFormat == .bgra8Unorm_srgb)
        }

        @Test(
            "Clear color readback converts BGRA to RGBA",
            arguments: [
                (MTLClearColor(red: 1, green: 0, blue: 0, alpha: 1), [UInt8(255), 0, 0, 255]),
                (MTLClearColor(red: 0, green: 1, blue: 0, alpha: 1), [UInt8(0), 255, 0, 255]),
                (MTLClearColor(red: 0, green: 0, blue: 1, alpha: 1), [UInt8(0), 0, 255, 255]),
            ],
        )
        func clearColorReadback(clearColor: MTLClearColor, expected: [UInt8]) throws {
            let (device, canvas) = try makeCanvas(width: 3, height: 2)
            let queue = try #require(device.makeCommandQueue())
            let descriptor = try #require(canvas.makeRenderPassDescriptor(clearColor: clearColor))
            let commandBuffer = try #require(queue.makeCommandBuffer())
            let encoder = try #require(commandBuffer.makeRenderCommandEncoder(descriptor: descriptor))
            encoder.endEncoding()
            commandBuffer.commit()
            commandBuffer.waitUntilCompleted()
            #expect(commandBuffer.status == .completed)

            let pixels = try canvas.readbackRGBA8(using: queue)
            #expect(pixels.count == 3 * 2 * 4)
            for pixel in 0..<(3 * 2) {
                let offset = pixel * 4
                #expect(Array(pixels[offset..<(offset + 4)]) == expected)
            }
        }

        @Test("RGBA8 format readback is not swizzled")
        func rgbaReadback() throws {
            let (device, canvas) = try makeCanvas(width: 2, height: 2, pixelFormat: .rgba8Unorm)
            let queue = try #require(device.makeCommandQueue())
            let descriptor = try #require(
                canvas.makeRenderPassDescriptor(clearColor: MTLClearColor(red: 1, green: 0, blue: 0, alpha: 1))
            )
            let commandBuffer = try #require(queue.makeCommandBuffer())
            let encoder = try #require(commandBuffer.makeRenderCommandEncoder(descriptor: descriptor))
            encoder.endEncoding()
            commandBuffer.commit()
            commandBuffer.waitUntilCompleted()

            let pixels = try canvas.readbackRGBA8(using: queue)
            #expect(Array(pixels.prefix(4)) == [255, 0, 0, 255])
        }
    }

    @MainActor
    @Suite("CAMetalLayerCanvas")
    struct CAMetalLayerCanvasTests {
        @Test("Forwards size and pixel format to the layer")
        func forwardsProperties() {
            let canvas = CAMetalLayerCanvas(pixelFormat: .bgra8Unorm)
            #expect(canvas.pixelFormat == .bgra8Unorm)
            canvas.drawableSize = CGSize(width: 64, height: 32)
            #expect(canvas.layer.drawableSize == CGSize(width: 64, height: 32))
            #expect(canvas.drawableSize == CGSize(width: 64, height: 32))
        }

        @Test("Wraps an existing layer")
        func wrapsLayer() {
            let layer = CAMetalLayer()
            layer.pixelFormat = .rgba16Float
            let canvas = CAMetalLayerCanvas(layer: layer)
            #expect(canvas.layer === layer)
            #expect(canvas.pixelFormat == .rgba16Float)
        }
    }
#endif
