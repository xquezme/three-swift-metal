import CoreGraphics
import Foundation
import ThreeCodecs
import ThreeCore
import ThreeMacros
import ThreeMath
import ThreeTextures

/// Metadata parsed from an OpenEXR file header.
@ThreeMemberwiseInit
public struct EXRHeader: Sendable, Equatable {
    /// One channel declaration from the channel list attribute.
    @ThreeMemberwiseInit
    public struct Channel: Sendable, Equatable {
        /// The channel name, such as `R`, `G`, `B`, `A`, or `Y`.
        public var name: String
        /// The pixel type code: `0` for unsigned integer, `1` for half, `2` for float.
        public var pixelType: Int
        /// Whether the channel is perceptually linear.
        @ThreeInit(default: false)
        public var pLinear: Bool
        /// Horizontal sampling factor.
        @ThreeInit(default: 1)
        public var xSampling: Int
        /// Vertical sampling factor.
        @ThreeInit(default: 1)
        public var ySampling: Int
    }

    /// An integer rectangular window attribute.
    @ThreeMemberwiseInit
    public struct Box: Sendable, Equatable {
        @ThreeInit(default: 0)
        public var xMin: Int
        @ThreeInit(default: 0)
        public var yMin: Int
        @ThreeInit(default: 0)
        public var xMax: Int
        @ThreeInit(default: 0)
        public var yMax: Int
    }

    /// The compression attribute name, for example `ZIP_COMPRESSION`.
    @ThreeInit(default: "NO_COMPRESSION")
    public var compression: String
    /// The data window defining the image bounds.
    public var dataWindow: Box = Box()
    /// The display window attribute.
    public var displayWindow: Box = Box()
    /// The channel declarations in file order.
    @ThreeInit(default: [])
    public var channels: [Channel]
    /// The line order attribute name.
    @ThreeInit(default: "INCREASING_Y")
    public var lineOrder: String
    /// The pixel aspect ratio attribute.
    @ThreeInit(default: 1)
    public var pixelAspectRatio: CGFloat
    /// The file format version byte.
    @ThreeInit(default: 2)
    public var version: Int
    /// The file format flag byte.
    @ThreeInit(default: 0)
    public var spec: Int
}

private struct EXRScanner {
    let bytes: [UInt8]
    var offset: Int = 0

    mutating func readUInt8() throws -> Int {
        guard offset < bytes.count else { throw LoaderError("EXRLoader: Unexpected end of file.") }
        defer { offset += 1 }
        return Int(bytes[offset])
    }

    mutating func readUInt16() throws -> Int {
        guard offset + 2 <= bytes.count else { throw LoaderError("EXRLoader: Unexpected end of file.") }
        defer { offset += 2 }
        return Int(bytes[offset]) | (Int(bytes[offset + 1]) << 8)
    }

    mutating func readInt32() throws -> Int {
        guard offset + 4 <= bytes.count else { throw LoaderError("EXRLoader: Unexpected end of file.") }
        let value =
            UInt32(bytes[offset])
            | (UInt32(bytes[offset + 1]) << 8)
            | (UInt32(bytes[offset + 2]) << 16)
            | (UInt32(bytes[offset + 3]) << 24)
        offset += 4
        return Int(Int32(bitPattern: value))
    }

    mutating func readUInt32() throws -> Int {
        guard offset + 4 <= bytes.count else { throw LoaderError("EXRLoader: Unexpected end of file.") }
        let value =
            UInt32(bytes[offset])
            | (UInt32(bytes[offset + 1]) << 8)
            | (UInt32(bytes[offset + 2]) << 16)
            | (UInt32(bytes[offset + 3]) << 24)
        offset += 4
        return Int(value)
    }

    mutating func readUInt64() throws -> UInt64 {
        guard offset + 8 <= bytes.count else { throw LoaderError("EXRLoader: Unexpected end of file.") }
        var value: UInt64 = 0
        for index in 0..<8 {
            value |= UInt64(bytes[offset + index]) << UInt64(index * 8)
        }
        offset += 8
        return value
    }

    mutating func readFloat32() throws -> CGFloat {
        let raw = UInt32(try readUInt32())
        return CGFloat(floatBits: raw)
    }

    mutating func readNullTerminatedString() throws -> String {
        var result: [UInt8] = []
        while true {
            let byte = try readUInt8()
            if byte == 0 { break }
            result.append(UInt8(byte))
        }
        return String(decoding: result, as: UTF8.self)
    }

