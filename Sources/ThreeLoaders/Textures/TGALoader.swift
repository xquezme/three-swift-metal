import Foundation
import ThreeCore
import ThreeMath
import ThreeTextures

private struct TGAHeader {
    let idLength: Int
    let colormapType: Int
    let imageType: Int
    let colormapIndex: Int
    let colormapLength: Int
    let colormapSize: Int
    let width: Int
    let height: Int
    let pixelSize: Int
    let flags: Int
}

private enum TGAImageType {
    static let noData = 0
    static let indexed = 1
    static let rgb = 2
    static let grey = 3
    static let rleIndexed = 9
    static let rleRGB = 10
    static let rleGrey = 11
}

/// Loads TGA textures into RGBA8 `DataTexture` data.
///
/// Supports uncompressed and run-length encoded true-color, grayscale, and
/// colormapped images for 8-, 16-, 24-, and 32-bit pixels, including all four
/// origin orientations. The resulting pixels are always RGBA8 in the texture's
/// top-left orientation, with `flipY = true` and mipmap generation enabled to
/// match Three.js.
///
/// ```js
/// const loader = new TGALoader();
/// const texture = await loader.loadAsync( 'textures/crate_color8.tga' );
/// texture.colorSpace = THREE.SRGBColorSpace; // only for color textures
/// ```
///
/// ```swift
/// let loader = TGALoader()
/// let texture = try await loader.loadAsync("textures/crate_color8.tga") as? DataTexture
/// texture?.colorSpace = SRGBColorSpace // only for color textures
/// ```
@MainActor
open class TGALoader: DataTextureLoader {
    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Parses TGA bytes and returns texture data.
    ///
    /// ```js
    /// const texData = loader.parse( arrayBuffer );
    /// ```
    ///
    /// ```swift
    /// let texData = try loader.parse(data)
    /// ```
    public override func parse(_ buffer: Data) throws -> TexData {
        let content = [UInt8](buffer)
        guard content.count >= 19 else {
            throw LoaderError("TGALoader: Not enough data to contain header.")
        }

        let header = readHeader(content)
        try checkHeader(header)

        var offset = 18
        guard header.idLength + offset <= content.count else {
            throw LoaderError("TGALoader: No data.")
        }
        offset += header.idLength

        var useRLE = false
        var usePalette = false
        var useGrey = false
        switch header.imageType {
        case TGAImageType.rleIndexed:
            useRLE = true
            usePalette = true
        case TGAImageType.indexed:
            usePalette = true
        case TGAImageType.rleRGB:
            useRLE = true
        case TGAImageType.rgb:
            break
        case TGAImageType.rleGrey:
            useRLE = true
            useGrey = true
        case TGAImageType.grey:
            useGrey = true
        default:
            break
        }

        var palette: [UInt8] = []
        if usePalette {
            let paletteLength = header.colormapLength * (header.colormapSize >> 3)
            guard offset + paletteLength <= content.count else {
                throw LoaderError("TGALoader: Unexpected end of colormap data.")
            }
            palette = Array(content[offset..<(offset + paletteLength)])
            offset += paletteLength
        }

        let pixelBytes = header.pixelSize >> 3
        let pixelTotal = header.width * header.height * pixelBytes
        let pixelData: [UInt8]

        if useRLE {
            var decoded = [UInt8](repeating: 0, count: pixelTotal)
            var shift = 0
            var pixel = [UInt8](repeating: 0, count: pixelBytes)
            while shift < pixelTotal {
                guard offset < content.count else {
                    throw LoaderError("TGALoader: Unexpected end of RLE data.")
                }
                let control = Int(content[offset])
                offset += 1
                let count = (control & 0x7f) + 1

                if control & 0x80 != 0 {
                    guard offset + pixelBytes <= content.count else {
                        throw LoaderError("TGALoader: Unexpected end of RLE data.")
                    }
                    for index in 0..<pixelBytes {
                        pixel[index] = content[offset + index]
                    }
                    offset += pixelBytes
                    for repeatIndex in 0..<count {
                        let destination = shift + repeatIndex * pixelBytes
                        guard destination + pixelBytes <= pixelTotal else {
                            throw LoaderError("TGALoader: Too much RLE pixel data.")
                        }
                        for index in 0..<pixelBytes {
                            decoded[destination + index] = pixel[index]
                        }
                    }
                    shift += pixelBytes * count
                } else {
                    let rawCount = count * pixelBytes
                    guard offset + rawCount <= content.count else {
                        throw LoaderError("TGALoader: Unexpected end of RLE data.")
                    }
                    guard shift + rawCount <= pixelTotal else {
                        throw LoaderError("TGALoader: Too much RLE pixel data.")
                    }
                    for index in 0..<rawCount {
                        decoded[shift + index] = content[offset + index]
                    }
                    offset += rawCount
                    shift += rawCount
                }
            }
            pixelData = decoded
        } else {
            let rawLength = usePalette ? header.width * header.height : pixelTotal
            guard offset + rawLength <= content.count else {
                throw LoaderError("TGALoader: Unexpected end of pixel data.")
            }
            pixelData = Array(content[offset..<(offset + rawLength)])
            offset += rawLength
        }

        let imageData = try buildRGBA(
            pixelData,
            palette: palette,
            header: header,
            useGrey: useGrey,
            usePalette: usePalette,
        )

        return TexData(
            width: header.width,
            height: header.height,
            data: TypedArray.uint8(imageData),
            flipY: true,
            generateMipmaps: true,
            minFilter: LinearMipmapLinearFilter,
        )
    }

