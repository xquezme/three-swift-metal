/// The data type of texel components.
///
/// ```js
/// const renderTarget = new THREE.WebGLRenderTarget( 1, 1, { type: THREE.HalfFloatType } );
/// ```
///
/// ```swift
/// let renderTarget = RenderTarget(1, 1, .init(type: HalfFloatType))
/// ```
public enum TextureDataType: Int, Sendable, Hashable {
    case unsignedByte = 1009
    case byte = 1010
    case short = 1011
    case unsignedShort = 1012
    case int = 1013
    case unsignedInt = 1014
    case float = 1015
    case halfFloat = 1016
    case unsignedShort4444 = 1017
    case unsignedShort5551 = 1018
    case unsignedInt248 = 1020
    case unsignedInt5999 = 35902
    case unsignedInt101111 = 35899
}

/// Unsigned 8-bit integer component type.
public let UnsignedByteType: TextureDataType = .unsignedByte

/// Signed 8-bit integer component type.
public let ByteType: TextureDataType = .byte

/// Signed 16-bit integer component type.
public let ShortType: TextureDataType = .short

/// Unsigned 16-bit integer component type.
public let UnsignedShortType: TextureDataType = .unsignedShort

/// Signed 32-bit integer component type.
public let IntType: TextureDataType = .int

/// Unsigned 32-bit integer component type.
public let UnsignedIntType: TextureDataType = .unsignedInt

/// 32-bit floating point component type.
public let FloatType: TextureDataType = .float

/// 16-bit floating point component type.
public let HalfFloatType: TextureDataType = .halfFloat

/// Packed 4/4/4/4 unsigned short type.
public let UnsignedShort4444Type: TextureDataType = .unsignedShort4444

/// Packed 5/5/5/1 unsigned short type.
public let UnsignedShort5551Type: TextureDataType = .unsignedShort5551

/// Packed 24-bit unsigned integer type.
public let UnsignedInt248Type: TextureDataType = .unsignedInt248

/// Packed 5/9/9 unsigned integer type.
public let UnsignedInt5999Type: TextureDataType = .unsignedInt5999

/// Packed 1/10/11/11 unsigned integer type.
public let UnsignedInt101111Type: TextureDataType = .unsignedInt101111
