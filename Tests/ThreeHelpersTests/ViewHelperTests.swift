import Testing
import ThreeCore
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeRenderMetal

@MainActor
@Suite("ViewHelper")
struct ViewHelperTests {
    @Test("Builds axes, labels, click animation, and renders")
    func helper() throws {
        let camera = PerspectiveCamera(60, 1, 0.1, 100)
        camera.position.set(0, 0, 5)
        let helper = ViewHelper(camera: camera)
        #expect(helper.isViewHelper)
        #expect(helper.type == "ViewHelper")
        #expect(helper.children.count == 9)
        #expect(helper.center == Vector3(0, 0, 0))
        helper.setLabels("X1", "Y1", "Z1")
        helper.setLabelStyle(font: "Arial", color: Color(0xffffff), radius: 12)
        #expect(helper.labelFont == "Arial" && helper.labelRadius == 12)
        #expect(helper.handleClick(1, 0))
        #expect(helper.animating)
        #expect(helper.handleClick(1, 0) == false)
        helper.update(delta: 0.5)
        let renderer = try MetalRenderer(offscreenWidth: 32, offscreenHeight: 32)
        helper.render(renderer: renderer)
        helper.dispose()
    }
}
