import CoreGraphics
import Testing
import ThreeNodes

/// Tests TSL procedural utility functions.
@MainActor
@Suite("TSLProceduralUtils")
struct TSLProceduralUtilsTests {
    @Test("premultiplyAlpha scales RGB by alpha and leaves alpha unchanged")
    func premultiplyAlphaValues() throws {
        expectClose(
            try TSLTestGPU.vector4(premultiplyAlpha(vec4(1, 0.5, 0.2, 0.5))),
            SIMD4<Double>(0.5, 0.25, 0.1, 0.5),
            1e-5,
        )
        expectClose(
            try TSLTestGPU.vector4(premultiplyAlpha(vec4(0.4, 0.8, 1, 1))),
            SIMD4<Double>(0.4, 0.8, 1, 1),
            1e-5,
        )
        expectClose(
            try TSLTestGPU.vector4(premultiplyAlpha(vec4(1, 1, 1, 0))),
            SIMD4<Double>(0, 0, 0, 0),
            1e-5,
        )
    }

    @Test("unpremultiplyAlpha divides RGB by alpha and avoids division by zero")
    func unpremultiplyAlphaValues() throws {
        expectClose(
            try TSLTestGPU.vector4(unpremultiplyAlpha(vec4(0.5, 0.25, 0.1, 0.5))),
            SIMD4<Double>(1, 0.5, 0.2, 0.5),
            1e-5,
        )
        expectClose(
            try TSLTestGPU.vector4(unpremultiplyAlpha(vec4(0.4, 0.8, 1, 1))),
            SIMD4<Double>(0.4, 0.8, 1, 1),
            1e-5,
        )
        expectClose(
            try TSLTestGPU.vector4(unpremultiplyAlpha(vec4(0.3, 0.6, 0.9, 0))),
            SIMD4<Double>(0, 0, 0, 0),
            1e-5,
        )
    }

    @Test("premultiplyAlpha and unpremultiplyAlpha round trip for non-zero alpha")
    func premultiplyRoundTrip() throws {
        let original = vec4(0.7, 0.3, 0.9, 0.42)
        expectClose(
            try TSLTestGPU.vector4(unpremultiplyAlpha(premultiplyAlpha(original))),
            SIMD4<Double>(0.7, 0.3, 0.9, 0.42),
            1e-4,
        )
    }

    @Test("rotateUV rotates counter-clockwise about a center point")
    func rotateUVValues() throws {
        expectClose(
            try TSLTestGPU.vector2(
                rotateUV(vec2(1.5, 1), float(CGFloat.pi / 2), vec2(0.5, 1))
            ),
            SIMD2<Double>(0.5, 2),
            1e-4,
        )
        expectClose(
            try TSLTestGPU.vector2(
                rotateUV(vec2(0.5, 0.5), float(1.234), vec2(0.5, 0.5))
            ),
            SIMD2<Double>(0.5, 0.5),
            1e-4,
        )
        expectClose(
            try TSLTestGPU.vector2(rotateUV(vec2(1, 0.5), float(CGFloat.pi))),
            SIMD2<Double>(0, 0.5),
            1e-4,
        )
    }

    @Test("spherizeUV warps UV by distance^4 from the center")
    func spherizeUVValues() throws {
        expectClose(
            try TSLTestGPU.vector2(
                spherizeUV(vec2(0.6, 0.5), float(2), vec2(0.5, 0.5))
            ),
            SIMD2<Double>(0.60002, 0.5),
            1e-5,
        )
        expectClose(
            try TSLTestGPU.vector2(
                spherizeUV(vec2(0.5, 0.5), float(5), vec2(0.5, 0.5))
            ),
            SIMD2<Double>(0.5, 0.5),
            1e-6,
        )
        expectClose(
            try TSLTestGPU.vector2(
                spherizeUV(vec2(0.9, 0.9), float(0), vec2(0.5, 0.5))
            ),
            SIMD2<Double>(0.9, 0.9),
            1e-6,
        )
    }

    @Test("checker produces a 2x2-per-unit checkerboard with floored mod")
    func checkerValues() throws {
        expectClose(try TSLTestGPU.float(checker(vec2(0, 0))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(checker(vec2(0.5, 0))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(checker(vec2(0.5, 0.5))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(checker(vec2(0.75, 0.25))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(checker(vec2(-0.25, 0))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(checker(vec2(-0.75, 0))), 0, 1e-6)
    }
}
