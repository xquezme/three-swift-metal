import CoreGraphics
import Foundation
import ThreeCodecs
import ThreeCore
import ThreeMacros
import ThreeMath
import ThreeTextures

/// Compression methods supported by `EXRExporter`.
///
/// Raw values match the OpenEXR `compression` attribute so the selected method
/// is written directly into the file header.
public enum EXRCompression: Int, Sendable, Hashable, CaseIterable {
    /// Scanlines stored without compression.
    case none = 0
    /// Per-scanline run-length encoding.
    case rle = 1
    /// Per-scanline zlib compressed blocks.
    case zips = 2
    /// 16-scanline zlib compressed blocks.
    case zip = 3
    /// 32-scanline wavelet and Huffman compressed blocks.
    case piz = 4
}

/// No compression.
public let NO_COMPRESSION: EXRCompression = .none
/// Run-length encoding.
public let RLE_COMPRESSION: EXRCompression = .rle
/// Per-scanline zlib compression.
public let ZIPS_COMPRESSION: EXRCompression = .zips
/// 16-scanline zlib compression.
public let ZIP_COMPRESSION: EXRCompression = .zip
/// PIZ compression.
public let PIZ_COMPRESSION: EXRCompression = .piz

/// Errors thrown by `EXRExporter`.
public enum EXRExportError: Error, Equatable, Sendable, CustomStringConvertible {
    /// The input is not a `DataTexture`.
    case unsupportedInput
    /// The input texture type must be `FloatType` or `HalfFloatType`.
    case unsupportedTextureType
    /// The input texture format must be `RGBAFormat`.
    case unsupportedTextureFormat
    /// The data texture has no pixel data or too few values for its dimensions.
    case invalidImageData
    /// The pixel array kind does not match the texture type.
    case dataTypeMismatch
    /// The texture has zero width or height, or a depth greater than one.
    case invalidDimensions
    /// The requested output type must be `FloatType` or `HalfFloatType`.
    case unsupportedOutputType
    /// The requested compression method is not implemented.
    case unsupportedCompression(EXRCompression)

    public var description: String {
        switch self {
        case .unsupportedInput:
            "EXRExporter.parse: Unsupported first parameter, expected instance of DataTexture."
        case .unsupportedTextureType:
            "EXRExporter.parse: Unsupported DataTexture texture type."
        case .unsupportedTextureFormat:
            "EXRExporter.parse: Unsupported DataTexture texture format, expected RGBAFormat."
        case .invalidImageData:
            "EXRExporter.parse: Invalid DataTexture image data."
        case .dataTypeMismatch:
            "EXRExporter.parse: DataTexture image data doesn't match type."
        case .invalidDimensions:
            "EXRExporter.parse: Invalid DataTexture dimensions."
        case .unsupportedOutputType:
            "EXRExporter.parse: Unsupported output type, expected FloatType or HalfFloatType."
        case .unsupportedCompression(let compression):
            "EXRExporter.parse: Unsupported compression method \(compression)."
        }
    }
}

/// An exporter for EXR.
///
/// The exporter writes scanline OpenEXR files with A, B, G, and R channels from
/// `DataTexture` inputs holding `FloatType` or `HalfFloatType` RGBA data.
/// Output may be half or full precision. Uncompressed, RLE, ZIPS, ZIP, and PIZ
/// compression are supported.
///
/// ```js
/// const exporter = new EXRExporter();
/// const result = await exporter.parse( dataTexture, { type: FloatType } );
/// ```
///
/// ```swift
/// let exporter = EXRExporter()
/// let result = try await exporter.parse(dataTexture, EXRExporter.Options(type: FloatType))
/// ```
@MainActor
public final class EXRExporter {
    /// Export options of `EXRExporter`.
    ///
    /// ```js
    /// const options = { type: FloatType, compression: ZIP_COMPRESSION, textureIndex: 0 };
    /// ```
    ///
    /// ```swift
    /// var options = EXRExporter.Options(type: FloatType, compression: ZIP_COMPRESSION)
    /// options.textureIndex = 0
    /// ```
    @ThreeMemberwiseInit
    public struct Options: Sendable, Equatable {
        /// Output sample type: `HalfFloatType` (default) or `FloatType`.
        @ThreeInit(default: HalfFloatType)
        public var type: TextureDataType

        /// Compression method. The default is `ZIP_COMPRESSION`.
        @ThreeInit(default: ZIP_COMPRESSION)
        public var compression: EXRCompression

