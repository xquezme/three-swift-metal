import CoreGraphics
import Foundation
import ImageIO
import ThreeTextures

enum GLTFContainer {
    static let binaryMagic: UInt32 = 0x4654_6C67
    static let jsonChunkType: UInt32 = 0x4E4F_534A
    static let binChunkType: UInt32 = 0x004E_4942

    struct Result {
        let json: [String: Any]
        let binaryChunk: Data?
    }

    static func parse(_ data: Data) throws -> Result {
        let bytes = [UInt8](data)
        guard !bytes.isEmpty else {
            throw GLTFError.malformedJSON("Input data is empty.")
        }

        if bytes.count >= 4, readUInt32(bytes, 0) == binaryMagic {
            return try parseGLB(bytes)
        }

        if looksLikeGLB(bytes) {
            throw GLTFError.invalidContainer("Unsupported glTF-Binary header.")
        }

        let json = try parseJSON(bytes)
        return Result(json: json, binaryChunk: nil)
    }

    private static func looksLikeGLB(_ bytes: [UInt8]) -> Bool {
        guard bytes.count >= 12 else { return false }
        let version = readUInt32(bytes, 4)
        let declaredLength = readUInt32(bytes, 8)
        if version == 1 || version == 2 { return true }
        return declaredLength == UInt32(truncatingIfNeeded: bytes.count)
    }

    private static func parseGLB(_ bytes: [UInt8]) throws -> Result {
        guard bytes.count >= 12 else {
            throw GLTFError.invalidContainer("Unexpected end of glTF-Binary data.")
        }

        let version = readUInt32(bytes, 4)
        guard version == 2 else {
            if version < 2 {
                throw GLTFError.unsupportedVersion("Legacy glTF-Binary version \(version) detected.")
            }
            throw GLTFError.unsupportedVersion("Unsupported glTF-Binary version \(version).")
        }

        let declaredLength = Int(readUInt32(bytes, 8))
        guard declaredLength >= 12, declaredLength <= bytes.count else {
            throw GLTFError.invalidContainer(
                "Truncated glTF-Binary data: declared length \(declaredLength) exceeds \(bytes.count) bytes."
            )
        }

        var jsonData: Data?
        var binaryData: Data?
        var offset = 12

        while offset < declaredLength {
            guard offset + 8 <= declaredLength else {
                throw GLTFError.invalidContainer("Truncated glTF-Binary chunk header.")
            }
            let chunkLength = Int(readUInt32(bytes, offset))
            let chunkType = readUInt32(bytes, offset + 4)
            offset += 8

            guard chunkLength % 4 == 0 else {
                throw GLTFError.invalidContainer("glTF-Binary chunk is not 4-byte aligned.")
            }
            guard offset + chunkLength <= declaredLength else {
                throw GLTFError.invalidContainer("Truncated glTF-Binary chunk data.")
            }

            let chunk = Data(bytes[offset..<(offset + chunkLength)])
            if chunkType == jsonChunkType, jsonData == nil {
                jsonData = chunk
            } else if chunkType == binChunkType, binaryData == nil {
                binaryData = chunk
            }
            offset += chunkLength
        }

        guard let jsonData else {
            throw GLTFError.invalidContainer("JSON content not found in glTF-Binary data.")
        }

        let json = try parseJSON([UInt8](jsonData))
        return Result(json: json, binaryChunk: binaryData)
    }

    private static func parseJSON(_ bytes: [UInt8]) throws -> [String: Any] {
        var end = bytes.count
        while end > 0,
            bytes[end - 1] == 0 || bytes[end - 1] == 0x20 || bytes[end - 1] == 0x0A || bytes[end - 1] == 0x0D
                || bytes[end - 1] == 0x09
        {
            end -= 1
        }
        let data = Data(bytes[0..<end])
        guard let text = String(data: data, encoding: .utf8) else {
            throw GLTFError.malformedJSON("glTF JSON is not valid UTF-8.")
        }
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            throw GLTFError.malformedJSON("glTF JSON is empty.")
        }

        let object: Any
        do {
            object = try JSONSerialization.jsonObject(with: Data(trimmed.utf8), options: [])
        } catch {
            throw GLTFError.malformedJSON("Unable to parse glTF JSON: \(error.localizedDescription)")
        }

        guard let json = object as? [String: Any] else {
            throw GLTFError.malformedJSON("glTF root JSON value must be an object.")
        }
        return json
    }

    static func decodeDataURI(_ uri: String, context: String) throws -> Data {
        guard uri.hasPrefix("data:") else {
            throw GLTFError.invalidData("\(context) is not a data URI.")
        }
        guard let comma = uri.firstIndex(of: ",") else {
            throw GLTFError.invalidData("\(context) data URI is missing a payload separator.")
        }
        let headerStart = uri.index(uri.startIndex, offsetBy: 5)
        let header = uri[headerStart..<comma].lowercased()
        let payload = String(uri[uri.index(after: comma)...])

        if header.contains(";base64") {
            guard let data = Data(base64Encoded: payload, options: .ignoreUnknownCharacters) else {
                throw GLTFError.invalidData("\(context) contains an invalid base64 payload.")
            }
            return data
        }

        guard let decoded = payload.removingPercentEncoding else {
            throw GLTFError.invalidData("\(context) contains an invalid percent-encoded payload.")
        }
        return Data(decoded.utf8)
    }

    static func decodeImage(_ data: Data, index: Int) throws -> ImageSource {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
            throw GLTFError.imageDecodingFailed("Image \(index) is not a readable image.")
        }
        guard let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
            throw GLTFError.imageDecodingFailed("Image \(index) could not be decoded.")
        }
        return ImageSource.cgImage(image)
    }

    static func readUInt32(_ bytes: [UInt8], _ offset: Int) -> UInt32 {
        UInt32(bytes[offset])
            | (UInt32(bytes[offset + 1]) << 8)
            | (UInt32(bytes[offset + 2]) << 16)
            | (UInt32(bytes[offset + 3]) << 24)
    }
}
