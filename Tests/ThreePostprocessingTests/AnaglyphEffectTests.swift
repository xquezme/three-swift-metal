import Testing
import ThreeCore
import ThreePostprocessing
import ThreeRenderMetal

@MainActor
@Suite("AnaglyphEffect")
struct AnaglyphEffectTests {
    @Test("Initializes matrices, dimensions, and resizes")
    func createAndResize() throws {
        let renderer = try MetalRenderer(offscreenWidth: 64, offscreenHeight: 64)
        let effect = AnaglyphEffect(renderer: renderer, width: 64, height: 64)
        #expect(effect.eyeSep == 0.064)
        #expect(effect.planeDistance == 0.5)
        #expect(effect.colorMatrixLeft.elements.count == 9)
        #expect(effect.colorMatrixRight.elements.count == 9)
        effect.eyeSep = 0.1
        effect.planeDistance = 1
        effect.setSize(width: 80, height: 40)
        effect.dispose()
    }
}
