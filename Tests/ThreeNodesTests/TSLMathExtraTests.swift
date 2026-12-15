import CoreGraphics
import Foundation
import Testing
import ThreeNodes

/// Tests TSL math helpers and edge cases.
@MainActor
@Suite("TSLMathExtra")
struct TSLMathExtraTests {
    @Test("hyperbolic and inverse hyperbolic functions")
    func hyperbolicFunctions() throws {
        let e = exp(CGFloat(1))
        let sinhOne = (e - 1 / e) / 2
        let coshOne = (e + 1 / e) / 2

        expectClose(try TSLTestGPU.float(sinh(float(0))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(sinh(float(1))), sinhOne, 1e-4)
        expectClose(try TSLTestGPU.float(cosh(float(0))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(cosh(float(1))), coshOne, 1e-4)
        expectClose(try TSLTestGPU.float(tanh(float(0))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(tanh(float(20))), 1, 1e-4)
        expectClose(try TSLTestGPU.float(tanh(float(-20))), -1, 1e-4)

        expectClose(try TSLTestGPU.float(asinh(float(sinhOne))), 1, 1e-4)
        expectClose(try TSLTestGPU.float(acosh(float(coshOne))), 1, 1e-4)
        expectClose(try TSLTestGPU.float(acosh(float(1))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(atanh(float(0))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(atanh(float(0.5))), log(CGFloat(3)) / 2, 1e-4)
    }

    @Test("power/root helpers and vector-reduction shorthands")
    func powerHelpersAndReductions() throws {
        expectClose(try TSLTestGPU.float(pow2(float(3))), 9, 1e-5)
        expectClose(try TSLTestGPU.float(pow3(float(3))), 27, 1e-4)
        expectClose(try TSLTestGPU.float(pow4(float(3))), 81, 1e-3)
        expectClose(try TSLTestGPU.float(pow2(float(-2))), 4, 1e-5)
        expectClose(try TSLTestGPU.float(cbrt(float(27))), 3, 1e-4)
        expectClose(try TSLTestGPU.float(cbrt(float(-27))), -3, 1e-4)
        expectClose(try TSLTestGPU.float(cbrt(float(0))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(lengthSq(vec3(3, 4, 0))), 25, 1e-4)
        expectClose(
            try TSLTestGPU.vector3(difference(vec3(1, 5, -3), vec3(4, 2, -3))),
            SIMD3<Double>(3, 3, 0),
            1e-5,
        )
    }

    @Test("all and any vector-to-scalar boolean reductions")
    func allAnyReductions() throws {
        let allTrue = vec3(1, 1, 1).greaterThan(vec3(0, 0, 0))
        let mixed = vec3(1, -1, 1).greaterThan(vec3(0, 0, 0))
        let allFalse = vec3(-1, -1, -1).greaterThan(vec3(0, 0, 0))

        expectClose(try TSLTestGPU.float(float(all(allTrue))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(float(all(mixed))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(float(any(mixed))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(float(any(allFalse))), 0, 1e-6)
    }
}