    private func readHeader(_ content: [UInt8]) -> TGAHeader {
        var offset = 0
        let idLength = Int(content[offset])
        offset += 1
        let colormapType = Int(content[offset])
        offset += 1
        let imageType = Int(content[offset])
        offset += 1
        let colormapIndex = Int(content[offset]) | (Int(content[offset + 1]) << 8)
        offset += 2
        let colormapLength = Int(content[offset]) | (Int(content[offset + 1]) << 8)
        offset += 2
        let colormapSize = Int(content[offset])
        offset += 1
        offset += 4
        let width = Int(content[offset]) | (Int(content[offset + 1]) << 8)
        offset += 2
        let height = Int(content[offset]) | (Int(content[offset + 1]) << 8)
        offset += 2
        let pixelSize = Int(content[offset])
        offset += 1
        let flags = Int(content[offset])

        return TGAHeader(
            idLength: idLength,
            colormapType: colormapType,
            imageType: imageType,
            colormapIndex: colormapIndex,
            colormapLength: colormapLength,
            colormapSize: colormapSize,
            width: width,
            height: height,
            pixelSize: pixelSize,
            flags: flags,
        )
    }

    private func checkHeader(_ header: TGAHeader) throws {
        switch header.imageType {
        case TGAImageType.indexed, TGAImageType.rleIndexed:
            if header.colormapLength > 256 || header.colormapSize != 24 || header.colormapType != 1 {
                throw LoaderError("TGALoader: Invalid type colormap data for indexed type.")
            }
        case TGAImageType.rgb, TGAImageType.grey, TGAImageType.rleRGB, TGAImageType.rleGrey:
            if header.colormapType != 0 {
                throw LoaderError("TGALoader: Invalid type colormap data for colormap type.")
            }
        case TGAImageType.noData:
            throw LoaderError("TGALoader: No data.")
        default:
            throw LoaderError("TGALoader: Invalid type \(header.imageType)")
        }

        if header.width <= 0 || header.height <= 0 {
            throw LoaderError("TGALoader: Invalid image size.")
        }
        if ![8, 16, 24, 32].contains(header.pixelSize) {
            throw LoaderError("TGALoader: Invalid pixel size \(header.pixelSize)")
        }
    }

