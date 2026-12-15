import Testing
import ThreeNodes

/// Tests TSL tone-mapping functions.
@MainActor
@Suite("TSLToneMapping")
struct TSLToneMappingTests {
    @Test("linearToneMapping multiplies by exposure and clamps")
    func linearMapping() throws {
        expectClose(
            try TSLTestGPU.vector3(
                linearToneMapping(vec3(0.5, 1.5, -0.2), float(2))
            ),
            SIMD3<Double>(1, 1, 0),
            1e-5,
        )
        expectClose(
            try TSLTestGPU.vector3(
                linearToneMapping(vec3(0.25, 0.25, 0.25), float(2))
            ),
            SIMD3<Double>(0.5, 0.5, 0.5),
            1e-5,
        )
    }

    @Test("reinhardToneMapping divides color by color plus one")
    func reinhardMapping() throws {
        expectClose(
            try TSLTestGPU.vector3(reinhardToneMapping(vec3(3, 3, 3), float(1))),
            SIMD3<Double>(0.75, 0.75, 0.75),
            1e-5,
        )
        expectClose(
            try TSLTestGPU.vector3(reinhardToneMapping(vec3(0, 0, 0), float(1))),
            SIMD3<Double>(0, 0, 0),
            1e-6,
        )
        expectClose(
            try TSLTestGPU.vector3(reinhardToneMapping(vec3(1, 1, 1), float(0))),
            SIMD3<Double>(0, 0, 0),
            1e-6,
        )
    }

    @Test("cineonToneMapping matches the filmic curve")
    func cineonMapping() throws {
        expectClose(
            try TSLTestGPU.vector3(
                cineonToneMapping(vec3(0.004, 0.004, 0.004), float(1))
            ),
            SIMD3<Double>(0, 0, 0),
            1e-6,
        )
        expectClose(
            try TSLTestGPU.vector3(cineonToneMapping(vec3(0, 0, 0), float(1))),
            SIMD3<Double>(0, 0, 0),
            1e-6,
        )
        expectClose(
            try TSLTestGPU.vector3(
                cineonToneMapping(vec3(0.204, 0.204, 0.204), float(1))
            ),
            SIMD3<Double>(repeating: 0.254688),
            2e-4,
        )
        expectClose(
            try TSLTestGPU.vector3(cineonToneMapping(vec3(1, 1, 1), float(1))),
            SIMD3<Double>(repeating: 0.683542),
            2e-4,
        )
    }

    @Test("acesFilmicToneMapping matches the ACES RRT and ODT fit")
    func acesFilmicMapping() throws {
        expectClose(
            try TSLTestGPU.vector3(
                acesFilmicToneMapping(vec3(0.18, 0.18, 0.18), float(1))
            ),
            SIMD3<Double>(repeating: 0.213105),
            5e-4,
        )
        expectClose(
            try TSLTestGPU.vector3(acesFilmicToneMapping(vec3(0, 0, 0), float(1))),
            SIMD3<Double>(0, 0, 0),
            1e-4,
        )
        expectClose(
            try TSLTestGPU.vector3(acesFilmicToneMapping(vec3(1, 1, 1), float(1))),
            SIMD3<Double>(repeating: 0.763397),
            5e-4,
        )
        expectClose(
            try TSLTestGPU.vector3(
                acesFilmicToneMapping(vec3(0.5, 0.8, 0.2), float(0))
            ),
            SIMD3<Double>(0, 0, 0),
            1e-4,
        )
    }

    @Test("agxToneMapping matches the AgX algorithm")
    func agxMapping() throws {
        expectClose(
            try TSLTestGPU.vector3(
                agxToneMapping(vec3(0.18, 0.18, 0.18), float(1))
            ),
            SIMD3<Double>(0.214549, 0.214502, 0.214499),
            1e-4,
        )
        expectClose(
            try TSLTestGPU.vector3(agxToneMapping(vec3(0, 0, 0), float(1))),
            SIMD3<Double>(0, 0, 0),
            1e-4,
        )
        expectClose(
            try TSLTestGPU.vector3(agxToneMapping(vec3(1, 1, 1), float(1))),
            SIMD3<Double>(0.590229, 0.590136, 0.590102),
            1e-4,
        )
        expectClose(
            try TSLTestGPU.vector3(
                agxToneMapping(vec3(0.5, 0.2, 0.1), float(1))
            ),
            SIMD3<Double>(0.441477, 0.236864, 0.150757),
            1e-4,
        )
    }

    @Test("neutralToneMapping applies the flat desaturation offset")
    func neutralFlatOffset() throws {
        expectClose(
            try TSLTestGPU.vector3(
                neutralToneMapping(vec3(0.1, 0.2, 0.3), float(1))
            ),
            SIMD3<Double>(0.06, 0.16, 0.26),
            1e-4,
        )
    }

    @Test("neutralToneMapping keeps black input at zero")
    func neutralBlack() throws {
        expectClose(
            try TSLTestGPU.vector3(neutralToneMapping(vec3(0, 0, 0), float(1))),
            SIMD3<Double>(0, 0, 0),
            1e-6,
        )
    }

    @Test("neutralToneMapping applies the quadratic desaturation offset")
    func neutralQuadraticOffset() throws {
        expectClose(
            try TSLTestGPU.vector3(
                neutralToneMapping(vec3(0.05, 0.5, 0.5), float(1))
            ),
            SIMD3<Double>(0.015625, 0.465625, 0.465625),
            1e-4,
        )
    }

    @Test("neutralToneMapping compresses highlights")
    func neutralHighlights() throws {
        expectClose(
            try TSLTestGPU.vector3(
                neutralToneMapping(vec3(1, 0.9, 0.5), float(1))
            ),
            SIMD3<Double>(0.869091, 0.779779, 0.422529),
            1e-4,
        )
    }
}
