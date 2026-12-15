import Testing
import ThreeCore
import ThreeHelpers

@MainActor
@Suite("RectAreaLightUniformsLib")
struct RectAreaLightUniformsLibTests {
    @Test("Creates and caches LTC textures")
    func uniforms() {
        RectAreaLightUniformsLib.LTC_FLOAT_1 = nil
        #expect(RectAreaLightUniformsLib.LTC_FLOAT_1 == nil)
        RectAreaLightUniformsLib.initialize()
        #expect(RectAreaLightUniformsLib.LTC_FLOAT_1 != nil)
        #expect(RectAreaLightUniformsLib.LTC_FLOAT_2 != nil)
        #expect(RectAreaLightUniformsLib.LTC_HALF_1 != nil)
        #expect(RectAreaLightUniformsLib.LTC_HALF_2 != nil)
        #expect(RectAreaLightUniformsLib.LTC_FLOAT_1?.image?.size.width == 64)
    }
}
