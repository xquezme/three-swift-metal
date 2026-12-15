import Testing
import ThreeCore
import ThreeMath
import ThreeObjects

@MainActor
@Suite("Light")
struct LightTests {
    private func makeLights() -> [Light] {
        [
            Light(),
            Light(0xaaaaaa),
            Light(0xaaaaaa, 0.5),
        ]
    }

    @Test("Extending")
    func extending() {
        let object = Light()
        let base: Object3D = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = Light()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = Light()
        #expect(object.type == "Light")
    }

    @Test("isLight")
    func isLight() {
        let object = Light()
        #expect(object.isLight)
    }

    @Test("defaults")
    func defaults() {
        let light = Light()
        #expect(light.color == Color(0xffffff))
        #expect(light.intensity == 1)
        #expect(light.color.getHex() == 0xffffff)

        let colored = Light(0xaaaaaa, 0.5)
        #expect(colored.color.getHex() == 0xaaaaaa)
        #expect(colored.intensity == 0.5)
    }

    @Test("dispose")
    func dispose() {
        let object = Light()
        object.dispose()
    }

    @Test("Standard light tests")
    func standardLightTests() {
        for light in makeLights() {
            expectStandardLightTests(light) { Light($0) }
        }
    }
}
