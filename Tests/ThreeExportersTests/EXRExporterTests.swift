import CoreGraphics
import Foundation
import ImageIO
import Testing
import ThreeCodecs
import ThreeCore
import ThreeExporters
import ThreeMath
import ThreeTextures

@MainActor
@Suite("EXRExporter")
struct EXRExporterTests {
    private func floatTexture(
        _ values: [CGFloat],
        width: Int,
        height: Int,
        type: TextureDataType = FloatType,
    ) -> DataTexture {
        if type == .float {
            return DataTexture(
                TypedArray(values, kind: .float32),
                width,
                height,
                RGBAFormat,
                FloatType,
            )
        }
        let halves = values.map { DataUtils.toHalfFloat($0) }
        return DataTexture(
            TypedArray.uint16(halves),
            width,
            height,
            RGBAFormat,
            HalfFloatType,
        )
    }

    private func readUInt16(_ bytes: [UInt8], _ offset: Int) -> UInt16 {
        UInt16(bytes[offset]) | (UInt16(bytes[offset + 1]) << 8)
    }

    private func readUInt32(_ bytes: [UInt8], _ offset: Int) -> UInt32 {
        UInt32(bytes[offset])
            | UInt32(bytes[offset + 1]) << 8
            | UInt32(bytes[offset + 2]) << 16
            | UInt32(bytes[offset + 3]) << 24
    }

    private func readUInt64(_ bytes: [UInt8], _ offset: Int) -> UInt64 {
        var value: UInt64 = 0
        for index in 0..<8 {
            value |= UInt64(bytes[offset + index]) << UInt64(index * 8)
        }
        return value
    }

    private func appendUInt16(_ bytes: inout [UInt8], _ value: UInt16) {
        bytes.append(UInt8(truncatingIfNeeded: value))
        bytes.append(UInt8(truncatingIfNeeded: value >> 8))
    }

    private func readHalf(_ bytes: [UInt8], _ offset: Int) -> CGFloat {
        DataUtils.fromHalfFloat(readUInt16(bytes, offset))
    }

    private func readFloat(_ bytes: [UInt8], _ offset: Int) -> CGFloat {
        CGFloat(floatBits: readUInt32(bytes, offset))
    }

    private func undoReorderAndPredict(_ input: [UInt8]) -> [UInt8] {
        var reordered = input
        if reordered.count > 1 {
            var previous = reordered[0]
            for index in 1..<reordered.count {
                let predicted = Int(reordered[index])
                let current = UInt8(truncatingIfNeeded: predicted - 128 + Int(previous))
                reordered[index] = current
                previous = current
            }
        }
        let half = (reordered.count + 1) / 2
        var output = [UInt8](repeating: 0, count: reordered.count)
        for index in 0..<reordered.count {
            output[index] = index % 2 == 0 ? reordered[index / 2] : reordered[half + index / 2]
        }
        return output
    }

    private func decodeRLE(_ input: [UInt8]) throws -> [UInt8] {
        var output: [UInt8] = []
        var index = 0
        while index < input.count {
            let count = Int(Int8(bitPattern: input[index]))
            index += 1
            if count >= 0 {
                guard index < input.count else {
                    throw EXRExportError.invalidImageData
                }
                let value = input[index]
                index += 1
                output.append(contentsOf: [UInt8](repeating: value, count: count + 1))
            } else {
                let literals = -count
                guard index + literals <= input.count else {
                    throw EXRExportError.invalidImageData
                }
                output.append(contentsOf: input[index..<(index + literals)])
                index += literals
            }
        }
        return output
    }

