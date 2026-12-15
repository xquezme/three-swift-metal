import CoreGraphics
import Testing
import ThreeCore
import ThreeMath
import ThreeObjects

@MainActor
@Suite("LightShadow")
struct LightShadowTests {
    @Test("Instancing")
    func instancing() {
        let camera = OrthographicCamera(-5, 5, 5, -5, 0.5, 500)
        let object = LightShadow(camera)
        #expect(object.camera === camera)
    }

    @Test("defaults")
    func defaults() {
        let shadow = LightShadow()
        #expect(shadow.intensity == 1)
        #expect(shadow.bias == 0)
        #expect(shadow.normalBias == 0)
        #expect(shadow.radius == 1)
        #expect(shadow.blurSamples == 8)
        #expect(shadow.mapSize.equals(Vector2(512, 512)))
        #expect(shadow.mapType == UnsignedByteType)
        #expect(shadow.map == nil)
        #expect(shadow.mapPass == nil)
        #expect(shadow.matrix.equals(Matrix4()))
        #expect(shadow.autoUpdate)
        #expect(!shadow.needsUpdate)
        #expect(shadow.biasNode == nil)
        #expect(shadow.getViewportCount() == 1)
        #expect(shadow.getViewport(0)?.equals(Vector4(0, 0, 1, 1)) == true)
        #expect(shadow.getViewport(1) == nil)
        #expect(shadow.getFrameExtents().equals(Vector2(1, 1)))
        #expect(shadow.getCamera() === shadow.camera)
        #expect(shadow.getFrustum().planes.count == 6)
    }

    @Test("dispose")
    func dispose() {
        let object = LightShadow()
        object.dispose()
    }

    @Test("clone/copy")
    func cloneCopy() {
        let a = LightShadow(OrthographicCamera(-5, 5, 5, -5, 0.5, 500))
        let b = LightShadow(OrthographicCamera(-3, 3, 3, -3, 0.3, 300))
        a.bias = 0.25
        a.radius = 2
        a.normalBias = 0.1
        a.blurSamples = 16
        a.intensity = 0.5
        a.autoUpdate = false
        a.needsUpdate = true
        a.mapSize.set(256, 256)
        a.mapType = FloatType

        #expect(!a.camera.projectionMatrix.equals(b.camera.projectionMatrix))

        let c = a.clone()
        #expect(c !== a)
        #expect(c.camera !== a.camera)
        #expect(c.camera.projectionMatrix.equals(a.camera.projectionMatrix))
        #expect(c.bias == 0.25)
        #expect(c.radius == 2)
        #expect(c.normalBias == 0.1)
        #expect(c.blurSamples == 16)
        #expect(c.intensity == 0.5)
        #expect(c.autoUpdate == false)
        #expect(c.needsUpdate == true)
        #expect(c.mapSize.equals(a.mapSize))
        #expect(c.mapType == FloatType)

        c.mapSize.set(512, 512)
        #expect(!a.mapSize.equals(c.mapSize))

        b.copy(a)
        #expect(b.camera.projectionMatrix.equals(a.camera.projectionMatrix))
        #expect(b.mapSize.equals(a.mapSize))
        #expect(b.bias == a.bias)
        b.mapSize.set(512, 512)
        #expect(!a.mapSize.equals(b.mapSize))
    }

    @Test("toJSON")
    func toJSON() {
        let shadow = LightShadow()
        shadow.bias = 10
        shadow.radius = 5
        shadow.mapSize.set(1024, 1024)
        let json = shadow.toJSON()
        #expect(json["bias"] as? CGFloat == 10)
        #expect(json["radius"] as? CGFloat == 5)
        #expect(json["mapSize"] as? [CGFloat] == [1024, 1024])
        guard let camera = json["camera"] as? [String: Any] else {
            Issue.record("missing camera")
            return
        }
        #expect(camera["matrix"] == nil)
    }
}
