import Metal
import ThreeCore
import ThreeMath

/// Native Metal replacement for the WebGL type and format conversion helper.
///
/// Converts Three.js texture data types and color spaces to Metal pixel formats.
///
/// ```js
/// const utils = new THREE.WebGLUtils( gl, extensions );
/// const internalFormat = utils.convert( THREE.UnsignedByteType, THREE.SRGBColorSpace );
/// ```
///
/// ```swift
/// let utils = WebGLUtils()
/// let pixelFormat = utils.convert(UnsignedByteType, SRGBColorSpace)
/// ```
public struct WebGLUtils: Sendable {
    public init() {}

    /// Converts a Three.js texture data type and color space to a Metal pixel format.
    public func convert(
        _ type: TextureDataType,
        _ colorSpace: ColorSpace = NoColorSpace,
    ) -> MTLPixelFormat? {
        let isSRGB = ColorManagement.getTransfer(colorSpace) == SRGBTransfer
        switch type {
        case .unsignedByte:
            return isSRGB ? .rgba8Unorm_srgb : .rgba8Unorm
        case .byte, .short, .int:
            return nil
        case .unsignedShort:
            return isSRGB ? .rgba16Unorm : .rgba16Unorm
        case .unsignedInt:
            return .rgba32Uint
        case .float:
            return .rgba32Float
        case .halfFloat:
            return .rgba16Float
        case .unsignedShort4444, .unsignedShort5551:
            return .rgba16Unorm
        case .unsignedInt248:
            return .depth32Float_stencil8
        case .unsignedInt5999:
            return .rgb9e5Float
        case .unsignedInt101111:
            return .rg11b10Float
        }
    }
}
