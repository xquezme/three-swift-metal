import CoreGraphics
import ThreeMaterials
import ThreeRenderMetal
import ThreeTextures

/// A post-processing pass that renders a texture over the full screen.
///
/// The pass draws a `MeshBasicMaterial` quad with `map`, `opacity`, and the `premultiplyAlpha`
/// blend mode, without swapping buffers (`needsSwap` is `false`). Image textures and render
/// target textures both sample upright. When the opacity is below `1`, the material uses
/// transparent normal blending over the destination contents.
///
/// ```js
/// const texturePass = new TexturePass( texture );
/// composer.addPass( texturePass );
/// ```
///
/// ```swift
/// let texturePass = TexturePass(map: texture)
/// composer.addPass(texturePass)
/// ```
@MainActor
public final class TexturePass: Pass {
    /// The texture to render.
    public var map: Texture?

    /// The opacity applied to the texture. Defaults to `1`.
    public var opacity: CGFloat

    /// Whether the source texture contains premultiplied alpha and uses premultiplied blending.
    public var premultiplyAlpha: Bool

    /// The material used to render the full-screen quad.
    public var material: MeshBasicMaterial

    /// The full-screen quad helper used to render the pass.
    public let fsQuad: FullScreenQuad

    /// Creates a texture pass.
    ///
    /// - Parameters:
    ///   - map: The texture to render.
    ///   - opacity: The opacity applied to the texture. Defaults to `1`.
    ///   - premultiplyAlpha: Whether the texture uses premultiplied alpha. Defaults to `false`.
    public init(map: Texture? = nil, opacity: CGFloat = 1, premultiplyAlpha: Bool = false) {
        self.map = map
        self.opacity = opacity
        self.premultiplyAlpha = premultiplyAlpha
        let material = MeshBasicMaterial(
            parameters: .init(
                name: "TexturePass",
                opacity: opacity,
                transparent: opacity < 1,
                depthTest: false,
                depthWrite: false,
                premultipliedAlpha: premultiplyAlpha,
                color: 0xffffff,
                map: map,
                fog: false,
            )
        )
        self.material = material
        self.fsQuad = FullScreenQuad(material: material)
        super.init()
        self.needsSwap = false
    }

    /// Renders the texture quad into the read buffer or the canvas.
    ///
    /// - Parameters:
    ///   - renderer: The renderer executing the chain.
    ///   - writeBuffer: The write buffer; a texture pass does not write into it.
    ///   - readBuffer: The buffer used when the pass does not render to the canvas.
    ///   - deltaTime: The elapsed time in seconds.
    ///   - maskActive: Whether a mask is currently active.
    public override func render(
        renderer: MetalRenderer,
        writeBuffer: MetalRenderTarget,
        readBuffer: MetalRenderTarget,
        deltaTime: CGFloat,
        maskActive: Bool,
    ) {
        material.map = map
        material.opacity = opacity
        material.transparent = opacity < 1
        material.premultipliedAlpha = premultiplyAlpha
        fsQuad.material = material
        renderer.setRenderTarget(renderToScreen ? nil : readBuffer)
        if clear {
            renderer.clear()
        }
        fsQuad.render(renderer)
    }

    /// Disposes the material and the full-screen quad geometry.
    public override func dispose() {
        material.dispose()
        fsQuad.dispose()
    }
}
