import Foundation
import ThreeSwift

@objc(TSWWebGLXRFallback)
@MainActor
public final class TSWWebGLXRFallback: NSObject {
    @objc(setupWithRenderer:createFallbackRenderer:onFallback:)
    public static func setup(
        renderer: TSWRenderer,
        createFallbackRenderer: @escaping @MainActor (TSWRenderer) -> TSWRenderer,
        onFallback: @escaping @MainActor (TSWRenderer, TSWRenderer) -> Void,
    ) -> TSWRenderer {
        let active = setupWebGLXRFallback(
            renderer: renderer.renderer,
            createFallbackRenderer: { fallbackInput in
                createFallbackRenderer(TSWRenderer(renderer: fallbackInput)).renderer
            },
            onFallback: { newRenderer, oldRenderer in
                onFallback(TSWRenderer(renderer: newRenderer), TSWRenderer(renderer: oldRenderer))
            },
        )
        return active === renderer.renderer ? renderer : TSWRenderer(renderer: active)
    }
}
