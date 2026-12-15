import CoreGraphics
import Testing
import ThreeCore
import ThreeMath
import ThreeObjects

@MainActor
@Suite("PointLight")
struct PointLightTests {
    private func makeLights() -> [PointLight] {
        [
            PointLight(),
            PointLight(0xaaaaaa),
            PointLight(0xaaaaaa, 0.5),
            PointLight(0xaaaaaa, 0.5, 100),
            PointLight(0xaaaaaa, 0.5, 100, 2),
        ]
    }

    @Test("Extending")
    func extending() {
        let object = PointLight()
        let base: Light = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = PointLight()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = PointLight()
        #expect(object.type == "PointLight")
    }

    @Test("power")
    func power() {
        let a = PointLight(0xaaaaaa)
        a.intensity = 100
        expectClose(a.power, 100 * CGFloat.pi * 4)
        a.intensity = 40
        expectClose(a.power, 40 * CGFloat.pi * 4)
        a.power = 100
        expectClose(a.intensity, 100 / (4 * CGFloat.pi))
    }

    @Test("defaults")
    func defaults() {
        let light = PointLight()
        #expect(light.distance == 0)
        #expect(light.decay == 2)
        #expect(light.shadow.isPointLightShadow)
        #expect(light.shadow.camera is PerspectiveCamera)
    }

    @Test("isPointLight")
    func isPointLight() {
        let object = PointLight()
        #expect(object.isPointLight)
    }

    @Test("dispose")
    func dispose() {
        let object = PointLight()
        object.dispose()
    }

    @Test("copy")
    func copy() {
        let source = PointLight(0xaaaaaa, 2, 50, 3)
        source.shadow.bias = 1
        let copy = source.clone()
        #expect(copy.distance == 50)
        #expect(copy.decay == 3)
        #expect(copy.shadow !== source.shadow)
        #expect(copy.shadow.bias == 1)
    }

    @Test("Standard light tests")
    func standardLightTests() {
        for light in makeLights() {
            expectStandardLightTests(light) { PointLight($0, 1, 0, 2) }
        }
    }
}
