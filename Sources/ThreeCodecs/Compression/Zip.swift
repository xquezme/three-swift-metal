import Foundation

/// Metadata for one entry in a ZIP archive.
public struct ZipEntry: Sendable, Equatable {
    /// Entry path as recorded in the archive, decoded as UTF-8.
    public let path: String
    /// Uncompressed size in bytes reported by the central directory.
    public let uncompressedSize: Int
    /// Compressed size in bytes reported by the central directory.
    public let compressedSize: Int
    /// CRC-32 checksum of the uncompressed entry data.
    public let crc32: UInt32
    /// ZIP compression method: 0 for stored data or 8 for deflate data.
    public let compressionMethod: UInt16
}

/// Errors thrown while reading a ZIP archive.
public enum ZipError: Error, Equatable, Sendable {
    /// The archive ended before a required structure was complete.
    case truncated
    /// The end of central directory record is missing or inconsistent.
    case invalidEndOfCentralDirectory
    /// The central directory is malformed or does not match the end record.
    case invalidCentralDirectory
    /// A local file header is malformed or disagrees with the central directory.
    case invalidLocalHeader
    /// An entry uses a compression method other than stored or deflate.
    case unsupportedCompressionMethod(UInt16)
    /// The archive uses ZIP64 extensions, which are not supported.
    case unsupportedZip64
    /// The archive spans multiple disks.
    case unsupportedMultiDisk
    /// An entry is encrypted.
    case encryptedEntry
    /// An entry name is empty or is not valid UTF-8.
    case invalidFileName
    /// Compressed entry data could not be decoded.
    case invalidCompressedData
    /// Entry data does not match the CRC-32 recorded in the central directory.
    case checksumMismatch
    /// Entry data length does not match the size recorded in the central directory.
    case sizeMismatch
    /// No entry with the requested path exists in the archive.
    case entryNotFound(String)
}

/// Reader for ZIP archives containing stored and deflate-compressed entries.
public struct ZipArchive: Sendable {
    private struct Record: Sendable {
        let entry: ZipEntry
        let dataOffset: Int
    }

    /// Entries listed in the central directory, in archive order.
    public let entries: [ZipEntry]
    /// Archive comment decoded as UTF-8, replacing invalid byte sequences.
    public let comment: String

    private let bytes: [UInt8]
    private let records: [Record]

