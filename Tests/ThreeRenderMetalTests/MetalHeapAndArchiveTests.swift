#if canImport(Metal)
    import Foundation
    import Metal
    import Testing
    import ThreeRenderMetal

    @MainActor
    @Suite("Metal heap and binary archives")
    struct MetalHeapAndArchiveTests {
        @Test("Heap allocator sub-allocates buffers and textures")
        func heapAllocation() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let heap = try MetalHeapAllocator(device: device, size: 4 * 1024 * 1024, storageMode: .private)
            #expect(heap.size >= 4 * 1024 * 1024)
            let buffer = try heap.makeBuffer(length: 4096)
            #expect(buffer.length == 4096)
            #expect(heap.usedSize >= 4096)
            let descriptor = MTLTextureDescriptor.texture2DDescriptor(
                pixelFormat: .rgba8Unorm,
                width: 32,
                height: 16,
                mipmapped: false,
            )
            descriptor.usage = [.shaderRead]
            descriptor.storageMode = .private
            let texture = try heap.makeTexture(descriptor: descriptor)
            #expect(texture.width == 32)
            #expect(texture.height == 16)
            #expect(heap.maxAvailableSize(alignment: 256) >= 0)
            #expect(heap.setPurgeableState(.nonVolatile) == .nonVolatile)
        }

        @Test("Binary archive serializes compute pipeline functions")
        func binaryArchiveSerialization() throws {
            #if targetEnvironment(simulator)
                return
            #else
                let device = try #require(MTLCreateSystemDefaultDevice())
                let library = try device.makeLibrary(
                    source: """
                        #include <metal_stdlib>
                        using namespace metal;
                        kernel void threeArchiveKernel(device float* values [[buffer(0)]], uint id [[thread_position_in_grid]]) {
                            values[id] = float(id);
                        }
                        """,
                    options: nil,
                )
                let function = try #require(library.makeFunction(name: "threeArchiveKernel"))
                let descriptor = MTLComputePipelineDescriptor()
                descriptor.label = "ThreeSwift.ArchiveKernel"
                descriptor.computeFunction = function
                let url = FileManager.default.temporaryDirectory
                    .appendingPathComponent("three-swift-\(UUID().uuidString).metalar")
                defer { try? FileManager.default.removeItem(at: url) }

                let archive = try MetalPipelineArchive(device: device)
                archive.label = "ThreeSwift"
                try archive.addComputePipeline(descriptor: descriptor)
                try archive.serialize(to: url)
                #expect(FileManager.default.fileExists(atPath: url.path))
                let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
                let size = (attributes[.size] as? NSNumber)?.intValue ?? 0
                #expect(size > 0)
                _ = try MetalPipelineArchive(url: url, device: device)
            #endif
        }

        @Test("Device capabilities expose ray tracing and shader function features")
        func expandedCapabilities() throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let renderer = try MetalRenderer(offscreenWidth: 8, offscreenHeight: 8)
            let capabilities = renderer.deviceCapabilities
            let device = renderer.device
            #expect(capabilities.supportsRaytracing == device.supportsRaytracing)
            #expect(capabilities.supportsRaytracingFromRender == device.supportsRaytracingFromRender)
            #expect(capabilities.supportsFunctionPointers == device.supportsFunctionPointers)
            #expect(capabilities.supportsDynamicLibraries == device.supportsDynamicLibraries)
        }
    }
#endif
