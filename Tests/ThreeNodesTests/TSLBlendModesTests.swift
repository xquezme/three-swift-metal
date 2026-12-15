import CoreGraphics
import Testing
import ThreeNodes

/// Tests TSL blend-mode calculations on the Swift TSL backends.
@MainActor
@Suite("TSLBlendModes")
struct TSLBlendModesTests {
    @Test("blendBurn darkens using min(1, (1-base)/blend)")
    func burnBlend() throws {
        expectClose(
            try TSLTestGPU.vector3(blendBurn(vec3(0.3, 0.6, 0.9), vec3(1, 1, 1))),
            SIMD3<Double>(0.3, 0.6, 0.9),
            1e-4,
        )
        expectClose(
            try TSLTestGPU.vector3(blendBurn(vec3(0.5, 0.5, 0.5), vec3(0.5, 0.5, 0.5))),
            SIMD3<Double>(0, 0, 0),
            1e-4,
        )
        expectClose(
            try TSLTestGPU.vector3(blendBurn(vec3(0.8, 0.8, 0.8), vec3(0.4, 0.4, 0.4))),
            SIMD3<Double>(0.5, 0.5, 0.5),
            1e-4,
        )
    }

    @Test("blendDodge lightens using min(base/(1-blend), 1)")
    func dodgeBlend() throws {
        expectClose(
            try TSLTestGPU.vector3(blendDodge(vec3(0.3, 0.6, 0.9), vec3(0, 0, 0))),
            SIMD3<Double>(0.3, 0.6, 0.9),
            1e-4,
        )
        expectClose(
            try TSLTestGPU.vector3(blendDodge(vec3(0.5, 0.5, 0.5), vec3(0.5, 0.5, 0.5))),
            SIMD3<Double>(1, 1, 1),
            1e-4,
        )
        expectClose(
            try TSLTestGPU.vector3(blendDodge(vec3(0.2, 0.2, 0.2), vec3(0.5, 0.5, 0.5))),
            SIMD3<Double>(0.4, 0.4, 0.4),
            1e-4,
        )
    }

    @Test("blendScreen computes 1 - (1-base)(1-blend)")
    func screenBlend() throws {
        expectClose(
            try TSLTestGPU.vector3(blendScreen(vec3(0, 0, 0), vec3(0, 0, 0))),
            SIMD3<Double>(0, 0, 0),
            1e-6,
        )
        expectClose(
            try TSLTestGPU.vector3(blendScreen(vec3(1, 1, 1), vec3(0.5, 0.5, 0.5))),
            SIMD3<Double>(1, 1, 1),
            1e-4,
        )
        expectClose(
            try TSLTestGPU.vector3(blendScreen(vec3(0.5, 0.5, 0.5), vec3(0.5, 0.5, 0.5))),
            SIMD3<Double>(repeating: 1 - 0.5 * 0.5),
            1e-4,
        )
        expectClose(
            try TSLTestGPU.vector3(blendScreen(vec3(0.2, 0.2, 0.2), vec3(0.6, 0.6, 0.6))),
            SIMD3<Double>(repeating: 1 - 0.8 * 0.4),
            1e-4,
        )
    }

    @Test("blendOverlay multiplies below 0.5 and screens above")
    func overlayBlend() throws {
        expectClose(
            try TSLTestGPU.vector3(blendOverlay(vec3(0.2, 0.2, 0.2), vec3(0.5, 0.5, 0.5))),
            SIMD3<Double>(repeating: 2 * 0.2 * 0.5),
            1e-4,
        )
        expectClose(
            try TSLTestGPU.vector3(blendOverlay(vec3(0.5, 0.5, 0.5), vec3(0.5, 0.5, 0.5))),
            SIMD3<Double>(repeating: 1 - 2 * 0.5 * 0.5),
            1e-4,
        )
        expectClose(
            try TSLTestGPU.vector3(blendOverlay(vec3(0.8, 0.8, 0.8), vec3(0.6, 0.6, 0.6))),
            SIMD3<Double>(repeating: 1 - 2 * 0.2 * 0.4),
            1e-4,
        )
        expectClose(
            try TSLTestGPU.vector3(blendOverlay(vec3(0.2, 0.8, 0.5), vec3(0.5, 0.6, 0.5))),
            SIMD3<Double>(2 * 0.2 * 0.5, 1 - 2 * 0.2 * 0.4, 1 - 2 * 0.5 * 0.5),
            1e-4,
        )
    }

    @Test("blendColor composites non-premultiplied colors over")
    func colorBlend() throws {
        expectClose(
            try TSLTestGPU.vector4(
                blendColor(vec4(0.2, 0.4, 0.6, 0.5), vec4(1, 0, 0, 1))
            ),
            SIMD4<Double>(1, 0, 0, 1),
            1e-4,
        )
        expectClose(
            try TSLTestGPU.vector4(
                blendColor(vec4(0.2, 0.4, 0.6, 0.7), vec4(1, 1, 1, 0))
            ),
            SIMD4<Double>(0.2, 0.4, 0.6, 0.7),
            1e-4,
        )

        let outAlpha: CGFloat = 0.75
        let outR = (1 * 0.5 * 0.5) / outAlpha
        let outG = (1 * 0.5) / outAlpha
        expectClose(
            try TSLTestGPU.vector4(
                blendColor(vec4(1, 0, 0, 0.5), vec4(0, 1, 0, 0.5))
            ),
            SIMD4<Double>(outR, outG, 0, outAlpha),
            1e-4,
        )
    }
}
