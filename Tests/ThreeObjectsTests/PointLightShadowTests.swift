import Testing
import ThreeCore
import ThreeMath
import ThreeObjects

@MainActor
@Suite("PointLightShadow")
struct PointLightShadowTests {
    @Test("Extending")
    func extending() {
        let object = PointLightShadow()
        let base: LightShadow = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = PointLightShadow()
        #expect(object.isPointLightShadow)
    }

    @Test("defaults")
    func defaults() {
        let shadow = PointLightShadow()
        guard let camera = shadow.camera as? PerspectiveCamera else {
            Issue.record("missing perspective camera")
            return
        }
        #expect(camera.fov == 90)
        #expect(camera.aspect == 1)
        #expect(camera.near == 0.5)
        #expect(camera.far == 500)
    }

    @Test("isPointLightShadow")
    func isPointLightShadow() {
        let object = PointLightShadow()
        #expect(object.isPointLightShadow)
    }
}