    private func buildRGBA(
        _ image: [UInt8],
        palette: [UInt8],
        header: TGAHeader,
        useGrey: Bool,
        usePalette: Bool,
    ) throws -> [UInt8] {
        let width = header.width
        let height = header.height
        var imageData = [UInt8](repeating: 0, count: width * height * 4)

        let orientation = (header.flags & 0x30) >> 4
        let xStart: Int
        let xStep: Int
        let xEnd: Int
        let yStart: Int
        let yStep: Int
        let yEnd: Int

        switch orientation {
        case 0:
            xStart = 0
            xStep = 1
            xEnd = width
            yStart = height - 1
            yStep = -1
            yEnd = -1
        case 1:
            xStart = width - 1
            xStep = -1
            xEnd = -1
            yStart = height - 1
            yStep = -1
            yEnd = -1
        case 3:
            xStart = width - 1
            xStep = -1
            xEnd = -1
            yStart = 0
            yStep = 1
            yEnd = height
        default:
            xStart = 0
            xStep = 1
            xEnd = width
            yStart = 0
            yStep = 1
            yEnd = height
        }

        if useGrey {
            switch header.pixelSize {
            case 8:
                var index = 0
                var y = yStart
                while y != yEnd {
                    var x = xStart
                    while x != xEnd {
                        let value = image[index]
                        let base = (x + width * y) * 4
                        imageData[base] = value
                        imageData[base + 1] = value
                        imageData[base + 2] = value
                        imageData[base + 3] = 255
                        index += 1
                        x += xStep
                    }
                    y += yStep
                }
            case 16:
                var index = 0
                var y = yStart
                while y != yEnd {
                    var x = xStart
                    while x != xEnd {
                        let base = (x + width * y) * 4
                        let value = image[index]
                        imageData[base] = value
                        imageData[base + 1] = value
                        imageData[base + 2] = value
                        imageData[base + 3] = image[index + 1]
                        index += 2
                        x += xStep
                    }
                    y += yStep
                }
            default:
                throw LoaderError("TGALoader: Format not supported.")
            }
            return imageData
        }

        switch header.pixelSize {
        case 8:
            guard usePalette else {
                throw LoaderError("TGALoader: Format not supported.")
            }
            var index = 0
            var y = yStart
            while y != yEnd {
                var x = xStart
                while x != xEnd {
                    let paletteIndex = Int(image[index]) - header.colormapIndex
                    let base = (x + width * y) * 4
                    imageData[base + 3] = 255
                    if paletteIndex >= 0, paletteIndex * 3 + 2 < palette.count {
                        imageData[base + 2] = palette[paletteIndex * 3]
                        imageData[base + 1] = palette[paletteIndex * 3 + 1]
                        imageData[base] = palette[paletteIndex * 3 + 2]
                    }
                    index += 1
                    x += xStep
                }
                y += yStep
            }
        case 16:
            var index = 0
            var y = yStart
            while y != yEnd {
                var x = xStart
                while x != xEnd {
                    let color = Int(image[index]) | (Int(image[index + 1]) << 8)
                    let base = (x + width * y) * 4
                    imageData[base] = UInt8((color & 0x7C00) >> 7)
                    imageData[base + 1] = UInt8((color & 0x03E0) >> 2)
                    imageData[base + 2] = UInt8((color & 0x001F) << 3)
                    imageData[base + 3] = (color & 0x8000) != 0 ? 0 : 255
                    index += 2
                    x += xStep
                }
                y += yStep
            }
        case 24:
            var index = 0
            var y = yStart
            while y != yEnd {
                var x = xStart
                while x != xEnd {
                    let base = (x + width * y) * 4
                    imageData[base + 3] = 255
                    imageData[base + 2] = image[index]
                    imageData[base + 1] = image[index + 1]
                    imageData[base] = image[index + 2]
                    index += 3
                    x += xStep
                }
                y += yStep
            }
        case 32:
            var index = 0
            var y = yStart
            while y != yEnd {
                var x = xStart
                while x != xEnd {
                    let base = (x + width * y) * 4
                    imageData[base + 2] = image[index]
                    imageData[base + 1] = image[index + 1]
                    imageData[base] = image[index + 2]
                    imageData[base + 3] = image[index + 3]
                    index += 4
                    x += xStep
                }
                y += yStep
            }
        default:
            throw LoaderError("TGALoader: Format not supported.")
        }

        return imageData
    }
}
