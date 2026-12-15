import CoreGraphics
import Foundation
import Synchronization

/// A collection of math utility functions.
///
/// ```js
/// const clamped = THREE.MathUtils.clamp( 1.5, 0, 1 );
/// const radians = THREE.MathUtils.degToRad( 90 );
/// ```
///
/// ```swift
/// let clamped = MathUtils.clamp(1.5, 0, 1)
/// let radians = MathUtils.degToRad(90)
/// ```
public enum MathUtils: Sendable {
    /// The number of degrees in one radian.
    public static let RAD2DEG: CGFloat = 180 / .pi

    /// The number of radians in one degree.
    public static let DEG2RAD: CGFloat = .pi / 180

    /// Identifies the component storage used by the normalization helpers.
    ///
    /// ```js
    /// const normalized = THREE.MathUtils.normalize( 0.5, new Uint8Array() );
    /// ```
    ///
    /// ```swift
    /// let normalized = MathUtils.normalize(0.5, .uint8)
    /// ```
    public enum TypedArrayKind: Sendable, Hashable {
        case float32
        case float64
        case uint32
        case uint16
        case uint8
        case uint8Clamped
        case int32
        case int16
        case int8
    }

    /// Identifies the axis order used by `setQuaternionFromProperEuler(_:_:_:_:_:)`.
    ///
    /// ```js
    /// THREE.MathUtils.setQuaternionFromProperEuler( q, a, b, c, 'XYX' );
    /// ```
    ///
    /// ```swift
    /// MathUtils.setQuaternionFromProperEuler(&q, a, b, c, .xyx)
    /// ```
    public enum ProperEulerOrder: String, Sendable, Hashable {
        case xyx = "XYX"
        case yzy = "YZY"
        case zxz = "ZXZ"
        case xzx = "XZX"
        case yxy = "YXY"
        case zyz = "ZYZ"
    }

    private static let seed = Mutex<UInt32>(1_234_567)

    /// Generates a version 4 UUID string.
    public static func generateUUID() -> String {
        UUID().uuidString.lowercased()
    }

    /// Clamps the given value between min and max.
    @inlinable
    public static func clamp(_ value: CGFloat, _ min: CGFloat, _ max: CGFloat) -> CGFloat {
        Swift.max(min, Swift.min(max, value))
    }

    /// Computes the Euclidean modulo of the given parameters that is `( ( n % m ) + m ) % m`.
    @inlinable
    public static func euclideanModulo(_ n: CGFloat, _ m: CGFloat) -> CGFloat {
        ((n.truncatingRemainder(dividingBy: m)) + m).truncatingRemainder(dividingBy: m)
    }

    /// Performs a linear mapping from range `<a1, a2>` to range `<b1, b2>` for the given value.
    @inlinable
    public static func mapLinear(_ x: CGFloat, _ a1: CGFloat, _ a2: CGFloat, _ b1: CGFloat, _ b2: CGFloat) -> CGFloat {
        b1 + (x - a1) * (b2 - b1) / (a2 - a1)
    }

    /// Returns the percentage in the closed interval `[0, 1]` of the given value between start and end.
    @inlinable
    public static func inverseLerp(_ x: CGFloat, _ y: CGFloat, _ value: CGFloat) -> CGFloat {
        x != y ? (value - x) / (y - x) : 0
    }

    /// Returns a value linearly interpolated from two known points based on the given interval.
    @inlinable
    public static func lerp(_ x: CGFloat, _ y: CGFloat, _ t: CGFloat) -> CGFloat {
        (1 - t) * x + t * y
    }

    /// Smoothly interpolates a number from `x` to `y` toward a target using a frame-rate independent damping factor.
    @inlinable
    public static func damp(_ x: CGFloat, _ y: CGFloat, _ lambda: CGFloat, _ dt: CGFloat) -> CGFloat {
        lerp(x, y, 1 - exp(-lambda * dt))
    }

    /// Returns a value that alternates between `0` and the given `length`.
    @inlinable
    public static func pingpong(_ x: CGFloat, _ length: CGFloat = 1) -> CGFloat {
        length - abs(euclideanModulo(x, length * 2) - length)
    }

    /// Returns a smooth Hermite interpolation between `0` and `1` for the given range.
    @inlinable
    public static func smoothstep(_ x: CGFloat, _ min: CGFloat, _ max: CGFloat) -> CGFloat {
        if x <= min { return 0 }
        if x >= max { return 1 }
        let t = (x - min) / (max - min)
        return t * t * (3 - 2 * t)
    }

    /// Returns a smoother Hermite interpolation with zero first and second derivatives at the bounds.
    @inlinable
    public static func smootherstep(_ x: CGFloat, _ min: CGFloat, _ max: CGFloat) -> CGFloat {
        if x <= min { return 0 }
        if x >= max { return 1 }
        let t = (x - min) / (max - min)
        return t * t * t * (t * (t * 6 - 15) + 10)
    }

