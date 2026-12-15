import Foundation
import Testing
import ThreeLoaders

@MainActor
@Suite("MaterialXCompileRegistry")
struct MaterialXCompileRegistryTests {
    @Test("Creates a populated compile registry")
    func registry() {
        let registry = createMaterialXCompileRegistry()
        #expect(registry.count >= 20)
        #expect(registry["convert"] != nil)
        #expect(registry["constant"] != nil)
        #expect(registry["image"] != nil)
        #expect(registry["switch"] != nil)
    }
}
