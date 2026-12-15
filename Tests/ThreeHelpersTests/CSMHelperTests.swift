import Testing
import ThreeCore
import ThreeHelpers
import ThreeMath
import ThreeObjects

@MainActor
@Suite("CSMHelper")
struct CSMHelperTests {
    @Test("Displays cascade frustums and toggles visibility")
    func helper() {
        let camera = PerspectiveCamera(60, 1, 0.1, 200)
        let parent = Object3D()
        let csm = CSM(camera: camera, parent: parent, cascades: 2)
        let helper = CSMHelper(csm: csm)
        #expect(helper.type == "CSMHelper")
        #expect(helper.displayFrustum && helper.displayPlanes && helper.displayShadowBounds)
        #expect(helper.frustumLines.visible)
        #expect(helper.cascadeLines.count == 2)
        #expect(helper.cascadePlanes.count == 2)
        #expect(helper.shadowLines.count == 2)
        #expect(helper.children.count == 7)
        helper.displayFrustum = false
        helper.updateVisibility()
        #expect(!helper.frustumLines.visible)
        helper.displayPlanes = false
        helper.updateVisibility()
        #expect(helper.cascadePlanes.allSatisfy { !$0.visible })
        helper.update()
        helper.dispose()
        #expect(helper.cascadeLines.isEmpty && helper.cascadePlanes.isEmpty && helper.shadowLines.isEmpty)
    }
}
