import CoreGraphics
import Foundation
import Testing
import ThreeMath
import ThreeNodes

/// Tests TSL color adjustment calculations on the Swift TSL backends.
@MainActor
@Suite("TSLColorAdjustment")
struct TSLColorAdjustmentTests {
    private let rec709 = (0.2126, 0.7152, 0.0722)

    @Test("luminance matches hand-computed Rec.709 dot product")
    func computesLuminance() throws {
        let coefficients = vec3(0.2126, 0.7152, 0.0722)
        expectClose(try TSLTestGPU.float(luminance(vec3(1, 0, 0), coefficients)), 0.2126, 1e-5)
        expectClose(try TSLTestGPU.float(luminance(vec3(0, 1, 0), coefficients)), 0.7152, 1e-5)
        expectClose(try TSLTestGPU.float(luminance(vec3(0, 0, 1), coefficients)), 0.0722, 1e-5)
        expectClose(try TSLTestGPU.float(luminance(vec3(1, 1, 1), coefficients)), 1.0, 1e-5)
    }

    @Test("grayscale returns scalar luminance")
    func computesGrayscaleScalar() throws {
        let gray = try TSLTestGPU.float(grayscale(vec3(1, 0, 0)))
        expectClose(gray, 0.2126, 2e-3)
    }

    @Test("saturation endpoints")
    func saturationEndpoints() throws {
        let color = vec3(0.8, 0.2, 0.4)
        let gray: CGFloat = 0.8 * 0.2126 + 0.2 * 0.7152 + 0.4 * 0.0722
        expectClose(
            try TSLTestGPU.vector3(saturation(color, float(0))),
            SIMD3<Double>(repeating: gray),
            1e-4,
        )
        expectClose(
            try TSLTestGPU.vector3(saturation(color, float(1))),
            SIMD3<Double>(0.8, 0.2, 0.4),
            1e-5,
        )
    }

    @Test("hue rotation identities")
    func hueRotationIdentities() throws {
        let color = vec3(0.8, 0.2, 0.4)
        expectClose(
            try TSLTestGPU.vector3(hue(color, float(0))),
            SIMD3<Double>(0.8, 0.2, 0.4),
            1e-5,
        )
        expectClose(
            try TSLTestGPU.vector3(hue(color, float(CGFloat.pi * 2))),
            SIMD3<Double>(0.8, 0.2, 0.4),
            1e-3,
        )
    }

    @Test("posterize known step counts")
    func posterizesSteps() throws {
        expectClose(try TSLTestGPU.float(posterize(float(0.37), float(4))), 0.25, 1e-5)
        expectClose(try TSLTestGPU.float(posterize(float(1.0), float(4))), 1.0, 1e-5)
        expectClose(try TSLTestGPU.float(posterize(float(0.0), float(4))), 0.0, 1e-5)
    }

    @Test("remap and remapClamp")
    func remapsAndClamps() throws {
        expectClose(
            try TSLTestGPU.float(remap(float(0.4), float(0.3), float(0.5))),
            0.5,
            1e-5,
        )
        expectClose(
            try TSLTestGPU.float(
                remap(float(5), float(0), float(10), float(100), float(200))
            ),
            150,
            1e-4,
        )
        expectClose(
            try TSLTestGPU.float(
                remap(float(20), float(0), float(10), float(0), float(1))
            ),
            2,
            1e-4,
        )
        expectClose(
            try TSLTestGPU.float(
                remapClamp(float(20), float(0), float(10), float(0), float(1))
            ),
            1,
            1e-5,
        )
        expectClose(
            try TSLTestGPU.float(
                remapClamp(float(-20), float(0), float(10), float(0), float(1))
            ),
            0,
            1e-5,
        )
    }

