import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// Creates a texture directly from raw buffer data.
///
/// The interpretation of the data depends on `format` and `type`. With `RGBAFormat` and
/// `UnsignedByteType`, four values describe one texel: red, green, blue, and alpha.
///
/// ```js
/// const data = new Uint8Array( 4 * 4 * 4 );
/// const texture = new THREE.DataTexture( data, 4, 4 );
/// texture.needsUpdate = true;
/// ```
///
/// ```swift
/// let data = TypedArray.uint8([UInt8](repeating: 255, count: 4 * 4 * 4))
/// let texture = DataTexture(data, 4, 4)
/// texture.needsUpdate = true
/// ```
@MainActor
@ThreeFlag("isDataTexture")
open class DataTexture: Texture {
    public init(
        _ data: TypedArray? = nil,
        _ width: Int = 1,
        _ height: Int = 1,
        _ format: TextureFormat = RGBAFormat,
        _ type: TextureDataType = UnsignedByteType,
        _ mapping: TextureMapping = UVMapping,
        _ wrapS: TextureWrapping = ClampToEdgeWrapping,
        _ wrapT: TextureWrapping = ClampToEdgeWrapping,
        _ magFilter: TextureFilter = NearestFilter,
        _ minFilter: TextureFilter = NearestFilter,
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
        image = .typedArray(data, width: width, height: height, depth: 0)
        generateMipmaps = false
        flipY = false
        unpackAlignment = 1
    }

    public required convenience init() {
        self.init(nil)
    }

    /// Creates a data texture backed by raw pixel bytes.
    public convenience init(
        data: Data,
        width: Int,
        height: Int,
        format: TextureFormat = RGBAFormat,
        type: TextureDataType = UnsignedByteType,
        colorSpace: ColorSpace = NoColorSpace,
    ) {
        self.init(
            nil,
            width,
            height,
            format,
            type,
            UVMapping,
            ClampToEdgeWrapping,
            ClampToEdgeWrapping,
            NearestFilter,
            NearestFilter,
            Texture.DEFAULT_ANISOTROPY,
            colorSpace,
        )
        image = .data(data, width: width, height: height, depth: 0)
    }
}
