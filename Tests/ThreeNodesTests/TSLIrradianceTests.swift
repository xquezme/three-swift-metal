import CoreGraphics
import Testing
import ThreeMath
import ThreeNodes

/// Tests TSL irradiance calculations.
@MainActor
@Suite("TSLIrradiance")
struct TSLIrradianceTests {
    private let shValues: [[CGFloat]] = [
        [1, 0, 0], [0, 1, 0], [0, 0, 1],
        [0.5, 0.5, 0], [0.2, 0, 0.3], [0, 0.4, 0],
        [0.1, 0.1, 0.1], [0, 0, 0.6], [0.3, 0, 0],
    ]

    private func makeShArray(_ values: [[CGFloat]]) -> ArrayNode {
        let nodes: [Node] = values.map { vec3($0[0], $0[1], $0[2]) }
        return array(nodes)
    }

    @Test("getShIrradianceAt matches SphericalHarmonics3 for several normals")
    func irradianceValues() throws {
        let shArray = makeShArray(shValues)
        var sh = SphericalHarmonics3()
        _ = sh.set(shValues.map { Vector3($0[0], $0[1], $0[2]) })

        let inverseSqrt3 = CGFloat(1) / CGFloat(3).squareRoot()
        let cases: [[CGFloat]] = [
            [0, 0, 1],
            [1, 0, 0],
            [inverseSqrt3, inverseSqrt3, inverseSqrt3],
        ]

        for normal in cases {
            var target = Vector3()
            let expected = sh.getIrradianceAt(Vector3(normal[0], normal[1], normal[2]), &target)
            expectClose(
                try TSLTestGPU.vector3(
                    getShIrradianceAt(vec3(normal[0], normal[1], normal[2]), shArray)
                ),
                SIMD3<Double>(expected.x, expected.y, expected.z),
                1e-4,
            )
        }
    }

    @Test("getShIrradianceAt is zero for all-zero SH coefficients")
    func irradianceZeroValues() throws {
        let shArray = makeShArray(Array(repeating: [CGFloat(0), 0, 0], count: 9))
        expectClose(
            try TSLTestGPU.vector3(getShIrradianceAt(vec3(0, 1, 0), shArray)),
            SIMD3<Double>(0, 0, 0),
            1e-6,
        )
        expectClose(
            try TSLTestGPU.vector3(getShIrradianceAt(vec3(0.6, 0, 0.8), shArray)),
            SIMD3<Double>(0, 0, 0),
            1e-6,
        )
    }
}
