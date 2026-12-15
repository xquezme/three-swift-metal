import ThreeMacros

/// A 3D render target backed by 3D textures.
///
/// ```js
/// const renderTarget = new THREE.WebGLRenderTarget3D( 32, 32, 16 );
/// ```
///
/// ```swift
/// let renderTarget = RenderTarget3D(32, 32, 16)
/// ```
@MainActor
@ThreeFlag("isRenderTarget3D")
public final class RenderTarget3D: RenderTarget {
    public init(
        _ width: Int = 1,
        _ height: Int = 1,
        _ depth: Int = 1,
        _ options: Options = Options(),
    ) {
        super.init(width, height, options, depthTexture: nil)

        self.depth = depth

        for index in textures.indices {
            let attachment = RenderTargetTexture(
                width: width,
                height: height,
                depth: depth,
                isData3DTexture: true,
            )
            attachment.renderTarget = self
            textures[index] = attachment
        }

        applyOptions(options)
    }

    public override func clone() -> RenderTarget3D {
        let copy = RenderTarget3D(width, height, depth)
        return copy.copy(self)
    }
}
