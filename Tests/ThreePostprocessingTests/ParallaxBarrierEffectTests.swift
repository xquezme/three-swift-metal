import Testing
import ThreeCore
import ThreePostprocessing
import ThreeRenderMetal

@MainActor
@Suite("ParallaxBarrierEffect")
struct ParallaxBarrierEffectTests {
    @Test("Creates and resizes parallax barrier effect")
    func createAndResize() throws {
        let renderer = try MetalRenderer(offscreenWidth: 64, offscreenHeight: 64)
        let effect = ParallaxBarrierEffect(renderer: renderer)
        effect.setSize(width: 80, height: 40)
        effect.dispose()
    }
}
