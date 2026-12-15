import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// A cube depth texture that stores depth information for each cube face.
///
/// This texture is used for point light shadows.
///
/// ```js
/// const depthTexture = new THREE.CubeDepthTexture( 512 );
/// ```
///
/// ```swift
/// let depthTexture = CubeDepthTexture(512)
/// ```
@MainActor
@ThreeFlag("isCubeDepthTexture")
open class CubeDepthTexture: DepthTexture {
    /// Whether this texture is a cube texture.
    nonisolated public var isCubeTexture: Bool { true }

    public init(
        _ size: Int = 0,
        _ type: TextureDataType = UnsignedIntType,
        _ mapping: TextureMapping = CubeReflectionMapping,
        _ wrapS: TextureWrapping = ClampToEdgeWrapping,
        _ wrapT: TextureWrapping = ClampToEdgeWrapping,
        _ magFilter: TextureFilter = NearestFilter,
        _ minFilter: TextureFilter = NearestFilter,
        _ anisotropy: Int = Texture.DEFAULT_ANISOTROPY,
        _ format: TextureFormat = DepthFormat,
    ) {
        super.init(
            size,
            size,
            type,
            mapping,
            wrapS,
            wrapT,
            magFilter,
            minFilter,
            anisotropy,
            format,
        )
        let face = ImageSource.dimensions(
            ImageDimensions(width: size, height: size, depth: 1)
        )
        image = .images([face, face, face, face, face, face])
    }

    public required convenience init() {
        self.init(0)
    }

    /// An alias for `image` holding the six face descriptors.
    public var images: [ImageSource] {
        get {
            if case .images(let images) = source.data {
                return images
            }
            if let image = source.data {
                return [image]
            }
            return []
        }
        set {
            source.data = .images(newValue)
        }
    }
}
