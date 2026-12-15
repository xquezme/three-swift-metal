import Foundation
import Testing
import ThreeLoaders

@Suite("ColladaParserUtils")
struct ColladaParserUtilsTests {
    @Test("Parses strings and identifiers")
    func strings() {
        #expect(parseStrings("") == [])
        #expect(parseStrings("  a b\n c  ") == ["a", "b", "c"])
        #expect(parseId("#geometry-0") == "geometry-0")
        #expect(parseId("+material") == "material")
        #expect(parseId("") == "")
        #expect(parseFloats(" 1.5 -2.25 3 ") == [1.5, -2.25, 3])
        #expect(parseFloats("") == [])
        #expect(parseInts(" 1 2 3 ") == [1, 2, 3])
        #expect(parseInts("4.9 7") == [4, 7])
        #expect(parseInts("") == [])
    }

    @Test("Returns matching direct child XML nodes")
    func elements() throws {
        let document = try XMLDocument(
            xmlString:
                "<collada><library_geometries id=\"g\"><geometry/></library_geometries><library_geometries/><library_visual_scenes/></collada>"
        )
        let root = try #require(document.rootElement())
        let geometries = getElementsByTagName(root, "library_geometries")
        #expect(geometries.count == 2)
        #expect(getElementsByTagName(root, "missing").isEmpty)
        let geometry = getElementsByTagName(root, "geometry")
        #expect(geometry.isEmpty)
    }
}
