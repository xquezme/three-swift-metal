import CoreGraphics
import Testing
import ThreeCore
import ThreeRenderMetal
import ThreeTextures

@MainActor
@Suite("Texture utils decompression")
struct TextureUtilsBlitTests {
    @Test("Blits a texture into a readable Metal texture")
    func decompress() async throws {
        let source = DataTexture(
            TypedArray([CGFloat(1), 0, 0, 1, 0, 1, 0, 1, 0, 0, 1, 1, 1, 1, 1, 1], kind: .float32),
            2,
            2,
            RGBAFormat,
            FloatType,
        )
        source.needsUpdate = true
        let readable = try WebGLTextureUtils.decompress(source, maxTextureSize: 2)
        #expect(readable.width == 2)
        #expect(readable.height == 2)
        #expect(readable.image != nil)
        let asyncReadable = try await WebGPUTextureUtils.decompress(source, maxTextureSize: 2)
        #expect(asyncReadable.width == 2 && asyncReadable.height == 2)
    }
}
