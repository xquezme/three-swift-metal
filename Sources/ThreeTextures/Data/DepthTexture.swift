import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// Creates a texture that stores the depth information of a rendering.
///
/// ```js
/// const depthTexture = new THREE.DepthTexture( 512, 512 );
/// depthTexture.compareFunction = THREE.LessEqualCompare;
/// ```
///
/// ```swift
/// let depthTexture = DepthTexture(512, 512)
/// depthTexture.compareFunction = LessEqualCompare
/// ```
@MainActor
@ThreeFlag("isDepthTexture")
open class DepthTexture: Texture {
    /// The depth comparison function used when sampling the texture, if any.
    public var compareFunction: DepthCompareFunction?

    public init(
        _ width: Int = 0,
        _ height: Int = 0,
        _ type: TextureDataType = UnsignedIntType,
        _ mapping: TextureMapping = UVMapping,
        _ wrapS: TextureWrapping = ClampToEdgeWrapping,
        _ wrapT: TextureWrapping = ClampToEdgeWrapping,
        _ magFilter: TextureFilter = NearestFilter,
        _ minFilter: TextureFilter = NearestFilter,
        _ anisotropy: Int = Texture.DEFAULT_ANISOTROPY,
        _ format: TextureFormat = DepthFormat,
        _ depth: Int = 1,
    ) {
        precondition(
            format == DepthFormat || format == DepthStencilFormat,
            "THREE.DepthTexture: format must be either THREE.DepthFormat or THREE.DepthStencilFormat",
        )
        let image = ImageSource.dimensions(
            ImageDimensions(width: width, height: height, depth: depth)
        )
        super.init(
            image,
            mapping,
            wrapS,
            wrapT,
            magFilter,
            minFilter,
            format,
            type,
            anisotropy,
        )
        flipY = false
        generateMipmaps = false
        compareFunction = nil
    }

    public required convenience init() {
        self.init(0, 0)
    }

    /// Copies the values of the given texture to this instance.
    @discardableResult
    public override func copy(_ source: Texture) -> Self {
        super.copy(source)
        self.source = TextureSource(source.image)
        compareFunction = (source as? DepthTexture)?.compareFunction
        return self
    }
}
