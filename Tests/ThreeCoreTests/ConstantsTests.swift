import Testing
import ThreeMath

@testable import ThreeCore

@MainActor
@Suite("Constants")
struct ConstantsTests {
    @Test("mouse and touch action constants")
    func mouseAndTouchConstants() {
        #expect(MOUSE.LEFT == 0)
        #expect(MOUSE.MIDDLE == 1)
        #expect(MOUSE.RIGHT == 2)
        #expect(MOUSE.ROTATE == 0)
        #expect(MOUSE.DOLLY == 1)
        #expect(MOUSE.PAN == 2)
        #expect(TOUCH.ROTATE == 0)
        #expect(TOUCH.PAN == 1)
        #expect(TOUCH.DOLLY_PAN == 2)
        #expect(TOUCH.DOLLY_ROTATE == 3)
    }
}