    mutating func skip(_ count: Int) throws {
        guard count >= 0, offset + count <= bytes.count else {
            throw LoaderError("EXRLoader: Unexpected end of file.")
        }
        offset += count
    }
}

/// Loads OpenEXR `.exr` textures into half-float or float `DataTexture` data.
///
/// The decoder parses the OpenEXR header and channel list, reads scanline
/// offsets, and expands uncompressed, RLE, ZIPS, and ZIP scanline blocks.
/// RGB, luminance/chroma (`Y`, `RY`, `BY`), and single-channel `Y` images are
/// supported, with output formats `RGBAFormat`, `RGFormat`, and `RedFormat`.
///
/// ```js
/// const loader = new EXRLoader();
/// const texture = await loader.loadAsync( 'textures/memorial.exr' );
/// texture.mapping = THREE.EquirectangularReflectionMapping;
/// ```
///
/// ```swift
/// let loader = EXRLoader()
/// let texture = try await loader.loadAsync("textures/memorial.exr") as? DataTexture
/// texture?.mapping = EquirectangularReflectionMapping
/// ```
@MainActor
open class EXRLoader: DataTextureLoader {
    /// The requested texture data type: `HalfFloatType` by default, or `FloatType`.
    public var type: TextureDataType = HalfFloatType

    /// The output texture format: `RGBAFormat` by default, `RGFormat`, or `RedFormat`.
    public var outputFormat: TextureFormat = RGBAFormat

    /// For multi-part EXR files, the index of the part to load.
    public var part: Int = 0

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Sets the texture data type used by `parse(_:)`.
    ///
    /// ```js
    /// loader.setDataType( THREE.FloatType );
    /// ```
    ///
    /// ```swift
    /// loader.setDataType(FloatType)
    /// ```
    @discardableResult
    public func setDataType(_ value: TextureDataType) -> Self {
        type = value
        return self
    }

    /// Sets the texture output format used by `parse(_:)`.
    ///
    /// ```js
    /// loader.setOutputFormat( THREE.RGFormat );
    /// ```
    ///
    /// ```swift
    /// loader.setOutputFormat(RGFormat)
    /// ```
    @discardableResult
    public func setOutputFormat(_ value: TextureFormat) -> Self {
        outputFormat = value
        return self
    }

    /// Selects the part index used when parsing a multi-part EXR file.
    ///
    /// ```js
    /// loader.setPart( 1 );
    /// ```
    ///
    /// ```swift
    /// loader.setPart(1)
    /// ```
    @discardableResult
    public func setPart(_ value: Int) -> Self {
        part = value
        return self
    }

