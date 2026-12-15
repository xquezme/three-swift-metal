import CoreGraphics
import Testing
import ThreeCore
import ThreeMath
import ThreeObjects
import ThreeTextures

@MainActor
@Suite("SpotLight")
struct SpotLightTests {
    private func makeLights() -> [SpotLight] {
        [
            SpotLight(0xaaaaaa),
            SpotLight(0xaaaaaa, 0.5),
            SpotLight(0xaaaaaa, 0.5, 100),
            SpotLight(0xaaaaaa, 0.5, 100, 0.8),
            SpotLight(0xaaaaaa, 0.5, 100, 0.8, 0.2),
            SpotLight(0xaaaaaa, 0.5, 100, 0.8, 0.2, 2),
        ]
    }

    @Test("Extending")
    func extending() {
        let object = SpotLight()
        let base: Light = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = SpotLight()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = SpotLight()
        #expect(object.type == "SpotLight")
    }

    @Test("power")
    func power() {
        let a = SpotLight(0xaaaaaa)
        a.intensity = 100
        expectClose(a.power, 100 * CGFloat.pi)
        a.intensity = 40
        expectClose(a.power, 40 * CGFloat.pi)
        a.power = 100
        expectClose(a.intensity, 100 / CGFloat.pi)
    }

    @Test("defaults")
    func defaults() {
        let light = SpotLight()
        #expect(light.position.equals(Object3D.DEFAULT_UP))
        #expect(light.distance == 0)
        expectClose(light.angle, CGFloat.pi / 3)
        #expect(light.penumbra == 0)
        #expect(light.decay == 2)
        #expect(light.map == nil)
        #expect(light.shadow.isSpotLightShadow)
    }

    @Test("isSpotLight")
    func isSpotLight() {
        let object = SpotLight()
        #expect(object.isSpotLight)
    }

    @Test("dispose")
    func dispose() {
        let object = SpotLight()
        object.dispose()
    }

    @Test("copy")
    func copy() {
        let source = SpotLight(0xaaaaaa, 2, 50, 0.5, 0.3, 4)
        source.target.position.set(2, 3, 4)
        source.map = Texture()
        source.shadow.mapSize.set(128, 128)
        let copy = source.clone()
        #expect(copy.distance == 50)
        #expect(copy.angle == 0.5)
        #expect(copy.penumbra == 0.3)
        #expect(copy.decay == 4)
        #expect(copy.target !== source.target)
        #expect(copy.target.position.equals(Vector3(2, 3, 4)))
        #expect(copy.map === source.map)
        #expect(copy.shadow.mapSize.equals(Vector2(128, 128)))
    }

    @Test("shadow updateMatrices")
    func shadowUpdateMatrices() {
        let light = SpotLight(0xffffff, 1, 50, .pi / 4, 0, 2)
        light.position.set(0, 10, 0)
        light.target.position.set(0, 0, 0)
        light.updateMatrixWorld(true)
        light.target.updateMatrixWorld(true)
        light.shadow.updateMatrices(light)
        guard let camera = light.shadow.camera as? PerspectiveCamera else {
            Issue.record("missing perspective shadow camera")
            return
        }
        let expectedFov = MathUtils.RAD2DEG * 2 * (CGFloat.pi / 4)
        expectClose(camera.fov, expectedFov)
        expectClose(camera.far, 50)
    }

    @Test("Standard light tests")
    func standardLightTests() {
        for light in makeLights() {
            expectStandardLightTests(light) {
                SpotLight($0, 1, 0, .pi / 3, 0, 2)
            }
        }
    }
}
