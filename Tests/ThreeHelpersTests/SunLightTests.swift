import Testing
import ThreeCore
import ThreeHelpers
import ThreeMath
import ThreeObjects

@MainActor
@Suite("SunLight")
struct SunLightTests {
    @Test("Creates a sun light and shadow with defaults")
    func createsSunLight() {
        let light = SunLight(0xfff2e3, 3)
        #expect(light.isSunLight)
        #expect(light.type == "SunLight")
        #expect(light.position.y == 1)
        #expect(light.shadow.isSunLightShadow)
        #expect(light.shadow.mapSize.x == 1024)
        light.dispose()
    }
}
