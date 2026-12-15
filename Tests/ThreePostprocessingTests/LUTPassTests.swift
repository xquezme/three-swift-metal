import Testing
import ThreeCore
import ThreePostprocessing
import ThreeTextures

@MainActor
@Suite("LUTPass")
struct LUTPassTests {
    @Test("Stores the LUT and intensity")
    func storesLUT() {
        let lut = Data3DTexture(TypedArray.uint8([UInt8](repeating: 0, count: 2 * 2 * 2 * 4)), 2, 2, 2)
        let pass = LUTPass(lut: lut, intensity: 0.5)
        #expect(pass.lut === lut)
        #expect(pass.intensity == 0.5)
        pass.intensity = 1
        #expect(pass.intensity == 1)
        pass.dispose()
    }
}
