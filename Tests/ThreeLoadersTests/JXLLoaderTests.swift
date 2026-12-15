import Foundation
import Testing
import ThreeCore
import ThreeLoaders
import ThreeMath
import ThreeTextures

@MainActor
@Suite("JXLLoader")
struct JXLLoaderTests {
    @Test
    func decodesImageData() async throws {
        let base64 = "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII="
        let data = try #require(Data(base64Encoded: base64))
        let loader = JXLLoader()
        let texture = try await loader.parseAsync(data)
        #expect(texture.image?.size.width == 1)
        #expect(texture.image?.size.height == 1)
        #expect(texture.format == RGBAFormat)
        #expect(texture.type == HalfFloatType)
        #expect(texture.colorSpace == LinearSRGBColorSpace)
        #expect(texture.minFilter == LinearFilter)
        #expect(texture.magFilter == LinearFilter)
        #expect(texture.flipY)
        if case .typedArray(let array, _, _, _) = texture.image {
            #expect(array?.length == 4)
        } else {
            Issue.record("Expected typed array image source")
        }
        #expect(throws: JXLLoaderError.self) {
            try loader.parse(Data())
        }
        #expect(throws: JXLLoaderError.self) {
            try loader.parse(Data([1, 2, 3, 4]))
        }
    }
}