    /// Returns a random integer from the inclusive `<low, high>` interval.
    public static func randInt(_ low: Int, _ high: Int) -> Int {
        Int.random(in: low...high)
    }

    /// Returns a random float from the `<low, high>` interval.
    @inlinable
    public static func randFloat(_ low: CGFloat, _ high: CGFloat) -> CGFloat {
        low + CGFloat.random(in: 0..<1) * (high - low)
    }

    /// Returns a random float from the `<-range/2, range/2>` interval.
    @inlinable
    public static func randFloatSpread(_ range: CGFloat) -> CGFloat {
        range * (0.5 - CGFloat.random(in: 0..<1))
    }

    /// Returns a deterministic pseudo-random float in the interval `[0, 1]`.
    public static func seededRandom(_ s: Int? = nil) -> CGFloat {
        seed.withLock { state in
            if let s {
                state = UInt32(truncatingIfNeeded: s)
            }
            state = state &+ 0x6D2B_79F5
            var t = state
            t = (t ^ (t >> 15)) &* (t | 1)
            t = t ^ (t &+ ((t ^ (t >> 7)) &* (t | 61)))
            return CGFloat(t ^ (t >> 14)) / 4_294_967_296
        }
    }

    /// Converts degrees to radians.
    @inlinable
    public static func degToRad(_ degrees: CGFloat) -> CGFloat {
        degrees * DEG2RAD
    }

    /// Converts radians to degrees.
    @inlinable
    public static func radToDeg(_ radians: CGFloat) -> CGFloat {
        radians * RAD2DEG
    }

    /// Returns `true` if the given integer value is a power of two.
    public static func isPowerOfTwo(_ value: CGFloat) -> Bool {
        guard value > 0, value.isFinite, value.rounded(.towardZero) == value else { return false }
        return Double(value).bitPattern & 0x000F_FFFF_FFFF_FFFF == 0
    }

    /// Returns the smallest power of two that is greater than or equal to the given number.
    public static func ceilPowerOfTwo(_ value: CGFloat) -> CGFloat {
        pow(2, ceil(log2(value)))
    }

    /// Returns the largest power of two that is less than or equal to the given number.
    public static func floorPowerOfTwo(_ value: CGFloat) -> CGFloat {
        pow(2, floor(log2(value)))
    }

    /// Sets the given quaternion from intrinsic proper Euler angles in the given order.
    public static func setQuaternionFromProperEuler(
        _ q: inout Quaternion,
        _ a: CGFloat,
        _ b: CGFloat,
        _ c: CGFloat,
        _ order: ProperEulerOrder,
    ) {
        let c2 = cos(b / 2)
        let s2 = sin(b / 2)
        let c13 = cos((a + c) / 2)
        let s13 = sin((a + c) / 2)
        let c1_3 = cos((a - c) / 2)
        let s1_3 = sin((a - c) / 2)
        let c3_1 = cos((c - a) / 2)
        let s3_1 = sin((c - a) / 2)

        switch order {
        case .xyx:
            q.set(c2 * s13, s2 * c1_3, s2 * s1_3, c2 * c13)
        case .yzy:
            q.set(s2 * s1_3, c2 * s13, s2 * c1_3, c2 * c13)
        case .zxz:
            q.set(s2 * c1_3, s2 * s1_3, c2 * s13, c2 * c13)
        case .xzx:
            q.set(c2 * s13, s2 * s3_1, s2 * c3_1, c2 * c13)
        case .yxy:
            q.set(s2 * c3_1, c2 * s13, s2 * s3_1, c2 * c13)
        case .zyz:
            q.set(s2 * s3_1, s2 * c3_1, c2 * s13, c2 * c13)
        }
    }

    /// Returns the normalization factor for the given component kind, or `nil` for floating point storage.
    public static func getNormalizationScale(_ kind: TypedArrayKind) -> CGFloat? {
        switch kind {
        case .uint32: 4294967295.0
        case .uint16: 65535.0
        case .uint8, .uint8Clamped: 255.0
        case .int32: 2147483647.0
        case .int16: 32767.0
        case .int8: 127.0
        case .float32, .float64: nil
        }
    }

    /// Normalizes a floating point value to the range of the given component kind.
    public static func normalize(_ value: CGFloat, _ kind: TypedArrayKind) -> CGFloat {
        guard let scale = getNormalizationScale(kind) else { return value }
        return (value * scale + 0.5).rounded(.down)
    }

    /// Denormalizes a component value according to the given component kind.
    public static func denormalize(_ value: CGFloat, _ kind: TypedArrayKind) -> CGFloat {
        guard let scale = getNormalizationScale(kind) else { return value }
        return Swift.max(value / scale, -1.0)
    }
}