    /// Parses a ZIP archive from `data`.
    ///
    /// Reads the end of central directory record including its comment, every
    /// central directory entry, and each local file header. Throws `ZipError`
    /// when the archive is malformed, truncated, spans multiple disks, uses
    /// ZIP64 extensions, uses an unsupported compression method, or encrypts an
    /// entry.
    public init(data: Data) throws {
        let bytes = [UInt8](data)
        let count = bytes.count
        guard count >= 22 else { throw ZipError.truncated }

        let eocd: Int
        switch ZipArchive.findEndOfCentralDirectory(bytes) {
        case .found(let offset):
            eocd = offset
        case .truncated:
            throw ZipError.truncated
        case .malformed:
            throw ZipError.invalidEndOfCentralDirectory
        case .missing:
            if count >= 4 {
                let signature = zipUInt32(bytes, 0)
                if signature == 0x0403_4B50 || signature == 0x0201_4B50 {
                    throw ZipError.truncated
                }
            }
            throw ZipError.invalidEndOfCentralDirectory
        }
        let diskNumber = zipUInt16(bytes, eocd + 4)
        let centralDisk = zipUInt16(bytes, eocd + 6)
        let entriesOnDisk = zipUInt16(bytes, eocd + 8)
        let totalEntries = zipUInt16(bytes, eocd + 10)
        let centralSize = zipUInt32(bytes, eocd + 12)
        let centralOffset = zipUInt32(bytes, eocd + 16)
        let commentLength = Int(zipUInt16(bytes, eocd + 20))

        if diskNumber == 0xFFFF || centralDisk == 0xFFFF || entriesOnDisk == 0xFFFF
            || totalEntries == 0xFFFF || centralSize == 0xFFFF_FFFF || centralOffset == 0xFFFF_FFFF
        {
            throw ZipError.unsupportedZip64
        }
        if eocd >= 20, zipUInt32(bytes, eocd - 20) == 0x0706_4B50 {
            throw ZipError.unsupportedZip64
        }
        if diskNumber != 0 || centralDisk != 0 {
            throw ZipError.unsupportedMultiDisk
        }
        guard entriesOnDisk == totalEntries else {
            throw ZipError.invalidEndOfCentralDirectory
        }

        let commentStart = eocd + 22
        let comment = String(decoding: bytes[commentStart..<commentStart + commentLength], as: UTF8.self)

        let cdOffset = Int(centralOffset)
        let cdSize = Int(centralSize)
        guard cdOffset <= count, cdSize <= count - cdOffset else { throw ZipError.truncated }
        let cdEnd = cdOffset + cdSize
        guard cdEnd <= eocd else { throw ZipError.invalidCentralDirectory }

        var pending: [PendingEntry] = []
        var cursor = cdOffset
        for _ in 0..<totalEntries {
            guard cdEnd - cursor >= 46 else { throw ZipError.invalidCentralDirectory }
            guard zipUInt32(bytes, cursor) == 0x0201_4B50 else { throw ZipError.invalidCentralDirectory }

            let flags = zipUInt16(bytes, cursor + 8)
            let method = zipUInt16(bytes, cursor + 10)
            let crc = zipUInt32(bytes, cursor + 16)
            let compressedSize = zipUInt32(bytes, cursor + 20)
            let uncompressedSize = zipUInt32(bytes, cursor + 24)
            let nameLength = Int(zipUInt16(bytes, cursor + 28))
            let extraLength = Int(zipUInt16(bytes, cursor + 30))
            let entryCommentLength = Int(zipUInt16(bytes, cursor + 32))
            let startDisk = zipUInt16(bytes, cursor + 34)
            let localOffset = zipUInt32(bytes, cursor + 42)

            if startDisk == 0xFFFF || compressedSize == 0xFFFF_FFFF || uncompressedSize == 0xFFFF_FFFF
                || localOffset == 0xFFFF_FFFF
            {
                throw ZipError.unsupportedZip64
            }
            if startDisk != 0 {
                throw ZipError.unsupportedMultiDisk
            }
            if flags & 0x0001 != 0 {
                throw ZipError.encryptedEntry
            }
            guard method == 0 || method == 8 else {
                throw ZipError.unsupportedCompressionMethod(method)
            }

            let entryLength = 46 + nameLength + extraLength + entryCommentLength
            guard entryLength <= cdEnd - cursor else { throw ZipError.invalidCentralDirectory }

            let nameStart = cursor + 46
            let nameBytes = Array(bytes[nameStart..<nameStart + nameLength])
            let extraStart = nameStart + nameLength
            guard let hasZip64Extra = zipExtraContainsZip64(bytes, start: extraStart, length: extraLength) else {
                throw ZipError.invalidCentralDirectory
            }
            if hasZip64Extra {
                throw ZipError.unsupportedZip64
            }
            guard let path = String(bytes: nameBytes, encoding: .utf8), !path.isEmpty else {
                throw ZipError.invalidFileName
            }

            let entry = ZipEntry(
                path: path,
                uncompressedSize: Int(uncompressedSize),
                compressedSize: Int(compressedSize),
                crc32: crc,
                compressionMethod: method,
            )
            pending.append(PendingEntry(entry: entry, nameBytes: nameBytes, localOffset: Int(localOffset)))
            cursor += entryLength
        }
        guard cursor == cdEnd else { throw ZipError.invalidCentralDirectory }

        var records: [Record] = []
        records.reserveCapacity(pending.count)
        for item in pending {
            let offset = item.localOffset
            guard offset <= count else { throw ZipError.invalidLocalHeader }
            guard count - offset >= 30 else { throw ZipError.truncated }
            guard zipUInt32(bytes, offset) == 0x0403_4B50 else { throw ZipError.invalidLocalHeader }
            let localFlags = zipUInt16(bytes, offset + 6)
            if localFlags & 0x0001 != 0 {
                throw ZipError.encryptedEntry
            }
            guard zipUInt16(bytes, offset + 8) == item.entry.compressionMethod else {
                throw ZipError.invalidLocalHeader
            }
            let nameLength = Int(zipUInt16(bytes, offset + 26))
            let extraLength = Int(zipUInt16(bytes, offset + 28))
            guard nameLength == item.nameBytes.count else { throw ZipError.invalidLocalHeader }
            let headerLength = 30 + nameLength + extraLength
            guard headerLength <= count - offset else { throw ZipError.truncated }
            let localNameStart = offset + 30
            guard Array(bytes[localNameStart..<localNameStart + nameLength]) == item.nameBytes else {
                throw ZipError.invalidLocalHeader
            }
            let localExtraStart = localNameStart + nameLength
            guard let localZip64 = zipExtraContainsZip64(bytes, start: localExtraStart, length: extraLength) else {
                throw ZipError.invalidLocalHeader
            }
            if localZip64 {
                throw ZipError.unsupportedZip64
            }
            let dataOffset = localExtraStart + extraLength
            guard item.entry.compressedSize <= count - dataOffset else { throw ZipError.truncated }
            records.append(Record(entry: item.entry, dataOffset: dataOffset))
        }

        self.bytes = bytes
        self.records = records
        self.entries = records.map(\.entry)
        self.comment = comment
    }

