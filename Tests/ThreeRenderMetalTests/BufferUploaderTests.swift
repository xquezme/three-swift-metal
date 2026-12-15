#if canImport(Metal)
    import Foundation
    import Metal
    import simd
    import Testing
    import CoreGraphics
    @testable import ThreeRenderMetal

    @MainActor
    @Suite("BufferUploader")
    struct BufferUploaderTests {
        private func makeUploader() throws -> BufferUploader {
            let device = try #require(MTLCreateSystemDefaultDevice())
            return BufferUploader(device: device)
        }

        @Test("Uploads float arrays into shared storage")
        func uploadsFloats() throws {
            let uploader = try makeUploader()
            let handle = try uploader.upload([Float](arrayLiteral: 1, 2, 3, 4))
            #expect(handle.length == 16)
            #expect(handle.buffer.storageMode == .shared)
            #expect(handle.buffer.length == 16)
            let values = handle.buffer.contents().bindMemory(to: Float.self, capacity: 4)
            #expect(Array(UnsafeBufferPointer(start: values, count: 4)) == [1, 2, 3, 4])
        }

        @Test("Uploads SIMD3 arrays using their trailing stride")
        func uploadsSIMD3() throws {
            let uploader = try makeUploader()
            let input: [SIMD3<Double>] = [SIMD3(1, 2, 3), SIMD3(4, 5, 6)]
            let handle = try uploader.upload(input)
            #expect(handle.length == input.count * MemoryLayout<SIMD3<Double>>.stride)
            let values = handle.buffer.contents().bindMemory(to: SIMD3<Double>.self, capacity: input.count)
            #expect(Array(UnsafeBufferPointer(start: values, count: input.count)) == input)
        }

        @Test("Uploads raw Data bytes")
        func uploadsData() throws {
            let uploader = try makeUploader()
            let bytes = Data([0, 1, 2, 3, 250, 255])
            let handle = try uploader.upload(bytes)
            #expect(handle.length == bytes.count)
            let contents = handle.buffer.contents().bindMemory(to: UInt8.self, capacity: bytes.count)
            #expect(Array(UnsafeBufferPointer(start: contents, count: bytes.count)) == Array(bytes))
        }

        @Test("Caches handles by identifier")
        func cachesByIdentifier() throws {
            let uploader = try makeUploader()
            let first = try uploader.upload([CGFloat](repeating: 1, count: 4), identifier: "positions")
            let second = try uploader.upload([CGFloat](repeating: 2, count: 4), identifier: "positions")
            #expect(first === second)
            #expect(uploader.cachedCount == 1)
            #expect(uploader.handle(for: "positions") === first)

            let third = try uploader.upload([CGFloat](repeating: 3, count: 4), identifier: "colors")
            #expect(third !== first)
            #expect(uploader.cachedCount == 2)

            uploader.invalidate(identifier: "positions")
            #expect(uploader.handle(for: "positions") == nil)
            #expect(uploader.cachedCount == 1)
            uploader.invalidateAll()
            #expect(uploader.cachedCount == 0)
        }

        @Test("Rejects empty input")
        func rejectsEmptyInput() throws {
            let uploader = try makeUploader()
            #expect(throws: MetalRenderError.self) {
                _ = try uploader.upload([CGFloat]())
            }
            #expect(throws: MetalRenderError.self) {
                _ = try uploader.upload(Data())
            }
        }
    }
#endif
