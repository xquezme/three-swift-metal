import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// An error raised while loading or parsing an asset.
///
/// Three.js reports loader failures as `Error` instances with a message. This
/// value type keeps the same message-oriented behaviour while remaining
/// `Sendable` across loader tasks.
///
/// ```js
/// loader.load( 'missing.json', onLoad, onProgress, ( error ) => console.error( error.message ) );
/// ```
///
/// ```swift
/// loader.load("missing.json", onLoad, onProgress: nil) { error in
///     print(error.localizedDescription)
/// }
/// ```
@ThreeMemberwiseInit
public struct LoaderError: Error, LocalizedError, Sendable, Equatable {
    /// The human-readable error message.
    @ThreeInit(label: "_")
    public let message: String

    /// The localized description of the error.
    public var errorDescription: String? {
        message
    }
}

func loaderTypedArrayKind(_ name: String?) -> MathUtils.TypedArrayKind? {
    switch name {
    case "Float32Array":
        return .float32
    case "Float64Array":
        return .float64
    case "Uint32Array":
        return .uint32
    case "Uint16Array":
        return .uint16
    case "Uint8Array":
        return .uint8
    case "Uint8ClampedArray":
        return .uint8Clamped
    case "Int32Array":
        return .int32
    case "Int16Array":
        return .int16
    case "Int8Array":
        return .int8
    default:
        return nil
    }
}

func loaderElementSize(_ kind: MathUtils.TypedArrayKind) -> Int {
    switch kind {
    case .float64:
        return 8
    case .float32, .uint32, .int32:
        return 4
    case .uint16, .int16:
        return 2
    case .uint8, .uint8Clamped, .int8:
        return 1
    }
}

func loaderTypedArrayFromJSON(_ json: [String: Any], defaultKind: MathUtils.TypedArrayKind = .float32) -> TypedArray? {
    let kind = loaderTypedArrayKind(json["type"] as? String) ?? defaultKind
    guard let values = JSONSupport.floats(json["array"]) else { return nil }
    return TypedArray(values, kind: kind)
}

func loaderTypedArrayFromWords(_ words: [UInt32], kind: MathUtils.TypedArrayKind) -> TypedArray {
    var bytes: [UInt8] = []
    bytes.reserveCapacity(words.count * 4)
    for word in words {
        bytes.append(UInt8(truncatingIfNeeded: word))
        bytes.append(UInt8(truncatingIfNeeded: word >> 8))
        bytes.append(UInt8(truncatingIfNeeded: word >> 16))
        bytes.append(UInt8(truncatingIfNeeded: word >> 24))
    }

    let elementSize = loaderElementSize(kind)
    let count = bytes.count / elementSize
    var values = [CGFloat](repeating: 0, count: count)
    for index in 0..<count {
        let offset = index * elementSize
        switch kind {
        case .float32:
            let raw =
                UInt32(bytes[offset])
                | (UInt32(bytes[offset + 1]) << 8)
                | (UInt32(bytes[offset + 2]) << 16)
                | (UInt32(bytes[offset + 3]) << 24)
            values[index] = CGFloat(floatBits: raw)
        case .float64:
            var raw: UInt64 = 0
            for byteIndex in 0..<8 {
                raw |= UInt64(bytes[offset + byteIndex]) << UInt64(byteIndex * 8)
            }
            values[index] = CGFloat(Double(bitPattern: raw))
        case .uint32:
            let raw =
                UInt32(bytes[offset])
                | (UInt32(bytes[offset + 1]) << 8)
                | (UInt32(bytes[offset + 2]) << 16)
                | (UInt32(bytes[offset + 3]) << 24)
            values[index] = CGFloat(raw)
        case .int32:
            let raw =
                UInt32(bytes[offset])
                | (UInt32(bytes[offset + 1]) << 8)
                | (UInt32(bytes[offset + 2]) << 16)
                | (UInt32(bytes[offset + 3]) << 24)
            values[index] = CGFloat(Int32(bitPattern: raw))
        case .uint16:
            values[index] = CGFloat(UInt16(bytes[offset]) | (UInt16(bytes[offset + 1]) << 8))
        case .int16:
            let raw = UInt16(bytes[offset]) | (UInt16(bytes[offset + 1]) << 8)
            values[index] = CGFloat(Int16(bitPattern: raw))
        case .uint8, .uint8Clamped:
            values[index] = CGFloat(bytes[offset])
        case .int8:
            values[index] = CGFloat(Int8(bitPattern: bytes[offset]))
        }
    }
    return TypedArray(values, kind: kind)
}

struct FetchedResource: Sendable {
    let data: Data
    let expectedLength: Int?
}

enum LoaderNetworking {
    static func url(from resolved: String) -> URL? {
        if resolved.hasPrefix("file://") {
            if let url = URL(string: resolved) {
                return url
            }
            return URL(fileURLWithPath: String(resolved.dropFirst("file://".count)))
        }
        if resolved.contains("://") {
            return URL(string: resolved)
        }
        return URL(fileURLWithPath: resolved)
    }

    @concurrent static func fetchData(
        _ url: URL,
        requestHeader: [String: String],
        withCredentials: Bool,
        cache: String,
        priority: String,
    ) async throws -> FetchedResource {
        if url.isFileURL {
            do {
                let data = try Data(contentsOf: url)
                return FetchedResource(data: data, expectedLength: data.count)
            } catch {
                throw LoaderError("FileLoader: Unable to read \(url.path): \(error.localizedDescription)")
            }
        }

        var request = URLRequest(url: url)
        for (name, value) in requestHeader {
            request.setValue(value, forHTTPHeaderField: name)
        }
        request.cachePolicy = cachePolicy(for: cache)
        _ = withCredentials
        _ = priority

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch is CancellationError {
            throw CancellationError()
        } catch let error as URLError where error.code == .cancelled {
            throw CancellationError()
        } catch {
            throw LoaderError("FileLoader: Request for \(url.absoluteString) failed: \(error.localizedDescription)")
        }

        if let httpResponse = response as? HTTPURLResponse {
            guard (200...299).contains(httpResponse.statusCode) else {
                let headerLength =
                    httpResponse.value(forHTTPHeaderField: "X-File-Size")
                    ?? httpResponse.value(forHTTPHeaderField: "Content-Length")
                _ = headerLength
                throw LoaderError(
                    "FileLoader: Request for \(url.absoluteString) responded with \(httpResponse.statusCode)."
                )
            }
            let headerLength =
                httpResponse.value(forHTTPHeaderField: "X-File-Size")
                ?? httpResponse.value(forHTTPHeaderField: "Content-Length")
            let expected =
                headerLength.flatMap { Int($0) }
                ?? (response.expectedContentLength > 0 ? Int(response.expectedContentLength) : nil)
            return FetchedResource(data: data, expectedLength: expected)
        }

        let expected = response.expectedContentLength > 0 ? Int(response.expectedContentLength) : nil
        return FetchedResource(data: data, expectedLength: expected)
    }

    private nonisolated static func cachePolicy(for mode: String) -> URLRequest.CachePolicy {
        switch mode {
        case "no-store", "no-cache":
            return .reloadIgnoringLocalCacheData
        case "reload":
            return .reloadIgnoringLocalAndRemoteCacheData
        case "force-cache":
            return .returnCacheDataElseLoad
        default:
            return .useProtocolCachePolicy
        }
    }
}