    private func decodePIZ(
        _ payload: [UInt8],
        width: Int,
        rows: Int,
        sampleSize: Int,
    ) throws -> [UInt8] {
        let channels = 4
        let wcount = sampleSize / 2
        let bitmapSize = 1 << 13
        guard payload.count >= 8 else { throw EXRExportError.invalidImageData }
        let minNonZero = Int(readUInt16(payload, 0))
        let maxNonZero = Int(readUInt16(payload, 2))
        guard minNonZero < bitmapSize, maxNonZero < bitmapSize else {
            throw EXRExportError.invalidImageData
        }
        var bitmap = [UInt8](repeating: 0, count: bitmapSize)
        var offset = 4
        if minNonZero <= maxNonZero {
            let length = maxNonZero - minNonZero + 1
            guard offset + length <= payload.count else { throw EXRExportError.invalidImageData }
            for index in 0..<length {
                bitmap[minNonZero + index] = payload[offset + index]
            }
            offset += length
        }
        guard offset + 4 <= payload.count else { throw EXRExportError.invalidImageData }
        let hufLength = Int(readUInt32(payload, offset))
        offset += 4
        guard offset + hufLength <= payload.count else { throw EXRExportError.invalidImageData }
        let hufBytes = Array(payload[offset..<(offset + hufLength)])

        var lut = [UInt16](repeating: 0, count: 1 << 16)
        var k = 0
        for value in 0..<(1 << 16) where value == 0 || (bitmap[value >> 3] & UInt8(1 << (value & 7))) != 0 {
            lut[k] = UInt16(value)
            k += 1
        }
        let maxValue = k - 1
        let ndata = width * rows * channels * wcount
        var buffer = try hufDecompress(hufBytes, count: ndata)

        let use14 = maxValue < (1 << 14)
        for channel in 0..<channels {
            let start = channel * width * rows * wcount
            for j in 0..<wcount {
                wav2Decode(
                    &buffer,
                    j: start + j,
                    nx: width,
                    ox: wcount,
                    ny: rows,
                    oy: wcount * width,
                    use14: use14,
                )
            }
        }
        for index in 0..<ndata {
            buffer[index] = lut[Int(buffer[index])]
        }

        var output = [UInt8](repeating: 0, count: ndata * 2)
        var destination = 0
        for y in 0..<rows {
            for channel in 0..<channels {
                let start = channel * width * rows * wcount + y * width * wcount
                for index in 0..<(width * wcount) {
                    let value = buffer[start + index]
                    output[destination] = UInt8(truncatingIfNeeded: value)
                    output[destination + 1] = UInt8(truncatingIfNeeded: value >> 8)
                    destination += 2
                }
            }
        }
        return output
    }

