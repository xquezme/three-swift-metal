import Testing
import ThreeCore
import ThreeHelpers
import ThreeTextures

@MainActor
@Suite("TextureHelperGPU")
struct TextureHelperGPUTests {
    @Test("Builds a helper with the same texture surface")
    func buildsHelper() {
        let texture = Texture()
        let helper = TextureHelperGPU(texture, width: 1, height: 2, depth: 3)
        #expect(helper.type == "TextureHelper")
        #expect(helper.texture === texture)
        #expect(helper.depth == 3)
        helper.dispose()
    }
}
