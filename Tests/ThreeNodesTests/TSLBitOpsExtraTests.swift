import Testing
import ThreeNodes

/// Tests TSL bitcasts and bit-count operations on the Swift TSL backends.
@MainActor
@Suite("TSLBitOpsExtra")
struct TSLBitOpsExtraTests {
    @Test("bitcast reinterprets bits between int and float")
    func bitcastFloatInt() throws {
        expectClose(try TSLTestGPU.float(bitcast(float(1.0), "int")), 1_065_353_216, 1)
        expectClose(try TSLTestGPU.float(bitcast(int(1_065_353_216), "float")), 1.0, 1e-5)
        expectClose(
            try TSLTestGPU.float(bitcast(bitcast(float(3.140625), "int"), "float")),
            3.140625,
            1e-5,
        )
    }

    @Test("bitcast reinterprets bits between int and uint")
    func bitcastIntUint() throws {
        expectClose(try TSLTestGPU.float(bitcast(int(-1), "uint")), 4_294_967_296, 1)
        expectClose(try TSLTestGPU.float(bitcast(uint(4_294_967_295), "int")), -1, 1e-6)
        expectClose(
            try TSLTestGPU.float(bitcast(bitcast(int(-42), "uint"), "int")),
            -42,
            1e-6,
        )
    }

    @Test("bitcast reinterprets bits between ivec4 and uvec4")
    func bitcastVectors() throws {
        let converted = bitcast(ivec4(-1, 1, 2, -2), "uvec4")
        expectClose(try TSLTestGPU.float(float(converted.x)), 4_294_967_296, 1)
        expectClose(try TSLTestGPU.float(float(converted.y)), 1, 1e-6)
        expectClose(try TSLTestGPU.float(float(converted.z)), 2, 1e-6)
        expectClose(try TSLTestGPU.float(float(converted.w)), 4_294_967_296, 1)

        let roundTrip = bitcast(bitcast(ivec4(-1, 1, 2, -2), "uvec4"), "ivec4")
        expectClose(try TSLTestGPU.float(float(roundTrip.x)), -1, 1e-6)
        expectClose(try TSLTestGPU.float(float(roundTrip.y)), 1, 1e-6)
        expectClose(try TSLTestGPU.float(float(roundTrip.z)), 2, 1e-6)
        expectClose(try TSLTestGPU.float(float(roundTrip.w)), -2, 1e-6)
    }

    @Test("countOneBits matches a hand-computed popcount")
    func countOneBitsValues() throws {
        expectClose(try TSLTestGPU.float(float(countOneBits(uint(0)))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(float(countOneBits(uint(0xF0)))), 4, 1e-6)
        expectClose(try TSLTestGPU.float(float(countOneBits(uint(0xFFFF_FFFF)))), 32, 1e-6)
    }

    @Test("countLeadingZeros matches known bit patterns")
    func countLeadingZerosValues() throws {
        expectClose(try TSLTestGPU.float(float(countLeadingZeros(uint(0)))), 32, 1e-6)
        expectClose(try TSLTestGPU.float(float(countLeadingZeros(uint(1)))), 31, 1e-6)
        expectClose(try TSLTestGPU.float(float(countLeadingZeros(uint(0xF0)))), 24, 1e-6)
        expectClose(try TSLTestGPU.float(float(countLeadingZeros(uint(0xFFFF_FFFF)))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(float(countLeadingZeros(int(0)))), 32, 1e-6)
        expectClose(try TSLTestGPU.float(float(countLeadingZeros(int(0xF0)))), 24, 1e-6)
    }

    @Test("countTrailingZeros matches known bit patterns")
    func countTrailingZerosValues() throws {
        expectClose(try TSLTestGPU.float(float(countTrailingZeros(uint(0)))), 32, 1e-6)
        expectClose(try TSLTestGPU.float(float(countTrailingZeros(uint(8)))), 3, 1e-6)
        expectClose(try TSLTestGPU.float(float(countTrailingZeros(uint(0xF0)))), 4, 1e-6)
        expectClose(try TSLTestGPU.float(float(countTrailingZeros(uint(1)))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(float(countTrailingZeros(int(0)))), 32, 1e-6)
        expectClose(try TSLTestGPU.float(float(countTrailingZeros(int(8)))), 3, 1e-6)
    }
}
