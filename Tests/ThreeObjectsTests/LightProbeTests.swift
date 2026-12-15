import Testing
import ThreeCore
import ThreeMath
import ThreeObjects

@MainActor
@Suite("LightProbe")
struct LightProbeTests {
    @Test("Extending")
    func extending() {
        let object = LightProbe()
        let base: Light = object
        #expect(base === object)
    }

    @Test("isLightProbe")
    func isLightProbe() {
        let object = LightProbe()
        #expect(object.isLightProbe)
    }

    @Test("defaults")
    func defaults() {
        let probe = LightProbe()
        #expect(probe.type == "LightProbe")
        #expect(probe.color == Color(0xffffff))
        #expect(probe.intensity == 1)
        #expect(probe.sh.coefficients.count == 9)
    }

    @Test("copy")
    func copy() {
        var sh = SphericalHarmonics3()
        var values = [Vector3](repeating: Vector3(), count: 9)
        values[0] = Vector3(1, 2, 3)
        sh.set(values)
        let probe = LightProbe(sh, 2)
        let copy = probe.clone()
        #expect(copy.sh.equals(sh))
        #expect(copy.intensity == 2)
        copy.sh.coefficients[0] = Vector3(4, 5, 6)
        #expect(!copy.sh.equals(sh))
    }
}
