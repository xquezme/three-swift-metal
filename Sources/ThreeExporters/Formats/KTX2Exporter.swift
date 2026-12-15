import Foundation
import ThreeCore
import ThreeMath
import ThreeRenderMetal
import ThreeTextures

/// An exporter for KTX2.
///
/// The exporter writes a single-level KTX2 container for `DataTexture` and
/// `Data3DTexture` inputs with RGBA, RG, or Red format, `UnsignedByteType`,
/// `HalfFloatType`, or `FloatType` data, and sRGB or linear color spaces.
///
/// ```js
/// const exporter = new KTX2Exporter();
/// const result = await exporter.parse( dataTexture );
/// ```
///
/// ```swift
/// let exporter = KTX2Exporter()
/// let result = try exporter.parse(dataTexture)
/// ```
@MainActor
public final class KTX2Exporter {
    /// Creates a new KTX2 exporter.
    public init() {}

    /// Reads a render target through the renderer and generates a KTX2 container.
    ///
    /// ```js
    /// const exporter = new KTX2Exporter();
    /// const result = await exporter.parse( renderer, renderTarget );
    /// ```
    ///
    /// ```swift
    /// let exporter = KTX2Exporter()
    /// let result = try await exporter.parse(renderer: renderer, renderTarget: renderTarget)
    /// ```
    public func parse(
        renderer: MetalRenderer,
        renderTarget: MetalRenderTarget,
    ) async throws -> Data {
        let readback = try await renderer.readRenderTargetPixelsAsync(renderTarget)
        let texture = DataTexture(
            TypedArray.uint8(readback.pixels),
            readback.width,
            readback.height,
            RGBAFormat,
            UnsignedByteType,
            UVMapping,
            ClampToEdgeWrapping,
            ClampToEdgeWrapping,
            NearestFilter,
            NearestFilter,
            1,
            renderTarget.texture.colorSpace,
        )
        return try parse(texture)
    }

    /// Parses the given data texture and generates a KTX2 container.

    /// Parses the given data texture and generates a KTX2 container.
    ///
    /// Use the renderer overload to export the contents of a Metal render target.
    ///
    /// ```js
    /// const exporter = new KTX2Exporter();
    /// const result = await exporter.parse( dataTexture );
    /// ```
    ///
    /// ```swift
    /// let exporter = KTX2Exporter()
    /// let result = try exporter.parse(dataTexture)
    /// ```
    public func parse(_ texture: Texture) throws -> Data {
        guard texture is DataTexture || texture is Data3DTexture else {
            throw ExportError(
                "KTX2Exporter: Supported inputs are DataTexture or Data3DTexture."
            )
        }
        guard let image = texture.image else {
            throw ExportError("KTX2Exporter: Invalid data texture image.")
        }

        let dimensions = image.size
        let width = dimensions.width
        let height = dimensions.height
        let depth = texture is Data3DTexture ? dimensions.depth : 0
        guard width > 0, height > 0 else {
            throw ExportError("KTX2Exporter: Invalid data texture dimensions.")
        }
        if texture is Data3DTexture, depth <= 0 {
            throw ExportError("KTX2Exporter: Invalid 3D data texture depth.")
        }

        let channelCount: Int
        switch texture.format {
        case .rgba: channelCount = 4
        case .rg: channelCount = 2
        case .red: channelCount = 1
        default:
            throw ExportError("KTX2Exporter: Supported formats are RGBAFormat, RGFormat, or RedFormat.")
        }

        guard texture.type == .unsignedByte || texture.type == .halfFloat || texture.type == .float else {
            throw ExportError("KTX2Exporter: Supported types are FloatType, HalfFloatType, or UnsignedByteType.")
        }

        let vkFormat = try vkFormat(format: texture.format, type: texture.type, colorSpace: texture.colorSpace)
        let typeSize: Int
        switch texture.type {
        case .unsignedByte: typeSize = 1
        case .halfFloat: typeSize = 2
        default: typeSize = 4
        }

        let levelData = try textureBytes(image)
        let expectedMinimum = width * height * max(depth, 1) * channelCount * typeSize
        guard levelData.count >= expectedMinimum else {
            throw ExportError("KTX2Exporter: Texture data is smaller than its dimensions require.")
        }

        let primitiveData = Array(levelData.prefix(expectedMinimum))
        let bytesPerTexel = channelCount * typeSize
        let alignment = levelAlignment(bytesPerTexel: bytesPerTexel)

        let identifier: [UInt8] = [171, 75, 84, 88, 32, 50, 48, 187, 13, 10, 26, 10]
        let levelIndexLength = 24
        let dfdOffset = identifier.count + 68 + levelIndexLength

        let dfd = makeDataFormatDescriptor(
            channelCount: channelCount,
            type: texture.type,
            typeSize: typeSize,
            colorSpace: texture.colorSpace,
        )

        let keyValueData = makeKeyValueData(["KTXwriter": "Three.js"])
        let kvdOffset = dfdOffset + dfd.count
        let dataStart = kvdOffset + keyValueData.count
        var levelOffset = dataStart
        if levelOffset % alignment != 0 {
            levelOffset += ((levelOffset + alignment - 1) / alignment) * alignment - levelOffset
        }
        let padding = [UInt8](repeating: 0, count: max(0, levelOffset - dataStart))

        var header = LittleEndianBuffer(capacity: 68)
        header.append(UInt32(vkFormat))
        header.append(UInt32(typeSize))
        header.append(UInt32(width))
        header.append(UInt32(height))
        header.append(UInt32(depth))
        header.append(UInt32(0))
        header.append(UInt32(1))
        header.append(UInt32(1))
        header.append(UInt32(0))
        header.append(UInt32(dfdOffset))
        header.append(UInt32(dfd.count))
        header.append(UInt32(kvdOffset))
        header.append(UInt32(keyValueData.count))
        header.append(UInt64(0))
        header.append(UInt64(0))

        var levelIndex = LittleEndianBuffer(capacity: 24)
        levelIndex.append(UInt64(levelOffset))
        levelIndex.append(UInt64(primitiveData.count))
        levelIndex.append(UInt64(primitiveData.count))

        var output = LittleEndianBuffer(capacity: levelOffset + primitiveData.count)
        output.append(identifier)
        output.append(header.bytes)
        output.append(levelIndex.bytes)
        output.append(dfd)
        output.append(keyValueData)
        output.append(padding)
        output.append(primitiveData)
        return Data(output.bytes)
    }

