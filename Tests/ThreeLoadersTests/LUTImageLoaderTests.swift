import Testing
import ThreeLoaders
import ThreeTextures

@MainActor
@Suite("LUTImageLoader")
struct LUTImageLoaderTests {
    @Test("Parses RGBA bytes into a 3D texture")
    func parsesLUT() {
        let bytes = [UInt8](repeating: 255, count: 2 * 2 * 2 * 4)
        let result = LUTImageLoader().parse(bytes, size: 2)
        #expect(result.size == 2)
        #expect(result.texture3D is Data3DTexture)
        #expect(result.texture3D.image?.size.width == 2)
        #expect(result.texture3D.image?.size.height == 2)
        #expect(result.texture3D.image?.size.depth == 2)
    }
}
