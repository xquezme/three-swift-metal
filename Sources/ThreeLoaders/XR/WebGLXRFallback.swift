import Foundation
import ThreeCore
import ThreeRenderMetal

/// Installs the native XR fallback hook for a renderer.
///
/// The native Metal renderer is the only renderer backend. No WebGPU-to-WebGL backend switch
/// occurs, so the native hook keeps the supplied renderer and returns it.
///
/// ```js
/// setupWebGLXRFallback( renderer, createFallbackRenderer, onFallback );
/// ```
///
/// ```swift
/// let active = setupWebGLXRFallback(renderer: renderer) { _ in renderer }
/// ```
@MainActor
@discardableResult
public func setupWebGLXRFallback(
    renderer: MetalRenderer,
    createFallbackRenderer: @escaping @MainActor (MetalRenderer) -> MetalRenderer,
    onFallback: @escaping @MainActor (MetalRenderer, MetalRenderer) -> Void = { _, _ in },
) -> MetalRenderer {
    _ = createFallbackRenderer
    _ = onFallback
    return renderer
}