    /// Parses OpenEXR bytes and returns texture data.
    ///
    /// ```js
    /// const texData = loader.parse( arrayBuffer );
    /// ```
    ///
    /// ```swift
    /// let texData = try loader.parse(data)
    /// ```
    public override func parse(_ buffer: Data) throws -> TexData {
        let bytes = [UInt8](buffer)
        guard bytes.count >= 8 else {
            throw LoaderError("EXRLoader: Provided file doesn't appear to be in OpenEXR format.")
        }
        let magic =
            UInt32(bytes[0])
            | (UInt32(bytes[1]) << 8)
            | (UInt32(bytes[2]) << 16)
            | (UInt32(bytes[3]) << 24)
        guard magic == 20_000_630 else {
            throw LoaderError("EXRLoader: Provided file doesn't appear to be in OpenEXR format.")
        }

        var scanner = EXRScanner(bytes: bytes)
        scanner.offset = 4
        let version = try scanner.readUInt8()
        let spec = try scanner.readUInt8()
        scanner.offset = 8

        if spec & 0x10 != 0 {
            throw LoaderError("EXRLoader: Multi-part EXR files are not supported.")
        }
        if spec & 0x08 != 0 {
            throw LoaderError("EXRLoader: Deep EXR files are not supported.")
        }
        if spec & 0x02 != 0 {
            throw LoaderError("EXRLoader: Tiled EXR files are not supported.")
        }

        var header = try EXRLoader.parseHeader(&scanner)
        header.version = version
        header.spec = spec
        try EXRLoader.validate(header)

        let width = header.dataWindow.xMax - header.dataWindow.xMin + 1
        let height = header.dataWindow.yMax - header.dataWindow.yMin + 1
        guard width >= 0, height >= 0 else {
            throw LoaderError("EXRLoader: Invalid data window.")
        }

        let compression = try EXRLoader.compressionInfo(header.compression)
        let channelsInfo = try EXRLoader.channelLayout(header: header, outputFormat: outputFormat)

        guard type == HalfFloatType || type == FloatType else {
            throw LoaderError("EXRLoader: Unsupported type: \(type.rawValue)")
        }
        guard channelsInfo.sampleType == 1 || channelsInfo.sampleType == 2 else {
            throw LoaderError("EXRLoader: Unsupported pixel type \(channelsInfo.sampleType).")
        }

        let outputChannels = channelsInfo.outputChannels
        let totalBytes = channelsInfo.totalBytes
        let outLineWidth = width * outputChannels
        let elementCount = width * height * outputChannels
        let blockHeight = compression.blockHeight
        let blockCount = blockHeight > 0 ? (height + blockHeight - 1) / blockHeight : 0

        var scanlineOffsets: [UInt64] = []
        scanlineOffsets.reserveCapacity(blockCount)
        for _ in 0..<blockCount {
            scanlineOffsets.append(try scanner.readUInt64())
        }

        var floatData: [CGFloat] = []
        var halfData: [UInt16] = []
        if type == FloatType {
            floatData = [CGFloat](repeating: channelsInfo.fillAlpha ? 1 : 0, count: elementCount)
        } else {
            halfData = [UInt16](repeating: channelsInfo.fillAlpha ? 0x3C00 : 0, count: elementCount)
        }

        for blockIndex in 0..<blockCount {
            var blockScanner = EXRScanner(bytes: bytes)
            blockScanner.offset = Int(scanlineOffsets[blockIndex])
            let storedLine = try blockScanner.readInt32()
            let line = storedLine - header.dataWindow.yMin
            let dataSize = try blockScanner.readUInt32()
            guard dataSize >= 0, blockScanner.offset + dataSize <= bytes.count else {
                throw LoaderError("EXRLoader: Truncated scanline block.")
            }
            let compressed = Array(bytes[blockScanner.offset..<(blockScanner.offset + dataSize)])
            let lines = blockHeight > 0 ? min(blockHeight, height - line) : 0
            guard line >= 0, lines > 0 else {
                throw LoaderError("EXRLoader: Invalid scanline block.")
            }
            let bytesPerLine = width * totalBytes
            let expectedRawSize = lines * bytesPerLine
            let raw: [UInt8]
            if compression.kind == .none || dataSize >= expectedRawSize {
                raw = compressed
            } else {
                raw = try EXRLoader.decompress(compressed, kind: compression.kind, expectedSize: expectedRawSize)
            }
            guard raw.count >= expectedRawSize else {
                throw LoaderError("EXRLoader: Truncated scanline data.")
            }

            var rawScanner = EXRScanner(bytes: raw)
            for lineY in 0..<lines {
                let trueY = line + lineY
                let lineOffset = lineY * bytesPerLine
                let outLineOffset = (height - 1 - trueY) * outLineWidth
                for channel in header.channels {
                    guard let outChannel = channelsInfo.decodeChannels[channel.name] else {
                        continue
                    }
                    let byteOffset = channelsInfo.channelByteOffsets[channel.name] ?? 0
                    rawScanner.offset = lineOffset + byteOffset * width
                    for x in 0..<width {
                        let sampleOffset = rawScanner.offset
                        let value: CGFloat
                        if channel.pixelType == 1 {
                            let rawHalf = UInt16(raw[sampleOffset]) | (UInt16(raw[sampleOffset + 1]) << 8)
                            rawScanner.offset += 2
                            if type == HalfFloatType {
                                halfData[outLineOffset + x * outputChannels + outChannel] = rawHalf
                                continue
                            }
                            value = DataUtils.fromHalfFloat(rawHalf)
                        } else if channel.pixelType == 2 {
                            let bits =
                                UInt32(raw[sampleOffset])
                                | (UInt32(raw[sampleOffset + 1]) << 8)
                                | (UInt32(raw[sampleOffset + 2]) << 16)
                                | (UInt32(raw[sampleOffset + 3]) << 24)
                            rawScanner.offset += 4
                            value = CGFloat(floatBits: bits)
                        } else {
                            throw LoaderError("EXRLoader: Unsupported pixel type \(channel.pixelType).")
                        }
                        if type == HalfFloatType {
                            halfData[outLineOffset + x * outputChannels + outChannel] = DataUtils.toHalfFloat(value)
                        } else {
                            floatData[outLineOffset + x * outputChannels + outChannel] = value
                        }
                    }
                }
            }
        }

        if channelsInfo.shouldExpand {
            if type == HalfFloatType {
                let one = UInt16(0x3C00)
                if outputFormat == RGBAFormat {
                    for index in stride(from: 0, to: halfData.count, by: 4) {
                        halfData[index + 1] = halfData[index]
                        halfData[index + 2] = halfData[index]
                        halfData[index + 3] = one
                    }
                } else if outputFormat == RGFormat {
                    for index in stride(from: 0, to: halfData.count, by: 2) {
                        halfData[index + 1] = halfData[index]
                    }
                }
            } else if outputFormat == RGBAFormat {
                for index in stride(from: 0, to: floatData.count, by: 4) {
                    floatData[index + 1] = floatData[index]
                    floatData[index + 2] = floatData[index]
                    floatData[index + 3] = 1
                }
            } else if outputFormat == RGFormat {
                for index in stride(from: 0, to: floatData.count, by: 2) {
                    floatData[index + 1] = floatData[index]
                }
            }
        }

        if channelsInfo.yCbCr {
            let pixelCount = width * height
            if type == HalfFloatType {
                for index in 0..<pixelCount {
                    let base = index * 4
                    let luma = DataUtils.fromHalfFloat(halfData[base])
                    let ry = DataUtils.fromHalfFloat(halfData[base + 1])
                    let by = DataUtils.fromHalfFloat(halfData[base + 2])
                    let red = (1 + ry) * luma
                    let blue = (1 + by) * luma
                    let green = (luma - red * 0.2126 - blue * 0.0722) / 0.7152
                    halfData[base] = DataUtils.toHalfFloat(max(0, red))
                    halfData[base + 1] = DataUtils.toHalfFloat(max(0, green))
                    halfData[base + 2] = DataUtils.toHalfFloat(max(0, blue))
                    halfData[base + 3] = 0x3C00
                }
            } else {
                for index in 0..<pixelCount {
                    let base = index * 4
                    let luma = floatData[base]
                    let ry = floatData[base + 1]
                    let by = floatData[base + 2]
                    let red = (1 + ry) * luma
                    let blue = (1 + by) * luma
                    let green = (luma - red * 0.2126 - blue * 0.0722) / 0.7152
                    floatData[base] = max(0, red)
                    floatData[base + 1] = max(0, green)
                    floatData[base + 2] = max(0, blue)
                    floatData[base + 3] = 1
                }
            }
        }

        let data: TypedArray
        if type == HalfFloatType {
            data = TypedArray.uint16(halfData)
        } else {
            data = TypedArray(floatData, kind: .float32)
        }

        return TexData(
            width: width,
            height: height,
            data: data,
            format: channelsInfo.format,
            type: type,
            flipY: false,
            generateMipmaps: false,
            colorSpace: LinearSRGBColorSpace,
            magFilter: LinearFilter,
            minFilter: LinearFilter,
            header: header.compression,
            exrHeader: header,
        )
    }

