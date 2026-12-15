import Foundation
import Testing
import ThreeLoaders

@MainActor
@Suite("KMZLoader")
struct KMZLoaderTests {
    @Test("Rejects an archive without a model")
    func rejectsInvalidArchive() {
        let loader = KMZLoader()
        #expect(throws: Error.self) {
            try loader.parse(Data([1, 2, 3, 4]))
        }
    }
}
