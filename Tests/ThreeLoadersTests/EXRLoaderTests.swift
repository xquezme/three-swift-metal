import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeLoaders
import ThreeMath
import ThreeTextures

private struct EXRTestChannel {
    let name: String
    let pixelType: Int
}

private enum EXRTestCompression: UInt8 {
    case none = 0
    case rle = 1
    case zips = 2
    case zip = 3
    case piz = 4
}

private func appendUInt8(_ value: UInt8, to data: inout Data) {
    data.append(value)
}

private func appendUInt32LE(_ value: UInt32, to data: inout Data) {
    data.append(UInt8(value & 0xff))
    data.append(UInt8((value >> 8) & 0xff))
    data.append(UInt8((value >> 16) & 0xff))
    data.append(UInt8((value >> 24) & 0xff))
}

private func appendInt32LE(_ value: Int32, to data: inout Data) {
    appendUInt32LE(UInt32(bitPattern: value), to: &data)
}

private func appendUInt64LE(_ value: UInt64, to data: inout Data) {
    for index in 0..<8 {
        data.append(UInt8((value >> UInt64(index * 8)) & 0xff))
    }
}

private func appendFloat32LE(_ value: CGFloat, to data: inout Data) {
    appendUInt32LE(value.floatBitPattern, to: &data)
}

private func hexData(_ hex: String) -> Data {
    var bytes: [UInt8] = []
    var index = hex.startIndex
    while index < hex.endIndex {
        let next = hex.index(index, offsetBy: 2)
        bytes.append(UInt8(hex[index..<next], radix: 16) ?? 0)
        index = next
    }
    return Data(bytes)
}

private func appendHeaderAttribute(_ name: String, _ type: String, _ value: Data, to data: inout Data) {
    data.append(contentsOf: name.utf8)
    data.append(0)
    data.append(contentsOf: type.utf8)
    data.append(0)
    appendUInt32LE(UInt32(value.count), to: &data)
    data.append(value)
}

private func makeEXRFixture(
    width: Int,
    height: Int,
    compression: EXRTestCompression,
    channels: [EXRTestChannel],
    rows: [[[CGFloat]]],
    compressedBlocks: [String]? = nil,
) -> Data {
    var file = Data()
    appendUInt32LE(20_000_630, to: &file)
    file.append(2)
    file.append(0)
    file.append(0)
    file.append(0)

    var chlist = Data()
    for channel in channels {
        chlist.append(contentsOf: channel.name.utf8)
        chlist.append(0)
        appendInt32LE(Int32(channel.pixelType), to: &chlist)
        chlist.append(0)
        chlist.append(0)
        chlist.append(0)
        chlist.append(0)
        appendInt32LE(1, to: &chlist)
        appendInt32LE(1, to: &chlist)
    }
    chlist.append(0)
    appendHeaderAttribute("channels", "chlist", chlist, to: &file)

    var compressionByte = Data()
    compressionByte.append(compression.rawValue)
    appendHeaderAttribute("compression", "compression", compressionByte, to: &file)

    var box = Data()
    appendInt32LE(0, to: &box)
    appendInt32LE(0, to: &box)
    appendInt32LE(Int32(width - 1), to: &box)
    appendInt32LE(Int32(height - 1), to: &box)
    appendHeaderAttribute("dataWindow", "box2i", box, to: &file)
    appendHeaderAttribute("displayWindow", "box2i", box, to: &file)

    var lineOrder = Data()
    lineOrder.append(0)
    appendHeaderAttribute("lineOrder", "lineOrder", lineOrder, to: &file)

    var aspect = Data()
    appendFloat32LE(1, to: &aspect)
    appendHeaderAttribute("pixelAspectRatio", "float", aspect, to: &file)

    file.append(0)

    let blockHeight = compression == .zip ? 16 : 1
    var blocks: [(y: Int, payload: Data)] = []
    var start = 0
    var blockIndex = 0
    while start < height {
        let end = min(start + blockHeight, height)
        var raw = Data()
        for y in start..<end {
            for channel in 0..<channels.count {
                for x in 0..<width {
                    let value = rows[y][x][channel]
                    if channels[channel].pixelType == 1 {
                        raw.append(UInt8(DataUtils.toHalfFloat(value) & 0xff))
                        raw.append(UInt8(DataUtils.toHalfFloat(value) >> 8))
                    } else {
                        appendFloat32LE(value, to: &raw)
                    }
                }
            }
        }
        var payload = raw
        if let compressedBlocks {
            payload = hexData(compressedBlocks[blockIndex])
        } else if compression == .zip || compression == .zips || compression == .rle {
            let rawBytes = [UInt8](raw)
            var encoded: [UInt8] = []
            encoded.reserveCapacity(rawBytes.count)
            encoded.append(contentsOf: rawBytes.enumerated().compactMap { $0.offset % 2 == 0 ? $0.element : nil })
            encoded.append(contentsOf: rawBytes.enumerated().compactMap { $0.offset % 2 == 1 ? $0.element : nil })
            for index in stride(from: encoded.count - 1, through: 1, by: -1) {
                encoded[index] = encoded[index] &- encoded[index - 1] &+ 128
            }
            if compression == .rle {
                var rle = Data()
                var position = 0
                while position < encoded.count {
                    let count = min(127, encoded.count - position)
                    rle.append(UInt8(truncatingIfNeeded: -count))
                    rle.append(contentsOf: encoded[position..<(position + count)])
                    position += count
                }
                payload = rle
            } else {
                payload = zlibStoredStream(Data(encoded))
            }
        }
        blocks.append((start, payload))
        start = end
        blockIndex += 1
    }

    let tableSize = blocks.count * 8
    let baseOffset = file.count + tableSize
    var running = baseOffset
    for block in blocks {
        appendUInt64LE(UInt64(running), to: &file)
        running += 8 + block.payload.count
    }
    for block in blocks {
        appendInt32LE(Int32(block.y), to: &file)
        appendUInt32LE(UInt32(block.payload.count), to: &file)
        file.append(block.payload)
    }
    return file
}

