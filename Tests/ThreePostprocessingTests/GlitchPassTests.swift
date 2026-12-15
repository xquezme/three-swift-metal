import Testing
import ThreeCore
import ThreePostprocessing
import ThreeTextures

@MainActor
@Suite("GlitchPass")
struct GlitchPassTests {
    @Test("Creates the displacement texture and uniforms")
    func createsPass() {
        let pass = GlitchPass(dtSize: 16)
        let texture = pass.uniforms["tDisp"]?.value as? DataTexture
        #expect(texture?.image?.size.width == 16)
        #expect(texture?.image?.size.height == 16)
        pass.goWild = true
        #expect(pass.goWild)
        pass.dispose()
    }
}
