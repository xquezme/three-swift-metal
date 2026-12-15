import Foundation
import Testing
import ThreeCodecs

@Suite("ZIP archive")
struct ZipTests {
    @Test("central directory metadata and comment")
    func centralDirectoryMetadata() throws {
        let archive = try ZipArchive(data: ZipVectors.multiEntry)
        #expect(
            archive.entries.map(\.path) == [
                "assets/",
                "hello.txt",
                "nested/data.txt",
                "empty.txt",
                "notes/café.txt",
            ]
        )
        #expect(archive.comment == "ThreeSwift archive comment")

        let directory = archive.entries[0]
        #expect(directory.compressionMethod == 0)
        #expect(directory.uncompressedSize == 0)
        #expect(directory.compressedSize == 0)
        #expect(directory.crc32 == 0)

        let stored = archive.entries[1]
        #expect(stored.compressionMethod == 0)
        #expect(stored.uncompressedSize == ZipVectors.helloPayload.count)
        #expect(stored.compressedSize == ZipVectors.helloPayload.count)
        #expect(stored.crc32 == CRC32.checksum(ZipVectors.helloPayload))

        let deflated = archive.entries[2]
        #expect(deflated.compressionMethod == 8)
        #expect(deflated.uncompressedSize == ZipVectors.nestedPayload.count)
        #expect(deflated.compressedSize < deflated.uncompressedSize)
        #expect(deflated.crc32 == CRC32.checksum(ZipVectors.nestedPayload))

        #expect(archive.contains("assets/"))
        #expect(archive.contains("hello.txt"))
        #expect(archive.contains("notes/café.txt"))
        #expect(!archive.contains("missing.txt"))
    }

    @Test("stored and deflated entries decode")
    func decodeEntries() throws {
        let archive = try ZipArchive(data: ZipVectors.multiEntry)
        #expect(try archive.data(for: "assets/").isEmpty)
        #expect(try archive.data(for: "hello.txt") == ZipVectors.helloPayload)
        #expect(try archive.data(for: "nested/data.txt") == ZipVectors.nestedPayload)
        #expect(try archive.data(for: "empty.txt").isEmpty)
        #expect(try archive.data(for: "notes/café.txt") == ZipVectors.utf8Payload)
    }

    @Test("missing entry throws entryNotFound")
    func missingEntry() throws {
        let archive = try ZipArchive(data: ZipVectors.simpleZip)
        #expect(throws: ZipError.entryNotFound("missing.txt")) {
            try archive.data(for: "missing.txt")
        }
    }

    @Test("CRC mismatch is rejected")
    func checksumMismatch() throws {
        var corrupted = ZipVectors.multiEntry
        let range = try #require(corrupted.range(of: ZipVectors.helloPayload))
        corrupted[range.lowerBound] ^= 0xFF
        let archive = try ZipArchive(data: corrupted)
        #expect(throws: ZipError.checksumMismatch) {
            try archive.data(for: "hello.txt")
        }
    }

    @Test("truncated archives throw truncated")
    func truncatedArchive() {
        #expect(throws: ZipError.truncated) {
            try ZipArchive(data: Data())
        }
        var truncatedEOCD = ZipVectors.simpleZip
        truncatedEOCD.removeLast(2)
        #expect(throws: ZipError.truncated) {
            try ZipArchive(data: truncatedEOCD)
        }
        var truncatedComment = ZipVectors.multiEntry
        truncatedComment.removeLast(3)
        #expect(throws: ZipError.truncated) {
            try ZipArchive(data: truncatedComment)
        }
        #expect(throws: ZipError.truncated) {
            try ZipArchive(data: Data(ZipVectors.simpleZip.prefix(60)))
        }
    }

    @Test("unsupported compression method is rejected")
    func unsupportedMethod() {
        #expect(throws: ZipError.unsupportedCompressionMethod(12)) {
            try ZipArchive(data: ZipVectors.unsupportedMethod)
        }
    }

    @Test("ZIP64 archives are rejected")
    func zip64Rejected() {
        #expect(throws: ZipError.unsupportedZip64) {
            try ZipArchive(data: ZipVectors.zip64Sentinel)
        }
    }

    @Test("invalid UTF-8 names are rejected")
    func invalidName() {
        #expect(throws: ZipError.invalidFileName) {
            try ZipArchive(data: ZipVectors.invalidName)
        }
    }

    @Test("malformed central directory and local headers are rejected")
    func malformedHeaders() throws {
        var badCentral = ZipVectors.simpleZip
        let centralRange = try #require(badCentral.range(of: Data([0x50, 0x4B, 0x01, 0x02])))
        badCentral[centralRange.lowerBound] ^= 0xFF
        #expect(throws: ZipError.invalidCentralDirectory) {
            try ZipArchive(data: badCentral)
        }

        var badLocal = ZipVectors.simpleZip
        let localRange = try #require(badLocal.range(of: Data([0x50, 0x4B, 0x03, 0x04])))
        badLocal[localRange.lowerBound] ^= 0xFF
        #expect(throws: ZipError.invalidLocalHeader) {
            try ZipArchive(data: badLocal)
        }

        var badComment = ZipVectors.simpleZip
        badComment.append(0x00)
        #expect(throws: ZipError.invalidEndOfCentralDirectory) {
            try ZipArchive(data: badComment)
        }
    }
}

