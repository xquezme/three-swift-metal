import Testing
import ThreeCore
import ThreeHelpers
import ThreeMath
import ThreeObjects

@MainActor
@Suite("CSMShadowNode")
struct CSMShadowNodeTests {
    @Test("Initializes cascades and updates frustums")
    func node() {
        let light = DirectionalLight()
        var options = CSMShadowNode.Options()
        options.cascades = 3
        options.maxFar = 200
        let node = CSMShadowNode(light: light, data: options)
        #expect(node.cascades == 3)
        #expect(node.camera == nil)
        let camera = PerspectiveCamera(60, 1, 0.1, 200)
        node.setup(camera: camera)
        #expect(node.camera === camera)
        #expect(node.lights.count == 3)
        #expect(node.frustums.count == 3)
        #expect(node.breaks.count == 4)
        #expect(node.cascadesVector.count == 3)
        #expect(node.cascadesVector[0].x == 0.1)
        #expect(node.cascadesVector[2].y == 200)
        #expect(node.lights.allSatisfy { $0.castShadow })
        node.fade = true
        node.updateFrustums()
        #expect(node.fade)
        node.dispose()
        #expect(node.lights.isEmpty && node.frustums.isEmpty)
        node.updateFrustums()
    }
}
