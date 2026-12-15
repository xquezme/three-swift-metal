import Foundation
import Testing
import ThreeCurves
import ThreeGeometries

@testable import ThreeLoaders

@MainActor
@Suite("TextGeometry")
struct TextGeometryTests {
    @Test("Builds extruded text from a font")
    func buildsText() throws {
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
        let font = try FontLoader().parseFont(json)
        let geometry = TextGeometry("A", options: .init(font: font, size: 10, depth: 2))
        #expect(geometry.type == "TextGeometry")
        #expect(geometry is ExtrudeGeometry)
        #expect((geometry.getAttribute("position")?.count ?? 0) > 0)
    }
}
