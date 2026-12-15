import CoreGraphics
import Testing
import ThreeCore
import ThreeMath
import ThreeObjects

@MainActor
@Suite("SpotLightShadow")
struct SpotLightShadowTests {
    @Test("Extending")
    func extending() {
        let object = SpotLightShadow()
        let base: LightShadow = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = SpotLightShadow()
        #expect(object.isSpotLightShadow)
    }

    @Test("defaults")
    func defaults() {
        let shadow = SpotLightShadow()
        #expect(shadow.focus == 1)
        #expect(shadow.aspect == 1)
        guard let camera = shadow.camera as? PerspectiveCamera else {
            Issue.record("missing perspective camera")
            return
        }
        #expect(camera.fov == 50)
        #expect(camera.aspect == 1)
        #expect(camera.near == 0.5)
        #expect(camera.far == 500)
    }

    @Test("isSpotLightShadow")
    func isSpotLightShadow() {
        let object = SpotLightShadow()
        #expect(object.isSpotLightShadow)
    }

    @Test("clone/copy")
    func cloneCopy() {
        let a = SpotLightShadow()
        let b = SpotLightShadow()
        a.focus = 0.25
        a.aspect = 2
        a.mapSize.set(1024, 1024)
        let c = a.clone()
        #expect(c.focus == 0.25)
        #expect(c.aspect == 2)
        #expect(c.mapSize.equals(a.mapSize))
        c.mapSize.set(256, 256)
        #expect(!a.mapSize.equals(c.mapSize))

        b.copy(a)
        #expect(b.focus == 0.25)
        #expect(b.aspect == 2)
        #expect(b.mapSize.equals(a.mapSize))
    }

    @Test("toJSON")
    func toJSON() {
        let shadow = SpotLightShadow()
        shadow.bias = 10
        shadow.radius = 5
        shadow.mapSize.set(128, 128)
        shadow.focus = 0.5
        shadow.aspect = 0.75
        let json = shadow.toJSON()
        #expect(json["bias"] as? CGFloat == 10)
        #expect(json["radius"] as? CGFloat == 5)
        #expect(json["mapSize"] as? [CGFloat] == [128, 128])
        #expect(json["focus"] as? CGFloat == 0.5)
        #expect(json["aspect"] as? CGFloat == 0.75)

        let light = SpotLight()
        light.shadow = shadow
        let lightJSON = light.toJSON()
        guard let object = lightJSON["object"] as? [String: Any] else {
            Issue.record("missing object")
            return
        }
        #expect(object["shadow"] is [String: Any])
    }

    @Test("updateMatrices")
    func updateMatrices() {
        let light = SpotLight(0xffffff, 1, 50, .pi / 4, 0, 2)
        light.position.set(0, 10, 0)
        light.target.position.set(0, 0, 0)
        light.updateMatrixWorld(true)
        light.target.updateMatrixWorld(true)
        let shadow = SpotLightShadow()
        shadow.focus = 0.5
        shadow.updateMatrices(light)
        guard let camera = shadow.camera as? PerspectiveCamera else {
            Issue.record("missing perspective camera")
            return
        }
        let expectedFov = MathUtils.RAD2DEG * 2 * (CGFloat.pi / 4) * 0.5
        expectClose(camera.fov, expectedFov)
        expectClose(camera.far, 50)
        expectClose(camera.aspect, 1)
        #expect(shadow.matrix.determinant() != 0)
    }
}