@MainActor
@Suite("EXRLoader")
struct EXRLoaderTests {
    @Test("Extending")
    func extending() {
        let object = EXRLoader()
        let base: Loader = object
        #expect(base === object)
        let dataBase: DataTextureLoader = object
        #expect(dataBase === object)
    }

    @Test("Instancing")
    func instancing() {
        let loader = EXRLoader()
        #expect(loader.priority == "auto")
        #expect(loader.path == "")
        #expect(loader.type == HalfFloatType)
        #expect(loader.outputFormat == RGBAFormat)
        #expect(loader.part == 0)
        #expect(loader.setDataType(FloatType) === loader)
        #expect(loader.setOutputFormat(RGFormat) === loader)
        #expect(loader.setPart(1) === loader)
    }

    @Test("parse uncompressed RGBA half")
    func parseUncompressedRGBAHalf() throws {
        let channels = [
            EXRTestChannel(name: "R", pixelType: 1),
            EXRTestChannel(name: "G", pixelType: 1),
            EXRTestChannel(name: "B", pixelType: 1),
            EXRTestChannel(name: "A", pixelType: 1),
        ]
        let rows: [[[CGFloat]]] = [
            [[1, 5, 9, 0.5], [2, 6, 10, 0.5]],
            [[3, 7, 11, 0.5], [4, 8, 12, 0.5]],
        ]
        let data = makeEXRFixture(width: 2, height: 2, compression: .none, channels: channels, rows: rows)

        let texData = try EXRLoader().parse(data)
        #expect(texData.width == 2)
        #expect(texData.height == 2)
        #expect(texData.format == RGBAFormat)
        #expect(texData.type == HalfFloatType)
        #expect(texData.colorSpace == LinearSRGBColorSpace)
        #expect(texData.flipY == false)
        #expect(texData.generateMipmaps == false)
        #expect(texData.magFilter == LinearFilter)
        #expect(texData.minFilter == LinearFilter)
        #expect(texData.header == "NO_COMPRESSION")
        #expect(texData.exrHeader?.compression == "NO_COMPRESSION")
        #expect(texData.exrHeader?.channels.map(\.name) == ["R", "G", "B", "A"])
        #expect(texData.exrHeader?.channels.first?.pixelType == 1)
        #expect(texData.exrHeader?.dataWindow == EXRHeader.Box(xMin: 0, yMin: 0, xMax: 1, yMax: 1))
        #expect(texData.exrHeader?.lineOrder == "INCREASING_Y")
        #expect(texData.exrHeader?.pixelAspectRatio == 1)
        #expect(texData.exrHeader?.version == 2)
        #expect(texData.data?.kind == .uint16)
        #expect(texData.data?.length == 16)

        let values = texData.data?.toArray() ?? []
        func half(_ index: Int) -> CGFloat {
            DataUtils.fromHalfFloat(UInt16(values[index]))
        }
        #expect(abs(half(0) - 3) < 0.002)
        #expect(abs(half(1) - 7) < 0.002)
        #expect(abs(half(2) - 11) < 0.002)
        #expect(abs(half(3) - 0.5) < 0.002)
        #expect(abs(half(4) - 4) < 0.002)
        #expect(abs(half(8) - 1) < 0.002)
        #expect(abs(half(12) - 2) < 0.002)
    }

