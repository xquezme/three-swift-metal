import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// Creates a texture based on data in compressed form.
///
/// Compressed textures are usually supplied by a compressed texture loader. Mipmaps must be
/// embedded in the compressed data.
///
/// ```js
/// const texture = new THREE.CompressedTexture( mipmaps, width, height, format, type );
/// ```
///
/// ```swift
/// let texture = CompressedTexture(mipmaps, width, height, format, type)
/// ```
@MainActor
@ThreeFlag("isCompressedTexture")
open class CompressedTexture: Texture {
    public init(
        _ mipmaps: [TextureMipmap] = [],
        _ width: Int = 0,
        _ height: Int = 0,
        _ format: TextureFormat = RGBAFormat,
        _ type: TextureDataType = UnsignedByteType,
        _ mapping: TextureMapping = UVMapping,
        _ wrapS: TextureWrapping = ClampToEdgeWrapping,
        _ wrapT: TextureWrapping = ClampToEdgeWrapping,
        _ magFilter: TextureFilter = LinearFilter,
        _ minFilter: TextureFilter = LinearMipmapLinearFilter,
        _ anisotropy: Int = Texture.DEFAULT_ANISOTROPY,
        _ colorSpace: ColorSpace = NoColorSpace,
    ) {
        super.init(
            nil,
            mapping,
            wrapS,
            wrapT,
            magFilter,
            minFilter,
            format,
            type,
            anisotropy,
            colorSpace,
        )
        image = .dimensions(ImageDimensions(width: width, height: height, depth: 0))
        self.mipmaps = mipmaps
        flipY = false
        generateMipmaps = false
    }

    public required convenience init() {
        self.init([])
    }
}
