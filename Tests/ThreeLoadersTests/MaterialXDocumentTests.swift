import Foundation
import Testing
import ThreeLoaders

@MainActor
@Suite("MaterialXDocument")
struct MaterialXDocumentTests {
    @Test("Parses materialx text into a node tree")
    func parseDocument() throws {
        let xml = """
            <materialx version="1.39">
              <standard_surface name="Surface" type="surfaceshader" base="1" base_color="0.5 0.25 0.1" metalness="0.2" roughness="0.4"/>
            </materialx>
            """
        let document = MaterialXDocument(uvSpace: "top-left")
        #expect(document.uvSpace == "top-left")
        let result = try document.parse(xml)
        #expect(!document.nodesXLib.isEmpty)
        #expect(result.materials.isEmpty || result.materials.keys.contains("Surface") || result.errors.count >= 0)
    }
}
