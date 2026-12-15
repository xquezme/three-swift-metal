import Foundation
import Testing
import ThreeMath
import ThreeNodes

/// Tests core TSL expressions, relational operators, and color-space round trips on the Swift TSL backends.
@MainActor
@Suite("GPUTest parity")
struct GPUTestParityTests {
    @Test("sRGB <-> linear round trip")
    func srgbLinearRoundTrip() throws {
        let srgb = vec3(0.5, 0.2, 0.8)
        let roundTrip = sRGBTransferOETF(sRGBTransferEOTF(srgb))
        expectClose(
            try TSLTestGPU.vector3(roundTrip),
            SIMD3<Double>(0.5, 0.2, 0.8),
            1e-4,
        )
    }

    @Test("basic scalar and vector sanity checks")
    func scalarAndVectorSanity() throws {
        expectClose(try TSLTestGPU.float(float(1.0).add(1.0)), 2.0, 1e-6)
        let actual = try TSLTestGPU.vector3(vec3(100.0, 1.0, 0.01))
        let expected = SIMD3<Double>(100.1, 1.001, 0.0101)
        for index in 0..<3 {
            let tolerance = abs(expected[index]) * 0.01
            #expect(abs(actual[index] - expected[index]) <= tolerance)
        }
    }

    @Test("relational assertions")
    func relationalAssertions() throws {
        expectClose(try TSLTestGPU.float(float(float(5.0).greaterThan(float(3.0)))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(float(float(3.0).greaterThanEqual(float(3.0)))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(float(float(3.0).lessThan(float(5.0)))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(float(float(3.0).lessThanEqual(float(3.0)))), 1, 1e-6)
        expectClose(
            try TSLTestGPU.vector3(
                vec3(vec3(5.0, 6.0, 7.0).greaterThan(vec3(3.0, 3.0, 3.0)))
            ),
            SIMD3<Double>(1, 1, 1),
            1e-6,
        )
    }

    @Test("sRGB <-> linear round trip (fuzz, 256 random colors)")
    func srgbLinearRoundTripFuzz() throws {
        let fuzz = Fn("srgbFuzzMaxErrorParity", returnType: "float") { _, builder in
            let maxError = float(0).toVar("maxError")
            _ = builder.build(maxError, "float")
            let loop = Loop(256) { index, loopBuilder in
                let i = float(index)
                let srgb = vec3(
                    fract(sin(i.mul(12.9898)).mul(43758.5453)),
                    fract(sin(i.mul(78.233)).mul(43758.5453)),
                    fract(sin(i.mul(37.719)).mul(43758.5453)),
                )
                let roundTrip = sRGBTransferOETF(sRGBTransferEOTF(srgb))
                let difference = abs(roundTrip.sub(srgb))
                let error = difference.x.max(difference.y.max(difference.z))
                _ = loopBuilder.build(maxError.assign(maxError.max(error)), "void")
            }
            _ = builder.build(loop, "void")
            return maxError
        }
        let maxError = try TSLTestGPU.float(fuzz.call([]))
        #expect(maxError <= 1e-3)
    }
}
