import CoreGraphics
import Foundation
import ThreeCore

/// Errors reported by texture utility calculations.
public enum TextureUtilsError: Error, Sendable, Equatable {
    /// The texture data type has no defined element byte length.
    case unknownTextureType(TextureDataType)

    /// The texture format has no defined byte length calculation.
    case unableToDetermineByteLength(TextureFormat)
}

/// Scales the texture as large as possible within its surface without cropping or stretching.
///
/// Preserves the original aspect ratio, akin to CSS `object-fit: contain`.
@MainActor
@discardableResult
public func contain(_ texture: Texture, aspect: CGFloat) -> Texture {
    let size = texture.image?.size ?? ImageDimensions()
    let imageAspect: CGFloat =
        (size.width > 0 && size.height > 0)
        ? CGFloat(size.width) / CGFloat(size.height)
        : 1
    if imageAspect > aspect {
        texture.repeat.x = 1
        texture.repeat.y = imageAspect / aspect
        texture.offset.x = 0
        texture.offset.y = (1 - texture.repeat.y) / 2
    } else {
        texture.repeat.x = aspect / imageAspect
        texture.repeat.y = 1
        texture.offset.x = (1 - texture.repeat.x) / 2
        texture.offset.y = 0
    }
    return texture
}

/// Scales the texture to the smallest possible size to fill the surface without empty space.
///
/// Preserves the original aspect ratio, akin to CSS `object-fit: cover`.
@MainActor
@discardableResult
public func cover(_ texture: Texture, aspect: CGFloat) -> Texture {
    let size = texture.image?.size ?? ImageDimensions()
    let imageAspect: CGFloat =
        (size.width > 0 && size.height > 0)
        ? CGFloat(size.width) / CGFloat(size.height)
        : 1
    if imageAspect > aspect {
        texture.repeat.x = aspect / imageAspect
        texture.repeat.y = 1
        texture.offset.x = (1 - texture.repeat.x) / 2
        texture.offset.y = 0
    } else {
        texture.repeat.x = 1
        texture.repeat.y = imageAspect / aspect
        texture.offset.x = 0
        texture.offset.y = (1 - texture.repeat.y) / 2
    }
    return texture
}

/// Configures the texture to the default identity transformation.
///
/// Akin to CSS `object-fit: fill`.
@MainActor
@discardableResult
public func fill(_ texture: Texture) -> Texture {
    texture.repeat.x = 1
    texture.repeat.y = 1
    texture.offset.x = 0
    texture.offset.y = 0
    return texture
}

/// Determines how many bytes are needed to represent a texture with the given dimensions, format, and type.
public func getByteLength(
    width: Int,
    height: Int,
    format: TextureFormat,
    type: TextureDataType,
) throws -> Int {
    let typeInfo = try textureTypeByteLength(type)
    let pixelCount = width * height
    switch format {
    case .alpha:
        return pixelCount
    case .red, .redInteger:
        return (pixelCount * typeInfo.byteLength) / typeInfo.components
    case .rg, .rgInteger:
        return (pixelCount * 2 * typeInfo.byteLength) / typeInfo.components
    case .rgb, .rgbInteger:
        return (pixelCount * 3 * typeInfo.byteLength) / typeInfo.components
    case .rgba, .rgbaInteger:
        return (pixelCount * 4 * typeInfo.byteLength) / typeInfo.components
    case .rgbPVRTC2BPPV1, .rgbaPVRTC2BPPV1:
        return (max(width, 16) * max(height, 8)) / 4
    case .rgbPVRTC4BPPV1, .rgbaPVRTC4BPPV1:
        return (max(width, 8) * max(height, 8)) / 2
    case .rgbS3TCDXT1, .rgbETC1, .rgbETC2, .r11EAC, .rg11EAC:
        let blocks = max(1, (width + 3) / 4) * max(1, (height + 3) / 4)
        return blocks * 8
    case .rgbaS3TCDXT3, .rgbaS3TCDXT5, .rgbaETC2EAC, .rgbBPTCSigned, .rgbBPTCUnsigned:
        let blocks = max(1, (width + 3) / 4) * max(1, (height + 3) / 4)
        return blocks * 16
    case .depth, .depthStencil:
        throw TextureUtilsError.unableToDetermineByteLength(format)
    }
}

private func textureTypeByteLength(_ type: TextureDataType) throws -> (byteLength: Int, components: Int) {
    switch type {
    case .unsignedByte, .byte:
        return (1, 1)
    case .unsignedShort, .short, .halfFloat:
        return (2, 1)
    case .unsignedShort4444, .unsignedShort5551:
        return (2, 4)
    case .unsignedInt, .int, .float:
        return (4, 1)
    case .unsignedInt5999, .unsignedInt101111:
        return (4, 3)
    case .unsignedInt248:
        throw TextureUtilsError.unknownTextureType(type)
    }
}

/// Utility functions for texture transforms and byte size calculations.
///
/// ```js
/// THREE.TextureUtils.contain( texture, aspect );
/// ```
///
/// ```swift
/// TextureUtils.contain(texture, aspect: aspect)
/// ```
@MainActor
public enum TextureUtils {
    /// Scales the texture as large as possible within its surface without cropping or stretching.
    @discardableResult
    public static func contain(_ texture: Texture, aspect: CGFloat) -> Texture {
        ThreeTextures.contain(texture, aspect: aspect)
    }

    /// Scales the texture to the smallest possible size to fill the surface without empty space.
    @discardableResult
    public static func cover(_ texture: Texture, aspect: CGFloat) -> Texture {
        ThreeTextures.cover(texture, aspect: aspect)
    }

    /// Configures the texture to the default identity transformation.
    @discardableResult
    public static func fill(_ texture: Texture) -> Texture {
        ThreeTextures.fill(texture)
    }

    /// Determines how many bytes are needed to represent the texture.
    public static func getByteLength(
        width: Int,
        height: Int,
        format: TextureFormat,
        type: TextureDataType,
    ) throws -> Int {
        try ThreeTextures.getByteLength(width: width, height: height, format: format, type: type)
    }
}
