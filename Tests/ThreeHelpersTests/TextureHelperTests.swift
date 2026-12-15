import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeTextures

@MainActor
@Suite("TextureHelper")
struct TextureHelperTests {
    @Test("Builds a plane helper for a 2D texture")
    func buildsPlaneHelper() {
        let helper = TextureHelper(Texture(), width: 2, height: 3)
        #expect(helper.type == "TextureHelper")
        #expect(helper.geometry is PlaneGeometry)
        #expect(helper.width == 2)
        #expect(helper.height == 3)
        helper.dispose()
    }
}
