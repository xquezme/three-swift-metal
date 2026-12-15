import Foundation
import Testing
import ThreeCore
import ThreeLoaders
import ThreeRenderMetal

@MainActor
@Suite("WebGLXRFallback")
struct WebGLXRFallbackTests {
    @Test("Keeps the native Metal renderer without invoking fallback")
    func passthrough() throws {
        let renderer = try MetalRenderer(offscreenWidth: 16, offscreenHeight: 16)
        var created = false
        var swapped = false
        let active = setupWebGLXRFallback(
            renderer: renderer,
            createFallbackRenderer: { input in
                created = true
                return input
            },
            onFallback: { _, _ in swapped = true },
        )
        #expect(active === renderer)
        #expect(!created)
        #expect(!swapped)
    }
}