    private struct CompressionInfo {
        enum Kind {
            case none
            case rle
            case zip
        }

        let kind: Kind
        let blockHeight: Int
    }

    private struct ChannelLayout {
        let outputChannels: Int
        let format: TextureFormat
        let decodeChannels: [String: Int]
        let channelByteOffsets: [String: Int]
        let totalBytes: Int
        let sampleType: Int
        let fillAlpha: Bool
        let shouldExpand: Bool
        let yCbCr: Bool
    }

    private static func compressionInfo(_ name: String) throws -> CompressionInfo {
        switch name {
        case "NO_COMPRESSION":
            return CompressionInfo(kind: .none, blockHeight: 1)
        case "RLE_COMPRESSION":
            return CompressionInfo(kind: .rle, blockHeight: 1)
        case "ZIPS_COMPRESSION":
            return CompressionInfo(kind: .zip, blockHeight: 1)
        case "ZIP_COMPRESSION":
            return CompressionInfo(kind: .zip, blockHeight: 16)
        default:
            throw LoaderError("EXRLoader: \(name) is unsupported.")
        }
    }

    private static func parseHeader(_ scanner: inout EXRScanner) throws -> EXRHeader {
        var header = EXRHeader()
        var hasDataWindow = false
        while true {
            let name = try scanner.readNullTerminatedString()
            if name.isEmpty { break }
            let type = try scanner.readNullTerminatedString()
            let size = try scanner.readUInt32()
            guard size >= 0, scanner.offset + size <= scanner.bytes.count else {
                throw LoaderError("EXRLoader: Truncated header attribute.")
            }
            let start = scanner.offset
            switch (name, type) {
            case ("channels", "chlist"):
                header.channels = try parseChlist(&scanner, start: start, size: size)
                scanner.offset = start + size
            case ("compression", "compression"):
                let code = try scanner.readUInt8()
                header.compression = compressionName(code)
                scanner.offset = start + size
            case ("dataWindow", "box2i"), ("displayWindow", "box2i"):
                let box = EXRHeader.Box(
                    xMin: try scanner.readInt32(),
                    yMin: try scanner.readInt32(),
                    xMax: try scanner.readInt32(),
                    yMax: try scanner.readInt32(),
                )
                if name == "dataWindow" {
                    header.dataWindow = box
                    hasDataWindow = true
                } else {
                    header.displayWindow = box
                }
                scanner.offset = start + size
            case ("lineOrder", "lineOrder"):
                let code = try scanner.readUInt8()
                header.lineOrder = ["INCREASING_Y", "DECREASING_Y", "RANDOM_Y"][min(code, 2)]
                scanner.offset = start + size
            case ("pixelAspectRatio", "float"):
                header.pixelAspectRatio = try scanner.readFloat32()
                scanner.offset = start + size
            default:
                scanner.offset = start + size
            }
        }
        guard hasDataWindow else {
            throw LoaderError("EXRLoader: Missing dataWindow attribute.")
        }
        guard !header.channels.isEmpty else {
            throw LoaderError("EXRLoader: Missing channels attribute.")
        }
        return header
    }