    /// Asynchronously parses the given data texture and generates a KTX2 container.
    ///
    /// ```js
    /// const exporter = new KTX2Exporter();
    /// const result = await exporter.parse( dataTexture );
    /// ```
    ///
    /// ```swift
    /// let exporter = KTX2Exporter()
    /// let result = try await exporter.parseAsync(dataTexture)
    /// ```
    public func parseAsync(_ texture: Texture) async throws -> Data {
        try parse(texture)
    }

    private func vkFormat(format: TextureFormat, type: TextureDataType, colorSpace: ColorSpace) throws -> Int {
        if colorSpace != .noColorSpace && colorSpace != .srgbLinear && colorSpace != .srgb {
            throw ExportError(
                "KTX2Exporter: Supported color spaces are SRGBColorSpace (UnsignedByteType only), LinearSRGBColorSpace, or NoColorSpace."
            )
        }
        if colorSpace == SRGBColorSpace, type != .unsignedByte {
            throw ExportError(
                "KTX2Exporter: Supported color spaces are SRGBColorSpace (UnsignedByteType only), LinearSRGBColorSpace, or NoColorSpace."
            )
        }
        switch format {
        case .rgba:
            switch type {
            case .float: return 109
            case .halfFloat: return 97
            default: return colorSpace == SRGBColorSpace ? 43 : 37
            }
        case .rg:
            switch type {
            case .float: return 103
            case .halfFloat: return 83
            default: return colorSpace == SRGBColorSpace ? 22 : 16
            }
        case .red:
            switch type {
            case .float: return 100
            case .halfFloat: return 76
            default: return colorSpace == SRGBColorSpace ? 15 : 9
            }
        default:
            throw ExportError("KTX2Exporter: Supported formats are RGBAFormat, RGFormat, or RedFormat.")
        }
    }

    private func levelAlignment(bytesPerTexel: Int) -> Int {
        let large = max(bytesPerTexel, 4)
        let small = min(bytesPerTexel, 4)
        var value = large
        while value % small != 0 {
            value += large
        }
        return value
    }

