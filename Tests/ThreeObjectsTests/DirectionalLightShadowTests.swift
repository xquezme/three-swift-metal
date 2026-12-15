import CoreGraphics
import Testing
import ThreeCore
import ThreeMath
import ThreeObjects

@MainActor
@Suite("DirectionalLightShadow")
struct DirectionalLightShadowTests {
    @Test("Extending")
    func extending() {
        let object = DirectionalLightShadow()
        let base: LightShadow = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = DirectionalLightShadow()
        #expect(object.camera is OrthographicCamera)
    }

    @Test("isDirectionalLightShadow")
    func isDirectionalLightShadow() {
        let object = DirectionalLightShadow()
        #expect(object.isDirectionalLightShadow)
    }

    @Test("defaults")
    func defaults() {
        let shadow = DirectionalLightShadow()
        guard let camera = shadow.camera as? OrthographicCamera else {
            Issue.record("missing orthographic camera")
            return
        }
        #expect(camera.left == -5)
        #expect(camera.right == 5)
        #expect(camera.top == 5)
        #expect(camera.bottom == -5)
        #expect(camera.near == 0.5)
        #expect(camera.far == 500)
    }

    @Test("clone/copy")
    func cloneCopy() {
        let a = DirectionalLightShadow()
        let b = DirectionalLightShadow()
        a.mapSize.set(1024, 1024)
        let c = a.clone()
        #expect(c !== a)
        #expect(c.mapSize.equals(a.mapSize))
        c.mapSize.set(256, 256)
        #expect(!a.mapSize.equals(c.mapSize))

        b.copy(a)
        #expect(b.mapSize.equals(a.mapSize))
        b.mapSize.set(512, 512)
        #expect(!a.mapSize.equals(b.mapSize))
    }

    @Test("toJSON")
    func toJSON() {
        let shadow = DirectionalLightShadow()
        shadow.bias = 10
        shadow.radius = 5
        shadow.mapSize.set(1024, 1024)
        let json = shadow.toJSON()
        #expect(json["bias"] as? CGFloat == 10)
        #expect(json["radius"] as? CGFloat == 5)
        #expect(json["mapSize"] as? [CGFloat] == [1024, 1024])

        let light = DirectionalLight()
        light.shadow = shadow
        let lightJSON = light.toJSON()
        guard let object = lightJSON["object"] as? [String: Any] else {
            Issue.record("missing object")
            return
        }
        #expect(object["shadow"] is [String: Any])
        #expect(object["target"] as? String == light.target.uuid)
    }
}
