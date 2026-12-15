import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMath

/// Packed high-order spherical harmonics coefficients for Gaussian splats.
///
/// ```js
/// const band = GaussianSplatUtils.createPackedSphericalHarmonicsBand( count, 1 );
/// ```
///
/// ```swift
/// let band = GaussianSplatUtils.createPackedSphericalHarmonicsBand(count, 1)
/// ```
@ThreeMemberwiseInit
public struct PackedSphericalHarmonicsBand: Sendable, Equatable {
    /// Packed 32-bit words containing four clamped-byte coefficients each.
    public var packed: [UInt32]
    /// Byte view of the packed words.
    public var bytes: [UInt8]
}

/// Shared helpers for decoding Gaussian splat geometry and covariance data.
///
/// ```js
/// const geometry = GaussianSplatUtils.createGaussianSplatGeometry( centers, covariances, colors );
/// ```
///
/// ```swift
/// let geometry = try GaussianSplatUtils.createGaussianSplatGeometry(centers, covariances, colors)
/// ```
@MainActor
public enum GaussianSplatUtils {
    /// The zero-order spherical harmonics constant.
    public static let SH_C0: CGFloat = 0.2820947917738781

    /// Number of higher-order spherical harmonics coefficients per band.
    public static let SH_BAND_COMPONENTS: [Int] = [0, 9, 15, 21]

    /// Packed 32-bit word counts per spherical harmonics band.
    public static let SH_BAND_WORDS: [Int] = [0, 3, 4, 6]

    /// Numerically stable logistic function.
    public static func sigmoid(_ value: CGFloat) -> CGFloat {
        1 / (1 + exp(-value))
    }

    /// Converts a zero-order spherical harmonics coefficient to linear color.
    public static func sh0ToLinear(_ coefficient: CGFloat) -> CGFloat {
        coefficient * SH_C0 + 0.5
    }

    /// Converts linear color to a zero-order spherical harmonics coefficient.
    public static func linearToSH0(_ color: CGFloat) -> CGFloat {
        (color - 0.5) / SH_C0
    }

    /// Writes clamped RGBA color bytes into the target array.
    public static func writeColorBytes(
        _ target: inout [CGFloat],
        _ offset: Int,
        _ r: CGFloat,
        _ g: CGFloat,
        _ b: CGFloat,
        _ a: CGFloat,
    ) {
        guard offset >= 0, offset + 3 < target.count else { return }
        target[offset] = r
        target[offset + 1] = g
        target[offset + 2] = b
        target[offset + 3] = a
    }

    /// Writes RGBA color bytes from zero-order spherical harmonics coefficients.
    public static func writeColorBytesFromSH0(
        _ target: inout [CGFloat],
        _ offset: Int,
        _ r: CGFloat,
        _ g: CGFloat,
        _ b: CGFloat,
        _ a: CGFloat,
    ) {
        writeColorBytes(
            &target,
            offset,
            sh0ToLinear(r) * 255,
            sh0ToLinear(g) * 255,
            sh0ToLinear(b) * 255,
            a * 255,
        )
    }

    /// Writes a symmetric 3×3 covariance matrix from scale and rotation components.
    public static func writeCovariance(
        _ target: inout [CGFloat],
        _ offset: Int,
        _ sx: CGFloat,
        _ sy: CGFloat,
        _ sz: CGFloat,
        _ qx: CGFloat,
        _ qy: CGFloat,
        _ qz: CGFloat,
        _ qw: CGFloat,
    ) {
        guard offset >= 0, offset + 5 < target.count else { return }
        var quaternion = Quaternion(qx, qy, qz, qw)
        quaternion.normalize()
        let scale = Vector3(sx, sy, sz)
        let zero = Vector3()
        var rotationScale = Matrix4()
        rotationScale.compose(zero, quaternion, scale)
        var covariance = Matrix3()
        covariance.setFromMatrix4(rotationScale)
        var transpose = covariance.clone()
        transpose.transpose()
        covariance.multiply(transpose)
        let elements = covariance.elements
        target[offset] = elements[0]
        target[offset + 1] = elements[3]
        target[offset + 2] = elements[6]
        target[offset + 3] = elements[4]
        target[offset + 4] = elements[7]
        target[offset + 5] = elements[8]
    }

