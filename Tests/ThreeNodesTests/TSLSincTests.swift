import Testing
import ThreeNodes

/// Tests TSL sinc values.
@MainActor
@Suite("TSLSinc")
struct TSLSincTests {
    @Test("sinc starts and ends at zero over one full bounce period")
    func sincBouncePeriod() throws {
        expectClose(try TSLTestGPU.float(sinc(float(0), float(1))), 0, 1e-4)
        expectClose(try TSLTestGPU.float(sinc(float(1), float(1))), 1, 1e-4)
        expectClose(try TSLTestGPU.float(sinc(float(2), float(1))), 0, 1e-3)
    }
}