    private func textureBytes(_ image: ImageSource) throws -> [UInt8] {
        switch image {
        case .data(let data, _, _, _):
            return [UInt8](data)
        case .typedArray(let array, _, _, _):
            guard let array else {
                throw ExportError("KTX2Exporter: Invalid data texture data.")
            }
            var bytes: [UInt8] = []
            bytes.reserveCapacity(array.byteLength)
            for index in 0..<array.length {
                let value = array[index]
                switch array.kind {
                case .uint8, .uint8Clamped:
                    bytes.append(UInt8(clamping: Int(value.rounded())))
                case .int8:
                    bytes.append(UInt8(bitPattern: Int8(truncatingIfNeeded: Int64(value.rounded(.towardZero)))))
                case .uint16:
                    let raw = UInt16(truncatingIfNeeded: Int64(value.rounded(.towardZero)))
                    bytes.append(UInt8(truncatingIfNeeded: raw))
                    bytes.append(UInt8(truncatingIfNeeded: raw >> 8))
                case .int16:
                    let raw = UInt16(bitPattern: Int16(truncatingIfNeeded: Int64(value.rounded(.towardZero))))
                    bytes.append(UInt8(truncatingIfNeeded: raw))
                    bytes.append(UInt8(truncatingIfNeeded: raw >> 8))
                case .uint32:
                    let raw = UInt32(truncatingIfNeeded: Int64(value.rounded(.towardZero)))
                    for shift in 0..<4 {
                        bytes.append(UInt8(truncatingIfNeeded: raw >> UInt32(shift * 8)))
                    }
                case .int32:
                    let raw = UInt32(bitPattern: Int32(truncatingIfNeeded: Int64(value.rounded(.towardZero))))
                    for shift in 0..<4 {
                        bytes.append(UInt8(truncatingIfNeeded: raw >> UInt32(shift * 8)))
                    }
                case .float32:
                    let raw = value.floatBitPattern
                    for shift in 0..<4 {
                        bytes.append(UInt8(truncatingIfNeeded: raw >> UInt32(shift * 8)))
                    }
                case .float64:
                    let raw = Double(value).bitPattern
                    for shift in 0..<8 {
                        bytes.append(UInt8(truncatingIfNeeded: raw >> UInt64(shift * 8)))
                    }
                }
            }
            return bytes
        default:
            throw ExportError("KTX2Exporter: Invalid data texture image data.")
        }
    }

    private func makeDataFormatDescriptor(
        channelCount: Int,
        type: TextureDataType,
        typeSize: Int,
        colorSpace: ColorSpace,
    ) -> [UInt8] {
        let transferFunction = ColorManagement.getTransfer(colorSpace) == SRGBTransfer ? 2 : 1
        let primaries = colorSpace == .noColorSpace ? 0 : 1
        let sampleCount = channelCount
        let descriptorBlockSize = 24 + 16 * sampleCount
        let totalSize = 28 + 16 * sampleCount

        var dfd = LittleEndianBuffer(capacity: totalSize)
        dfd.append(UInt32(totalSize))
        dfd.append(UInt16(0))
        dfd.append(UInt16(0))
        dfd.append(UInt16(2))
        dfd.append(UInt16(descriptorBlockSize))
        dfd.append(UInt8(1))
        dfd.append(UInt8(primaries))
        dfd.append(UInt8(transferFunction))
        dfd.append(UInt8(0))
        dfd.append([UInt8](repeating: 0, count: 4))
        var bytesPlane = [UInt8](repeating: 0, count: 8)
        bytesPlane[0] = UInt8(truncatingIfNeeded: typeSize * channelCount)
        dfd.append(bytesPlane)

        let channelTypes: [UInt8] = [0, 1, 2, 15]
        let lower: UInt32
        let upper: UInt32
        switch type {
        case .float, .halfFloat:
            lower = 0xbf80_0000
            upper = 0x3f80_0000
        default:
            lower = 0
            upper = 255
        }
        for index in 0..<sampleCount {
            var channelType = channelTypes[index]
            if channelType == 15 && transferFunction != 1 {
                channelType |= 16
            }
            if type == .float || type == .halfFloat {
                channelType |= 128
                channelType |= 64
            }
            dfd.append(UInt16(index * typeSize * 8))
            dfd.append(UInt8(typeSize * 8 - 1))
            dfd.append(channelType)
            dfd.append([UInt8](repeating: 0, count: 4))
            dfd.append(lower)
            dfd.append(upper)
        }
        return dfd.bytes
    }

    private func makeKeyValueData(_ values: [String: String]) -> [UInt8] {
        var output: [UInt8] = []
        for key in values.keys.sorted() {
            let keyBytes = Array(key.utf8)
            let valueBytes = Array((values[key] ?? "").utf8)
            let length = keyBytes.count + 1 + valueBytes.count + 1
            var entry = LittleEndianBuffer()
            entry.append(UInt32(length))
            entry.append(keyBytes)
            entry.append(UInt8(0))
            entry.append(valueBytes)
            entry.append(UInt8(0))
            let padding = (4 - (length % 4)) % 4
            if padding > 0 {
                entry.append([UInt8](repeating: 0, count: padding))
            }
            output.append(contentsOf: entry.bytes)
        }
        return output
    }
}
