import Foundation
import Testing
import ThreeCodecs

@Suite("KTX2 container")
struct KTX2Tests {
    @Test("valid container exposes header, levels, and key/value data")
    func validContainer() throws {
        let level0 = Data("level-zero-bytes".utf8)
        let level1 = Data("level-one".utf8)
        let keyValueData = Data("app\0ThreeSwift".utf8)
        var builder = KTX2Builder()
        builder.levels = [level0, level1]
        builder.kvd = keyValueData
        let file = try KTX2File(data: builder.build())

        #expect(file.header.vkFormat == 37)
        #expect(file.header.typeSize == 1)
        #expect(file.header.pixelWidth == 4)
        #expect(file.header.pixelHeight == 2)
        #expect(file.header.pixelDepth == 0)
        #expect(file.header.layerCount == 0)
        #expect(file.header.faceCount == 1)
        #expect(file.header.levelCount == 2)
        #expect(file.header.supercompressionScheme == 0)
        #expect(file.header.dfdByteOffset == 128)
        #expect(file.header.dfdByteLength == 4)
        #expect(file.header.kvdByteOffset == 132)
        #expect(file.header.kvdByteLength == UInt32(keyValueData.count))
        #expect(file.header.sgdByteOffset == 0)
        #expect(file.header.sgdByteLength == 0)
        #expect(file.levels == [level0, level1])
        #expect(file.keyValueData == keyValueData)
    }

    @Test("single level with empty optional sections")
    func singleLevelWithoutSections() throws {
        let payload = Data([0x01, 0x02, 0x03, 0x04])
        var builder = KTX2Builder()
        builder.levels = [payload]
        builder.dfd = Data()
        builder.kvd = Data()
        builder.sgd = Data()
        let file = try KTX2File(data: builder.build())

        #expect(file.header.levelCount == 1)
        #expect(file.header.dfdByteOffset == 0)
        #expect(file.header.dfdByteLength == 0)
        #expect(file.header.kvdByteOffset == 0)
        #expect(file.header.kvdByteLength == 0)
        #expect(file.header.sgdByteOffset == 0)
        #expect(file.header.sgdByteLength == 0)
        #expect(file.levels == [payload])
        #expect(file.keyValueData.isEmpty)
    }

    @Test("invalid identifier is rejected")
    func invalidIdentifier() throws {
        var bytes = [UInt8](try validBytes())
        bytes[0] ^= 0xFF
        #expect(throws: KTX2Error.invalidIdentifier) {
            try KTX2File(data: Data(bytes))
        }
    }

    @Test("truncated header is rejected")
    func truncatedHeader() throws {
        let valid = try validBytes()
        #expect(throws: KTX2Error.truncatedHeader) {
            try KTX2File(data: Data())
        }
        #expect(throws: KTX2Error.truncatedHeader) {
            try KTX2File(data: Data(valid.prefix(12)))
        }
        #expect(throws: KTX2Error.truncatedHeader) {
            try KTX2File(data: Data(valid.prefix(40)))
        }
    }

    @Test("truncated level index is rejected")
    func truncatedLevelIndex() throws {
        let valid = try validBytes()
        #expect(throws: KTX2Error.truncatedLevelIndex) {
            try KTX2File(data: Data(valid.prefix(80 + 24)))
        }
        var hugeLevelCount = [UInt8](valid)
        ktxWriteUInt32(UInt32.max, into: &hugeLevelCount, at: 40)
        #expect(throws: KTX2Error.truncatedLevelIndex) {
            try KTX2File(data: Data(hugeLevelCount))
        }
    }

    @Test("zero level count is invalid")
    func zeroLevelCount() {
        #expect(throws: KTX2Error.invalidHeader) {
            try KTX2File(data: KTX2Builder().build())
        }
    }

    @Test("out-of-bounds levels are rejected")
    func outOfBoundsLevels() throws {
        let valid = try validBytes()

        var pastEnd = [UInt8](valid)
        ktxWriteUInt64(UInt64(valid.count - 2), into: &pastEnd, at: 80)
        #expect(throws: KTX2Error.levelOutOfBounds(0)) {
            try KTX2File(data: Data(pastEnd))
        }

        var hugeLength = [UInt8](valid)
        ktxWriteUInt64(UInt64.max, into: &hugeLength, at: 80 + 8)
        #expect(throws: KTX2Error.levelOutOfBounds(0)) {
            try KTX2File(data: Data(hugeLength))
        }

        var secondPastEnd = [UInt8](valid)
        ktxWriteUInt64(UInt64(valid.count), into: &secondPastEnd, at: 80 + 24)
        #expect(throws: KTX2Error.levelOutOfBounds(1)) {
            try KTX2File(data: Data(secondPastEnd))
        }

        var insideHeader = [UInt8](valid)
        ktxWriteUInt64(16, into: &insideHeader, at: 80)
        #expect(throws: KTX2Error.levelOutOfBounds(0)) {
            try KTX2File(data: Data(insideHeader))
        }
    }

    @Test("sections outside the file are rejected")
    func outOfBoundsSections() throws {
        let valid = try validBytes()

        var badKVDLength = [UInt8](valid)
        ktxWriteUInt32(UInt32(valid.count), into: &badKVDLength, at: 60)
        #expect(throws: KTX2Error.sectionOutOfBounds) {
            try KTX2File(data: Data(badKVDLength))
        }

        var badSGDOffset = [UInt8](valid)
        ktxWriteUInt64(UInt64.max, into: &badSGDOffset, at: 64)
        #expect(throws: KTX2Error.sectionOutOfBounds) {
            try KTX2File(data: Data(badSGDOffset))
        }

        var overlappingDFD = [UInt8](valid)
        ktxWriteUInt32(0, into: &overlappingDFD, at: 48)
        #expect(throws: KTX2Error.sectionOutOfBounds) {
            try KTX2File(data: Data(overlappingDFD))
        }
    }

    private func validBytes() throws -> Data {
        var builder = KTX2Builder()
        builder.levels = [Data("level-zero-bytes".utf8), Data("level-one".utf8)]
        return builder.build()
    }
}

