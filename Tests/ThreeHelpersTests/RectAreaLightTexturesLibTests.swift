import Testing
import ThreeCore
import ThreeHelpers
import ThreeTextures

@MainActor
@Suite("RectAreaLightTexturesLib")
struct RectAreaLightTexturesLibTests {
    @Test("Creates 64x64 LTC float and half textures")
    func textures() {
        let lib = RectAreaLightTexturesLib.initialize()
        #expect(lib.LTC_FLOAT_1.image?.size.width == 64)
        #expect(lib.LTC_FLOAT_2.image?.size.height == 64)
        #expect(lib.LTC_FLOAT_1.format == RGBAFormat)
        #expect(lib.LTC_FLOAT_1.type == FloatType)
        #expect(lib.LTC_FLOAT_2.type == FloatType)
        #expect(lib.LTC_HALF_1.type == HalfFloatType)
        #expect(lib.LTC_HALF_2.type == HalfFloatType)
        #expect(lib.LTC_FLOAT_1.magFilter == LinearFilter)
        #expect(lib.LTC_FLOAT_1.minFilter == NearestFilter)
        if case .typedArray(let array, _, _, _) = lib.LTC_FLOAT_1.image {
            #expect(array?.length == 16384)
        } else {
            Issue.record("Expected typed array")
        }
        if case .typedArray(let array, _, _, _) = lib.LTC_HALF_1.image {
            #expect(array?.length == 16384)
        } else {
            Issue.record("Expected typed array")
        }
    }
}
