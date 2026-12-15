import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeTextures

@MainActor
@Suite("TextureUtils")
struct TextureUtilsTests {
    private func makeTexture(width: Int, height: Int) -> Texture {
        let texture = Texture(.dimensions(ImageDimensions(width: width, height: height)))
        return texture
    }

    @Test("contain preserves aspect ratio without cropping")
    func contain() {
        let wide = makeTexture(width: 200, height: 100)
        TextureUtils.contain(wide, aspect: 1)
        #expect(wide.repeat.x == 1)
        #expect(wide.repeat.y == 2)
        #expect(wide.offset.x == 0)
        #expect(wide.offset.y == -0.5)

        let tall = makeTexture(width: 100, height: 200)
        ThreeTextures.contain(tall, aspect: 1)
        #expect(tall.repeat.x == 2)
        #expect(tall.repeat.y == 1)
        #expect(tall.offset.x == -0.5)
        #expect(tall.offset.y == 0)
    }

    @Test("cover fills the aspect ratio without empty space")
    func cover() {
        let wide = makeTexture(width: 200, height: 100)
        TextureUtils.cover(wide, aspect: 1)
        #expect(wide.repeat.x == 0.5)
        #expect(wide.repeat.y == 1)
        #expect(wide.offset.x == 0.25)
        #expect(wide.offset.y == 0)

        let tall = makeTexture(width: 100, height: 200)
        ThreeTextures.cover(tall, aspect: 1)
        #expect(tall.repeat.x == 1)
        #expect(tall.repeat.y == 0.5)
        #expect(tall.offset.x == 0)
        #expect(tall.offset.y == 0.25)
    }

    @Test("fill resets repeat and offset")
    func fill() {
        let texture = makeTexture(width: 64, height: 32)
        texture.repeat.set(3, 4)
        texture.offset.set(0.25, 0.5)
        TextureUtils.fill(texture)
        #expect(texture.repeat == Vector2(1, 1))
        #expect(texture.offset == Vector2(0, 0))
    }

    @Test("contain and cover default to a square aspect for missing image sizes")
    func missingDimensions() {
        let texture = Texture()
        TextureUtils.contain(texture, aspect: 2)
        #expect(texture.repeat.x == 2)
        #expect(texture.repeat.y == 1)
        TextureUtils.cover(texture, aspect: 2)
        #expect(texture.repeat.x == 1)
        #expect(texture.repeat.y == 0.5)
        #expect(texture.offset.x == 0)
        #expect(texture.offset.y == 0.25)
    }

    @Test("getByteLength covers uncompressed formats and packed types")
    func byteLength() throws {
        #expect(try TextureUtils.getByteLength(width: 8, height: 8, format: AlphaFormat, type: UnsignedByteType) == 64)
        #expect(try TextureUtils.getByteLength(width: 4, height: 4, format: RGBAFormat, type: UnsignedByteType) == 64)
        #expect(try TextureUtils.getByteLength(width: 4, height: 4, format: RGBFormat, type: HalfFloatType) == 96)
        #expect(try TextureUtils.getByteLength(width: 4, height: 4, format: RedFormat, type: FloatType) == 64)
        #expect(try TextureUtils.getByteLength(width: 4, height: 4, format: RGFormat, type: UnsignedShortType) == 64)
        #expect(
            try TextureUtils.getByteLength(width: 4, height: 4, format: RGBAIntegerFormat, type: UnsignedInt5999Type)
                == 85
        )
    }

    @Test("getByteLength covers PVRTC formats")
    func pvrTCByteLength() throws {
        #expect(
            try TextureUtils.getByteLength(
                width: 16,
                height: 16,
                format: RGB_PVRTC_2BPPV1_Format,
                type: UnsignedByteType,
            ) == 64
        )
        #expect(
            try TextureUtils.getByteLength(
                width: 16,
                height: 16,
                format: RGBA_PVRTC_2BPPV1_Format,
                type: UnsignedByteType,
            ) == 64
        )
        #expect(
            try TextureUtils.getByteLength(
                width: 16,
                height: 16,
                format: RGB_PVRTC_4BPPV1_Format,
                type: UnsignedByteType,
            ) == 128
        )
        #expect(
            try TextureUtils.getByteLength(
                width: 4,
                height: 4,
                format: RGBA_PVRTC_4BPPV1_Format,
                type: UnsignedByteType,
            ) == 32
        )
    }

    @Test("getByteLength rejects unsupported formats and types")
    func byteLengthErrors() {
        #expect(throws: TextureUtilsError.unableToDetermineByteLength(DepthFormat)) {
            try TextureUtils.getByteLength(width: 4, height: 4, format: DepthFormat, type: UnsignedByteType)
        }
        #expect(throws: TextureUtilsError.unableToDetermineByteLength(DepthStencilFormat)) {
            try TextureUtils.getByteLength(width: 4, height: 4, format: DepthStencilFormat, type: UnsignedByteType)
        }
        #expect(throws: TextureUtilsError.unknownTextureType(UnsignedInt248Type)) {
            try TextureUtils.getByteLength(width: 4, height: 4, format: RGBAFormat, type: UnsignedInt248Type)
        }
    }
}