private struct KTX2Builder {
    var vkFormat: UInt32 = 37
    var typeSize: UInt32 = 1
    var pixelWidth: UInt32 = 4
    var pixelHeight: UInt32 = 2
    var pixelDepth: UInt32 = 0
    var layerCount: UInt32 = 0
    var faceCount: UInt32 = 1
    var supercompressionScheme: UInt32 = 0
    var levels: [Data] = []
    var dfd = Data([0x01, 0x02, 0x03, 0x04])
    var kvd = Data("app\0ThreeSwift".utf8)
    var sgd = Data()

    func build() -> Data {
        let tableEnd = 80 + levels.count * 24
        let dfdOffset = dfd.isEmpty ? 0 : tableEnd
        let kvdOffset = kvd.isEmpty ? 0 : tableEnd + dfd.count
        let sgdOffset = sgd.isEmpty ? 0 : tableEnd + dfd.count + kvd.count
        var dataOffset = tableEnd + dfd.count + kvd.count + sgd.count
        var levelOffsets: [Int] = []
        var levelData: [UInt8] = []

        for level in levels {
            let padding = (4 - dataOffset % 4) % 4
            levelData.append(contentsOf: repeatElement(UInt8(0), count: padding))
            dataOffset += padding
            levelOffsets.append(dataOffset)
            levelData.append(contentsOf: level)
            dataOffset += level.count
        }

        var bytes = KTX2Tests.identifier
        ktxAppendUInt32(vkFormat, to: &bytes)
        ktxAppendUInt32(typeSize, to: &bytes)
        ktxAppendUInt32(pixelWidth, to: &bytes)
        ktxAppendUInt32(pixelHeight, to: &bytes)
        ktxAppendUInt32(pixelDepth, to: &bytes)
        ktxAppendUInt32(layerCount, to: &bytes)
        ktxAppendUInt32(faceCount, to: &bytes)
        ktxAppendUInt32(UInt32(levels.count), to: &bytes)
        ktxAppendUInt32(supercompressionScheme, to: &bytes)
        ktxAppendUInt32(UInt32(dfdOffset), to: &bytes)
        ktxAppendUInt32(UInt32(dfd.count), to: &bytes)
        ktxAppendUInt32(UInt32(kvdOffset), to: &bytes)
        ktxAppendUInt32(UInt32(kvd.count), to: &bytes)
        ktxAppendUInt64(UInt64(sgdOffset), to: &bytes)
        ktxAppendUInt64(UInt64(sgd.count), to: &bytes)

        for index in levels.indices {
            let length = UInt64(levels[index].count)
            ktxAppendUInt64(UInt64(levelOffsets[index]), to: &bytes)
            ktxAppendUInt64(length, to: &bytes)
            ktxAppendUInt64(length, to: &bytes)
        }

        bytes.append(contentsOf: dfd)
        bytes.append(contentsOf: kvd)
        bytes.append(contentsOf: sgd)
        bytes.append(contentsOf: levelData)
        return Data(bytes)
    }
}

extension KTX2Tests {
    fileprivate static let identifier: [UInt8] = [
        0xAB, 0x4B, 0x54, 0x58, 0x20, 0x32, 0x30, 0xBB, 0x0D, 0x0A, 0x1A, 0x0A,
    ]
}

private func ktxAppendUInt32(_ value: UInt32, to bytes: inout [UInt8]) {
    bytes.append(UInt8(value & 0xFF))
    bytes.append(UInt8((value >> 8) & 0xFF))
    bytes.append(UInt8((value >> 16) & 0xFF))
    bytes.append(UInt8((value >> 24) & 0xFF))
}

private func ktxAppendUInt64(_ value: UInt64, to bytes: inout [UInt8]) {
    for index in 0..<8 {
        bytes.append(UInt8((value >> UInt64(index * 8)) & 0xFF))
    }
}

private func ktxWriteUInt32(_ value: UInt32, into bytes: inout [UInt8], at offset: Int) {
    bytes[offset] = UInt8(value & 0xFF)
    bytes[offset + 1] = UInt8((value >> 8) & 0xFF)
    bytes[offset + 2] = UInt8((value >> 16) & 0xFF)
    bytes[offset + 3] = UInt8((value >> 24) & 0xFF)
}

private func ktxWriteUInt64(_ value: UInt64, into bytes: inout [UInt8], at offset: Int) {
    for index in 0..<8 {
        bytes[offset + index] = UInt8((value >> UInt64(index * 8)) & 0xFF)
    }
}
