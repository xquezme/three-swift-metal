import Testing
import ThreeCore
import ThreeMath
import ThreeObjects

@MainActor
@Suite("HemisphereLight")
struct HemisphereLightTests {
    private func makeLights() -> [HemisphereLight] {
        [
            HemisphereLight(),
            HemisphereLight(0x123456),
            HemisphereLight(0x123456, 0xabc012),
            HemisphereLight(0x123456, 0xabc012, 0.6),
        ]
    }

    @Test("Extending")
    func extending() {
        let object = HemisphereLight()
        let base: Light = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = HemisphereLight()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = HemisphereLight()
        #expect(object.type == "HemisphereLight")
    }

    @Test("isHemisphereLight")
    func isHemisphereLight() {
        let object = HemisphereLight()
        #expect(object.isHemisphereLight)
    }

    @Test("defaults")
    func defaults() {
        let light = HemisphereLight()
        #expect(light.color == Color(0xffffff))
        #expect(light.groundColor == Color(0xffffff))
        #expect(light.intensity == 1)
        #expect(light.position.equals(Object3D.DEFAULT_UP))

        let colored = HemisphereLight(0x123456, 0xabc012, 0.6)
        #expect(colored.color.getHex() == 0x123456)
        #expect(colored.groundColor.getHex() == 0xabc012)
        #expect(colored.intensity == 0.6)
    }

    @Test("copy")
    func copy() {
        let source = HemisphereLight(0x123456, 0xabc012, 0.6)
        let copy = source.clone()
        #expect(copy.color == source.color)
        #expect(copy.groundColor == source.groundColor)
        copy.groundColor.setHex(0x000000)
        #expect(copy.groundColor.getHex() != source.groundColor.getHex())
    }

    @Test("Standard light tests")
    func standardLightTests() {
        for light in makeLights() {
            expectStandardLightTests(light) { HemisphereLight($0, 0xffffff, 1) }
        }
    }
}
