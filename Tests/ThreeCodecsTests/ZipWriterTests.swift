import Foundation
import Testing
import ThreeCodecs

@Suite("ZIP writer")
struct ZipWriterTests {
    @Test("stored entries round trip through ZipArchive")
    func roundTrip() throws {
        let payload = Data("hello usdz".utf8)
        let second = Data((0..<300).map { UInt8($0 % 251) })
        var writer = ZipWriter()
        try writer.addEntry("model.usda", payload)
        try writer.addEntry("textures/Texture_1.png", second)
        let archive = try writer.finalize()

        let reader = try ZipArchive(data: archive)
        #expect(reader.entries.map(\.path) == ["model.usda", "textures/Texture_1.png"])
        #expect(reader.entries.allSatisfy { $0.compressionMethod == 0 })
        #expect(reader.entries[0].crc32 == CRC32.checksum(payload))
        #expect(reader.entries[0].uncompressedSize == payload.count)
        #expect(try reader.data(for: "model.usda") == payload)
        #expect(try reader.data(for: "textures/Texture_1.png") == second)
    }

    @Test("entry data starts on the requested alignment")
    func alignment() throws {
        let first = Data("first".utf8)
        let second = Data(repeating: 0xAB, count: 13)
        var writer = ZipWriter()
        try writer.addEntry("model.usda", first, alignment: 64)
        try writer.addEntry("textures/Texture_1.png", second, alignment: 64)
        let archive = try writer.finalize()
        let bytes = [UInt8](archive)

        var offsets: [Int] = []
        for entry in try ZipArchive(data: archive).entries {
            let header = try #require(findLocalHeader(bytes, name: entry.path))
            let nameLength = Int(readUInt16(bytes, header + 26))
            let extraLength = Int(readUInt16(bytes, header + 28))
            offsets.append(header + 30 + nameLength + extraLength)
        }
        #expect(offsets.count == 2)
        #expect(offsets[0] % 64 == 0)
        #expect(offsets[1] % 64 == 0)
        #expect(Array(bytes[offsets[0]..<(offsets[0] + first.count)]) == Array(first))
        #expect(Array(bytes[offsets[1]..<(offsets[1] + second.count)]) == Array(second))

        let firstHeader = try #require(findLocalHeader(bytes, name: "model.usda"))
        let firstNameLength = Int(readUInt16(bytes, firstHeader + 26))
        #expect(readUInt16(bytes, firstHeader + 30 + firstNameLength) == 0x1986)
    }

    @Test("duplicate paths and invalid inputs are rejected")
    func invalidInputs() throws {
        var writer = ZipWriter()
        try writer.addEntry("a.txt", Data())
        #expect(throws: ZipWriteError.duplicatePath("a.txt")) {
            try writer.addEntry("a.txt", Data())
        }
        #expect(throws: ZipWriteError.invalidPath) {
            try writer.addEntry("", Data())
        }
        #expect(throws: ZipWriteError.invalidAlignment(0)) {
            try writer.addEntry("b.txt", Data(), alignment: 0)
        }
    }

    @Test("empty archive has a valid end record")
    func emptyArchive() throws {
        let archive = try ZipWriter().finalize()
        #expect(archive.count == 22)
        let reader = try ZipArchive(data: archive)
        #expect(reader.entries.isEmpty)
    }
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

private func findLocalHeader(_ bytes: [UInt8], name: String) -> Int? {
    let nameBytes = Array(name.utf8)
    var offset = 0
    while offset + 30 <= bytes.count {
        if readUInt32(bytes, offset) == 0x0403_4B50 {
            let nameLength = Int(readUInt16(bytes, offset + 26))
            let extraLength = Int(readUInt16(bytes, offset + 28))
            if offset + 30 + nameLength <= bytes.count {
                let candidate = Array(bytes[(offset + 30)..<(offset + 30 + nameLength)])
                if candidate == nameBytes { return offset }
            }
            let compressedSize = Int(readUInt32(bytes, offset + 18))
            offset += 30 + nameLength + extraLength + compressedSize
        } else {
            offset += 1
        }
    }
    return nil
}
