import Foundation
import Testing

@testable import ThreeCore

@MainActor
@Suite("LoadingManager")
struct LoadingManagerTests {
    @Test("Instancing")
    func instancing() {
        let object = LoadingManager()
        #expect(object.onStart == nil)
        #expect(object.onLoad == nil)
        #expect(object.onProgress == nil)
        #expect(object.onError == nil)
    }

    @Test("addHandler/getHandler/removeHandler")
    func handlers() throws {
        let loadingManager = LoadingManager()
        let loader = Loader()

        let regex1 = try NSRegularExpression(pattern: "\\.jpg$", options: [.caseInsensitive])
        let regex2 = try NSRegularExpression(pattern: "\\.jpg$", options: [.caseInsensitive])

        loadingManager.addHandler(regex1, loader)

        #expect(loadingManager.getHandler("foo.jpg") === loader)
        #expect(loadingManager.getHandler("foo.jpg.png") == nil)
        #expect(loadingManager.getHandler("foo.jpeg") == nil)

        loadingManager.removeHandler(regex1)
        loadingManager.addHandler(regex2, loader)

        #expect(loadingManager.getHandler("foo.jpg") === loader)
        #expect(loadingManager.getHandler("foo.jpg") === loader)
    }

    @Test("abortController - lazy instantiation")
    func abortControllerLazy() {
        let loadingManager = LoadingManager()

        #expect(loadingManager._abortController == nil)

        let controller = loadingManager.abortController

        let firstAny: Any = controller
        #expect(firstAny is AbortController)
        #expect(loadingManager._abortController === controller)

        let controller2 = loadingManager.abortController
        #expect(controller === controller2)
    }

    @Test("abort() - aborts controller and resets")
    func abort() {
        let loadingManager = LoadingManager()
        let controller = loadingManager.abortController

        #expect(!controller.signal.aborted)

        loadingManager.abort()

        #expect(controller.signal.aborted)
        #expect(loadingManager._abortController == nil)
    }

    @Test("abortController - recreation after abort")
    func abortRecreation() {
        let loadingManager = LoadingManager()
        let controller1 = loadingManager.abortController

        loadingManager.abort()

        #expect(controller1.signal.aborted)
        #expect(loadingManager._abortController == nil)

        let controller2 = loadingManager.abortController

        let secondAny: Any = controller2
        #expect(secondAny is AbortController)
        #expect(controller1 !== controller2)
        #expect(!controller2.signal.aborted)
    }

    @Test("item lifecycle callbacks")
    func itemLifecycle() {
        var events: [String] = []
        let manager = LoadingManager()
        manager.onStart = { url, loaded, total in
            events.append("start:\(url):\(loaded):\(total)")
        }
        manager.onProgress = { url, loaded, total in
            events.append("progress:\(url):\(loaded):\(total)")
        }
        manager.onLoad = { events.append("load") }
        manager.onError = { url in events.append("error:\(url)") }

        manager.itemStart("a")
        manager.itemStart("b")
        manager.itemEnd("a")
        manager.itemEnd("b")
        manager.itemError("c")

        #expect(
            events == [
                "start:a:0:1",
                "progress:a:1:2",
                "progress:b:2:2",
                "load",
                "error:c",
            ]
        )
    }

    @Test("resolveURL and URL modifier")
    func resolveURL() {
        let manager = LoadingManager()
        #expect(manager.resolveURL("foo") == "foo")

        #expect(manager.setURLModifier { "mapped/\($0)" } === manager)
        #expect(manager.resolveURL("foo") == "mapped/foo")
    }
}