        /// Texture index for multi-texture render targets. Kept for API parity;
        /// data texture exports always use the supplied texture.
        @ThreeInit(default: 0)
        public var textureIndex: Int
    }

    /// Creates a new EXR exporter.
    public init() {}

    /// Parses the given data texture and generates the EXR output.
    ///
    /// ```js
    /// const exporter = new EXRExporter();
    /// const result = await exporter.parse( dataTexture, { type: FloatType } );
    /// ```
    ///
    /// ```swift
    /// let exporter = EXRExporter()
    /// let result = try await exporter.parse(dataTexture, EXRExporter.Options(type: FloatType))
    /// ```
    public func parse(_ texture: Texture, _ options: Options = Options()) async throws -> Data {
        try write(texture, options)
    }

    /// Parses the given data texture and generates the EXR output.
    ///
    /// ```js
    /// const exporter = new EXRExporter();
    /// const result = await exporter.parse( dataTexture, options );
    /// ```
    ///
    /// ```swift
    /// let exporter = EXRExporter()
    /// let result = try await exporter.parse(texture: dataTexture, options: options)
    /// ```
    public func parse(texture: Texture, options: Options = Options()) async throws -> Data {
        try write(texture, options)
    }

    /// Asynchronously parses the given data texture and returns the EXR bytes.
    ///
    /// ```js
    /// const exporter = new EXRExporter();
    /// const result = await exporter.parse( dataTexture, options );
    /// ```
    ///
    /// ```swift
    /// let exporter = EXRExporter()
    /// let result = try await exporter.parseAsync(dataTexture, options)
    /// ```
    public func parseAsync(_ texture: Texture, _ options: Options = Options()) async throws -> Data {
        try write(texture, options)
    }

    /// Asynchronously parses the given data texture and returns the EXR bytes.
    ///
    /// ```js
    /// const exporter = new EXRExporter();
    /// const result = await exporter.parse( dataTexture, options );
    /// ```
    ///
    /// ```swift
    /// let exporter = EXRExporter()
    /// let result = try await exporter.parseAsync(texture: dataTexture, options: options)
    /// ```
    public func parseAsync(texture: Texture, options: Options = Options()) async throws -> Data {
        try write(texture, options)
    }

