import Testing
import ThreeCore
import ThreeObjects

@MainActor
@Suite("AmbientLight")
struct AmbientLightTests {
    private func makeLights() -> [AmbientLight] {
        [
            AmbientLight(),
            AmbientLight(0xaaaaaa),
            AmbientLight(0xaaaaaa, 0.5),
        ]
    }

    @Test("Extending")
    func extending() {
        let object = AmbientLight()
        let base: Light = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = AmbientLight()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = AmbientLight()
        #expect(object.type == "AmbientLight")
    }

    @Test("isAmbientLight")
    func isAmbientLight() {
        let object = AmbientLight()
        #expect(object.isAmbientLight)
    }

    @Test("Standard light tests")
    func standardLightTests() {
        for light in makeLights() {
            expectStandardLightTests(light) { AmbientLight($0, 1) }
        }
    }
}
