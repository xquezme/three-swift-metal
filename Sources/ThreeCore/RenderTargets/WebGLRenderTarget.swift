import Foundation
import ThreeMacros

/// Compatibility alias for render targets created by the WebGL renderer in Three.js.
public typealias WebGLRenderTarget = RenderTarget

/// Compatibility alias for 3D render targets created by the WebGL renderer in Three.js.
public typealias WebGL3DRenderTarget = RenderTarget3D

/// A render target backed by array texture storage.
///
/// ```js
/// const target = new THREE.WebGLArrayRenderTarget( 32, 32, 4 );
/// ```
///
/// ```swift
/// let target = WebGLArrayRenderTarget(32, 32, 4)
/// ```
@MainActor
@ThreeFlag("isWebGLArrayRenderTarget")
public final class WebGLArrayRenderTarget: RenderTarget {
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
                isData3DTexture: false,
            )
            attachment.isArrayTexture = true
            attachment.renderTarget = self
            textures[index] = attachment
        }
        applyOptions(options)
    }

    public override func clone() -> WebGLArrayRenderTarget {
        let copy = WebGLArrayRenderTarget(width, height, depth)
        return copy.copy(self)
    }
}
