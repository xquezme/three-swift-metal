import CoreGraphics
import Foundation
import Testing
import ThreeMath
import ThreeNodes

/// Tests TSL math operators and functions.
@MainActor
@Suite("TSLMath")
struct TSLMathTests {
    @Test("trigonometric functions at known angles")
    func trigonometricFunctions() throws {
        expectClose(try TSLTestGPU.float(sin(float(0))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(sin(float(CGFloat.pi / 2))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(sin(float(CGFloat.pi))), 0, 1e-5)
        expectClose(try TSLTestGPU.float(cos(float(0))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(cos(float(CGFloat.pi))), -1, 1e-6)
        expectClose(try TSLTestGPU.float(cos(float(CGFloat.pi / 3))), 0.5, 1e-5)
        expectClose(try TSLTestGPU.float(tan(float(CGFloat.pi / 4))), 1, 1e-5)
        expectClose(try TSLTestGPU.float(tan(float(0))), 0, 1e-6)
    }

    @Test("inverse trigonometric functions at domain boundaries")
    func inverseTrigonometricFunctions() throws {
        expectClose(try TSLTestGPU.float(asin(float(1))), CGFloat.pi / 2, 1e-5)
        expectClose(try TSLTestGPU.float(asin(float(-1))), -CGFloat.pi / 2, 1e-5)
        expectClose(try TSLTestGPU.float(asin(float(0))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(acos(float(1))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(acos(float(-1))), CGFloat.pi, 1e-5)
        expectClose(try TSLTestGPU.float(acos(float(0))), CGFloat.pi / 2, 1e-5)
    }

    @Test("atan2-style quadrant handling")
    func atanQuadrants() throws {
        let cases: [(CGFloat, CGFloat)] = [
            (1, 1), (1, -1), (-1, -1), (-1, 1),
            (0, 1), (1, 0), (0, -1), (-1, 0),
        ]
        for (y, x) in cases {
            let expected = atan2(y, x)
            expectClose(try TSLTestGPU.float(atan(float(y), float(x))), expected, 1e-5)
        }
    }

    @Test("exponential and logarithmic functions")
    func exponentialAndLogarithmicFunctions() throws {
        expectClose(try TSLTestGPU.float(exp(float(0))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(exp(float(1))), exp(CGFloat(1)), 1e-4)
        expectClose(try TSLTestGPU.float(log(float(1))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(log(float(exp(CGFloat(1))))), 1, 1e-5)
        expectClose(try TSLTestGPU.float(log2(float(8))), 3, 1e-5)
        expectClose(try TSLTestGPU.float(exp2(float(3))), 8, 1e-4)
        expectClose(try TSLTestGPU.float(sqrt(float(4))), 2, 1e-6)
        expectClose(try TSLTestGPU.float(sqrt(float(0))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(inverseSqrt(float(4))), 0.5, 1e-5)
        expectClose(try TSLTestGPU.float(inverseSqrt(float(0.25))), 2, 1e-4)
        expectClose(try TSLTestGPU.float(pow(float(2), float(10))), 1024, 1e-2)
        expectClose(try TSLTestGPU.float(pow(float(2), float(0))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(pow(float(0), float(5))), 0, 1e-6)
    }

    @Test("rounding functions at negative and fractional edge values")
    func roundingFunctions() throws {
        expectClose(try TSLTestGPU.float(floor(float(-1.5))), -2, 1e-6)
        expectClose(try TSLTestGPU.float(floor(float(1.5))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(ceil(float(-1.5))), -1, 1e-6)
        expectClose(try TSLTestGPU.float(ceil(float(1.5))), 2, 1e-6)
        expectClose(try TSLTestGPU.float(trunc(float(-1.9))), -1, 1e-6)
        expectClose(try TSLTestGPU.float(trunc(float(1.9))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(fract(float(-1.5))), 0.5, 1e-5)
        expectClose(try TSLTestGPU.float(fract(float(2.25))), 0.25, 1e-5)
        expectClose(try TSLTestGPU.float(round(float(2.4))), 2, 1e-6)
        expectClose(try TSLTestGPU.float(round(float(2.6))), 3, 1e-6)
        expectClose(try TSLTestGPU.float(round(float(-2.4))), -2, 1e-6)
        expectClose(try TSLTestGPU.float(round(float(-2.6))), -3, 1e-6)
    }

    @Test("sign and abs at zero and negative values")
    func signAndAbs() throws {
        expectClose(try TSLTestGPU.float(sign(float(0))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(sign(float(-5))), -1, 1e-6)
        expectClose(try TSLTestGPU.float(sign(float(5))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(abs(float(-3.5))), 3.5, 1e-6)
        expectClose(try TSLTestGPU.float(abs(float(0))), 0, 1e-6)
    }

    @Test("min, max, clamp, and saturate")
    func minMaxClampSaturate() throws {
        expectClose(try TSLTestGPU.float(min(float(3), float(1))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(max(float(3), float(1))), 3, 1e-6)
        expectClose(try TSLTestGPU.float(clamp(float(5), float(0), float(1))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(clamp(float(-5), float(0), float(1))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(clamp(float(0.5), float(0), float(1))), 0.5, 1e-6)
        expectClose(try TSLTestGPU.float(saturate(float(-5))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(saturate(float(5))), 1, 1e-6)
    }

    @Test("mix, step, and smoothstep")
    func mixStepSmoothstep() throws {
        expectClose(try TSLTestGPU.float(mix(float(0), float(10), float(0.3))), 3, 1e-5)
        expectClose(try TSLTestGPU.float(mix(float(0), float(10), float(1.5))), 15, 1e-4)
        expectClose(try TSLTestGPU.float(mix(float(0), float(10), float(-0.5))), -5, 1e-4)
        expectClose(try TSLTestGPU.float(smoothstep(float(0), float(1), float(0.5))), 0.5, 1e-5)
        expectClose(try TSLTestGPU.float(smoothstep(float(0), float(1), float(-1))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(smoothstep(float(0), float(1), float(2))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(step(float(0.5), float(0.3))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(step(float(0.5), float(0.7))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(step(float(0.5), float(0.5))), 1, 1e-6)
    }

    @Test("reciprocal, degrees/radians, and constants")
    func reciprocalAndAngles() throws {
        expectClose(try TSLTestGPU.float(reciprocal(float(4))), 0.25, 1e-5)
        expectClose(try TSLTestGPU.float(reciprocal(float(0.25))), 4, 1e-4)
        expectClose(try TSLTestGPU.float(degrees(float(CGFloat.pi))), 180, 1e-3)
        expectClose(try TSLTestGPU.float(radians(float(180))), CGFloat.pi, 1e-5)
        expectClose(try TSLTestGPU.float(TSL.PI), CGFloat.pi, 1e-6)
        expectClose(try TSLTestGPU.float(TSL.HALF_PI), CGFloat.pi / 2, 1e-6)
        expectClose(try TSLTestGPU.float(TSL.TWO_PI), CGFloat.pi * 2, 1e-5)
    }

    @Test("mod: integer truncated and float floored semantics diverge on negative operands")
    func modSemantics() throws {
        expectClose(try TSLTestGPU.float(mod(float(-5).toVar(), float(3).toVar())), 1, 1e-5)
        expectClose(try TSLTestGPU.float(mod(float(5).toVar(), float(-3).toVar())), -1, 1e-5)
        expectClose(try TSLTestGPU.float(mod(int(-5).toVar(), int(3).toVar())), -2, 1e-6)
        expectClose(try TSLTestGPU.float(mod(int(5).toVar(), int(-3).toVar())), 2, 1e-6)
        expectClose(try TSLTestGPU.float(mod(float(5).toVar(), float(3).toVar())), 2, 1e-5)
        expectClose(try TSLTestGPU.float(mod(int(5).toVar(), int(3).toVar())), 2, 1e-6)
    }

    @Test("uint/int/float type-cast round trips")
    func typeCastRoundTrips() throws {
        expectClose(try TSLTestGPU.float(uint(int(5)).toInt()), 5, 1e-6)
        expectClose(try TSLTestGPU.float(float(int(7))), 7, 1e-6)
        expectClose(try TSLTestGPU.float(int(float(7.9).toVar())), 7, 1e-6)
        expectClose(try TSLTestGPU.float(int(float(-7.9).toVar())), -7, 1e-6)
    }

    private func mod(_ a: Node, _ b: Node) -> Node {
        a.mod(b)
    }
}
