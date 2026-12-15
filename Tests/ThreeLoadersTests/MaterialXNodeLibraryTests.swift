import Foundation
import Testing
import ThreeLoaders

@MainActor
@Suite("MaterialXNodeLibrary")
struct MaterialXNodeLibraryTests {
    @Test("Exposes MaterialX library entries and compile context")
    func libraryEntries() {
        #expect(MaterialXNodeLibrary.elements.count >= 100)
        #expect(MtlXLibrary["add"] != nil)
        #expect(MtlXLibrary["checkerboard"] != nil)
        #expect(MaterialXNodeLibrary.mtlXLibrary["multiply"]?.name == "multiply")
        let context = MaterialXNodeLibrary.makeCompileContext(uvSpace: "bottom-left")
        #expect(context.nodeLibrary.count >= 100)
    }
}