    private func hufDecompress(_ bytes: [UInt8], count: Int) throws -> [UInt16] {
        guard bytes.count >= 20 else { throw EXRExportError.invalidImageData }
        let im = Int(readUInt32(bytes, 0))
        let iM = Int(readUInt32(bytes, 4))
        let tableLength = Int(readUInt32(bytes, 8))
        let nBits = Int(readUInt32(bytes, 12))
        guard im >= 0, im <= iM, iM < (1 << 16) + 1 else {
            throw EXRExportError.invalidImageData
        }

        var reader = TestBitReader(bytes: bytes, bitOffset: 20 * 8)
        var lengths = [Int](repeating: 0, count: (1 << 16) + 1)
        var index = im
        while index <= iM {
            let length = try reader.readBits(6)
            lengths[index] = length
            if length == 63 {
                let extra = try reader.readBits(8)
                let zeroRun = extra + 6
                guard index + zeroRun <= iM + 1 else { throw EXRExportError.invalidImageData }
                for _ in 0..<zeroRun {
                    lengths[index] = 0
                    index += 1
                }
                index -= 1
            } else if length >= 59 {
                let zeroRun = length - 59 + 2
                guard index + zeroRun <= iM + 1 else { throw EXRExportError.invalidImageData }
                for _ in 0..<zeroRun {
                    lengths[index] = 0
                    index += 1
                }
                index -= 1
            }
            index += 1
        }
        reader.alignToByte()
        let dataStartBit = reader.bitOffset
        guard dataStartBit / 8 == 20 + tableLength else { throw EXRExportError.invalidImageData }

        var counts = [Int](repeating: 0, count: 59)
        for symbol in im...iM {
            let length = lengths[symbol]
            guard length >= 0, length <= 58 else { throw EXRExportError.invalidImageData }
            counts[length] += 1
        }
        var codeBase = 0
        for length in stride(from: 58, through: 1, by: -1) {
            let next = (codeBase + counts[length]) >> 1
            counts[length] = codeBase
            codeBase = next
        }
        var decodeTable: [UInt64: Int] = [:]
        for symbol in im...iM where lengths[symbol] > 0 {
            let length = lengths[symbol]
            let code = UInt64(counts[length])
            counts[length] += 1
            decodeTable[(code << 6) | UInt64(length)] = symbol
        }

        var output = [UInt16](repeating: 0, count: count)
        var outputIndex = 0
        let rlc = iM
        while outputIndex < count {
            var code: UInt64 = 0
            var length = 0
            var symbol: Int?
            while length < 58 {
                let bit = try reader.readBits(1)
                code = (code << 1) | UInt64(bit)
                length += 1
                if let match = decodeTable[(code << 6) | UInt64(length)] {
                    symbol = match
                    break
                }
            }
            guard let symbol else { throw EXRExportError.invalidImageData }
            if symbol == rlc {
                let runCount = try reader.readBits(8)
                guard outputIndex > 0, outputIndex + runCount <= count else {
                    throw EXRExportError.invalidImageData
                }
                let previous = output[outputIndex - 1]
                for _ in 0..<runCount {
                    output[outputIndex] = previous
                    outputIndex += 1
                }
            } else {
                output[outputIndex] = UInt16(symbol)
                outputIndex += 1
            }
        }
        guard reader.bitOffset - dataStartBit == nBits else {
            throw EXRExportError.invalidImageData
        }
        return output
    }

    private func wav2Decode(
        _ buffer: inout [UInt16],
        j: Int,
        nx: Int,
        ox: Int,
        ny: Int,
        oy: Int,
        use14: Bool,
    ) {
        let n = nx > ny ? ny : nx
        var p = 1
        while p <= n { p <<= 1 }
        p >>= 1
        var p2 = p
        p >>= 1
        while p >= 1 {
            var py = 0
            let ey = py + oy * (ny - p2)
            let oy1 = oy * p
            let oy2 = oy * p2
            let ox1 = ox * p
            let ox2 = ox * p2

            while py <= ey {
                var px = py
                let ex = py + ox * (nx - p2)
                while px <= ex {
                    let p01 = px + ox1
                    let p10 = px + oy1
                    let p11 = p10 + ox1
                    let (i00, i10) = decodePair(
                        buffer[px + j],
                        buffer[p10 + j],
                        use14: use14,
                    )
                    let (i01, i11) = decodePair(
                        buffer[p01 + j],
                        buffer[p11 + j],
                        use14: use14,
                    )
                    let (o00, o01) = decodePair(i00, i01, use14: use14)
                    buffer[px + j] = o00
                    buffer[p01 + j] = o01
                    let (o10, o11) = decodePair(i10, i11, use14: use14)
                    buffer[p10 + j] = o10
                    buffer[p11 + j] = o11
                    px += ox2
                }
                if (nx & p) != 0 {
                    let p10 = px + oy1
                    let (low, high) = decodePair(
                        buffer[px + j],
                        buffer[p10 + j],
                        use14: use14,
                    )
                    buffer[px + j] = low
                    buffer[p10 + j] = high
                }
                py += oy2
            }

            if (ny & p) != 0 {
                var px = py
                let ex = py + ox * (nx - p2)
                while px <= ex {
                    let p01 = px + ox1
                    let (low, high) = decodePair(
                        buffer[px + j],
                        buffer[p01 + j],
                        use14: use14,
                    )
                    buffer[px + j] = low
                    buffer[p01 + j] = high
                    px += ox2
                }
            }

            p2 = p
            p >>= 1
        }
    }

