import Foundation
import Testing
import ThreeLoaders

@Suite("USDAParser")
struct USDAParserTests {
    @Test("Parses USDA text and spec data")
    func parseUSDA() throws {
        let text = """
            #usda 1.0
            (
                defaultPrim = "World"
            )
            def Xform "World"
            {
                def Mesh "Cube"
                {
                    int[] faceVertexCounts = [4, 4]
                    float3 xformOp:translate = (1, 2, 3)
                    string label = "cube"
                }
            }
            """
        let parser = USDAParser()
        let root = parser.parseText(text)
        #expect(!root.keys.isEmpty)
        let data = parser.parseData(text)
        #expect(data.specsByPath["/World"] != nil)
        #expect(data.specsByPath["/World/Cube"] != nil)
        #expect(data.specsByPath["/World"]?.fields.primChildren?.contains("Cube") == true)
        #expect(data.specsByPath["/World/Cube"]?.specType == .prim)
        #expect(data.specsByPath["/World/Cube.label"] != nil || data.specsByPath["/World/Cube"]?.fields.default != nil)
        #expect(SpecType.allCases.count == 12)
        #expect(SpecType.prim.rawValue == 6)
    }
}
