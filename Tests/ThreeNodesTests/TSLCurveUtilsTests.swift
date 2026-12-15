import CoreGraphics
import Foundation
import Testing
import ThreeNodes

/// Tests TSL curve utilities and cube-root calculations.
@MainActor
@Suite("TSLCurveUtils")
struct TSLCurveUtilsTests {
    @Test("parabola maps [0,1] corners to 0 and the center to 1")
    func parabolaCurve() throws {
        expectClose(try TSLTestGPU.float(parabola(float(0), float(1))), 0, 1e-5)
        expectClose(try TSLTestGPU.float(parabola(float(1), float(1))), 0, 1e-5)
        expectClose(try TSLTestGPU.float(parabola(float(0.5), float(1))), 1, 1e-5)

        let p25k1: CGFloat = 0.75
        let p25k2: CGFloat = 0.5625
        expectClose(try TSLTestGPU.float(parabola(float(0.25), float(1))), p25k1, 1e-5)
        expectClose(try TSLTestGPU.float(parabola(float(0.25), float(2))), p25k2, 1e-5)
    }

    @Test("oscillators at known phases")
    func oscillators() throws {
        let sineAtZero: CGFloat = 0
        expectClose(try TSLTestGPU.float(oscSine(float(0))), sineAtZero, 1e-4)
        expectClose(try TSLTestGPU.float(oscSine(float(0.5))), 1, 1e-4)
        expectClose(try TSLTestGPU.float(oscSine(float(0))), 0, 1e-4)

        expectClose(try TSLTestGPU.float(oscSquare(float(0.2))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(oscSquare(float(0.8))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(oscSquare(float(1.2))), 0, 1e-6)

        expectClose(try TSLTestGPU.float(oscTriangle(float(0))), 0, 1e-5)
        expectClose(try TSLTestGPU.float(oscTriangle(float(0.5))), 1, 1e-5)
        expectClose(try TSLTestGPU.float(oscTriangle(float(0.25))), 0.5, 1e-4)

        expectClose(try TSLTestGPU.float(oscSawtooth(float(0.3))), 0.3, 1e-5)
        expectClose(try TSLTestGPU.float(oscSawtooth(float(1.3))), 0.3, 1e-5)
    }

    @Test("float bit reinterpretation rounds trip and matches IEEE-754 patterns")
    func bitReinterpretationCasts() throws {
        expectClose(try TSLTestGPU.float(floatBitsToInt(float(1.0))), 1_065_353_216, 1)
        expectClose(try TSLTestGPU.float(floatBitsToUint(float(1.0))), 1_065_353_216, 1)
        expectClose(try TSLTestGPU.float(floatBitsToInt(float(-2.0))), -1_073_741_824, 1)
        expectClose(
            try TSLTestGPU.float(intBitsToFloat(floatBitsToInt(float(3.140625)))),
            3.140625,
            1e-5,
        )
        expectClose(
            try TSLTestGPU.float(uintBitsToFloat(floatBitsToUint(float(-7.5)))),
            -7.5,
            1e-5,
        )
    }

    @Test("cbrt matches the signed cube root")
    func cbrtValues() throws {
        expectClose(try TSLTestGPU.float(cbrt(float(8))), 2, 1e-4)
        expectClose(try TSLTestGPU.float(cbrt(float(-8))), -2, 1e-4)
        expectClose(try TSLTestGPU.float(cbrt(float(0))), 0, 1e-6)
    }
}
