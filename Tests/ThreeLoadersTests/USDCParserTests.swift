import Foundation
import Testing
import ThreeLoaders

@Suite("USDCParser")
struct USDCParserTests {
    @Test("Handles empty and invalid crate buffers without failing")
    func invalidBuffers() {
        let parser = USDCParser()
        #expect(parser.parseData(Data()).specsByPath.isEmpty)
        #expect(parser.parseData(Data("not-a-crate".utf8)).specsByPath.isEmpty)
        let truncated = Data("PXR-USDC".utf8)
        #expect(parser.parseData(truncated).specsByPath.isEmpty)
    }
}
