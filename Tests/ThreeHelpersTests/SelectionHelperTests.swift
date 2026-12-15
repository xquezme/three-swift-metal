import Testing
import ThreeCore
import ThreeHelpers
import ThreeMath
import ThreeRenderMetal

@MainActor
@Suite("SelectionHelper")
struct SelectionHelperTests {
    @Test("Tracks a normalized selection rectangle")
    func selection() throws {
        let renderer = try MetalRenderer(offscreenWidth: 64, offscreenHeight: 64)
        let helper = SelectionHelper(renderer: renderer, cssClassName: "selectBox")
        #expect(helper.cssClassName == "selectBox")
        #expect(helper.enabled && !helper.isDown)
        helper.onSelectStart(0.8, 0.9)
        #expect(helper.isDown)
        helper.onSelectMove(0.2, 0.3)
        let rect = helper.selectionRect()
        #expect(rect.x == 0.2)
        #expect(rect.y == 0.3)
        #expect(abs(rect.z - 0.6) < 0.0001)
        #expect(abs(rect.w - 0.6) < 0.0001)
        helper.onSelectEnd()
        #expect(!helper.isDown)
        helper.enabled = false
        helper.onSelectStart(0, 0)
        #expect(!helper.isDown)
        helper.dispose()
        #expect(!helper.enabled)
    }
}
