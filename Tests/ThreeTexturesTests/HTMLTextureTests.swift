import Testing
import ThreeCore
import ThreeMath

@testable import ThreeTextures

@MainActor
@Suite("HTMLTexture")
struct HTMLTextureTests {
    @Test("HTMLTexture creates canvas-backed texture with immediate upload")
    func htmlTextureDefaults() {
        let canvas = ThreeTextures.createCanvasElement(width: 64, height: 32)
        let texture = HTMLTexture(canvas)
        #expect(texture.isHTMLTexture)
        #expect(!texture.generateMipmaps)
        #expect(texture.version > 0)
        #expect(texture.source.data != nil)
        #expect(texture.mapping == UVMapping)
        #expect(texture.wrapS == ClampToEdgeWrapping)
    }

    @Test("HTMLTexture supports empty construction and custom options")
    func htmlTextureOptions() {
        let texture = HTMLTexture(
            nil,
            CubeReflectionMapping,
            RepeatWrapping,
            MirroredRepeatWrapping,
            NearestFilter,
            LinearFilter,
            RGBFormat,
            HalfFloatType,
            4,
        )
        #expect(texture.isHTMLTexture)
        #expect(texture.mapping == CubeReflectionMapping)
        #expect(texture.wrapS == RepeatWrapping)
        #expect(texture.wrapT == MirroredRepeatWrapping)
        #expect(texture.magFilter == NearestFilter)
        #expect(texture.minFilter == LinearFilter)
        #expect(texture.format == RGBFormat)
        #expect(texture.type == HalfFloatType)
        #expect(texture.anisotropy == 4)
    }

    @Test("createCanvasElement returns sized canvas")
    func createCanvasElement() {
        let canvas = ThreeTextures.createCanvasElement(width: 256, height: 128)
        #expect(canvas.width == 256)
        #expect(canvas.height == 128)
    }
}
