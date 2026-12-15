import Testing

@testable import ThreeCore

@MainActor
@Suite("Loader")
struct LoaderTests {
    @Test("request settings")
    func requestSettings() {
        let loader = Loader()
        #expect(loader.priority == "auto")
        #expect(loader.cache == "default")
        #expect(loader.setPriority("high") === loader)
        #expect(loader.setCache("no-store") === loader)
        #expect(loader.priority == "high")
        #expect(loader.cache == "no-store")
    }

    @Test("Instancing")
    func instancing() {
        let object = Loader()
        #expect(object.crossOrigin == "anonymous")
        #expect(object.withCredentials == false)
        #expect(object.path == "")
        #expect(object.resourcePath == "")
        #expect(object.requestHeader.isEmpty)
        #expect(Loader.DEFAULT_MATERIAL_NAME == "__DEFAULT")
    }

    @Test("manager")
    func manager() {
        let object = Loader().manager
        #expect(type(of: object) == LoadingManager.self)
        #expect(object === DefaultLoadingManager)
    }

    @Test("crossOrigin")
    func crossOrigin() {
        let actual = Loader().crossOrigin
        let expected = "anonymous"
        #expect(actual == expected)
    }

    @Test("withCredentials")
    func withCredentials() {
        let actual = Loader().withCredentials
        let expected = false
        #expect(actual == expected)
    }

    @Test("path")
    func path() {
        let actual = Loader().path
        let expected = ""
        #expect(actual == expected)
    }

    @Test("resourcePath")
    func resourcePath() {
        let actual = Loader().resourcePath
        let expected = ""
        #expect(actual == expected)
    }

    @Test("requestHeader")
    func requestHeader() {
        let actual = Loader().requestHeader
        let expected: [String: String] = [:]
        #expect(actual == expected)
    }

    @Test("setters chain")
    func settersChain() {
        let loader = Loader()
        let result =
            loader
            .setCrossOrigin("use-credentials")
            .setWithCredentials(true)
            .setPath("assets/")
            .setResourcePath("assets/res/")
            .setRequestHeader(["Authorization": "Bearer token"])
            .setPriority("low")
            .setCache("no-cache")

        #expect(result === loader)
        #expect(loader.crossOrigin == "use-credentials")
        #expect(loader.withCredentials)
        #expect(loader.path == "assets/")
        #expect(loader.resourcePath == "assets/res/")
        #expect(loader.requestHeader == ["Authorization": "Bearer token"])
        #expect(loader.priority == "low")
        #expect(loader.cache == "no-cache")
    }

    @Test("custom manager")
    func customManager() {
        let manager = LoadingManager()
        let loader = Loader(manager)
        #expect(loader.manager === manager)
    }

    @Test("abort returns self")
    func abort() {
        let loader = Loader()
        #expect(loader.abort() === loader)
    }
}
