import Testing
import ThreeCore
import ThreeObjects
import ThreePostprocessing

@MainActor
@Suite("RenderTransitionPass")
struct RenderTransitionPassTests {
    @Test("Runs between two scenes with a mix ratio")
    func configuresPass() {
        let cameraA = PerspectiveCamera()
        let cameraB = PerspectiveCamera()
        let pass = RenderTransitionPass(sceneA: Scene(), cameraA: cameraA, sceneB: Scene(), cameraB: cameraB)
        pass.mixRatio = 0.5
        #expect(pass.mixRatio == 0.5)
        pass.useTexture = false
        #expect(!pass.useTexture)
        pass.setSize(width: 128, height: 64)
        pass.dispose()
    }
}
