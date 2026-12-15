import CoreGraphics
import Foundation
import ThreeCodecs
import ThreeCore
import ThreeGeometries
import ThreeMath

/// Errors thrown by `SPZLoader`.
public enum SPZLoaderError: Error, LocalizedError, Sendable, Equatable {
    case invalidHeader
    case invalidMagic
    case unsupportedVersion(Int)
    case unsupportedSHDegree(Int)
    case invalidByteLength
    case unsupportedCompression

    public var errorDescription: String? {
        switch self {
        case .invalidHeader: return "SPZLoader: Invalid SPZ header."
        case .invalidMagic: return "SPZLoader: Invalid SPZ magic."
        case .unsupportedVersion(let version): return "SPZLoader: SPZ version \(version) is not supported."
        case .unsupportedSHDegree(let degree): return "SPZLoader: Unsupported spherical harmonics degree \(degree)."
        case .invalidByteLength: return "SPZLoader: Invalid SPZ byte length."
        case .unsupportedCompression: return "SPZLoader: Unsupported SPZ compression."
        }
    }
}

/// Loads compressed 3D Gaussian splat `.spz` files into geometry.
///
/// ```js
/// const loader = new SPZLoader();
/// const geometry = await loader.loadAsync( 'scene.spz' );
/// ```
///
/// ```swift
/// let loader = SPZLoader()
/// let geometry = try await loader.loadAsync("scene.spz")
/// ```
@MainActor
open class SPZLoader: Loader {
    public static let spzMagic: UInt32 = 0x5053_474E
    private static let maxSupportedSHDegree = 3
    private static let shDegreeToVectors = [0, 3, 8, 15, 24]
    private static let scaleLUT: [CGFloat] = (0..<256).map { exp(CGFloat($0) / 16 - 10) }
    private static let colorLut: [UInt8] = (0..<256).map { i in
        let value = ((CGFloat(i) / 255 - 0.5) * (GaussianSplatUtils.SH_C0 / 0.15) + 0.5) * 255
        return UInt8(max(0, min(255, value.rounded())))
    }

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Loads an SPZ file from a URL.
    public func load(
        _ url: String,
        _ onLoad: ((BufferGeometry) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        let fileLoader = FileLoader(manager)
        fileLoader.setPriority(priority)
        fileLoader.setCache(cache)
        fileLoader.setPath(path)
        fileLoader.setResponseType("arraybuffer")
        fileLoader.setRequestHeader(requestHeader)
        fileLoader.setCrossOrigin(crossOrigin)
        fileLoader.setWithCredentials(withCredentials)
        fileLoader.load(
            url,
            { payload in
                let data: Data?
                if let value = payload as? Data {
                    data = value
                } else if let value = payload as? TypedArray {
                    data = Data(value.toArray().map { UInt8(truncatingIfNeeded: Int($0)) })
                } else {
                    data = nil
                }
                guard let data else {
                    onError?(SPZLoaderError.invalidHeader)
                    self.manager.itemError(url)
                    return
                }
                do {
                    onLoad?(try self.parse(data))
                } catch {
                    onError?(error)
                    self.manager.itemError(url)
                }
            },
            onProgress,
            onError,
        )
    }

    open override func load(
        _ url: String,
        _ onLoad: ((Any) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        let onGeometry: ((BufferGeometry) -> Void)? = onLoad.map { handler in { geometry in handler(geometry) } }
        load(url, onGeometry, onProgress, onError)
    }

    /// Parses raw or gzip-compressed SPZ v1-v3 data.
    public func parse(_ data: Data) throws -> BufferGeometry {
        guard data.count >= 8 else { throw SPZLoaderError.invalidHeader }
        let bytes = [UInt8](data)
        let magic = UInt32(bytes[0]) | (UInt32(bytes[1]) << 8) | (UInt32(bytes[2]) << 16) | (UInt32(bytes[3]) << 24)
        var payload = bytes
        if magic == 0x5053_474E {
            let version =
                UInt32(bytes[4]) | (UInt32(bytes[5]) << 8) | (UInt32(bytes[6]) << 16) | (UInt32(bytes[7]) << 24)
            if version == 4 {
                throw SPZLoaderError.unsupportedCompression
            }
            return try parseRawSPZ(payload)
        }
        if bytes[0] == 0x1F && bytes[1] == 0x8B {
            payload = [UInt8](try Inflate.decompress(data, format: .gzip))
            guard payload.count >= 8 else { throw SPZLoaderError.invalidHeader }
            return try parseRawSPZ(payload)
        }
        throw SPZLoaderError.invalidMagic
    }

    private func parseRawSPZ(_ bytes: [UInt8]) throws -> BufferGeometry {
        guard bytes.count >= 16 else { throw SPZLoaderError.invalidHeader }
        func u32(_ offset: Int) -> UInt32 {
            UInt32(bytes[offset]) | (UInt32(bytes[offset + 1]) << 8) | (UInt32(bytes[offset + 2]) << 16)
                | (UInt32(bytes[offset + 3]) << 24)
        }
        let magic = u32(0)
        let version = Int(u32(4))
        let count = Int(u32(8))
        let storedShDegree = Int(bytes[12])
        let fractionalBits = Int(bytes[13])
        let flags = bytes[14]
        guard magic == SPZLoader.spzMagic else { throw SPZLoaderError.invalidMagic }
        guard version >= 1, version <= 3 else { throw SPZLoaderError.unsupportedVersion(version) }
        guard storedShDegree < SPZLoader.shDegreeToVectors.count else {
            throw SPZLoaderError.unsupportedSHDegree(storedShDegree)
        }
        let shDegree = min(storedShDegree, SPZLoader.maxSupportedSHDegree)
        let positionsSize = count * 3 * (version == 1 ? 2 : 3)
        let rotationsSize = count * (version == 3 ? 4 : 3)
        let shSize = count * (SPZLoader.shDegreeToVectors[safe: storedShDegree] ?? 0) * 3
        let lodSize = (flags & 0x80) != 0 ? count * 6 : 0
        let expectedSize = 16 + positionsSize + count + count * 3 + count * 3 + rotationsSize + shSize + lodSize
        guard bytes.count == expectedSize else { throw SPZLoaderError.invalidByteLength }
        var offset = 16
        let positions = Array(bytes[offset..<(offset + positionsSize)])
        offset += positionsSize
        let alphas = Array(bytes[offset..<(offset + count)])
        offset += count
        let colors = Array(bytes[offset..<(offset + count * 3)])
        offset += count * 3
        let scales = Array(bytes[offset..<(offset + count * 3)])
        offset += count * 3
        let rotations = Array(bytes[offset..<(offset + rotationsSize)])
        offset += rotationsSize
        let sphericalHarmonics = Array(bytes[offset..<(offset + shSize)])
        let centers = try readCenters(positions, count: count, version: version, fractionalBits: fractionalBits)
        var covariances = [CGFloat](repeating: 0, count: count * 6)
        let colorValues: [CGFloat] = { () -> [CGFloat] in
            var values = [CGFloat](repeating: 0, count: count * 4)
            for i in 0..<count {
                let i3 = i * 3
                let i4 = i * 4
                let sx = SPZLoader.scaleLUT[Int(scales[i3])]
                let sy = SPZLoader.scaleLUT[Int(scales[i3 + 1])]
                let sz = SPZLoader.scaleLUT[Int(scales[i3 + 2])]
                let quaternion: (CGFloat, CGFloat, CGFloat, CGFloat)
                if version >= 3 {
                    let r0 = UInt32(rotations[i * 4])
                    let r1 = UInt32(rotations[i * 4 + 1]) << 8
                    let r2 = UInt32(rotations[i * 4 + 2]) << 16
                    let r3 = UInt32(rotations[i * 4 + 3]) << 24
                    let packed = r0 | r1 | r2 | r3
                    quaternion = readSmallestThreeQuaternion(packed)
                } else {
                    let qx = CGFloat(rotations[i3]) / 127.5 - 1
                    let qy = CGFloat(rotations[i3 + 1]) / 127.5 - 1
                    let qz = CGFloat(rotations[i3 + 2]) / 127.5 - 1
                    quaternion = (qx, qy, qz, sqrt(max(0, 1 - qx * qx - qy * qy - qz * qz)))
                }
                GaussianSplatUtils.writeCovariance(
                    &covariances,
                    i * 6,
                    sx,
                    sy,
                    sz,
                    quaternion.0,
                    quaternion.1,
                    quaternion.2,
                    quaternion.3,
                )
                values[i4] = CGFloat(SPZLoader.colorLut[Int(colors[i3])])
                values[i4 + 1] = CGFloat(SPZLoader.colorLut[Int(colors[i3 + 1])])
                values[i4 + 2] = CGFloat(SPZLoader.colorLut[Int(colors[i3 + 2])])
                values[i4 + 3] = CGFloat(alphas[i])
            }
            return values
        }()
        var shBands: [String: [UInt32]] = [:]
        if shDegree > 0 {
            let sourceStride = (SPZLoader.shDegreeToVectors[safe: storedShDegree] ?? 0) * 3
            for band in 1...shDegree {
                let packed = GaussianSplatUtils.createPackedSphericalHarmonicsBand(count, band)
                var bandBytes = packed.bytes
                let components = GaussianSplatUtils.SH_BAND_COMPONENTS[band]
                for i in 0..<count {
                    let sourceOffset = i * sourceStride
                    let targetOffset = i * (GaussianSplatUtils.SH_BAND_WORDS[band] * 4)
                    for j in 0..<min(components, bandBytes.count - targetOffset) {
                        bandBytes[targetOffset + j] = sphericalHarmonics[sourceOffset + j]
                    }
                }
                shBands["sh\(band)"] = packed.packed
            }
        }
        return try GaussianSplatUtils.createGaussianSplatGeometry(centers, covariances, colorValues, shBands)
    }

    private func readCenters(_ bytes: [UInt8], count: Int, version: Int, fractionalBits: Int) throws -> [CGFloat] {
        var centers = [CGFloat](repeating: 0, count: count * 3)
        if version == 1 {
            for i in 0..<count {
                let base = i * 6
                for axis in 0..<3 {
                    let bits = UInt16(bytes[base + axis * 2]) | (UInt16(bytes[base + axis * 2 + 1]) << 8)
                    centers[i * 3 + axis] = CGFloat(Float16(bitPattern: bits))
                }
            }
            return centers
        }
        let fixedScale = 1 / CGFloat(1 << fractionalBits)
        for i in 0..<count {
            let base = i * 9
            for axis in 0..<3 {
                let offset = base + axis * 3
                let raw =
                    (Int32(bytes[offset]) << 8) | (Int32(bytes[offset + 1]) << 16) | (Int32(bytes[offset + 2]) << 24)
                centers[i * 3 + axis] = CGFloat(raw >> 8) * fixedScale
            }
        }
        return centers
    }

    private func readSmallestThreeQuaternion(_ packed: UInt32) -> (CGFloat, CGFloat, CGFloat, CGFloat) {
        let largestIndex = Int(packed >> 30)
        func component(_ value: UInt32) -> CGFloat {
            let magnitude = CGFloat(value & 511) / 511 * 0.70710678118
            return (value & 512) != 0 ? -magnitude : magnitude
        }
        let a = component(packed & 1023)
        let b = component((packed >> 10) & 1023)
        let c = component((packed >> 20) & 1023)
        var target: (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0)
        switch largestIndex {
        case 0:
            target.1 = c
            target.2 = b
            target.3 = a
        case 1:
            target.0 = c
            target.2 = b
            target.3 = a
        case 2:
            target.0 = c
            target.1 = b
            target.3 = a
        default:
            target.0 = c
            target.1 = b
            target.2 = a
        }
        let largest = sqrt(max(0, 1 - (a * a + b * b + c * c)))
        switch largestIndex {
        case 0: target.0 = largest
        case 1: target.1 = largest
        case 2: target.2 = largest
        default: target.3 = largest
        }
        return target
    }
}

extension Array {
    fileprivate subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
