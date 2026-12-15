import Foundation
import Testing
import ThreeMath
import ThreeNodes

/// Tests TSL color-space encoding and decoding on the Swift TSL backends.
@MainActor
@Suite("TSLColorSpace")
struct TSLColorSpaceTests {
    @Test("sRGBTransferEOTF decodes sRGB to linear")
    func eotfDecodesSRGBToLinear() throws {
        expectClose(
            try TSLTestGPU.vector3(sRGBTransferEOTF(vec3(0, 0, 0))),
            SIMD3<Double>(0, 0, 0),
            1e-6,
        )
        expectClose(
            try TSLTestGPU.vector3(sRGBTransferEOTF(vec3(1, 1, 1))),
            SIMD3<Double>(1, 1, 1),
            1e-4,
        )

        let low = SRGBToLinear(0.02)
        expectClose(
            try TSLTestGPU.vector3(sRGBTransferEOTF(vec3(0.02, 0.02, 0.02))),
            SIMD3<Double>(repeating: low),
            1e-6,
        )

        let mid = SRGBToLinear(0.5)
        expectClose(
            try TSLTestGPU.vector3(sRGBTransferEOTF(vec3(0.5, 0.5, 0.5))),
            SIMD3<Double>(repeating: mid),
            1e-4,
        )
        expectClose(
            try TSLTestGPU.vector3(sRGBTransferEOTF(vec3(0.5, 0.5, 0.5))),
            SIMD3<Double>(repeating: 0.21404114),
            1e-4,
        )
    }

    @Test("sRGBTransferOETF encodes linear to sRGB")
    func oetfEncodesLinearToSRGB() throws {
        expectClose(
            try TSLTestGPU.vector3(sRGBTransferOETF(vec3(0, 0, 0))),
            SIMD3<Double>(0, 0, 0),
            1e-6,
        )
        expectClose(
            try TSLTestGPU.vector3(sRGBTransferOETF(vec3(1, 1, 1))),
            SIMD3<Double>(1, 1, 1),
            1e-4,
        )

        let low = LinearToSRGB(0.001)
        expectClose(
            try TSLTestGPU.vector3(sRGBTransferOETF(vec3(0.001, 0.001, 0.001))),
            SIMD3<Double>(repeating: low),
            1e-6,
        )

        let mid = LinearToSRGB(0.21404114)
        expectClose(
            try TSLTestGPU.vector3(sRGBTransferOETF(vec3(0.21404114, 0.21404114, 0.21404114))),
            SIMD3<Double>(repeating: mid),
            1e-3,
        )
        expectClose(
            try TSLTestGPU.vector3(sRGBTransferOETF(vec3(0.21404114, 0.21404114, 0.21404114))),
            SIMD3<Double>(repeating: 0.5),
            1e-3,
        )
    }

    @Test("sRGB transfer functions select per component")
    func transferSelectionIsComponentwise() throws {
        let srgb = SIMD3<Double>(0.02, 0.5, 0.8)
        let linear = SIMD3<Double>(
            SRGBToLinear(srgb.x),
            SRGBToLinear(srgb.y),
            SRGBToLinear(srgb.z),
        )
        expectClose(
            try TSLTestGPU.vector3(
                sRGBTransferEOTF(vec3(srgb.x, srgb.y, srgb.z))
            ),
            linear,
            1e-4,
        )

        let encodedInput = SIMD3<Double>(0.001, 0.21404114, 0.8)
        let encoded = SIMD3<Double>(
            LinearToSRGB(encodedInput.x),
            LinearToSRGB(encodedInput.y),
            LinearToSRGB(encodedInput.z),
        )
        expectClose(
            try TSLTestGPU.vector3(
                sRGBTransferOETF(vec3(encodedInput.x, encodedInput.y, encodedInput.z))
            ),
            encoded,
            1e-4,
        )
    }

    @Test("sRGBTransferEOTF and sRGBTransferOETF are inverses")
    func transferRoundTrip() throws {
        let linear = SIMD3<Double>(0.02, 0.2140411, 0.8)
        let roundTrip = sRGBTransferEOTF(
            sRGBTransferOETF(vec3(linear.x, linear.y, linear.z))
        )
        expectClose(try TSLTestGPU.vector3(roundTrip), linear, 1e-3)
    }

    @Test("colorSpaceToWorking applies the sRGB EOTF")
    func convertsSRGBToWorkingSpace() throws {
        let color = vec4(0.5, 0.25, 0.75, 1)
        let expected = SIMD4<Double>(
            SRGBToLinear(0.5),
            SRGBToLinear(0.25),
            SRGBToLinear(0.75),
            1,
        )
        expectClose(
            try TSLTestGPU.vector4(colorSpaceToWorking(color, SRGBColorSpace)),
            expected,
            1e-5,
        )
    }

    @Test("workingToColorSpace applies the sRGB OETF")
    func convertsWorkingSpaceToSRGB() throws {
        let color = vec4(0.5, 0.25, 0.75, 1)
        let expected = SIMD4<Double>(
            LinearToSRGB(0.5),
            LinearToSRGB(0.25),
            LinearToSRGB(0.75),
            1,
        )
        expectClose(
            try TSLTestGPU.vector4(workingToColorSpace(color, SRGBColorSpace)),
            expected,
            1e-5,
        )
    }

    @Test("convertColorSpace matches colorSpaceToWorking for sRGB")
    func convertsSRGBToLinearSpace() throws {
        let color = vec4(0.9, 0.1, 0.4, 0.6)
        let converted = try TSLTestGPU.vector4(
            convertColorSpace(color, SRGBColorSpace, LinearSRGBColorSpace)
        )
        let working = try TSLTestGPU.vector4(colorSpaceToWorking(color, SRGBColorSpace))
        expectClose(converted, working, 1e-5)
        expectClose(
            converted,
            SIMD4<Double>(SRGBToLinear(0.9), SRGBToLinear(0.1), SRGBToLinear(0.4), 0.6),
            1e-5,
        )
    }

    @Test("colorSpaceToWorking and workingToColorSpace round-trip")
    func convertsColorSpaceRoundTrip() throws {
        let original = SIMD4<Double>(0.6, 0.3, 0.9, 1)
        let roundTripped = workingToColorSpace(
            colorSpaceToWorking(
                vec4(original.x, original.y, original.z, original.w),
                SRGBColorSpace,
            ),
            SRGBColorSpace,
        )
        expectClose(try TSLTestGPU.vector4(roundTripped), original, 1e-4)
    }

    @Test("converting between the same color space is the identity")
    func sameColorSpaceIdentity() throws {
        let color = vec4(0.2, 0.7, 0.5, 0.8)
        expectClose(
            try TSLTestGPU.vector4(convertColorSpace(color, SRGBColorSpace, SRGBColorSpace)),
            SIMD4<Double>(0.2, 0.7, 0.5, 0.8),
            1e-6,
        )
    }

    @Test("sRGB and linear round trip")
    func srgbLinearRoundTrip() throws {
        let srgb = vec3(0.5, 0.2, 0.8)
        let roundTrip = sRGBTransferOETF(sRGBTransferEOTF(srgb))
        expectClose(
            try TSLTestGPU.vector3(roundTrip),
            SIMD3<Double>(0.5, 0.2, 0.8),
            1e-4,
        )
    }

    @Test("sRGB and linear round trip fuzz")
    func srgbLinearRoundTripFuzz() throws {
        let fuzz = Fn("srgbFuzzMaxError", returnType: "float") { _, builder in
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