    private func decodePair(_ low: UInt16, _ high: UInt16, use14: Bool) -> (UInt16, UInt16) {
        if use14 {
            let ls = Int(Int16(truncatingIfNeeded: Int(low)))
            let hs = Int(Int16(truncatingIfNeeded: Int(high)))
            let ai = ls + (hs & 1) + (hs >> 1)
            return (
                UInt16(truncatingIfNeeded: ai),
                UInt16(truncatingIfNeeded: ai - hs),
            )
        }
        let m = Int(low)
        let d = Int(high)
        let bb = (m - (d >> 1)) & 0xffff
        let aa = (d + bb - 32768) & 0xffff
        return (UInt16(aa), UInt16(bb))
    }

    private func decodeEXR(
        _ data: Data,
        width: Int,
        height: Int,
        compression: EXRCompression,
        outputType: TextureDataType,
    ) throws -> [CGFloat] {
        let bytes = [UInt8](data)
        #expect(readUInt32(bytes, 0) == 20_000_630)
        #expect(readUInt32(bytes, 4) == 2)
        #expect(bytes[36] == UInt8(compression.rawValue))
        let dataSize = outputType == .float ? 4 : 2
        let headerSize = 331
        let blockLines: Int
        switch compression {
        case .zip: blockLines = 16
        case .piz: blockLines = 32
        default: blockLines = 1
        }
        let numBlocks = (height + blockLines - 1) / blockLines
        let rowBytes = width * 4 * dataSize
        var output = [CGFloat](repeating: 0, count: width * height * 4)

        for block in 0..<numBlocks {
            let chunkOffset = Int(readUInt64(bytes, headerSize + block * 8))
            let y = Int(readUInt32(bytes, chunkOffset))
            let size = Int(readUInt32(bytes, chunkOffset + 4))
            let payload = Array(bytes[(chunkOffset + 8)..<(chunkOffset + 8 + size)])
            let rows = min(blockLines, height - y)
            let rawLength = rows * rowBytes
            let scanlines: [UInt8]
            if size == rawLength {
                scanlines = payload
            } else {
                switch compression {
                case .none:
                    scanlines = payload
                case .rle:
                    scanlines = undoReorderAndPredict(try decodeRLE(payload))
                case .zips, .zip:
                    let inflated = [UInt8](try Inflate.decompress(Data(payload), format: .zlib))
                    scanlines = undoReorderAndPredict(inflated)
                case .piz:
                    scanlines = try decodePIZ(payload, width: width, rows: rows, sampleSize: dataSize)
                }
            }
            #expect(scanlines.count == rawLength)
            let channelStride = width * dataSize
            for row in 0..<rows {
                let base = row * rowBytes
                let outputRow = height - 1 - (y + row)
                for x in 0..<width {
                    let target = (outputRow * width + x) * 4
                    let a = sample(scanlines, base + x * dataSize, outputType)
                    let b = sample(scanlines, base + channelStride + x * dataSize, outputType)
                    let g = sample(scanlines, base + 2 * channelStride + x * dataSize, outputType)
                    let r = sample(scanlines, base + 3 * channelStride + x * dataSize, outputType)
                    output[target] = r
                    output[target + 1] = g
                    output[target + 2] = b
                    output[target + 3] = a
                }
            }
        }
        return output
    }

    private func sample(_ bytes: [UInt8], _ offset: Int, _ type: TextureDataType) -> CGFloat {
        type == .float ? readFloat(bytes, offset) : readHalf(bytes, offset)
    }

