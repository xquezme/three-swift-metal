import Foundation
import Testing

@testable import ThreeLoaders

@MainActor
@Suite("LoaderUtils")
struct LoaderUtilsTests {
    @Test("extractUrlBase")
    func extractUrlBase() {
        #expect(LoaderUtils.extractUrlBase("/path/to/model.glb") == "/path/to/")
        #expect(LoaderUtils.extractUrlBase("model.glb") == "./")
        #expect(LoaderUtils.extractUrlBase("/model.glb") == "/")
    }

    @Test("resolveURL")
    func resolveURL() {
        #expect(LoaderUtils.resolveURL("", "assets/") == "")
        #expect(LoaderUtils.resolveURL("model.glb", "assets/") == "assets/model.glb")
        #expect(
            LoaderUtils.resolveURL("/model.glb", "https://example.com/models/scene.json")
                == "https://example.com/model.glb"
        )
        #expect(
            LoaderUtils.resolveURL("https://cdn.example.com/model.glb", "assets/")
                == "https://cdn.example.com/model.glb"
        )
        #expect(LoaderUtils.resolveURL("//cdn.example.com/model.glb", "assets/") == "//cdn.example.com/model.glb")
        #expect(LoaderUtils.resolveURL("data:text/plain,hello", "assets/") == "data:text/plain,hello")
        #expect(LoaderUtils.resolveURL("blob:https://example.com/id", "assets/") == "blob:https://example.com/id")
    }

    @Test("decodeText")
    func decodeText() {
        let utf8 = Data("hello".utf8)
        #expect(LoaderUtils.decodeText(utf8) == "hello")
        #expect(LoaderUtils.decodeText(utf8, "text/plain; charset=utf-8") == "hello")

        let latin1 = Data([0x63, 0x61, 0x66, 0xE9])
        #expect(LoaderUtils.decodeText(latin1, "text/plain; charset=iso-8859-1") == "café")
    }
}
