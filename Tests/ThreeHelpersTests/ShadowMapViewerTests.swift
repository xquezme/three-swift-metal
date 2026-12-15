import Testing
import ThreeCore
import ThreeHelpers
import ThreeObjects

@MainActor
@Suite("ShadowMapViewer")
struct ShadowMapViewerTests {
    @Test("Positions the viewer HUD")
    func positionsViewer() {
        let light = DirectionalLight()
        let viewer = ShadowMapViewer(light: light, viewportWidth: 800, viewportHeight: 600)
        viewer.setPosition(x: 20, y: 30)
        viewer.setSize(width: 128, height: 128)
        #expect(viewer.position.x == 20)
        #expect(viewer.size.width == 128)
        #expect(viewer.scene.children.count == 1)
    }
}