    @Test("uncompressed FLOAT layout, header, offsets, channel order, and flipY")
    func floatUncompressed() async throws {
        let values: [CGFloat] = [
            0.25, 0.5, 0.75, 1.0, 1.5, -2.0, 3.25, 0.5,
            4, 5, 6, 7, -0.125, 0.0625, 8, 0.25,
        ]
        let texture = floatTexture(values, width: 2, height: 2)
        let data = try await EXRExporter().parse(
            texture,
            EXRExporter.Options(type: FloatType, compression: NO_COMPRESSION),
        )
        let bytes = [UInt8](data)
        let headerSize = 331
        let tableSize = 2 * 8
        let chunkSize = 8 + 32
        #expect(bytes.count == headerSize + tableSize + 2 * chunkSize)
        #expect(bytes[36] == 0)
        let firstOffset = headerSize + tableSize
        let secondOffset = firstOffset + chunkSize
        #expect(readUInt64(bytes, 331) == UInt64(firstOffset))
        #expect(readUInt64(bytes, 339) == UInt64(secondOffset))
        #expect(readUInt32(bytes, 347) == 0)
        #expect(readUInt32(bytes, 351) == 32)
        #expect(readUInt32(bytes, 387) == 1)
        #expect(readUInt32(bytes, 391) == 32)
        #expect(readFloat(bytes, 355) == 7)
        #expect(readFloat(bytes, 355 + 4) == 0.25)
        #expect(readFloat(bytes, 355 + 8) == 6)
        #expect(readFloat(bytes, 355 + 12) == 8)
        #expect(readFloat(bytes, 355 + 16) == 5)
        #expect(readFloat(bytes, 355 + 20) == 0.0625)
        #expect(readFloat(bytes, 355 + 24) == 4)
        #expect(readFloat(bytes, 355 + 28) == -0.125)
        let decoded = try decodeEXR(
            data,
            width: 2,
            height: 2,
            compression: .none,
            outputType: .float,
        )
        #expect(decoded == values)
    }

    @Test("uncompressed HALF output and half input")
    func halfOutputAndInput() async throws {
        let values: [CGFloat] = [
            0.5, -2, 0.25, 1, 2.5, 0.125, -0.5, 0.75,
            1.5, 3, -1, 0.5, 0.25, 0.5, 1, 2,
        ]
        let floatInput = floatTexture(values, width: 2, height: 2)
        let floatData = try await EXRExporter().parse(
            floatInput,
            EXRExporter.Options(type: HalfFloatType, compression: NO_COMPRESSION),
        )
        let floatBytes = [UInt8](floatData)
        let expectedLength = 331 + 2 * 8 + 2 * (8 + 16)
        #expect(floatBytes.count == expectedLength)
        #expect(readUInt16(floatBytes, 347 + 8) == DataUtils.toHalfFloat(0.5))
        let floatDecoded = try decodeEXR(
            floatData,
            width: 2,
            height: 2,
            compression: .none,
            outputType: .halfFloat,
        )
        for (lhs, rhs) in zip(floatDecoded, values) {
            let difference = abs(lhs - rhs)
            #expect(difference < 0.001)
        }

        let halfInput = floatTexture(values, width: 2, height: 2, type: HalfFloatType)
        let halfData = try await EXRExporter().parse(
            halfInput,
            EXRExporter.Options(type: HalfFloatType, compression: NO_COMPRESSION),
        )
        let halfDecoded = try decodeEXR(
            halfData,
            width: 2,
            height: 2,
            compression: .none,
            outputType: .halfFloat,
        )
        for (lhs, rhs) in zip(halfDecoded, values) {
            let difference = abs(lhs - rhs)
            #expect(difference < 0.001)
        }
    }