    /// Returns true when the archive contains an entry at `path`.
    public func contains(_ path: String) -> Bool {
        records.contains { $0.entry.path == path }
    }

    /// Returns the decompressed and checksum-verified contents of the entry at `path`.
    ///
    /// Throws `ZipError.entryNotFound` when no matching entry exists. Throws
    /// `ZipError.invalidCompressedData`, `ZipError.sizeMismatch`, or
    /// `ZipError.checksumMismatch` when the entry cannot be decoded or fails
    /// validation.
    public func data(for path: String) throws -> Data {
        guard let record = records.first(where: { $0.entry.path == path }) else {
            throw ZipError.entryNotFound(path)
        }
        let start = record.dataOffset
        let end = start + record.entry.compressedSize
        let compressed = Data(bytes[start..<end])
        let output: Data
        switch record.entry.compressionMethod {
        case 0:
            output = compressed
        case 8:
            do {
                output = try Inflate.decompress(compressed, format: .deflate)
            } catch {
                throw ZipError.invalidCompressedData
            }
        default:
            throw ZipError.unsupportedCompressionMethod(record.entry.compressionMethod)
        }
        guard output.count == record.entry.uncompressedSize else { throw ZipError.sizeMismatch }
        guard CRC32.checksum(output) == record.entry.crc32 else { throw ZipError.checksumMismatch }
        return output
    }

    private struct PendingEntry {
        let entry: ZipEntry
        let nameBytes: [UInt8]
        let localOffset: Int
    }

    private enum EndOfCentralDirectoryLookup {
        case found(Int)
        case truncated
        case malformed
        case missing
    }

    private static func findEndOfCentralDirectory(_ bytes: [UInt8]) -> EndOfCentralDirectoryLookup {
        let count = bytes.count
        let lowerBound = max(0, count - 22 - 65_535)
        var candidate = count - 4
        var sawTruncatedRecord = false
        var sawMalformedRecord = false
        while candidate >= lowerBound {
            if bytes[candidate] == 0x50, bytes[candidate + 1] == 0x4B,
                bytes[candidate + 2] == 0x05, bytes[candidate + 3] == 0x06
            {
                if candidate + 22 > count {
                    sawTruncatedRecord = true
                    candidate -= 1
                    continue
                }
                let commentLength = Int(zipUInt16(bytes, candidate + 20))
                if candidate + 22 + commentLength == count {
                    return .found(candidate)
                }
                if candidate + 22 + commentLength > count {
                    sawTruncatedRecord = true
                } else {
                    sawMalformedRecord = true
                }
            }
            candidate -= 1
        }
        if sawTruncatedRecord { return .truncated }
        if sawMalformedRecord { return .malformed }
        return .missing
    }
}

private func zipUInt16(_ bytes: [UInt8], _ offset: Int) -> UInt16 {
    UInt16(bytes[offset]) | UInt16(bytes[offset + 1]) << 8
}

private func zipUInt32(_ bytes: [UInt8], _ offset: Int) -> UInt32 {
    UInt32(bytes[offset])
        | UInt32(bytes[offset + 1]) << 8
        | UInt32(bytes[offset + 2]) << 16
        | UInt32(bytes[offset + 3]) << 24
}

private func zipExtraContainsZip64(_ bytes: [UInt8], start: Int, length: Int) -> Bool? {
    var position = start
    let end = start + length
    while position < end {
        guard end - position >= 4 else { return nil }
        let fieldID = zipUInt16(bytes, position)
        let fieldSize = Int(zipUInt16(bytes, position + 2))
        guard fieldSize <= end - position - 4 else { return nil }
        if fieldID == 0x0001 {
            return true
        }
        position += 4 + fieldSize
    }
    return false
}