    private static func compressionName(_ code: Int) -> String {
        let names = [
            "NO_COMPRESSION",
            "RLE_COMPRESSION",
            "ZIPS_COMPRESSION",
            "ZIP_COMPRESSION",
            "PIZ_COMPRESSION",
            "PXR24_COMPRESSION",
            "B44_COMPRESSION",
            "B44A_COMPRESSION",
            "DWAA_COMPRESSION",
            "DWAB_COMPRESSION",
        ]
        return names.indices.contains(code) ? names[code] : "UNKNOWN_COMPRESSION"
    }

    private static func parseChlist(
        _ scanner: inout EXRScanner,
        start: Int,
        size: Int,
    ) throws -> [EXRHeader.Channel] {
        var channels: [EXRHeader.Channel] = []
        let end = start + size
        while scanner.offset < end {
            let name = try scanner.readNullTerminatedString()
            if name.isEmpty { break }
            guard scanner.offset + 16 <= end else {
                throw LoaderError("EXRLoader: Truncated channel list.")
            }
            let pixelType = try scanner.readInt32()
            let pLinear = try scanner.readUInt8()
            try scanner.skip(3)
            let xSampling = try scanner.readInt32()
            let ySampling = try scanner.readInt32()
            channels.append(
                EXRHeader.Channel(
                    name: name,
                    pixelType: pixelType,
                    pLinear: pLinear != 0,
                    xSampling: xSampling,
                    ySampling: ySampling,
                )
            )
        }
        return channels
    }

    private static func validate(_ header: EXRHeader) throws {
        guard header.dataWindow.xMax >= header.dataWindow.xMin,
            header.dataWindow.yMax >= header.dataWindow.yMin
        else {
            throw LoaderError("EXRLoader: Invalid data window.")
        }
        guard header.channels.allSatisfy({ $0.xSampling == 1 && $0.ySampling == 1 }) else {
            throw LoaderError("EXRLoader: Subsampled EXR channels are not supported.")
        }
    }

