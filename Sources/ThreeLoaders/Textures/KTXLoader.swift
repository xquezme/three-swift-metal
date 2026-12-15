import Foundation
import ThreeCore
import ThreeTextures

/// A loader for KTX 1 compressed textures.
///
/// ```js
/// const loader = new KTXLoader();
/// const map = loader.load( 'textures/compressed/lensflare_ASTC8x8.ktx' );
/// ```
///
/// ```swift
/// let loader = KTXLoader()
/// let map = loader.load("textures/compressed/lensflare_ASTC8x8.ktx")
/// ```
@MainActor
open class KTXLoader: CompressedTextureLoader {
    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Parses a KTX 1 container into compressed texture data.
    public override func parse(_ buffer: Data, _ loadMipmaps: Bool = true) throws -> TexData {
        let bytes = [UInt8](buffer)
        guard bytes.count >= 64 else {
            throw LoaderError("KTXLoader: Not enough data to contain header.")
        }
        let identifier: [UInt8] = [0xAB, 0x4B, 0x54, 0x58, 0x20, 0x31, 0x31, 0xBB, 0x0D, 0x0A, 0x1A, 0x0A]
        for index in 0..<12 where bytes[index] != identifier[index] {
            throw LoaderError("KTXLoader: Texture missing KTX identifier.")
        }
        func read(_ offset: Int, _ littleEndian: Bool) -> UInt32 {
            let b0 = UInt32(bytes[offset])
            let b1 = UInt32(bytes[offset + 1])
            let b2 = UInt32(bytes[offset + 2])
            let b3 = UInt32(bytes[offset + 3])
            if littleEndian {
                return b0 | (b1 << 8) | (b2 << 16) | (b3 << 24)
            }
            return (b0 << 24) | (b1 << 16) | (b2 << 8) | b3
        }
        let littleEndian = read(12, true) == 0x0403_0201
        let endianness = read(12, true)
        let isLittleEndian = endianness == 0x0403_0201
        _ = littleEndian
        let glType = read(16, isLittleEndian)
        _ = read(20, isLittleEndian)
        _ = read(24, isLittleEndian)
        let glInternalFormat = read(28, isLittleEndian)
        _ = read(32, isLittleEndian)
        let pixelWidth = Int(read(36, isLittleEndian))
        let pixelHeight = Int(read(40, isLittleEndian))
        let pixelDepth = read(44, isLittleEndian)
        let numberOfArrayElements = read(48, isLittleEndian)
        let numberOfFaces = Int(read(52, isLittleEndian))
        var numberOfMipmapLevels = Int(read(56, isLittleEndian))
        let bytesOfKeyValueData = Int(read(60, isLittleEndian))
        guard glType == 0 else {
            throw LoaderError("KTXLoader: Only compressed formats are supported.")
        }
        numberOfMipmapLevels = max(1, numberOfMipmapLevels)
        guard pixelHeight > 0, pixelDepth == 0 else {
            throw LoaderError("KTXLoader: Only 2D textures are supported.")
        }
        guard numberOfArrayElements == 0 else {
            throw LoaderError("KTXLoader: Texture arrays are not supported.")
        }
        guard numberOfFaces == 1 else {
            throw LoaderError("KTXLoader: Only single-face KTX textures are supported.")
        }
        guard let format = TextureFormat(rawValue: Int(glInternalFormat)) else {
            throw LoaderError("KTXLoader: Unsupported KTX internal format \(glInternalFormat).")
        }
        guard bytesOfKeyValueData >= 0, 64 + bytesOfKeyValueData <= bytes.count else {
            throw LoaderError("KTXLoader: KTX key-value data is truncated.")
        }
        var dataOffset = 64 + bytesOfKeyValueData
        let mipmapCount = loadMipmaps ? numberOfMipmapLevels : 1
        var width = pixelWidth
        var height = pixelHeight
        var mipmaps: [TextureMipmap] = []
        mipmaps.reserveCapacity(mipmapCount)
        for _ in 0..<mipmapCount {
            guard dataOffset + 4 <= bytes.count else {
                throw LoaderError("KTXLoader: KTX mipmap header is truncated.")
            }
            let imageSize = Int(read(dataOffset, isLittleEndian))
            dataOffset += 4
            guard imageSize >= 0, dataOffset + imageSize <= bytes.count else {
                throw LoaderError("KTXLoader: KTX mipmap data is truncated.")
            }
            let data = TypedArray.uint8(Array(bytes[dataOffset..<(dataOffset + imageSize)]))
            mipmaps.append(TextureMipmap(data: data, width: width, height: height))
            dataOffset += imageSize
            dataOffset += 3 - ((imageSize + 3) % 4)
            width = max(width >> 1, 1)
            height = max(height >> 1, 1)
        }
        return TexData(
            width: pixelWidth,
            height: pixelHeight,
            isCubemap: false,
            mipmapCount: numberOfMipmapLevels,
            mipmaps: mipmaps,
            format: format,
        )
    }
}
