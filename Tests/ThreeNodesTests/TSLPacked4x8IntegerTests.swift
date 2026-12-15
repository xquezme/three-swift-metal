import Testing
import ThreeNodes

/// Tests TSL 4x8 packed integer operations.
@MainActor
@Suite("TSLPacked4x8Integer")
struct TSLPacked4x8IntegerTests {
    private func byte(_ value: Node, _ offset: Int) -> Node {
        value.shiftRight(uint(offset)).bitAnd(uint(0xff))
    }

    @Test("packed integer dot products")
    func packedDotProducts() throws {
        expectClose(
            try TSLTestGPU.float(float(dot4U8Packed(uint(0x0102_0304), uint(0x0204_0405)))),
            42,
            1e-6,
        )

        let signedA = pack4xI8(ivec4(1, -1, 2, -2))
        let signedB = pack4xI8(ivec4(3, 4, -1, -1))
        expectClose(try TSLTestGPU.float(float(dot4I8Packed(signedA, signedB))), -1, 1e-6)
    }

    @Test("pack4xU8 and pack4xI8 bit layout")
    func packedBitLayout() throws {
        let packedUnsigned = pack4xU8(uvec4(1, 2, 3, 4))
        expectClose(try TSLTestGPU.float(float(byte(packedUnsigned, 0))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(float(byte(packedUnsigned, 8))), 2, 1e-6)
        expectClose(try TSLTestGPU.float(float(byte(packedUnsigned, 16))), 3, 1e-6)
        expectClose(try TSLTestGPU.float(float(byte(packedUnsigned, 24))), 4, 1e-6)

        let packedSigned = pack4xI8(ivec4(-1, -2, 127, -128))
        expectClose(try TSLTestGPU.float(float(byte(packedSigned, 0))), 0xff, 1e-6)
        expectClose(try TSLTestGPU.float(float(byte(packedSigned, 8))), 0xfe, 1e-6)
        expectClose(try TSLTestGPU.float(float(byte(packedSigned, 16))), 0x7f, 1e-6)
        expectClose(try TSLTestGPU.float(float(byte(packedSigned, 24))), 0x80, 1e-6)

        expectClose(try TSLTestGPU.float(float(byte(pack4xU8(uvec4(256, 0, 0, 0)), 0))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(float(byte(pack4xI8(ivec4(128, 0, 0, 0)), 0))), 0x80, 1e-6)
    }

    @Test("pack4xU8Clamp and pack4xI8Clamp ranges")
    func packedClampRanges() throws {
        let packedUnsigned = pack4xU8Clamp(uvec4(0, 256, 1000, 255))
        expectClose(try TSLTestGPU.float(float(byte(packedUnsigned, 0))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(float(byte(packedUnsigned, 8))), 255, 1e-6)
        expectClose(try TSLTestGPU.float(float(byte(packedUnsigned, 16))), 255, 1e-6)
        expectClose(try TSLTestGPU.float(float(byte(packedUnsigned, 24))), 255, 1e-6)

        let packedSigned = pack4xI8Clamp(ivec4(200, -200, 127, -128))
        expectClose(try TSLTestGPU.float(float(byte(packedSigned, 0))), 0x7f, 1e-6)
        expectClose(try TSLTestGPU.float(float(byte(packedSigned, 8))), 0x80, 1e-6)
        expectClose(try TSLTestGPU.float(float(byte(packedSigned, 16))), 0x7f, 1e-6)
        expectClose(try TSLTestGPU.float(float(byte(packedSigned, 24))), 0x80, 1e-6)
    }

    @Test("unpack4xU8 and unpack4xI8 extension")
    func unpackExtension() throws {
        let unsigned = unpack4xU8(uint(0x0403_0201))
        expectClose(try TSLTestGPU.float(float(unsigned.x)), 1, 1e-6)
        expectClose(try TSLTestGPU.float(float(unsigned.y)), 2, 1e-6)
        expectClose(try TSLTestGPU.float(float(unsigned.z)), 3, 1e-6)
        expectClose(try TSLTestGPU.float(float(unsigned.w)), 4, 1e-6)

        let signed = unpack4xI8(uint(0x807f_feff))
        expectClose(try TSLTestGPU.float(float(signed.x)), -1, 1e-6)
        expectClose(try TSLTestGPU.float(float(signed.y)), -2, 1e-6)
        expectClose(try TSLTestGPU.float(float(signed.z)), 127, 1e-6)
        expectClose(try TSLTestGPU.float(float(signed.w)), -128, 1e-6)
    }
}