    private func write(_ texture: Texture, _ options: Options) throws -> Data {
        guard texture is DataTexture else {
            throw EXRExportError.unsupportedInput
        }
        guard texture.type == .float || texture.type == .halfFloat else {
            throw EXRExportError.unsupportedTextureType
        }
        guard texture.format == .rgba else {
            throw EXRExportError.unsupportedTextureFormat
        }
        guard options.type == .float || options.type == .halfFloat else {
            throw EXRExportError.unsupportedOutputType
        }
        guard let image = texture.image else {
            throw EXRExportError.invalidImageData
        }

        let width: Int
        let height: Int
        let depth: Int
        let input: SampleSource
        switch image {
        case .typedArray(let array, let imageWidth, let imageHeight, let imageDepth):
            guard let array else {
                throw EXRExportError.invalidImageData
            }
            switch texture.type {
            case .float:
                guard array.kind == .float32 else {
                    throw EXRExportError.dataTypeMismatch
                }
            default:
                guard array.kind == .uint16 else {
                    throw EXRExportError.dataTypeMismatch
                }
            }
            width = imageWidth
            height = imageHeight
            depth = imageDepth
            input = .typedArray(array)
        case .data(let bytes, let imageWidth, let imageHeight, let imageDepth):
            width = imageWidth
            height = imageHeight
            depth = imageDepth
            input = .bytes(bytes)
        default:
            throw EXRExportError.invalidImageData
        }

        guard width > 0, height > 0 else {
            throw EXRExportError.invalidDimensions
        }
        guard depth <= 1 else {
            throw EXRExportError.invalidDimensions
        }

        let valueCount = width * height * 4
        let inputValues = try readInputValues(
            input,
            inputType: texture.type,
            valueCount: valueCount,
        )

        let outputType = options.type
        let dataType: UInt32 = outputType == .float ? 2 : 1
        let dataSize = outputType == .float ? 4 : 2
        let compression = options.compression
        let blockLines: Int
        switch compression {
        case .none, .rle, .zips:
            blockLines = 1
        case .zip:
            blockLines = 16
        case .piz:
            blockLines = 32
        }

        let rowBytes = width * 4 * dataSize
        let numBlocks = (height + blockLines - 1) / blockLines
        var raw = [UInt8](repeating: 0, count: height * rowBytes)

        for y in 0..<height {
            let destinationRow = height - y - 1
            let line = destinationRow * rowBytes
            let channelStride = width * dataSize
            for x in 0..<width {
                let source = (y * width + x) * 4
                let r = inputValues[source]
                let g = inputValues[source + 1]
                let b = inputValues[source + 2]
                let a = inputValues[source + 3]
                writeSample(&raw, offset: line + x * dataSize, value: a, outputType: outputType)
                writeSample(&raw, offset: line + channelStride + x * dataSize, value: b, outputType: outputType)
                writeSample(&raw, offset: line + 2 * channelStride + x * dataSize, value: g, outputType: outputType)
                writeSample(&raw, offset: line + 3 * channelStride + x * dataSize, value: r, outputType: outputType)
            }
        }

        var chunks: [(y: UInt32, data: [UInt8])] = []
        chunks.reserveCapacity(numBlocks)
        for block in 0..<numBlocks {
            let firstRow = block * blockLines
            let rows = min(blockLines, height - firstRow)
            let start = firstRow * rowBytes
            let end = start + rows * rowBytes
            let source = Array(raw[start..<end])
            let compressed = compressBlock(
                source,
                compression: compression,
                width: width,
                sampleSize: dataSize,
            )
            let payload = compressed.count < source.count ? compressed : source
            chunks.append((UInt32(firstRow), payload))
        }

        var header = LittleEndianBuffer()
        header.append(UInt32(20_000_630))
        header.append(UInt32(2))
        appendHeaderAttribute(&header, name: "compression", type: "compression")
        header.append(UInt32(1))
        header.append(UInt8(compression.rawValue))
        appendHeaderAttribute(&header, name: "screenWindowCenter", type: "v2f")
        header.append(UInt32(8))
        header.append(CGFloat(0))
        header.append(CGFloat(0))
        appendHeaderAttribute(&header, name: "screenWindowWidth", type: "float")
        header.append(UInt32(4))
        header.append(CGFloat(1))
        appendHeaderAttribute(&header, name: "pixelAspectRatio", type: "float")
        header.append(UInt32(4))
        header.append(CGFloat(1))
        appendHeaderAttribute(&header, name: "lineOrder", type: "lineOrder")
        header.append(UInt32(1))
        header.append(UInt8(0))
        appendWindowAttribute(&header, name: "dataWindow", width: width, height: height)
        appendWindowAttribute(&header, name: "displayWindow", width: width, height: height)
        appendHeaderAttribute(&header, name: "channels", type: "chlist")
        header.append(UInt32(4 * 18 + 1))
        for channel in ["A", "B", "G", "R"] {
            header.append(Array(channel.utf8))
            header.append(UInt8(0))
            header.append(dataType)
            header.append(UInt8(0))
            header.append(UInt8(0))
            header.append(UInt8(0))
            header.append(UInt8(0))
            header.append(UInt32(1))
            header.append(UInt32(1))
        }
        header.append(UInt8(0))
        header.append(UInt8(0))

        var output = LittleEndianBuffer(capacity: header.count + numBlocks * 8)
        output.append(header.bytes)

        var offset = header.count + numBlocks * 8
        for chunk in chunks {
            output.append(UInt64(offset))
            offset += 8 + chunk.data.count
        }
        for chunk in chunks {
            output.append(chunk.y)
            output.append(UInt32(chunk.data.count))
            output.append(chunk.data)
        }
        return Data(output.bytes)
    }

    private enum SampleSource {
        case typedArray(TypedArray)
        case bytes(Data)
    }

    private func readInputValues(
        _ source: SampleSource,
        inputType: TextureDataType,
        valueCount: Int,
    ) throws -> [CGFloat] {
        switch source {
        case .typedArray(let array):
            guard array.length >= valueCount else {
                throw EXRExportError.invalidImageData
            }
            var values = [CGFloat](repeating: 0, count: valueCount)
            if inputType == .float {
                for index in 0..<valueCount {
                    values[index] = array[index]
                }
            } else {
                for index in 0..<valueCount {
                    let raw = UInt16(truncatingIfNeeded: Int(array[index].rounded(.towardZero)))
                    values[index] = DataUtils.fromHalfFloat(raw)
                }
            }
            return values

        case .bytes(let data):
            let bytes = [UInt8](data)
            let elementSize = inputType == .float ? 4 : 2
            guard bytes.count >= valueCount * elementSize else {
                throw EXRExportError.invalidImageData
            }
            var values = [CGFloat](repeating: 0, count: valueCount)
            for index in 0..<valueCount {
                let offset = index * elementSize
                if inputType == .float {
                    var bits: UInt32 = 0
                    for byte in 0..<4 {
                        bits |= UInt32(bytes[offset + byte]) << UInt32(byte * 8)
                    }
                    values[index] = CGFloat(floatBits: bits)
                } else {
                    let raw = UInt16(bytes[offset]) | (UInt16(bytes[offset + 1]) << 8)
                    values[index] = DataUtils.fromHalfFloat(raw)
                }
            }
            return values
        }
    }

