import Foundation
import Testing
import ThreeHelpers

@Suite("InspectorColorGrading")
struct InspectorColorGradingTests {
    @Test("Converts HSV and RGB and parses cube LUT files")
    func colorMath() {
        let hsv = rgbToHsv(1.0, 0.5, 0.25)
        let rgb = hsvToRgb(hsv)
        #expect(abs(rgb.r - 1.0) < 0.001)
        #expect(abs(rgb.g - 0.5) < 0.001)
        #expect(abs(rgb.b - 0.25) < 0.001)
        let cube = """
            TITLE "Test"
            LUT_3D_SIZE 2
            0.0 0.0 0.0
            1.0 0.0 0.0
            0.0 1.0 0.0
            1.0 1.0 0.0
            0.0 0.0 1.0
            1.0 0.0 1.0
            0.0 1.0 1.0
            1.0 1.0 1.0
            """
        let parsed = parseCubeFormat(cube)
        #expect(parsed.size == 2)
        #expect(parsed.dataLines.count == 8)
        let sampled = sample3DLUT(0.5, 0.5, 0.5, 2, parsed.dataLines)
        #expect(sampled.r > 0)
        #expect(LUT_PRESETS.isEmpty == false)
        #expect(createDefaultParams().exposure == 0)
    }
}