    @Test("default options use ZIP compression and half output")
    func defaultOptions() async throws {
        let values: [CGFloat] = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16]
        let texture = floatTexture(values, width: 2, height: 2)
        let data = try await EXRExporter().parse(texture)
        let bytes = [UInt8](data)
        #expect(bytes[36] == 3)
        let decoded = try decodeEXR(data, width: 2, height: 2, compression: .zip, outputType: .halfFloat)
        for (lhs, rhs) in zip(decoded, values) {
            let difference = abs(lhs - rhs)
            #expect(difference < 0.01)
        }
    }

    @Test("RLE, ZIPS, ZIP, and PIZ round trip gradients and noise")
    func compressionRoundTrips() async throws {
        let compressions: [EXRCompression] = [.none, .rle, .zips, .zip, .piz]
        let sizes = [(5, 16), (5, 17), (33, 70)]
        for (width, height) in sizes {
            for noisy in [false, true] {
                let count = width * height * 4
                var values = [CGFloat](repeating: 0, count: count)
                for index in 0..<count {
                    if noisy {
                        values[index] = CGFloat((index * 7919) % 1000) / 250
                    } else {
                        values[index] = CGFloat(index / (width * 4)) / 8
                    }
                }
                let texture = floatTexture(values, width: width, height: height)
                for compression in compressions {
                    for outputType in [TextureDataType.float, .halfFloat] {
                        let data = try await EXRExporter().parse(
                            texture,
                            EXRExporter.Options(type: outputType, compression: compression),
                        )
                        let decoded = try decodeEXR(
                            data,
                            width: width,
                            height: height,
                            compression: compression,
                            outputType: outputType,
                        )
                        for (lhs, rhs) in zip(decoded, values) {
                            if outputType == .float {
                                #expect(lhs == CGFloat(Float(rhs)))
                            } else {
                                let difference = abs(lhs - rhs)
                                let tolerance = Swift.max(CGFloat(0.01), abs(rhs) * CGFloat(0.001))
                                #expect(difference <= tolerance)
                            }
                        }
                    }
                }
                if !noisy {
                    let uncompressed = try await EXRExporter().parse(
                        texture,
                        EXRExporter.Options(type: FloatType, compression: NO_COMPRESSION),
                    )
                    let compressed = try await EXRExporter().parse(
                        texture,
                        EXRExporter.Options(type: FloatType, compression: ZIP_COMPRESSION),
                    )
                    #expect(compressed.count < uncompressed.count)
                }
            }
        }
    }

    @Test("exported scanline EXR files decode with ImageIO")
    func imageIODecode() async throws {
        let width = 4
        let height = 3
        var values = [CGFloat](repeating: 0, count: width * height * 4)
        for index in 0..<values.count {
            values[index] = CGFloat(index) / 32
        }
        let texture = floatTexture(values, width: width, height: height)
        for compression in [EXRCompression.none, .rle, .zips, .zip, .piz] {
            for outputType in [TextureDataType.halfFloat, .float] {
                let data = try await EXRExporter().parse(
                    texture,
                    EXRExporter.Options(type: outputType, compression: compression),
                )
                let source = try #require(CGImageSourceCreateWithData(data as CFData, nil))
                let image = try #require(CGImageSourceCreateImageAtIndex(source, 0, nil))
                #expect(image.width == width)
                #expect(image.height == height)
            }
        }
    }

    @Test("options, constants, and typed errors")
    func optionsAndErrors() async throws {
        #expect(NO_COMPRESSION == .none)
        #expect(RLE_COMPRESSION == .rle)
        #expect(ZIPS_COMPRESSION == .zips)
        #expect(ZIP_COMPRESSION == .zip)
        #expect(PIZ_COMPRESSION == .piz)
        #expect(EXRCompression.none.rawValue == 0)
        #expect(EXRCompression.piz.rawValue == 4)

        let values: [CGFloat] = [1, 2, 3, 4]
        let texture = floatTexture(values, width: 1, height: 1)
        let pizData = try await EXRExporter().parse(
            texture,
            EXRExporter.Options(compression: PIZ_COMPRESSION),
        )
        #expect([UInt8](pizData)[36] == 4)
        let pizDecoded = try decodeEXR(
            pizData,
            width: 1,
            height: 1,
            compression: .piz,
            outputType: .halfFloat,
        )
        for (actual, expected) in zip(pizDecoded, values) {
            #expect(abs(actual - expected) < 0.001)
        }
        await #expect(throws: EXRExportError.unsupportedOutputType) {
            _ = try await EXRExporter().parse(
                texture,
                EXRExporter.Options(type: UnsignedByteType),
            )
        }

        let notDataTexture = Texture()
        await #expect(throws: EXRExportError.unsupportedInput) {
            _ = try await EXRExporter().parse(notDataTexture)
        }

        let wrongFormat = DataTexture(
            TypedArray(values, kind: .float32),
            1,
            1,
            RGFormat,
            FloatType,
        )
        await #expect(throws: EXRExportError.unsupportedTextureFormat) {
            _ = try await EXRExporter().parse(wrongFormat)
        }

        let wrongType = DataTexture(
            TypedArray.uint8([0, 0, 0, 0]),
            1,
            1,
            RGBAFormat,
            UnsignedByteType,
        )
        await #expect(throws: EXRExportError.unsupportedTextureType) {
            _ = try await EXRExporter().parse(wrongType)
        }

        let floatWithHalfArray = DataTexture(
            TypedArray.uint16([0, 0, 0, 0]),
            1,
            1,
            RGBAFormat,
            FloatType,
        )
        await #expect(throws: EXRExportError.dataTypeMismatch) {
            _ = try await EXRExporter().parse(floatWithHalfArray)
        }

        let halfWithFloatArray = DataTexture(
            TypedArray(values, kind: .float32),
            1,
            1,
            RGBAFormat,
            HalfFloatType,
        )
        await #expect(throws: EXRExportError.dataTypeMismatch) {
            _ = try await EXRExporter().parse(halfWithFloatArray)
        }

        let emptyArray = DataTexture(
            TypedArray([CGFloat](), kind: .float32),
            1,
            1,
            RGBAFormat,
            FloatType,
        )
        await #expect(throws: EXRExportError.invalidImageData) {
            _ = try await EXRExporter().parse(emptyArray)
        }

        let zeroWidth = DataTexture(
            TypedArray([CGFloat](), kind: .float32),
            0,
            1,
            RGBAFormat,
            FloatType,
        )
        await #expect(throws: EXRExportError.invalidDimensions) {
            _ = try await EXRExporter().parse(zeroWidth)
        }

        let dataBacked = DataTexture(
            data: Data([0, 0, 0, 0]),
            width: 1,
            height: 1,
            format: RGBAFormat,
            type: FloatType,
        )
        await #expect(throws: EXRExportError.invalidImageData) {
            _ = try await EXRExporter().parse(dataBacked)
        }

        let labelled = try await EXRExporter().parseAsync(
            texture: texture,
            options: EXRExporter.Options(type: FloatType, compression: ZIPS_COMPRESSION),
        )
        #expect([UInt8](labelled)[36] == 2)
    }

    @Test("PIZ round trip gradients and noise")
    func pizRoundTrips() async throws {
        let sizes = [(1, 1), (5, 16), (5, 17), (33, 70)]
        for (width, height) in sizes {
            for noisy in [false, true] {
                let count = width * height * 4
                var values = [CGFloat](repeating: 0, count: count)
                for index in 0..<count {
                    if noisy {
                        values[index] = CGFloat((index * 7919) % 1000) / 250
                    } else {
                        values[index] = CGFloat(index / (width * 4)) / 8
                    }
                }
                let texture = floatTexture(values, width: width, height: height)
                for outputType in [TextureDataType.float, .halfFloat] {
                    let data = try await EXRExporter().parse(
                        texture,
                        EXRExporter.Options(type: outputType, compression: PIZ_COMPRESSION),
                    )
                    let bytes = [UInt8](data)
                    #expect(bytes[36] == UInt8(EXRCompression.piz.rawValue))
                    let decoded = try decodeEXR(
                        data,
                        width: width,
                        height: height,
                        compression: .piz,
                        outputType: outputType,
                    )
                    for (lhs, rhs) in zip(decoded, values) {
                        if outputType == .float {
                            #expect(lhs == CGFloat(Float(rhs)))
                        } else {
                            let difference = abs(lhs - rhs)
                            let tolerance = Swift.max(CGFloat(0.01), abs(rhs) * CGFloat(0.001))
                            #expect(difference <= tolerance)
                        }
                    }
                }
            }
        }
    }

    @Test("PIZ header, 32-line block layout, fallback, and compression")
    func pizStructureAndFallback() async throws {
        let width = 9
        let height = 70
        let count = width * height * 4
        var values = [CGFloat](repeating: 0, count: count)
        for index in 0..<count {
            values[index] = CGFloat(index / (width * 4)) / 8
        }
        let texture = floatTexture(values, width: width, height: height)
        let data = try await EXRExporter().parse(
            texture,
            EXRExporter.Options(type: FloatType, compression: PIZ_COMPRESSION),
        )
        let bytes = [UInt8](data)
        let headerSize = 331
        let blockLines = 32
        let numBlocks = (height + blockLines - 1) / blockLines
        #expect(bytes[36] == 4)
        #expect(numBlocks == 3)
        let rowBytes = width * 4 * 4
        var totalChunkBytes = 0
        for block in 0..<numBlocks {
            let offset = Int(readUInt64(bytes, headerSize + block * 8))
            let y = Int(readUInt32(bytes, offset))
            let size = Int(readUInt32(bytes, offset + 4))
            let rows = min(blockLines, height - y)
            let rawLength = rows * rowBytes
            #expect(y == block * blockLines)
            #expect(size > 0)
            #expect(size < rawLength)
            totalChunkBytes += size
        }
        #expect(bytes.count == headerSize + numBlocks * 8 + totalChunkBytes + numBlocks * 8)
        let decoded = try decodeEXR(
            data,
            width: width,
            height: height,
            compression: .piz,
            outputType: .float,
        )
        #expect(decoded == values)

        let uncompressed = try await EXRExporter().parse(
            texture,
            EXRExporter.Options(type: FloatType, compression: NO_COMPRESSION),
        )
        #expect(data.count < uncompressed.count)

        let source = try #require(CGImageSourceCreateWithData(data as CFData, nil))
        let image = try #require(CGImageSourceCreateImageAtIndex(source, 0, nil))
        #expect(image.width == width)
        #expect(image.height == height)

        let tiny = floatTexture([1, 2, 3, 4], width: 1, height: 1)
        let tinyData = try await EXRExporter().parse(
            tiny,
            EXRExporter.Options(type: HalfFloatType, compression: PIZ_COMPRESSION),
        )
        let tinyBytes = [UInt8](tinyData)
        let tinyOffset = Int(readUInt64(tinyBytes, headerSize))
        #expect(readUInt32(tinyBytes, tinyOffset + 4) == 8)
        let tinyDecoded = try decodeEXR(
            tinyData,
            width: 1,
            height: 1,
            compression: .piz,
            outputType: .halfFloat,
        )
        for (actual, expected) in zip(tinyDecoded, [CGFloat(1), 2, 3, 4]) {
            #expect(abs(actual - expected) < 0.001)
        }
    }
}

private struct TestBitReader {
    let bytes: [UInt8]
    var bitOffset: Int

    mutating func readBits(_ count: Int) throws -> Int {
        var value = 0
        for _ in 0..<count {
            let byteIndex = bitOffset >> 3
            guard byteIndex < bytes.count else {
                throw EXRExportError.invalidImageData
            }
            let shift = 7 - (bitOffset & 7)
            let bit = (bytes[byteIndex] >> shift) & 1
            value = (value << 1) | Int(bit)
            bitOffset += 1
        }
        return value
    }

    mutating func alignToByte() {
        bitOffset = (bitOffset + 7) & ~7
    }
}
