import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath

/// Errors thrown by `NRRDLoader`.
public enum NRRDLoaderError: Error, LocalizedError, Sendable, Equatable {
    case invalidHeader
    case missingField(String)
    case invalidDimensions
    case unsupportedEncoding(String)
    case unsupportedType(String)
    case invalidData

    public var errorDescription: String? {
        switch self {
        case .invalidHeader: return "NRRDLoader: Invalid NRRD header."
        case .missingField(let field): return "NRRDLoader: Missing NRRD header field \(field)."
        case .invalidDimensions: return "NRRDLoader: Invalid NRRD dimensions."
        case .unsupportedEncoding(let encoding): return "NRRDLoader: Unsupported encoding \(encoding)."
        case .unsupportedType(let type): return "NRRDLoader: Unsupported NRRD data type \(type)."
        case .invalidData: return "NRRDLoader: Invalid NRRD data payload."
        }
    }
}

/// Loads NRRD medical volume files into `Volume` objects.
///
/// ```js
/// const loader = new NRRDLoader();
/// const volume = loader.parse( data );
/// ```
///
/// ```swift
/// let loader = NRRDLoader()
/// let volume = try loader.parse(data)
/// ```
@MainActor
open class NRRDLoader: Loader {
    /// Marks parsed volumes as segmentation volumes.
    public var segmentation: Bool = false

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Marks future parsed volumes as segmentation volumes.
    public func setSegmentation(_ segmentation: Bool) {
        self.segmentation = segmentation
    }

