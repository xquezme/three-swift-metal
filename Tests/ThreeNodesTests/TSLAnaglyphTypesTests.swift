import Foundation
import Testing
import ThreeNodes

@Suite("TSLAnaglyphTypes")
struct TSLAnaglyphTypesTests {
    @Test("Anaglyph algorithms and color modes expose string values")
    func enums() {
        #expect(AnaglyphAlgorithm.allCases.count == 7)
        #expect(AnaglyphAlgorithm.TRUE.rawValue == "true")
        #expect(AnaglyphAlgorithm.HALF_COLOUR.rawValue == "halfColour")
        #expect(AnaglyphAlgorithm.DUBOIS.rawValue == "dubois")
        #expect(AnaglyphColorMode.allCases.count == 3)
        #expect(AnaglyphColorMode.RED_CYAN.rawValue == "redCyan")
        #expect(AnaglyphColorMode.MAGENTA_GREEN.rawValue == "magentaGreen")
    }
}