    private func writeSample(
        _ buffer: inout [UInt8],
        offset: Int,
        value: CGFloat,
        outputType: TextureDataType,
    ) {
        if outputType == .float {
            let bits = value.floatBitPattern
            for byte in 0..<4 {
                buffer[offset + byte] = UInt8(truncatingIfNeeded: bits >> UInt32(byte * 8))
            }
        } else {
            let bits = DataUtils.toHalfFloat(value)
            buffer[offset] = UInt8(truncatingIfNeeded: bits)
            buffer[offset + 1] = UInt8(truncatingIfNeeded: bits >> 8)
        }
    }

    private func compressBlock(
        _ source: [UInt8],
        compression: EXRCompression,
        width: Int,
        sampleSize: Int,
    ) -> [UInt8] {
        switch compression {
        case .none:
            return source
        case .rle:
            return Self.compressRLE(source)
        case .zips, .zip:
            let reordered = Self.reorderAndPredict(source)
            return [UInt8](Deflate.compress(Data(reordered), format: .zlib))
        case .piz:
            return EXRPIZ.compress(
                source,
                width: width,
                channels: 4,
                sampleSize: sampleSize,
            ) ?? source
        }
    }

    private static func reorderAndPredict(_ data: [UInt8]) -> [UInt8] {
        let count = data.count
        guard count > 0 else { return [] }
        var reordered = [UInt8](repeating: 0, count: count)
        let half = (count + 1) / 2
        var first = 0
        var second = half
        var source = 0
        while source < count {
            reordered[first] = data[source]
            first += 1
            source += 1
            if source < count {
                reordered[second] = data[source]
                second += 1
                source += 1
            }
        }
        var previous = reordered[0]
        if count > 1 {
            for index in 1..<count {
                let current = reordered[index]
                reordered[index] = UInt8(truncatingIfNeeded: Int(current) - Int(previous) + 128)
                previous = current
            }
        }
        return reordered
    }

    private static func compressRLE(_ data: [UInt8]) -> [UInt8] {
        let buffer = reorderAndPredict(data)
        let end = buffer.count
        guard end > 0 else { return [] }
        var output: [UInt8] = []
        output.reserveCapacity(end)
        var runs = 0
        var rune = 1
        while runs < end {
            var count = 0
            while rune < end && buffer[runs] == buffer[rune] && count < 127 {
                rune += 1
                count += 1
            }
            if count >= 2 {
                output.append(UInt8(count))
                output.append(buffer[runs])
                runs = rune
            } else {
                count += 1
                while rune < end
                    && (rune + 1 >= end || buffer[rune] != buffer[rune + 1]
                        || rune + 2 >= end || buffer[rune + 1] != buffer[rune + 2])
                    && count < 127
                {
                    count += 1
                    rune += 1
                }
                output.append(UInt8(bitPattern: Int8(-count)))
                while runs < rune {
                    output.append(buffer[runs])
                    runs += 1
                }
            }
            rune += 1
        }
        return output
    }

    private func appendHeaderAttribute(_ buffer: inout LittleEndianBuffer, name: String, type: String) {
        buffer.append(Array(name.utf8))
        buffer.append(UInt8(0))
        buffer.append(Array(type.utf8))
        buffer.append(UInt8(0))
    }

    private func appendWindowAttribute(
        _ buffer: inout LittleEndianBuffer,
        name: String,
        width: Int,
        height: Int,
    ) {
        appendHeaderAttribute(&buffer, name: name, type: "box2i")
        buffer.append(UInt32(16))
        buffer.append(UInt32(0))
        buffer.append(UInt32(0))
        buffer.append(UInt32(width - 1))
        buffer.append(UInt32(height - 1))
    }
}