    @Test("parse float ZIPS")
    func parseFloatZIPS() throws {
        let channels = [
            EXRTestChannel(name: "R", pixelType: 2),
            EXRTestChannel(name: "G", pixelType: 2),
            EXRTestChannel(name: "B", pixelType: 2),
        ]
        let rows: [[[CGFloat]]] = [
            [[0.25, 0.5, 0.75], [0.25, 0.5, 0.75], [0.25, 0.5, 0.75], [0.25, 0.5, 0.75]],
            [[2, 2.25, 2.5], [2, 2.25, 2.5], [2, 2.25, 2.5], [2, 2.25, 2.5]],
        ]
        let data = makeEXRFixture(
            width: 4,
            height: 2,
            compression: .zips,
            channels: channels,
            rows: rows,
            compressedBlocks: [
                "789c63608082062838e00081fb9c2070bf230a04008a2f13c0",
                "789c63688082090510b82001020f38608500380e17c1",
            ],
        )

        let loader = EXRLoader().setDataType(FloatType)
        let texData = try loader.parse(data)
        #expect(texData.width == 4)
        #expect(texData.height == 2)
        #expect(texData.format == RGBAFormat)
        #expect(texData.type == FloatType)
        #expect(texData.data?.kind == .float32)
        #expect(texData.data?.length == 4 * 2 * 4)
        #expect(texData.exrHeader?.compression == "ZIPS_COMPRESSION")
        let values = texData.data?.toArray() ?? []
        for x in 0..<4 {
            let base = x * 4
            #expect(abs(values[base] - 2) < 0.0001)
            #expect(abs(values[base + 1] - 2.25) < 0.0001)
            #expect(abs(values[base + 2] - 2.5) < 0.0001)
            #expect(abs(values[base + 3] - 1) < 0.0001)
            let second = 16 + base
            #expect(abs(values[second] - 0.25) < 0.0001)
            #expect(abs(values[second + 1] - 0.5) < 0.0001)
            #expect(abs(values[second + 2] - 0.75) < 0.0001)
            #expect(abs(values[second + 3] - 1) < 0.0001)
        }
    }

    @Test("parse half ZIP")
    func parseHalfZIP() throws {
        let channels = [
            EXRTestChannel(name: "R", pixelType: 1),
            EXRTestChannel(name: "G", pixelType: 1),
            EXRTestChannel(name: "B", pixelType: 1),
        ]
        let rows: [[[CGFloat]]] = [
            [[1, 2, 3], [1, 2, 3], [1, 2, 3], [1, 2, 3]],
            [[2, 3, 4], [2, 3, 4], [2, 3, 4], [2, 3, 4]],
            [[3, 4, 5], [3, 4, 5], [3, 4, 5], [3, 4, 5]],
            [[4, 5, 6], [4, 5, 6], [4, 5, 6], [4, 5, 6]],
        ]
        let data = makeEXRFixture(
            width: 4,
            height: 4,
            compression: .zip,
            channels: channels,
            rows: rows,
            compressedBlocks: ["789c6368200dec01e216206e02e23a288dcc6e04e27a280dc200f5502fc7"],
        )

        let texData = try EXRLoader().parse(data)
        #expect(texData.width == 4)
        #expect(texData.height == 4)
        #expect(texData.exrHeader?.compression == "ZIP_COMPRESSION")
        let values = texData.data?.toArray() ?? []
        func half(_ index: Int) -> CGFloat {
            DataUtils.fromHalfFloat(UInt16(values[index]))
        }
        #expect(abs(half(0) - 4) < 0.002)
        #expect(abs(half(1) - 5) < 0.002)
        #expect(abs(half(2) - 6) < 0.002)
        #expect(abs(half(3) - 1) < 0.002)
        let lastRow = 3 * 4 * 4
        #expect(abs(half(lastRow) - 1) < 0.002)
        #expect(abs(half(lastRow + 1) - 2) < 0.002)
        #expect(abs(half(lastRow + 2) - 3) < 0.002)
    }

