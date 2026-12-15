#if canImport(Metal)
    import Metal
    import Testing
    @testable import ThreeRenderMetal

    @MainActor
    @Suite("MetalContext")
    struct MetalContextTests {
        @Test("Creates a command buffer with the system device")
        func makesCommandBuffer() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let context = try MetalContext(device: device)
            #expect(context.device.name == device.name)

            let commandBuffer = try context.makeCommandBuffer()
            #expect(commandBuffer.status == .notEnqueued)
        }

        @Test("Compiles a minimal shader library")
        func compilesShader() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let context = try MetalContext(device: device)
            let library = try context.makeLibrary(
                source: """
                    #include <metal_stdlib>
                    using namespace metal;

                    vertex float4 testVertex(uint vertexID [[vertex_id]]) {
                        return float4(0.0, 0.0, 0.0, 1.0);
                    }
                    """,
                material: "TestMaterial",
            )
            #expect(library.functionNames.contains("testVertex"))
        }

        @Test("Invalid shader source reports material, defines, and diagnostics")
        func badShaderSource() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let context = try MetalContext(device: device)
            do {
                _ = try context.makeLibrary(
                    source: "this is not metal shading language",
                    material: "BrokenMaterial",
                    defines: ["THREE_ALPHA": "1", "THREE_BAKED": "0"],
                )
                Issue.record("Expected shaderCompilation error")
            } catch let error as MetalRenderError {
                guard case .shaderCompilation(let message) = error else {
                    Issue.record("Unexpected error: \(error)")
                    return
                }
                #expect(message.contains("material: BrokenMaterial"))
                #expect(message.contains("THREE_ALPHA=1"))
                #expect(message.contains("THREE_BAKED=0"))
                #expect(message.contains("message:"))
                #expect(error.description.contains("shader compilation failed"))
            } catch {
                Issue.record("Unexpected error: \(error)")
            }
        }
    }
#endif
