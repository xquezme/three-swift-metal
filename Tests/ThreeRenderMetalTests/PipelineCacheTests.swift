#if canImport(Metal)
    import Metal
    import Testing
    @testable import ThreeRenderMetal

    @MainActor
    @Suite("PipelineCache")
    struct PipelineCacheTests {
        private static let shaderSource = """
            #include <metal_stdlib>
            using namespace metal;

            struct CacheTestOut {
                float4 position [[position]];
            };

            vertex CacheTestOut cacheTestVertex(uint vertexID [[vertex_id]]) {
                CacheTestOut out;
                out.position = float4(0.0f, 0.0f, 0.0f, 1.0f);
                return out;
            }

            fragment float4 cacheTestFragment(CacheTestOut in [[stage_in]]) {
                return float4(1.0f, 0.0f, 0.0f, 1.0f);
            }
            """

        private func makeCache() throws -> (MetalContext, PipelineCache) {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let context = try MetalContext(device: device)
            return (context, PipelineCache(context: context))
        }

        @Test("Reuses the cached pipeline state for the same key")
        func reusesPipeline() throws {
            let (_, cache) = try makeCache()
            let source = Self.shaderSource
            let key = PipelineKey(
                source: source,
                vertexFunction: "cacheTestVertex",
                fragmentFunction: "cacheTestFragment",
                colorPixelFormat: .bgra8Unorm,
            )
            let first = try cache.pipelineState(for: key, source: source, material: "CacheTest")
            let second = try cache.pipelineState(for: key, source: source, material: "CacheTest")
            #expect(first === second)
            #expect(cache.pipelineCount == 1)
            #expect(cache.libraryCount == 1)
        }

        @Test("Different keys build distinct pipeline states")
        func distinctKeys() throws {
            let (_, cache) = try makeCache()
            let source = Self.shaderSource
            let bgraKey = PipelineKey(
                source: source,
                vertexFunction: "cacheTestVertex",
                fragmentFunction: "cacheTestFragment",
                colorPixelFormat: .bgra8Unorm,
            )
            let rgbaKey = PipelineKey(
                source: source,
                vertexFunction: "cacheTestVertex",
                fragmentFunction: "cacheTestFragment",
                colorPixelFormat: .rgba8Unorm,
            )
            let first = try cache.pipelineState(for: bgraKey, source: source, material: "CacheTest")
            let second = try cache.pipelineState(for: rgbaKey, source: source, material: "CacheTest")
            #expect(first !== second)
            #expect(cache.pipelineCount == 2)
            #expect(cache.libraryCount == 1)
        }

        @Test("Different sample counts build distinct color and depth pipelines")
        func sampleCountKeys() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            guard device.supportsTextureSampleCount(4) else { return }
            let (_, cache) = try makeCache()
            let source = Self.shaderSource
            let singleKey = PipelineKey(
                source: source,
                vertexFunction: "cacheTestVertex",
                fragmentFunction: "cacheTestFragment",
                colorPixelFormat: .bgra8Unorm,
                sampleCount: 1,
            )
            let multisampleKey = PipelineKey(
                source: source,
                vertexFunction: "cacheTestVertex",
                fragmentFunction: "cacheTestFragment",
                colorPixelFormat: .bgra8Unorm,
                sampleCount: 4,
            )
            let first = try cache.pipelineState(for: singleKey, source: source, material: "CacheTest")
            let second = try cache.pipelineState(for: multisampleKey, source: source, material: "CacheTest")
            #expect(first !== second)
            #expect(cache.pipelineCount == 2)

            let singleDepth = try cache.depthPipelineState(
                source: source,
                vertexFunction: "cacheTestVertex",
                depthPixelFormat: .depth32Float,
                sampleCount: 1,
                material: "CacheTest",
            )
            let multisampleDepth = try cache.depthPipelineState(
                source: source,
                vertexFunction: "cacheTestVertex",
                depthPixelFormat: .depth32Float,
                sampleCount: 4,
                material: "CacheTest",
            )
            #expect(singleDepth !== multisampleDepth)
            #expect(cache.pipelineCount == 4)
        }

        @Test("Missing functions report pipeline diagnostics")
        func missingFunction() throws {
            let (_, cache) = try makeCache()
            let source = Self.shaderSource
            let key = PipelineKey(
                source: source,
                vertexFunction: "missingVertex",
                fragmentFunction: "cacheTestFragment",
                colorPixelFormat: .bgra8Unorm,
            )
            do {
                _ = try cache.pipelineState(for: key, source: source, material: "MissingFunction")
                Issue.record("Expected pipelineCreation error")
            } catch let error as MetalRenderError {
                guard case .pipelineCreation(let message) = error else {
                    Issue.record("Unexpected error: \(error)")
                    return
                }
                #expect(message.contains("MissingFunction"))
                #expect(message.contains("missingVertex"))
            } catch {
                Issue.record("Unexpected error: \(error)")
            }
            #expect(cache.pipelineCount == 0)
        }

        @Test("Invalid shader source surfaces shaderCompilation")
        func invalidSource() throws {
            let (_, cache) = try makeCache()
            do {
                _ = try cache.library(for: "broken shader", material: "BrokenCache", defines: ["CACHE_FLAG": "1"])
                Issue.record("Expected shaderCompilation error")
            } catch let error as MetalRenderError {
                guard case .shaderCompilation(let message) = error else {
                    Issue.record("Unexpected error: \(error)")
                    return
                }
                #expect(message.contains("BrokenCache"))
                #expect(message.contains("CACHE_FLAG=1"))
            } catch {
                Issue.record("Unexpected error: \(error)")
            }
        }

        @Test("Mismatched source hash is rejected")
        func mismatchedHash() throws {
            let (_, cache) = try makeCache()
            let source = Self.shaderSource
            let key = PipelineKey(
                shaderSourceHash: 0,
                vertexFunction: "cacheTestVertex",
                fragmentFunction: "cacheTestFragment",
                colorPixelFormat: .bgra8Unorm,
            )
            do {
                _ = try cache.pipelineState(for: key, source: source)
                Issue.record("Expected pipelineCreation error")
            } catch let error as MetalRenderError {
                guard case .pipelineCreation(let message) = error else {
                    Issue.record("Unexpected error: \(error)")
                    return
                }
                #expect(message.contains("hash"))
            } catch {
                Issue.record("Unexpected error: \(error)")
            }
        }

        @Test("removeAll clears cached resources")
        func removeAll() throws {
            let (_, cache) = try makeCache()
            let source = Self.shaderSource
            let key = PipelineKey(
                source: source,
                vertexFunction: "cacheTestVertex",
                fragmentFunction: "cacheTestFragment",
                colorPixelFormat: .bgra8Unorm,
            )
            _ = try cache.pipelineState(for: key, source: source)
            #expect(cache.pipelineCount == 1)
            #expect(cache.libraryCount == 1)
            cache.removeAll()
            #expect(cache.pipelineCount == 0)
            #expect(cache.libraryCount == 0)
        }
    }
#endif
