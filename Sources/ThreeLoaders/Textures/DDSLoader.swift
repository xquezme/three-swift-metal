import Foundation
import ThreeCore
import ThreeTextures

/// A loader for S3TC compressed DDS textures.
///
/// ```js
/// const loader = new DDSLoader();
/// const map = loader.load( 'textures/compressed/disturb_dxt1_nomip.dds' );
/// ```
///
/// ```swift
/// let loader = DDSLoader()
/// let map = loader.load("textures/compressed/disturb_dxt1_nomip.dds")
/// ```
@MainActor
open class DDSLoader: CompressedTextureLoader {
    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Parses a DDS container into compressed or uncompressed texture data.
    public override func parse(_ buffer: Data, _ loadMipmaps: Bool = true) throws -> TexData {
        let bytes = [UInt8](buffer)
        guard bytes.count >= 128 else {
            throw LoaderError("DDSLoader: Not enough data to contain header.")
        }
        func readUInt32(_ offset: Int) -> UInt32 {
            UInt32(bytes[offset])
                | (UInt32(bytes[offset + 1]) << 8)
                | (UInt32(bytes[offset + 2]) << 16)
                | (UInt32(bytes[offset + 3]) << 24)
        }
        func fourCC(_ value: String) -> UInt32 {
            let codes = Array(value.utf8)
            return UInt32(codes[0])
                | (UInt32(codes[1]) << 8)
                | (UInt32(codes[2]) << 16)
                | (UInt32(codes[3]) << 24)
        }
        var header = [UInt32](repeating: 0, count: 31)
        for index in 0..<31 {
            header[index] = readUInt32(index * 4)
        }
        guard header[0] == 0x2053_4444 else {
            throw LoaderError("DDSLoader: Invalid magic number in DDS header.")
        }
        let offSize = 1
        let offFlags = 2
        let offHeight = 3
        let offWidth = 4
        let offMipmapCount = 7
        let offPfFourCC = 21
        let offRGBBitCount = 22
        let offRBitMask = 23
        let offGBitMask = 24
        let offBBitMask = 25
        let offABitMask = 26
        let offCaps2 = 28
        let ddsdMipmapCount: UInt32 = 0x20000
        let ddsCaps2Cubemap: UInt32 = 0x200
        let faceFlags: [UInt32] = [0x400, 0x800, 0x1000, 0x2000, 0x4000, 0x8000]
        let fourCCDXT1 = fourCC("DXT1")
        let fourCCDXT3 = fourCC("DXT3")
        let fourCCDXT5 = fourCC("DXT5")
        let fourCCETC1 = fourCC("ETC1")
        let fourCCDX10 = fourCC("DX10")
        let fourCCValue = header[offPfFourCC]
        var blockBytes = 0
        var format: TextureFormat = RGBAFormat
        var isRGBAUncompressed = false
        var isRGBUncompressed = false
        var dataOffset = Int(header[offSize]) + 4
        switch fourCCValue {
        case fourCCDXT1:
            blockBytes = 8
            format = RGB_S3TC_DXT1_Format
        case fourCCDXT3:
            blockBytes = 16
            format = RGBA_S3TC_DXT3_Format
        case fourCCDXT5:
            blockBytes = 16
            format = RGBA_S3TC_DXT5_Format
        case fourCCETC1:
            blockBytes = 8
            format = RGB_ETC1_Format
        case fourCCDX10:
            dataOffset += 20
            guard bytes.count >= 128 + 20 else {
                throw LoaderError("DDSLoader: Extended DX10 header is truncated.")
            }
            let dxgiFormat = readUInt32(128)
            switch dxgiFormat {
            case 96:
                blockBytes = 16
                format = RGB_BPTC_SIGNED_Format
            case 95:
                blockBytes = 16
                format = RGB_BPTC_UNSIGNED_Format
            default:
                throw LoaderError("DDSLoader: Unsupported DXGI_FORMAT code \(dxgiFormat).")
            }
        default:
            if header[offRGBBitCount] == 32,
                header[offRBitMask] & 0xff0000 != 0,
                header[offGBitMask] & 0xff00 != 0,
                header[offBBitMask] & 0xff != 0,
                header[offABitMask] & 0xff00_0000 != 0
            {
                isRGBAUncompressed = true
                blockBytes = 64
                format = RGBAFormat
            } else if header[offRGBBitCount] == 24,
                header[offRBitMask] & 0xff0000 != 0,
                header[offGBitMask] & 0xff00 != 0,
                header[offBBitMask] & 0xff != 0
            {
                isRGBUncompressed = true
                blockBytes = 64
                format = RGBAFormat
            } else {
                throw LoaderError("DDSLoader: Unsupported FourCC code.")
            }
        }
        var mipmapCount = 1
        if header[offFlags] & ddsdMipmapCount != 0, loadMipmaps {
            mipmapCount = max(1, Int(header[offMipmapCount]))
        }
        let caps2 = header[offCaps2]
        let isCubemap = caps2 & ddsCaps2Cubemap != 0
        if isCubemap {
            for flag in faceFlags where caps2 & flag == 0 {
                throw LoaderError("DDSLoader: Incomplete cubemap faces.")
            }
        }
        let width = Int(header[offWidth])
        let height = Int(header[offHeight])
        guard width > 0, height > 0 else {
            throw LoaderError("DDSLoader: Invalid DDS dimensions.")
        }
        let faces = isCubemap ? 6 : 1
        var mipmaps: [TextureMipmap] = []
        mipmaps.reserveCapacity(faces * mipmapCount)
        for _ in 0..<faces {
            var levelWidth = width
            var levelHeight = height
            for _ in 0..<mipmapCount {
                let data: TypedArray
                let dataLength: Int
                if isRGBAUncompressed {
                    dataLength = levelWidth * levelHeight * 4
                    guard dataOffset + dataLength <= bytes.count else {
                        throw LoaderError("DDSLoader: Uncompressed pixel data is truncated.")
                    }
                    var rgba = [UInt8](repeating: 0, count: dataLength)
                    var src = dataOffset
                    var dst = 0
                    for _ in 0..<levelHeight {
                        for _ in 0..<levelWidth {
                            let b = bytes[src]
                            let g = bytes[src + 1]
                            let r = bytes[src + 2]
                            let a = bytes[src + 3]
                            rgba[dst] = r
                            rgba[dst + 1] = g
                            rgba[dst + 2] = b
                            rgba[dst + 3] = a
                            src += 4
                            dst += 4
                        }
                    }
                    data = TypedArray.uint8(rgba)
                } else if isRGBUncompressed {
                    dataLength = levelWidth * levelHeight * 3
                    guard dataOffset + dataLength <= bytes.count else {
                        throw LoaderError("DDSLoader: Uncompressed pixel data is truncated.")
                    }
                    var rgba = [UInt8](repeating: 0, count: levelWidth * levelHeight * 4)
                    var src = dataOffset
                    var dst = 0
                    for _ in 0..<levelHeight {
                        for _ in 0..<levelWidth {
                            let b = bytes[src]
                            let g = bytes[src + 1]
                            let r = bytes[src + 2]
                            rgba[dst] = r
                            rgba[dst + 1] = g
                            rgba[dst + 2] = b
                            rgba[dst + 3] = 255
                            src += 3
                            dst += 4
                        }
                    }
                    data = TypedArray.uint8(rgba)
                } else {
                    dataLength = ((levelWidth + 3) / 4) * ((levelHeight + 3) / 4) * blockBytes
                    guard dataOffset + dataLength <= bytes.count else {
                        throw LoaderError("DDSLoader: Compressed pixel data is truncated.")
                    }
                    data = TypedArray.uint8(Array(bytes[dataOffset..<(dataOffset + dataLength)]))
                }
                mipmaps.append(TextureMipmap(data: data, width: levelWidth, height: levelHeight))
                dataOffset += dataLength
                levelWidth = max(levelWidth >> 1, 1)
                levelHeight = max(levelHeight >> 1, 1)
            }
        }
        return TexData(
            width: width,
            height: height,
            isCubemap: isCubemap,
            mipmapCount: mipmapCount,
            mipmaps: mipmaps,
            format: format,
        )
    }
}