    /// Creates a zero-filled packed spherical harmonics band.
    public static func createPackedSphericalHarmonicsBand(
        _ count: Int,
        _ degree: Int,
    ) -> PackedSphericalHarmonicsBand {
        let words = degree > 0 && degree < SH_BAND_WORDS.count ? SH_BAND_WORDS[degree] : 0
        let packed = [UInt32](repeating: 0x8080_8080, count: count * words)
        var bytes = [UInt8](repeating: 0, count: packed.count * 4)
        for (index, word) in packed.enumerated() {
            bytes[index * 4] = UInt8(word & 0xff)
            bytes[index * 4 + 1] = UInt8((word >> 8) & 0xff)
            bytes[index * 4 + 2] = UInt8((word >> 16) & 0xff)
            bytes[index * 4 + 3] = UInt8((word >> 24) & 0xff)
        }
        return PackedSphericalHarmonicsBand(packed: packed, bytes: bytes)
    }

    /// Creates a packed uint32 buffer attribute for a spherical harmonics band.
    public static func createSphericalHarmonicsAttribute(
        _ values: [UInt32],
        _ count: Int,
        _ degree: Int,
    ) throws -> BufferAttribute {
        guard degree > 0, degree < SH_BAND_WORDS.count else {
            throw LoaderError("GaussianSplatUtils: Invalid spherical harmonics band.")
        }
        let words = SH_BAND_WORDS[degree]
        guard values.count == count * words else {
            throw LoaderError("GaussianSplatUtils: Invalid sphericalHarmonics\(degree) packed length.")
        }
        return BufferAttribute(TypedArray.uint32(values), words, false)
    }

    /// Returns the highest contiguous spherical harmonics band degree on a geometry.
    public static func getSphericalHarmonicsDegree(_ geometry: BufferGeometry?) throws -> Int {
        guard let geometry, geometry.isBufferGeometry else { return 0 }
        var degree = 0
        for index in 1...3 {
            guard let attribute = geometry.getAttribute("sphericalHarmonics\(index)") as? BufferAttribute else {
                break
            }
            if attribute.itemSize != SH_BAND_WORDS[index] {
                throw LoaderError("getSphericalHarmonicsDegree: Invalid sphericalHarmonics\(index) itemSize.")
            }
            if attribute.array.kind != .uint32 {
                throw LoaderError(
                    "getSphericalHarmonicsDegree: sphericalHarmonics\(index) must use packed uint32 words."
                )
            }
            degree = index
        }
        if degree < 3 {
            for index in (degree + 1)...3 where geometry.getAttribute("sphericalHarmonics\(index)") != nil {
                throw LoaderError("getSphericalHarmonicsDegree: Spherical harmonics attributes must be contiguous.")
            }
        }
        if let position = geometry.getAttribute("position") as? BufferAttribute {
            if degree >= 1 {
                for index in 1...degree {
                    if let attribute = geometry.getAttribute("sphericalHarmonics\(index)") as? BufferAttribute,
                        attribute.count != position.count
                    {
                        throw LoaderError(
                            "getSphericalHarmonicsDegree: Spherical harmonics attribute counts must match position."
                        )
                    }
                }
            }
        }
        return degree
    }

    /// Creates a geometry with position, covariance, normalized color, and optional spherical harmonics attributes.
    public static func createGaussianSplatGeometry(
        _ centers: [CGFloat],
        _ covariances: [CGFloat],
        _ colors: [CGFloat],
        _ sphericalHarmonics: [String: [UInt32]] = [:],
    ) throws -> BufferGeometry {
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute(centers, 3))
        geometry.setAttribute("covariance", Float32BufferAttribute(covariances, 6))
        geometry.setAttribute("color", Uint8ClampedBufferAttribute(colors, 4, true))
        let count = centers.count / 3
        for index in 1...3 {
            if let values = sphericalHarmonics["sh\(index)"] ?? sphericalHarmonics["sphericalHarmonics\(index)"] {
                let attribute = try createSphericalHarmonicsAttribute(values, count, index)
                geometry.setAttribute("sphericalHarmonics\(index)", attribute)
            }
        }
        _ = try getSphericalHarmonicsDegree(geometry)
        geometry.computeBoundingBox()
        geometry.computeBoundingSphere()
        return geometry
    }
}