    @Test("parse half RLE")
    func parseHalfRLE() throws {
        let channels = [
            EXRTestChannel(name: "R", pixelType: 1),
            EXRTestChannel(name: "G", pixelType: 1),
            EXRTestChannel(name: "B", pixelType: 1),
        ]
        let rows: [[[CGFloat]]] = [
            [[1, 2, 3], [1, 2, 3], [1, 2, 3], [1, 2, 3], [1, 2, 3], [1, 2, 3], [1, 2, 3], [1, 2, 3]]
        ]
        let data = makeEXRFixture(
            width: 8,
            height: 1,
            compression: .rle,
            channels: channels,
            rows: rows,
            compressedBlocks: ["ff001680ffbc0680ff840680ff820680"],
        )

        let texData = try EXRLoader().parse(data)
        #expect(texData.width == 8)
        #expect(texData.height == 1)
        #expect(texData.exrHeader?.compression == "RLE_COMPRESSION")
        let values = texData.data?.toArray() ?? []
        func half(_ index: Int) -> CGFloat {
            DataUtils.fromHalfFloat(UInt16(values[index]))
        }
        for pixel in 0..<8 {
            #expect(abs(half(pixel * 4) - 1) < 0.002)
            #expect(abs(half(pixel * 4 + 1) - 2) < 0.002)
            #expect(abs(half(pixel * 4 + 2) - 3) < 0.002)
            #expect(abs(half(pixel * 4 + 3) - 1) < 0.002)
        }
    }

    @Test("output formats for RGB")
    func outputFormats() throws {
        let channels = [
            EXRTestChannel(name: "R", pixelType: 1),
            EXRTestChannel(name: "G", pixelType: 1),
            EXRTestChannel(name: "B", pixelType: 1),
        ]
        let rows: [[[CGFloat]]] = [[[1, 2, 3]], [[4, 5, 6]]]
        let data = makeEXRFixture(width: 1, height: 2, compression: .none, channels: channels, rows: rows)

        let rg = try EXRLoader().setOutputFormat(RGFormat).parse(data)
        #expect(rg.format == RGFormat)
        #expect(rg.data?.length == 4)
        let rgValues = rg.data?.toArray() ?? []
        #expect(abs(DataUtils.fromHalfFloat(UInt16(rgValues[0])) - 4) < 0.002)
        #expect(abs(DataUtils.fromHalfFloat(UInt16(rgValues[1])) - 5) < 0.002)
        #expect(abs(DataUtils.fromHalfFloat(UInt16(rgValues[2])) - 1) < 0.002)
        #expect(abs(DataUtils.fromHalfFloat(UInt16(rgValues[3])) - 2) < 0.002)

        let red = try EXRLoader().setOutputFormat(RedFormat).parse(data)
        #expect(red.format == RedFormat)
        #expect(red.data?.length == 2)
        let redValues = red.data?.toArray() ?? []
        #expect(abs(DataUtils.fromHalfFloat(UInt16(redValues[0])) - 4) < 0.002)
        #expect(abs(DataUtils.fromHalfFloat(UInt16(redValues[1])) - 1) < 0.002)
    }

