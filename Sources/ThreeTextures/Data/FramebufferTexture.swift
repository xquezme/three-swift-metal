import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// A texture that receives pixels copied from the current framebuffer.
///
/// The native renderer copies a region of the rendered frame into this texture.
///
/// ```js
/// const texture = new THREE.FramebufferTexture( 128, 128 );
/// renderer.copyFramebufferToTexture( texture, new THREE.Vector2() );
/// ```
///
/// ```swift
/// let texture = FramebufferTexture(128, 128)
/// renderer.copyFramebufferToTexture(texture, Vector2())
/// ```
@MainActor
@ThreeFlag("isFramebufferTexture")
open class FramebufferTexture: Texture {
    public init(_ width: Int = 0, _ height: Int = 0) {
        super.init(.dimensions(ImageDimensions(width: width, height: height, depth: 0)))
        magFilter = NearestFilter
        minFilter = NearestFilter
        generateMipmaps = false
        needsUpdate = true
    }

    public required convenience init() {
        self.init(0)
    }

    /// Copies the values of the given texture to this instance.
    @discardableResult
    public override func copy(_ source: Texture) -> Self {
        super.copy(source)
        self.source = TextureSource(source.image)
        return self
    }
}
