import Testing
import ThreeCore
import ThreeObjects
import ThreePostprocessing

@MainActor
@Suite("RenderPixelatedPass")
struct RenderPixelatedPassTests {
    @Test("Configures pixel size and scene")
    func configuresPass() {
        let pass = RenderPixelatedPass(pixelSize: 6, scene: Scene(), camera: PerspectiveCamera())
        #expect(pass.pixelSize == 6)
        pass.pixelSize = 4
        #expect(pass.pixelSize == 4)
        pass.dispose()
    }
}