    /// Loads an NRRD file from a URL.
    public func load(
        _ url: String,
        _ onLoad: ((Volume) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        manager.itemStart(url)
        Task { @MainActor in
            do {
                let fullURL = path.isEmpty ? url : path + url
                guard let requestURL = URL(string: fullURL) else {
                    throw NRRDLoaderError.invalidData
                }
                let response = try await URLSession.shared.data(from: requestURL)
                onLoad?(try self.parse(response.0))
            } catch {
                onError?(error)
                self.manager.itemError(url)
            }
            self.manager.itemEnd(url)
        }
    }

    open override func load(
        _ url: String,
        _ onLoad: ((Any) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        let onVolume: ((Volume) -> Void)? = onLoad.map { handler in { volume in handler(volume) } }
        load(url, onVolume, onProgress, onError)
    }

    /// Parses NRRD bytes into a `Volume`.
    public func parse(_ data: Data) throws -> Volume {
        guard let headerEnd = findHeaderEnd(in: data) else {
            throw NRRDLoaderError.invalidHeader
        }
        let headerData = data.subdata(in: 0..<headerEnd)
        guard let headerText = String(data: headerData, encoding: .utf8) ?? String(data: headerData, encoding: .ascii)
        else {
            throw NRRDLoaderError.invalidHeader
        }
        let header = try parseHeader(headerText)
        let payloadStart = headerEnd + 2
        let payload = data.subdata(in: min(payloadStart, data.count)..<data.count)
        guard let sizes = header["sizes"]?.split(separator: " ").compactMap({ Int($0) }), sizes.count >= 3,
            sizes[0] > 0, sizes[1] > 0, sizes[2] > 0
        else {
            throw NRRDLoaderError.invalidDimensions
        }
        let typeName = header["type"] ?? ""
        let encoding = (header["encoding"] ?? "raw").lowercased()
        let littleEndian = (header["endian"] ?? "little").lowercased() != "big"
        let total = sizes[0] * sizes[1] * sizes[2]
        var values = [CGFloat](repeating: 0, count: total)
        switch encoding {
        case "raw":
            try decodeBinary(payload, into: &values, typeName: typeName, littleEndian: littleEndian)
        case "ascii", "txt", "text":
            guard let text = String(data: payload, encoding: .utf8) else {
                throw NRRDLoaderError.invalidData
            }
            let numbers = text.split(whereSeparator: { $0 == " " || $0 == "\n" || $0 == "\r" || $0 == "\t" }).compactMap
            { Double($0).map { CGFloat($0) } }
            guard numbers.count >= total else { throw NRRDLoaderError.invalidData }
            for index in 0..<total { values[index] = numbers[index] }
        default:
            throw NRRDLoaderError.unsupportedEncoding(encoding)
        }
        let array = TypedArray(kind: .float32, length: total)
        for (index, value) in values.enumerated() { array.setElement(at: index, value) }
        let volume = try Volume(
            xLength: sizes[0],
            yLength: sizes[1],
            zLength: sizes[2],
            type: typeName,
            data: array,
        )
        if let spacings = header["spacings"]?.split(separator: " ").compactMap({ Double($0).map { CGFloat($0) } }),
            spacings.count >= 3
        {
            volume.spacing = Array(spacings.prefix(3))
        }
        if let origin = header["space origin"]?.split(separator: " ").compactMap({ Double($0).map { CGFloat($0) } }),
            origin.count >= 3
        {
            volume.offset = Array(origin.prefix(3))
        }
        volume.segmentation = segmentation
        _ = volume.computeMinMax()
        return volume
    }

    private func findHeaderEnd(in data: Data) -> Int? {
        let bytes = [UInt8](data.prefix(4096))
        var index = 0
        while index + 1 < bytes.count {
            if bytes[index] == 0x0A && bytes[index + 1] == 0x0A {
                return index
            }
            index += 1
        }
        return nil
    }

    private func parseHeader(_ text: String) throws -> [String: String] {
        let lines = text.split(whereSeparator: { $0 == "\n" || $0 == "\r" })
        guard let first = lines.first, first.hasPrefix("NRRD") else {
            throw NRRDLoaderError.invalidHeader
        }
        var header: [String: String] = [:]
        for line in lines.dropFirst() {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty || trimmed.hasPrefix("#") { continue }
            let parts = trimmed.split(separator: ":", maxSplits: 1, omittingEmptySubsequences: false)
            guard parts.count == 2 else { continue }
            let key = parts[0].trimmingCharacters(in: .whitespaces).lowercased()
            let value = parts[1].trimmingCharacters(in: .whitespaces)
            if key == "data file" || key == "datafile" { continue }
            header[key] = value
        }
        return header
    }

    private func decodeBinary(
        _ payload: Data,
        into values: inout [CGFloat],
        typeName: String,
        littleEndian: Bool,
    ) throws {
        let bytes = [UInt8](payload)
        let order: [Int] = littleEndian ? Array(0..<8) : Array((0..<8).reversed())
        func readUInt(_ offset: Int, _ count: Int) -> UInt64 {
            var result: UInt64 = 0
            for i in 0..<count {
                result |= UInt64(bytes[offset + order[i]]) << UInt64(i * 8)
            }
            return result
        }
        let typeInfo: (size: Int, convert: (Int) -> CGFloat)
        switch typeName.lowercased() {
        case "uchar", "unsigned char", "uint8", "uint8_t":
            typeInfo = (1, { offset in CGFloat(bytes[offset]) })
        case "schar", "signed char", "int8", "int8_t":
            typeInfo = (1, { offset in CGFloat(Int8(bitPattern: bytes[offset])) })
        case "ushort", "unsigned short", "uint16", "uint16_t":
            typeInfo = (2, { offset in CGFloat(readUInt(offset, 2)) })
        case "sshort", "signed short", "short", "int16", "int16_t":
            typeInfo = (2, { offset in CGFloat(Int16(bitPattern: UInt16(readUInt(offset, 2)))) })
        case "uint", "unsigned int", "uint32", "uint32_t":
            typeInfo = (4, { offset in CGFloat(readUInt(offset, 4)) })
        case "sint", "signed int", "int", "int32", "int32_t":
            typeInfo = (4, { offset in CGFloat(Int32(bitPattern: UInt32(readUInt(offset, 4)))) })
        case "float":
            typeInfo = (4, { offset in CGFloat(Float32(bitPattern: UInt32(readUInt(offset, 4)))) })
        case "double":
            typeInfo = (8, { offset in CGFloat(Double(bitPattern: readUInt(offset, 8))) })
        default:
            throw NRRDLoaderError.unsupportedType(typeName)
        }
        let required = values.count * typeInfo.size
        guard bytes.count >= required else { throw NRRDLoaderError.invalidData }
        for index in 0..<values.count {
            values[index] = typeInfo.convert(index * typeInfo.size)
        }
    }
}
