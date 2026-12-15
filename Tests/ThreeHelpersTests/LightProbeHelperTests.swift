import Testing
import ThreeCore
import ThreeHelpers
import ThreeObjects

@MainActor
@Suite("LightProbeHelper")
struct LightProbeHelperTests {
    @Test("Updates position, scale, and vertex colors")
    func updatesProbe() {
        let lightProbe = LightProbe()
        lightProbe.position.set(1, 2, 3)
        lightProbe.intensity = 2
        let helper = LightProbeHelper(lightProbe, size: 3)
        #expect(helper.type == "LightProbeHelper")
        #expect(helper.position.x == 1)
        #expect(helper.position.y == 2)
        #expect(helper.position.z == 3)
        #expect(helper.scale.x == 3)
        #expect(helper.geometry.getAttribute("color") != nil)
        helper.dispose()
    }
}
