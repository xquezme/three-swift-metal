import Foundation
import Testing
import ThreeCore
import ThreeCurves

@testable import ThreeLoaders

@MainActor
@Suite("FontLoader")
struct FontLoaderTests {
    @Test("Parses typeface JSON and generates text shapes")
    func parsesFontAndGeneratesShapes() throws {
        let json = """
            {
              "resolution": 10,
              "boundingBox": {"yMax": 10, "yMin": -2},
              "underlineThickness": 1,
              "ascender": 8,
              "familyName": "Test",
              "glyphs": {
                "A": {"ha": 8, "o": "m 0 0 l 5 0 l 5 5 l 0 0"}
              }
            }
            """
        let loader = FontLoader()
        let font = try loader.parseFont(json)
        #expect(font.isFont)
        #expect(font.type == "Font")
        let shapes = font.generateShapes("A", size: 10)
        #expect(shapes.count == 1)
        #expect(!shapes[0].extractPoints(1).shape.isEmpty)
    }
}
