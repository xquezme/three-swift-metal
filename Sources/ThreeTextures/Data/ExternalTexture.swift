import CoreGraphics
import Foundation
import Metal
import ThreeCore
import ThreeMacros
import ThreeMath

/// A texture created externally with the same renderer context.
///
/// This can be a texture from a protected media stream, device camera feed, or another data feed.
///
/// ```js
/// const texture = new THREE.ExternalTexture( sourceTexture );
/// ```
///
/// ```swift
/// let texture = ExternalTexture(metalTexture)
/// ```
@MainActor
@ThreeFlag("isExternalTexture")
open class ExternalTexture: Texture {
    /// The external Metal texture, if any.
    public var sourceTexture: (any MTLTexture)?

    public init(_ sourceTexture: (any MTLTexture)? = nil) {
        super.init()
        self.sourceTexture = sourceTexture
    }

    public required convenience init() {
        self.init(nil)
    }

    /// Copies the values of the given texture to this instance.
    @discardableResult
    public override func copy(_ source: Texture) -> Self {
        super.copy(source)
        sourceTexture = (source as? ExternalTexture)?.sourceTexture
        return self
    }
}
