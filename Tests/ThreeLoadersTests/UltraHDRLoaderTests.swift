import Foundation
import Testing
import ThreeCore
import ThreeLoaders
import ThreeMath
import ThreeTextures

@MainActor
@Suite("UltraHDRLoader")
struct UltraHDRLoaderTests {
    @Test("Decodes image data into linear half and float textures")
    func ultraHDR() async throws {
        let base64 = "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII="
        let data = try #require(Data(base64Encoded: base64))
        let loader = UltraHDRLoader()
        #expect(loader.type == HalfFloatType)
        let texture = try await loader.parseAsync(data)
        #expect(texture.image?.size.width == 1)
        #expect(texture.format == RGBAFormat)
        #expect(texture.type == HalfFloatType)
        #expect(texture.colorSpace == LinearSRGBColorSpace)
        #expect(texture.flipY)
        #expect(texture.generateMipmaps)
        #expect(texture.minFilter == LinearMipmapLinearFilter)
        #expect(texture.magFilter == LinearFilter)
        if case .typedArray(let array, _, _, _) = texture.image {
            #expect(array?.length == 4)
            #expect(array?.kind == .uint16)
        } else {
            Issue.record("Expected typed array")
        }
        _ = loader.setDataType(FloatType)
        let floatTexture = try loader.parse(data)
        #expect(floatTexture.type == FloatType)
        #expect(throws: UltraHDRLoaderError.self) {
            try loader.parse(Data())
        }
    }
}
