/// The pixel format of texture data.
///
/// ```js
/// const renderTarget = new THREE.WebGLRenderTarget( 1, 1, { format: THREE.RGBAFormat } );
/// ```
///
/// ```swift
/// let renderTarget = RenderTarget(1, 1, .init(format: RGBAFormat))
/// ```
public enum TextureFormat: Int, Sendable, Hashable {
    case alpha = 1021
    case red = 1028
    case redInteger = 1029
    case rg = 1030
    case rgInteger = 1031
    case rgb = 1022
    case rgbInteger = 1032
    case rgba = 1023
    case rgbaInteger = 1033
    case depth = 1026
    case depthStencil = 1027
    case rgbPVRTC2BPPV1 = 35841
    case rgbaPVRTC2BPPV1 = 35843
    case rgbPVRTC4BPPV1 = 35840
    case rgbaPVRTC4BPPV1 = 35842
    case rgbS3TCDXT1 = 33776
    case rgbaS3TCDXT3 = 33778
    case rgbaS3TCDXT5 = 33779
    case rgbETC1 = 36143
    case rgbETC2 = 37492
    case rgbaETC2EAC = 37496
    case r11EAC = 37488
    case rg11EAC = 37489
    case rgbBPTCSigned = 36494
    case rgbBPTCUnsigned = 36495
}

/// Alpha-only texture format.
public let AlphaFormat: TextureFormat = .alpha

/// Red-only texture format.
public let RedFormat: TextureFormat = .red

/// Red integer texture format.
public let RedIntegerFormat: TextureFormat = .redInteger

/// Two-channel red/green texture format.
public let RGFormat: TextureFormat = .rg

/// Two-channel integer red/green texture format.
public let RGIntegerFormat: TextureFormat = .rgInteger

/// Three-channel red/green/blue texture format.
public let RGBFormat: TextureFormat = .rgb

/// Three-channel integer texture format.
public let RGBIntegerFormat: TextureFormat = .rgbInteger

/// Four-channel RGBA texture format.
public let RGBAFormat: TextureFormat = .rgba

/// Four-channel integer RGBA texture format.
public let RGBAIntegerFormat: TextureFormat = .rgbaInteger

/// Depth-only texture format.
public let DepthFormat: TextureFormat = .depth

/// Combined depth/stencil texture format.
public let DepthStencilFormat: TextureFormat = .depthStencil

/// RGB PVRTC 2-bit-per-pixel texture format.
public let RGB_PVRTC_2BPPV1_Format: TextureFormat = .rgbPVRTC2BPPV1

/// RGBA PVRTC 2-bit-per-pixel texture format.
public let RGBA_PVRTC_2BPPV1_Format: TextureFormat = .rgbaPVRTC2BPPV1

/// RGB PVRTC 4-bit-per-pixel texture format.
public let RGB_PVRTC_4BPPV1_Format: TextureFormat = .rgbPVRTC4BPPV1

/// RGBA PVRTC 4-bit-per-pixel texture format.
public let RGBA_PVRTC_4BPPV1_Format: TextureFormat = .rgbaPVRTC4BPPV1

/// RGB S3TC DXT1 texture format.
public let RGB_S3TC_DXT1_Format: TextureFormat = .rgbS3TCDXT1

/// RGBA S3TC DXT3 texture format.
public let RGBA_S3TC_DXT3_Format: TextureFormat = .rgbaS3TCDXT3

/// RGBA S3TC DXT5 texture format.
public let RGBA_S3TC_DXT5_Format: TextureFormat = .rgbaS3TCDXT5

/// RGB ETC1 texture format.
public let RGB_ETC1_Format: TextureFormat = .rgbETC1

/// RGB ETC2 texture format.
public let RGB_ETC2_Format: TextureFormat = .rgbETC2

/// RGBA ETC2 EAC texture format.
public let RGBA_ETC2_EAC_Format: TextureFormat = .rgbaETC2EAC

/// R11 EAC texture format.
public let R11_EAC_Format: TextureFormat = .r11EAC

/// RG11 EAC texture format.
public let RG11_EAC_Format: TextureFormat = .rg11EAC

/// RGB BPTC signed float texture format.
public let RGB_BPTC_SIGNED_Format: TextureFormat = .rgbBPTCSigned

/// RGB BPTC unsigned float texture format.
public let RGB_BPTC_UNSIGNED_Format: TextureFormat = .rgbBPTCUnsigned
