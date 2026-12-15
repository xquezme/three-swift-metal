import CoreGraphics
import Foundation

/// Utility functions for half-precision floating point data.
///
/// ```js
/// const bits = THREE.DataUtils.toHalfFloat( Math.PI );
/// const value = THREE.DataUtils.fromHalfFloat( bits );
/// ```
///
/// ```swift
/// let bits = DataUtils.toHalfFloat(CGFloat.pi)
/// let value = DataUtils.fromHalfFloat(bits)
/// ```
public enum DataUtils: Sendable {
    /// Returns the FP16 bit pattern for the given FP32 value.
    ///
    /// Values outside the finite half precision range are clamped to `-65504...65504`.
    public static func toHalfFloat(_ val: CGFloat) -> UInt16 {
        let clamped = MathUtils.clamp(val, -65504, 65504)
        let f = Float(clamped).bitPattern
        let sign = UInt16((f >> 16) & 0x8000)
        let mantissa = f & 0x007f_ffff
        let exponent = Int((f >> 23) & 0xff)
        let e = exponent - 127

        if e < -27 {
            return sign
        }

        if e < -14 {
            let base = UInt16(0x0400 >> (-e - 14))
            let shift = UInt32(-e - 1)
            return sign | base | UInt16(mantissa >> shift)
        }

        if e <= 15 {
            let base = UInt16((e + 15) << 10)
            return sign | base | UInt16(mantissa >> 13)
        }

        if e < 128 {
            return sign | 0x7c00
        }

        return sign | 0x7c00 | UInt16(mantissa >> 13)
    }

    /// Returns the FP32 value represented by the given FP16 bit pattern.
    public static func fromHalfFloat(_ val: UInt16) -> CGFloat {
        let sign = UInt32(val >> 15) << 31
        let exponent = Int((val >> 10) & 0x1f)
        let mantissa = UInt32(val & 0x3ff)

        if exponent == 0 {
            if mantissa == 0 {
                return CGFloat(Float(bitPattern: sign))
            }
            var m = mantissa
            var shift: UInt32 = 0
            while (m & 0x400) == 0 {
                m <<= 1
                shift += 1
            }
            let floatExponent = UInt32(127 - 15 - Int(shift) + 1) << 23
            return CGFloat(Float(bitPattern: sign | floatExponent | ((m & ~0x400) << 13)))
        }

        if exponent == 31 {
            return CGFloat(Float(bitPattern: sign | 0x7f80_0000 | (mantissa << 13)))
        }

        let floatExponent = UInt32(exponent + 112) << 23
        return CGFloat(Float(bitPattern: sign | floatExponent | (mantissa << 13)))
    }
}
