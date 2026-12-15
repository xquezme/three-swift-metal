import Testing
import ThreeNodes

/// Tests TSL bitwise helpers on the Swift TSL backends.
/// Swift exposes the reciprocal-square-root helper as `inverseSqrt()`.
@MainActor
@Suite("TSLBitOps")
struct TSLBitOpsTests {
    @Test("inverseSqrt is 1/sqrt(x)")
    func inverseSqrtValues() throws {
        expectClose(try TSLTestGPU.float(inverseSqrt(float(4))), 0.5, 1e-5)
        expectClose(try TSLTestGPU.float(inverseSqrt(float(0.25))), 2, 1e-4)
    }
}
