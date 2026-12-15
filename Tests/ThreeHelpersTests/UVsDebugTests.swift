import Testing
import ThreeGeometries
import ThreeHelpers

@MainActor
@Suite("UVsDebug")
struct UVsDebugTests {
    @Test("Renders a debug UV image")
    func rendersImage() {
        let image = UVsDebug.createImage(for: PlaneGeometry(1, 1), size: 64)
        #expect(image?.width == 64)
        #expect(image?.height == 64)
    }
}