private enum ZipVectors {
    static let helloPayload = Data("Hello, ThreeSwift ZIP!\n".utf8)
    static let utf8Payload = Data("utf-8 name payload".utf8)
    static let nestedPayload = Data((String(repeating: "Pure Swift ZIP reader with deflate. ", count: 12) + "\n").utf8)

    static let multiEntry = decode(
        "UEsDBBQAAAAAAAAAIQAAAAAAAAAAAAAAAAAHAAAAYXNzZXRzL1BLAwQUAAAAAAAAACEAFT8oMBcAAAAXAAAACQAAAGhlbGxvLnR4dEhlbGxvLCBUaHJlZVN3aWZ0IFpJUCEKUEsDBBQAAAAIAAAAIQCGzUJILQAAALEBAAAPAAAAbmVzdGVkL2RhdGEudHh0CygtSlUILs9MK1GI8gxQKEpNTEktUijPLMlQSElNy0ksSdVTCBhVM2jUcAEAUEsDBBQAAAAAAAAAIQAAAAAAAAAAAAAAAAAJAAAAZW1wdHkudHh0UEsDBBQAAAgAAAAAIQAgAD0sEgAAABIAAAAPAAAAbm90ZXMvY2Fmw6kudHh0dXRmLTggbmFtZSBwYXlsb2FkUEsBAhQDFAAAAAAAAAAhAAAAAAAAAAAAAAAAAAcAAAAAAAAAAAAQAP1BAAAAAGFzc2V0cy9QSwECFAMUAAAAAAAAACEAFT8oMBcAAAAXAAAACQAAAAAAAAAAAAAAgAElAAAAaGVsbG8udHh0UEsBAhQDFAAAAAgAAAAhAIbNQkgtAAAAsQEAAA8AAAAAAAAAAAAAAIABYwAAAG5lc3RlZC9kYXRhLnR4dFBLAQIUAxQAAAAAAAAAIQAAAAAAAAAAAAAAAAAJAAAAAAAAAAAAAACAAb0AAABlbXB0eS50eHRQSwECFAMUAAAIAAAAACEAIAA9LBIAAAASAAAADwAAAAAAAAAAAAAAgAHkAAAAbm90ZXMvY2Fmw6kudHh0UEsFBgAAAAAFAAUAHQEAACMBAAAaAFRocmVlU3dpZnQgYXJjaGl2ZSBjb21tZW50"
    )
    static let simpleZip = decode(
        "UEsDBBQAAAAAAAAAIQDCQSQ1AwAAAAMAAAAKAAAAbWV0aG9kLnR4dGFiY1BLAQIUAxQAAAAAAAAAIQDCQSQ1AwAAAAMAAAAKAAAAAAAAAAAAAACAAQAAAABtZXRob2QudHh0UEsFBgAAAAABAAEAOAAAACsAAAAAAA=="
    )
    static let unsupportedMethod = decode(
        "UEsDBBQAAAAMAAAAIQDCQSQ1AwAAAAMAAAAKAAAAbWV0aG9kLnR4dGFiY1BLAQIUAxQAAAAMAAAAIQDCQSQ1AwAAAAMAAAAKAAAAAAAAAAAAAACAAQAAAABtZXRob2QudHh0UEsFBgAAAAABAAEAOAAAACsAAAAAAA=="
    )
    static let zip64Sentinel = decode(
        "UEsDBBQAAAAAAAAAIQDCQSQ1AwAAAAMAAAAKAAAAbWV0aG9kLnR4dGFiY1BLAQIUAxQAAAAAAAAAIQDCQSQ1AwAAAAMAAAAKAAAAAAAAAAAAAACAAQAAAABtZXRob2QudHh0UEsFBgAAAAABAP//OAAAACsAAAAAAA=="
    )
    static let invalidName = decode(
        "UEsDBBQAAAAAAAAAIQDCQSQ1AwAAAAMAAAAKAAAAbWV0aG9kLnR4dGFiY1BLAQIUAxQAAAAAAAAAIQDCQSQ1AwAAAAMAAAAKAAAAAAAAAAAAAACAAQAAAAD/ZXRob2QudHh0UEsFBgAAAAABAAEAOAAAACsAAAAAAA=="
    )

    private static func decode(_ base64: String) -> Data {
        Data(base64Encoded: base64, options: .ignoreUnknownCharacters)!
    }
}
