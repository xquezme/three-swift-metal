import Testing
import ThreePostprocessing

@MainActor
@Suite("SMAAPass")
struct SMAAPassTests {
    @Test("Creates SMAA targets and resizes")
    func createsPass() {
        let pass = SMAAPass()
        pass.setSize(width: 128, height: 64)
        #expect(pass.needsSwap)
        pass.dispose()
    }
}