    @Test("vibrance pushes less-saturated channels toward the max channel")
    func pushesChannelsTowardMax() throws {
        expectClose(
            try TSLTestGPU.vector3(vibrance(vec3(0.2, 0.5, 0.8), float(0))),
            SIMD3<Double>(0.2, 0.5, 0.8),
            1e-5,
        )
        expectClose(
            try TSLTestGPU.vector3(vibrance(vec3(0.2, 0.5, 0.8), float(0.5))),
            SIMD3<Double>(0, 0.365, 0.8),
            1e-4,
        )
        let blue = try TSLTestGPU.vector3(vibrance(vec3(0.2, 0.5, 0.8), float(2))).z
        expectClose(blue, 0.8, 1e-4)
    }

    @Test("cdl applies slope, offset, power, then saturation")
    func appliesCDL() throws {
        let lumCoeff = vec3(0.2126, 0.7152, 0.0722)
        let identity = vec4(
            0.2,
            0.5,
            0.8,
            1,
        )
        expectClose(
            try TSLTestGPU.vector4(
                cdl(
                    identity,
                    vec3(1, 1, 1),
                    vec3(0, 0, 0),
                    vec3(1, 1, 1),
                    float(1),
                    lumCoeff,
                )
            ),
            SIMD4<Double>(0.2, 0.5, 0.8, 1),
            1e-4,
        )

        expectClose(
            try TSLTestGPU.vector4(
                cdl(
                    vec4(0.1, 0.2, 0.3, 1),
                    vec3(2, 2, 2),
                    vec3(0, 0, 0),
                    vec3(1, 1, 1),
                    float(1),
                    lumCoeff,
                )
            ),
            SIMD4<Double>(0.2, 0.4, 0.6, 1),
            1e-4,
        )

        let luma: CGFloat = 0.2 * 0.2126 + 0.5 * 0.7152 + 0.8 * 0.0722
        let expected = SIMD4<Double>(
            max(2 * 0.2 - luma, 0),
            2 * 0.5 - luma,
            2 * 0.8 - luma,
            1,
        )
        expectClose(
            try TSLTestGPU.vector4(
                cdl(
                    vec4(0.2, 0.5, 0.8, 1),
                    vec3(1, 1, 1),
                    vec3(0, 0, 0),
                    vec3(1, 1, 1),
                    float(2),
                    lumCoeff,
                )
            ),
            expected,
            1e-4,
        )

        let alpha = try TSLTestGPU.vector4(
            cdl(
                vec4(0.2, 0.5, 0.8, 0.37),
                vec3(3, 3, 3),
                vec3(0.1, 0.1, 0.1),
                vec3(1.5, 1.5, 1.5),
                float(0.5),
                lumCoeff,
            )
        ).w
        expectClose(alpha, 0.37, 1e-6)
    }

    @Test("gain keeps endpoints and midpoint fixed")
    func keepsGainEndpoints() throws {
        expectClose(try TSLTestGPU.float(gain(float(0.2), float(1))), 0.2, 1e-4)
        expectClose(try TSLTestGPU.float(gain(float(0.7), float(1))), 0.7, 1e-4)
        expectClose(try TSLTestGPU.float(gain(float(0), float(3))), 0, 1e-5)
        expectClose(try TSLTestGPU.float(gain(float(1), float(3))), 1, 1e-5)
        expectClose(try TSLTestGPU.float(gain(float(0.5), float(3))), 0.5, 1e-4)
    }

    @Test("pcurve matches its documented formula")
    func matchesPcurveFormula() throws {
        let x: CGFloat = 0.3
        let a: CGFloat = 2
        let b: CGFloat = 3
        let dx = Double(x)
        let da = Double(a)
        let db = Double(b)
        let expected = CGFloat(pow(pow(dx, da) / (pow(dx, da) + pow(1 - dx, db)), 1 / da))
        expectClose(
            try TSLTestGPU.float(pcurve(float(x), float(a), float(b))),
            expected,
            1e-4,
        )
        expectClose(try TSLTestGPU.float(pcurve(float(0), float(2), float(3))), 0, 1e-4)
        expectClose(try TSLTestGPU.float(pcurve(float(1), float(2), float(3))), 1, 1e-4)
    }
}
