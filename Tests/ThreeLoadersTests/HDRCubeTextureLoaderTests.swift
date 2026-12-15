import Testing
import ThreeCore
import ThreeLoaders
import ThreeMath
import ThreeTextures

@MainActor
@Suite("HDRCubeTextureLoader")
struct HDRCubeTextureLoaderTests {
    @Test("Defaults to half-float texture data")
    func defaultsToHalfFloat() {
        let loader = HDRCubeTextureLoader()
        #expect(loader.type == HalfFloatType)
        loader.setDataType(FloatType)
        #expect(loader.type == FloatType)
        #expect(loader.hdrLoader.type == FloatType)
    }
}
