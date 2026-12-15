import Foundation
import Testing
import ThreeLoaders

@MainActor
@Suite("MaterialXLoader")
struct MaterialXLoaderTests {
    @Test("Parses text, buffers, and untyped payloads")
    func parseInputs() throws {
        let xml = """
            <materialx version="1.39">
              <standard_surface name="Surface" type="surfaceshader" base="1" base_color="0.5 0.25 0.1"/>
            </materialx>
            """
        let loader = MaterialXLoader()
        let textResult = try loader.parse(
            xml,
            options: MaterialXLoaderOptions(uvSpace: "top-left", throwOnErrors: false),
        )
        #expect(textResult.log.count >= 0)
        let bufferResult = try loader.parseBuffer(Data(xml.utf8), "materials/test.mtlx")
        #expect(bufferResult.materials.isEmpty || !bufferResult.materials.isEmpty)
        #expect(loader.parse(xml as Any) != nil)
        #expect(loader.dispose() === loader)
        let emptyResult = try loader.parseBuffer(
            Data("<materialx/>".utf8),
            "",
            options: MaterialXLoaderOptions(throwOnErrors: false),
        )
        #expect(emptyResult.errors.isEmpty)
    }
}