    private static func channelLayout(
        header: EXRHeader,
        outputFormat: TextureFormat,
    ) throws -> ChannelLayout {
        var names = Set<String>()
        var sampleType = 0
        for channel in header.channels {
            switch channel.name {
            case "BY", "RY", "Y", "R", "G", "B", "A":
                names.insert(channel.name)
                sampleType = channel.pixelType
            default:
                break
            }
        }

        let yCbCr = names.contains("Y") && names.contains("RY") && names.contains("BY")
        let rgb = names.contains("R") && names.contains("G") && names.contains("B")
        let lumaOnly = names.contains("Y") && !yCbCr
        guard yCbCr || rgb || lumaOnly else {
            throw LoaderError("EXRLoader: File contains unsupported data channels.")
        }

        var outputChannels: Int
        var format: TextureFormat
        var decodeChannels: [String: Int]
        var fillAlpha = false
        var shouldExpand = false

        if yCbCr {
            outputChannels = 4
            format = RGBAFormat
            decodeChannels = ["Y": 0, "RY": 1, "BY": 2]
            fillAlpha = true
        } else if rgb {
            switch outputFormat {
            case RGBAFormat:
                outputChannels = 4
                format = RGBAFormat
                fillAlpha = !names.contains("A")
                decodeChannels = ["R": 0, "G": 1, "B": 2, "A": 3]
            case RGFormat:
                outputChannels = 2
                format = RGFormat
                decodeChannels = ["R": 0, "G": 1]
            case RedFormat:
                outputChannels = 1
                format = RedFormat
                decodeChannels = ["R": 0]
            default:
                throw LoaderError("EXRLoader: Invalid output format for specified file.")
            }
        } else {
            switch outputFormat {
            case RGBAFormat:
                outputChannels = 4
                format = RGBAFormat
                shouldExpand = true
                fillAlpha = true
                decodeChannels = ["Y": 0]
            case RGFormat:
                outputChannels = 2
                format = RGFormat
                shouldExpand = true
                fillAlpha = true
                decodeChannels = ["Y": 0]
            case RedFormat:
                outputChannels = 1
                format = RedFormat
                fillAlpha = true
                decodeChannels = ["Y": 0]
            default:
                throw LoaderError("EXRLoader: Invalid output format for specified file.")
            }
        }

        if yCbCr {
            shouldExpand = false
        }

        var channelByteOffsets: [String: Int] = [:]
        var byteOffset = 0
        for channel in header.channels {
            if decodeChannels[channel.name] != nil {
                channelByteOffsets[channel.name] = byteOffset
            }
            byteOffset += channel.pixelType == 0 ? 4 : channel.pixelType * 2
        }
        guard byteOffset > 0 else {
            throw LoaderError("EXRLoader: File contains unsupported data channels.")
        }

        return ChannelLayout(
            outputChannels: outputChannels,
            format: format,
            decodeChannels: decodeChannels,
            channelByteOffsets: channelByteOffsets,
            totalBytes: byteOffset,
            sampleType: sampleType,
            fillAlpha: fillAlpha,
            shouldExpand: shouldExpand,
            yCbCr: yCbCr,
        )
    }

    private static func decompress(
        _ compressed: [UInt8],
        kind: CompressionInfo.Kind,
        expectedSize: Int,
    ) throws -> [UInt8] {
        switch kind {
        case .none:
            return compressed
        case .rle:
            let raw = try decodeRunLength(compressed)
            guard raw.count >= expectedSize else {
                throw LoaderError("EXRLoader: Truncated RLE scanline data.")
            }
            return try predictAndInterleave(Array(raw[0..<expectedSize]), expectedSize: expectedSize)
        case .zip:
            let data: Data
            do {
                data = try Inflate.decompress(Data(compressed), format: .zlib)
            } catch {
                throw LoaderError("EXRLoader: Unable to decompress ZIP scanline: \(error)")
            }
            let raw = [UInt8](data)
            guard raw.count >= expectedSize else {
                throw LoaderError("EXRLoader: Truncated ZIP scanline data.")
            }
            return try predictAndInterleave(Array(raw[0..<expectedSize]), expectedSize: expectedSize)
        }
    }

    private static func decodeRunLength(_ source: [UInt8]) throws -> [UInt8] {
        var output: [UInt8] = []
        var position = 0
        while position < source.count {
            let raw = Int8(bitPattern: source[position])
            position += 1
            if raw < 0 {
                let count = -Int(raw)
                guard position + count <= source.count else {
                    throw LoaderError("EXRLoader: Truncated RLE data.")
                }
                output.append(contentsOf: source[position..<(position + count)])
                position += count
            } else {
                let count = Int(raw) + 1
                guard position < source.count else {
                    throw LoaderError("EXRLoader: Truncated RLE data.")
                }
                let value = source[position]
                position += 1
                output.append(contentsOf: repeatElement(value, count: count))
            }
        }
        return output
    }

    private static func predictAndInterleave(_ raw: [UInt8], expectedSize: Int) throws -> [UInt8] {
        var source = raw
        if source.count > 1 {
            for index in 1..<source.count {
                source[index] = source[index] &+ source[index - 1] &- 128
            }
        }
        var output = [UInt8](repeating: 0, count: expectedSize)
        var first = 0
        var second = (source.count + 1) / 2
        var destination = 0
        while destination < expectedSize {
            output[destination] = source[first]
            destination += 1
            first += 1
            if destination >= expectedSize { break }
            output[destination] = source[second]
            destination += 1
            second += 1
        }
        return output
    }
}
