import CoreGraphics
import Foundation
import ThreeCore
import ThreeTextures

/// Loads PVRTC compressed textures from PowerVR container files (`.pvr`).
///
/// Both PVR v3 and PVR v2 containers are supported for RGB and RGBA PVRTC
/// 2-bpp and 4-bpp data, including mip levels and six-face cubemaps. The
/// returned texture data is decoded into the format constants
/// `RGB_PVRTC_2BPPV1_Format`, `RGBA_PVRTC_2BPPV1_Format`,
/// `RGB_PVRTC_4BPPV1_Format`, and `RGBA_PVRTC_4BPPV1_Format`.
///
/// ```js
/// const loader = new PVRLoader();
///
/// const map = loader.load( 'textures/compressed/disturb_4bpp_rgb.pvr' );
/// map.colorSpace = THREE.SRGBColorSpace; // only for color textures
/// ```
///
/// ```swift
/// let loader = PVRLoader()
///
/// let map = loader.load("textures/compressed/disturb_4bpp_rgb.pvr")
/// map.colorSpace = SRGBColorSpace // only for color textures
/// ```
@MainActor
open class PVRLoader: CompressedTextureLoader {
    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Parses PVRTC texture data.
    ///
    /// ```js
    /// const texData = loader.parse( buffer, true );
    /// ```
    ///
    /// ```swift
    /// let texData = try loader.parse(data, true)
    /// ```
    public override func parse(_ buffer: Data, _ loadMipmaps: Bool = true) throws -> TexData {
        let bytes = [UInt8](buffer)
        guard bytes.count >= 52 else {
            throw LoaderError("PVRLoader: Not enough data to contain header.")
        }
        var header: [UInt32] = []
        header.reserveCapacity(13)
        for index in 0..<13 {
            let offset = index * 4
            let value =
                UInt32(bytes[offset])
                | (UInt32(bytes[offset + 1]) << 8)
                | (UInt32(bytes[offset + 2]) << 16)
                | (UInt32(bytes[offset + 3]) << 24)
            header.append(value)
        }

        if header[0] == 0x0352_5650 {
            return try parseV3(bytes: bytes, header: header)
        } else if header[11] == 0x2152_5650 {
            return try parseV2(bytes: bytes, header: header)
        }
        throw LoaderError("PVRLoader: Unknown PVR format.")
    }

    private func parseV3(bytes: [UInt8], header: [UInt32]) throws -> TexData {
        let metaLength = Int(header[12])
        let pixelFormat = header[2]
        let height = Int(header[6])
        let width = Int(header[7])
        let numFaces = Int(header[10])
        let numMipmaps = Int(header[11])

        let bpp: Int
        let format: TextureFormat
        switch pixelFormat {
        case 0:
            bpp = 2
            format = RGB_PVRTC_2BPPV1_Format
        case 1:
            bpp = 2
            format = RGBA_PVRTC_2BPPV1_Format
        case 2:
            bpp = 4
            format = RGB_PVRTC_4BPPV1_Format
        case 3:
            bpp = 4
            format = RGBA_PVRTC_4BPPV1_Format
        default:
            throw LoaderError("PVRLoader: Unsupported PVR format: \(pixelFormat).")
        }
        guard metaLength >= 0, 52 + metaLength <= bytes.count else {
            throw LoaderError("PVRLoader: PVR metadata is truncated.")
        }
        guard width > 0, height > 0, numFaces > 0, numMipmaps > 0 else {
            throw LoaderError("PVRLoader: Invalid PVR dimensions or surface count.")
        }
        return try extract(
            bytes: bytes,
            dataOffset: 52 + metaLength,
            bpp: bpp,
            format: format,
            width: width,
            height: height,
            numSurfaces: numFaces,
            numMipmaps: numMipmaps,
            isCubemap: numFaces == 6,
        )
    }

    private func parseV2(bytes: [UInt8], header: [UInt32]) throws -> TexData {
        let headerLength = Int(header[0])
        let height = Int(header[1])
        let width = Int(header[2])
        let numMipmaps = Int(header[3]) + 1
        let flags = header[4]
        let bitmaskAlpha = header[10]
        let numSurfaces = Int(header[12])

        let typeMask: UInt32 = 0xff
        let pvrtc2: UInt32 = 24
        let pvrtc4: UInt32 = 25
        let formatFlags = flags & typeMask
        let hasAlpha = bitmaskAlpha > 0

        let bpp: Int
        let format: TextureFormat
        if formatFlags == pvrtc4 {
            format = hasAlpha ? RGBA_PVRTC_4BPPV1_Format : RGB_PVRTC_4BPPV1_Format
            bpp = 4
        } else if formatFlags == pvrtc2 {
            format = hasAlpha ? RGBA_PVRTC_2BPPV1_Format : RGB_PVRTC_2BPPV1_Format
            bpp = 2
        } else {
            throw LoaderError("PVRLoader: Unknown PVR format: \(formatFlags).")
        }
        guard headerLength >= 52, headerLength <= bytes.count else {
            throw LoaderError("PVRLoader: PVR header length is invalid.")
        }
        guard width > 0, height > 0, numSurfaces > 0, numMipmaps > 0 else {
            throw LoaderError("PVRLoader: Invalid PVR dimensions or surface count.")
        }
        return try extract(
            bytes: bytes,
            dataOffset: headerLength,
            bpp: bpp,
            format: format,
            width: width,
            height: height,
            numSurfaces: numSurfaces,
            numMipmaps: numMipmaps,
            isCubemap: numSurfaces == 6,
        )
    }

    private func extract(
        bytes: [UInt8],
        dataOffset startOffset: Int,
        bpp: Int,
        format: TextureFormat,
        width: Int,
        height: Int,
        numSurfaces: Int,
        numMipmaps: Int,
        isCubemap: Bool,
    ) throws -> TexData {
        let blockWidth = bpp == 2 ? 8 : 4
        let blockHeight = bpp == 2 ? 4 : 4
        let blockSize = blockWidth * blockHeight * bpp / 8

        var dataOffset = startOffset
        var mipmaps = [TextureMipmap?](repeating: nil, count: numMipmaps * numSurfaces)

        for mipLevel in 0..<numMipmaps {
            let surfaceWidth = max(width >> mipLevel, 1)
            let surfaceHeight = max(height >> mipLevel, 1)
            let widthBlocks = max(CGFloat(surfaceWidth) / CGFloat(blockWidth), 2)
            let heightBlocks = max(CGFloat(surfaceHeight) / CGFloat(blockHeight), 2)
            let dataSize = Int(widthBlocks * heightBlocks * CGFloat(blockSize))
            for surfaceIndex in 0..<numSurfaces {
                guard dataOffset >= 0, dataOffset + dataSize <= bytes.count else {
                    throw LoaderError("PVRLoader: PVR texture data is truncated.")
                }
                let data = TypedArray.uint8(Array(bytes[dataOffset..<(dataOffset + dataSize)]))
                mipmaps[surfaceIndex * numMipmaps + mipLevel] = TextureMipmap(
                    data: data,
                    width: surfaceWidth,
                    height: surfaceHeight,
                )
                dataOffset += dataSize
            }
        }

        let resolved = mipmaps.compactMap { $0 }
        guard resolved.count == numMipmaps * numSurfaces else {
            throw LoaderError("PVRLoader: PVR mipmap data is incomplete.")
        }
        return TexData(
            width: width,
            height: height,
            isCubemap: isCubemap,
            mipmapCount: numMipmaps,
            mipmaps: resolved,
            format: format,
        )
    }
}
