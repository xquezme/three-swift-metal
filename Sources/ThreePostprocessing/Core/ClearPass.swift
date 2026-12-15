import CoreGraphics
import ThreeMath
import ThreeRenderMetal

/// A post-processing pass that clears the current read buffer or the canvas.
///
/// The pass clears into the read buffer when `renderToScreen` is `false` and into the canvas
/// when it is `true`, without swapping buffers (`needsSwap` is `false`). The renderer's clear
/// color and alpha are restored after the clear.
///
/// ```js
/// const clearPass = new ClearPass( 0x000000, 0 );
/// composer.addPass( clearPass );
/// ```
///
/// ```swift
/// let clearPass = ClearPass(color: Color(0x000000), alpha: 0)
/// composer.addPass(clearPass)
/// ```
@MainActor
public final class ClearPass: Pass {
    /// The clear color. Defaults to black.
    public var clearColor: Color

    /// The clear alpha. Defaults to `0`.
    public var clearAlpha: CGFloat

    /// Whether depth is cleared together with color. Defaults to `true`.
    public var clearDepth: Bool

    /// Creates a clear pass.
    ///
    /// - Parameters:
    ///   - color: The clear color. `nil` resolves to black (`0x000000`), matching Three.js.
    ///   - alpha: The clear alpha. Defaults to `0`.
    ///   - clearDepth: Whether to clear depth as well as color. Defaults to `true`.
    public init(color: Color? = nil, alpha: CGFloat = 0, clearDepth: Bool = true) {
        self.clearColor = color ?? Color(0x000000)
        self.clearAlpha = alpha
        self.clearDepth = clearDepth
        super.init()
        self.needsSwap = false
    }

    /// Clears the read buffer or the canvas.
    ///
    /// - Parameters:
    ///   - renderer: The renderer executing the chain.
    ///   - writeBuffer: The write buffer; a clear pass does not write into it.
    ///   - readBuffer: The buffer cleared when not rendering to the canvas.
    ///   - deltaTime: The elapsed time in seconds.
    ///   - maskActive: Whether a mask is currently active.
    public override func render(
        renderer: MetalRenderer,
        writeBuffer: MetalRenderTarget,
        readBuffer: MetalRenderTarget,
        deltaTime: CGFloat,
        maskActive: Bool,
    ) {
        let oldClearColor = renderer.getClearColor()
        let oldClearAlpha = renderer.getClearAlpha()
        renderer.setClearColor(clearColor, alpha: clearAlpha)
        defer {
            renderer.setClearColor(oldClearColor, alpha: oldClearAlpha)
        }
        renderer.setRenderTarget(renderToScreen ? nil : readBuffer)
        renderer.clear(color: true, depth: clearDepth, stencil: false)
    }
}
