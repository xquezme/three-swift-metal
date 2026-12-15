import Foundation

/// Errors thrown while assembling a ZIP archive.
public enum ZipWriteError: Error, Equatable, Sendable {
    /// An entry path is empty.
    case invalidPath
    /// An entry with the same path was added more than once.
    case duplicatePath(String)
    /// An entry alignment is not a positive number.
    case invalidAlignment(Int)
    /// An entry or archive size does not fit in the 32-bit ZIP fields.
    case sizeOverflow
    /// The archive would contain more entries than the 16-bit count fields allow.
    case tooManyEntries
}

/// Writer for uncompressed ZIP archives.
///
/// Entries are stored without compression. Each entry may request an alignment
/// for the start of its file data; the writer uses a `0x1986` extra field with
/// zero padding in the local file header, matching the alignment scheme used by
/// USDZ packages. Timestamps are fixed so identical inputs produce identical
/// archives.
public struct ZipWriter: Sendable {
    private struct Entry: Sendable {
        let path: String
        let data: Data
        let alignment: Int
    }

    private var entries: [Entry] = []
    private var paths: Set<String> = []

    /// Creates an empty ZIP writer.
    public init() {}

    /// Number of entries added to the archive.
    public var entryCount: Int {
        entries.count
    }

    /// Adds an uncompressed entry.
    ///
    /// - Parameters:
    ///   - path: Entry path recorded in the archive. Must be non-empty.
    ///   - data: File contents.
    ///   - alignment: Required alignment of the first byte of `data` within the
    ///     final archive. Must be positive; `1` disables padding.
    public mutating func addEntry(_ path: String, _ data: Data, alignment: Int = 1) throws {
        guard !path.isEmpty else { throw ZipWriteError.invalidPath }
        guard alignment > 0 else { throw ZipWriteError.invalidAlignment(alignment) }
        guard !paths.contains(path) else { throw ZipWriteError.duplicatePath(path) }
        guard entries.count < Int(UInt16.max) else { throw ZipWriteError.tooManyEntries }
        guard data.count <= Int(UInt32.max) else { throw ZipWriteError.sizeOverflow }
        paths.insert(path)
        entries.append(Entry(path: path, data: data, alignment: alignment))
    }

    /// Builds the archive from the added entries, in insertion order.
    public func finalize() throws -> Data {
        var output = LittleEndianBytes()
        var directory: [CentralRecord] = []
        directory.reserveCapacity(entries.count)

        for entry in entries {
            let nameBytes = Array(entry.path.utf8)
            guard nameBytes.count <= Int(UInt16.max) else { throw ZipWriteError.invalidPath }
            guard output.count <= Int(UInt32.max) else { throw ZipWriteError.sizeOverflow }
            let localOffset = output.count
            let usesUTF8 = nameBytes.contains { $0 >= 0x80 }
            let flags: UInt16 = usesUTF8 ? 0x0800 : 0
            let versionNeeded: UInt16 = usesUTF8 ? 20 : 10

            let baseExtra = 4
            let headerEnd = localOffset + 30 + nameBytes.count
            let remainder = (headerEnd + baseExtra) % entry.alignment
            let padLength = remainder == 0 ? 0 : entry.alignment - remainder
            let extraLength = baseExtra + padLength
            guard headerEnd + extraLength <= Int(UInt32.max) else { throw ZipWriteError.sizeOverflow }
            let dataOffset = headerEnd + extraLength
            guard dataOffset % entry.alignment == 0 else { throw ZipWriteError.invalidAlignment(entry.alignment) }

            let crc = CRC32.checksum(entry.data)
            let size = UInt32(entry.data.count)

            output.append(UInt32(0x0403_4B50))
            output.append(versionNeeded)
            output.append(flags)
            output.append(UInt16(0))
            output.append(UInt16(0))
            output.append(UInt16(0x0021))
            output.append(crc)
            output.append(size)
            output.append(size)
            output.append(UInt16(nameBytes.count))
            output.append(UInt16(extraLength))
            output.append(nameBytes)
            output.append(UInt16(0x1986))
            output.append(UInt16(padLength))
            if padLength > 0 {
                output.append([UInt8](repeating: 0, count: padLength))
            }
            output.append([UInt8](entry.data))

            directory.append(
                CentralRecord(
                    nameBytes: nameBytes,
                    flags: flags,
                    versionNeeded: versionNeeded,
                    crc: crc,
                    size: size,
                    localOffset: UInt32(localOffset),
                )
            )
        }

        guard output.count <= Int(UInt32.max) else { throw ZipWriteError.sizeOverflow }
        let directoryOffset = output.count
        for record in directory {
            output.append(UInt32(0x0201_4B50))
            output.append(UInt16(20))
            output.append(record.versionNeeded)
            output.append(record.flags)
            output.append(UInt16(0))
            output.append(UInt16(0))
            output.append(UInt16(0x0021))
            output.append(record.crc)
            output.append(record.size)
            output.append(record.size)
            output.append(UInt16(record.nameBytes.count))
            output.append(UInt16(0))
            output.append(UInt16(0))
            output.append(UInt16(0))
            output.append(UInt16(0))
            output.append(UInt32(0))
            output.append(record.localOffset)
            output.append(record.nameBytes)
        }
        guard output.count <= Int(UInt32.max) else { throw ZipWriteError.sizeOverflow }
        let directorySize = output.count - directoryOffset
        let count = UInt16(directory.count)

        output.append(UInt32(0x0605_4B50))
        output.append(UInt16(0))
        output.append(UInt16(0))
        output.append(count)
        output.append(count)
        output.append(UInt32(directorySize))
        output.append(UInt32(directoryOffset))
        output.append(UInt16(0))
        return Data(output.bytes)
    }

    private struct CentralRecord: Sendable {
        let nameBytes: [UInt8]
        let flags: UInt16
        let versionNeeded: UInt16
        let crc: UInt32
        let size: UInt32
        let localOffset: UInt32
    }
}

private struct LittleEndianBytes: Sendable {
    var bytes: [UInt8] = []

    var count: Int { bytes.count }

    mutating func append(_ value: UInt8) {
        bytes.append(value)
    }

    mutating func append(_ value: UInt16) {
        bytes.append(UInt8(truncatingIfNeeded: value))
        bytes.append(UInt8(truncatingIfNeeded: value >> 8))
    }

    mutating func append(_ value: UInt32) {
        bytes.append(UInt8(truncatingIfNeeded: value))
        bytes.append(UInt8(truncatingIfNeeded: value >> 8))
        bytes.append(UInt8(truncatingIfNeeded: value >> 16))
        bytes.append(UInt8(truncatingIfNeeded: value >> 24))
    }

    mutating func append(_ value: [UInt8]) {
        bytes.append(contentsOf: value)
    }
}