    @Test("luminance only expands")
    func luminanceOnly() throws {
        let channels = [EXRTestChannel(name: "Y", pixelType: 1)]
        let rows: [[[CGFloat]]] = [[[0.5]], [[0.25]]]
        let data = makeEXRFixture(width: 1, height: 2, compression: .none, channels: channels, rows: rows)

        let rgba = try EXRLoader().parse(data)
        #expect(rgba.format == RGBAFormat)
        #expect(rgba.data?.length == 8)
        let values = rgba.data?.toArray() ?? []
        func half(_ index: Int) -> CGFloat {
            DataUtils.fromHalfFloat(UInt16(values[index]))
        }
        #expect(abs(half(0) - 0.25) < 0.002)
        #expect(abs(half(1) - 0.25) < 0.002)
        #expect(abs(half(2) - 0.25) < 0.002)
        #expect(abs(half(3) - 1) < 0.002)

        let red = try EXRLoader().setOutputFormat(RedFormat).parse(data)
        #expect(red.format == RedFormat)
        #expect(red.data?.length == 2)
    }

    @Test("create data texture")
    func createDataTexture() throws {
        let channels = [EXRTestChannel(name: "Y", pixelType: 1)]
        let rows: [[[CGFloat]]] = [[[1]]]
        let data = makeEXRFixture(width: 1, height: 1, compression: .none, channels: channels, rows: rows)
        let texture = try EXRLoader().createDataTexture(data)
        #expect(texture.width == 1)
        #expect(texture.height == 1)
        #expect(texture.type == HalfFloatType)
        #expect(texture.format == RGBAFormat)
        #expect(texture.colorSpace == LinearSRGBColorSpace)
        #expect(texture.flipY == false)
    }

    @Test("base entry point")
    func baseEntryPoint() throws {
        let channels = [EXRTestChannel(name: "Y", pixelType: 1)]
        let rows: [[[CGFloat]]] = [[[1]]]
        let data = makeEXRFixture(width: 1, height: 1, compression: .none, channels: channels, rows: rows)
        let result = EXRLoader().parse(data as Any) as? DataTextureLoader.TexData
        #expect(result?.width == 1)
        #expect(result?.height == 1)
    }

    @Test("load asynchronously")
    func loadAsync() async throws {
        let channels = [EXRTestChannel(name: "Y", pixelType: 1)]
        let rows: [[[CGFloat]]] = [[[1]]]
        let data = makeEXRFixture(width: 1, height: 1, compression: .none, channels: channels, rows: rows)
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "env.exr", data: data, in: directory)

        let loader = EXRLoader()
        let texture = try await loader.loadAsync(url.path) as? DataTexture
        #expect(texture?.width == 1)
        #expect(texture?.height == 1)
        #expect(texture?.type == HalfFloatType)
        #expect(texture?.version ?? 0 > 0)
    }

    @Test("malformed input throws")
    func malformedInput() throws {
        #expect(throws: LoaderError.self) {
            _ = try EXRLoader().parse(Data([0, 1, 2, 3, 4, 5, 6, 7]))
        }
        #expect(throws: LoaderError.self) {
            _ = try EXRLoader().parse(Data())
        }

        let channels = [
            EXRTestChannel(name: "R", pixelType: 1), EXRTestChannel(name: "G", pixelType: 1),
            EXRTestChannel(name: "B", pixelType: 1),
        ]
        let rows: [[[CGFloat]]] = [[[1, 2, 3]]]
        let valid = makeEXRFixture(width: 1, height: 1, compression: .none, channels: channels, rows: rows)
        #expect(throws: LoaderError.self) {
            _ = try EXRLoader().parse(valid.dropLast(4))
        }

        let pizChannels = [
            EXRTestChannel(name: "R", pixelType: 1), EXRTestChannel(name: "G", pixelType: 1),
            EXRTestChannel(name: "B", pixelType: 1),
        ]
        let piz = makeEXRFixture(width: 1, height: 1, compression: .piz, channels: pizChannels, rows: [[[1, 2, 3]]])
        #expect(throws: LoaderError.self) {
            _ = try EXRLoader().parse(piz)
        }

        let yOnly = [EXRTestChannel(name: "Z", pixelType: 1)]
        let badChannels = makeEXRFixture(width: 1, height: 1, compression: .none, channels: yOnly, rows: [[[1]]])
        #expect(throws: LoaderError.self) {
            _ = try EXRLoader().parse(badChannels)
        }
    }
}
