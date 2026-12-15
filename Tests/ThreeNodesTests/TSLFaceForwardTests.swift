import Testing
import ThreeNodes

/// Tests TSL face-forward normal adjustment.
@MainActor
@Suite("TSLFaceForward")
struct TSLFaceForwardTests {
    @Test("faceForward picks the side facing the incident ray")
    func faceForwardSide() throws {
        let normal = vec3(0, 1, 0)
        expectClose(
            try TSLTestGPU.vector3(faceForward(normal, vec3(0, -1, 0), vec3(0, 1, 0))),
            SIMD3<Double>(0, 1, 0),
            1e-5,
        )
        expectClose(
            try TSLTestGPU.vector3(faceForward(normal, vec3(0, 1, 0), vec3(0, 1, 0))),
            SIMD3<Double>(0, -1, 0),
            1e-5,
        )
    }
}
