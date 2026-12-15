import Testing

@testable import ThreeAnimation

@MainActor
@Suite("AnimationSmoke")
struct AnimationSmokeTests {
    @Test("module loads")
    func moduleLoads() {
        #expect(LoopOnce.rawValue == 2200)
    }
}
