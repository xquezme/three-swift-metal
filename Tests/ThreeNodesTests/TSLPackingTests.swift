import CoreGraphics
import Testing
import ThreeNodes

/// Tests TSL packing helpers.
@MainActor
@Suite("TSLPacking")
struct TSLPackingTests {
    @Test("packSnorm2x16 <-> unpackSnorm2x16 round trip")
    func snorm2x16RoundTrip() throws {
        let value = vec2(0.5, -0.25)
        expectClose(
            try TSLTestGPU.vector2(unpackSnorm2x16(packSnorm2x16(value))),
            SIMD2<Double>(0.5, -0.25),
            2e-4,
        )

        let edge = vec2(1.0, -1.0)
        expectClose(
            try TSLTestGPU.vector2(unpackSnorm2x16(packSnorm2x16(edge))),
            SIMD2<Double>(1, -1),
            2e-4,
        )

        let outOfRange = vec2(2.0, -3.0)
        expectClose(
            try TSLTestGPU.vector2(unpackSnorm2x16(packSnorm2x16(outOfRange))),
            SIMD2<Double>(1, -1),
            2e-4,
        )
    }

    @Test("packUnorm2x16 <-> unpackUnorm2x16 round trip")
    func unorm2x16RoundTrip() throws {
        let value = vec2(0.75, 0.1)
        expectClose(
            try TSLTestGPU.vector2(unpackUnorm2x16(packUnorm2x16(value))),
            SIMD2<Double>(0.75, 0.1),
            2e-4,
        )
        expectClose(
            try TSLTestGPU.vector2(unpackUnorm2x16(packUnorm2x16(vec2(0.0, 1.0)))),
            SIMD2<Double>(0, 1),
            2e-4,
        )
        expectClose(
            try TSLTestGPU.vector2(unpackUnorm2x16(packUnorm2x16(vec2(-1.0, 2.0)))),
            SIMD2<Double>(0, 1),
            2e-4,
        )
    }

    @Test("packHalf2x16 <-> unpackHalf2x16 round trip and bit pattern")
    func half2x16RoundTrip() throws {
        let value = vec2(123.5, -0.0009765625)
        expectClose(
            try TSLTestGPU.vector2(unpackHalf2x16(packHalf2x16(value))),
            SIMD2<Double>(123.5, -0.0009765625),
            1e-3,
        )

        let packed = packHalf2x16(value)
        let lo = Float16(123.5).bitPattern
        let hi = Float16(-0.0009765625).bitPattern
        expectClose(
            try TSLTestGPU.float(float(packed.bitAnd(uint(0xffff)))),
            CGFloat(lo),
            1.0,
        )
        expectClose(
            try TSLTestGPU.float(float(packed.shiftRight(uint(16)))),
            CGFloat(hi),
            1.0,
        )
    }

    @Test("packSnorm4x8 <-> unpackSnorm4x8 round trip")
    func snorm4x8RoundTrip() throws {
        let value = vec4(1.0, 0.5, -0.5, -1.0)
        expectClose(
            try TSLTestGPU.vector4(unpackSnorm4x8(packSnorm4x8(value))),
            SIMD4<Double>(1.0, 0.5, -0.5, -1.0),
            1e-2,
        )
    }

    @Test("packUnorm4x8 <-> unpackUnorm4x8 round trip")
    func unorm4x8RoundTrip() throws {
        let value = vec4(0.0, 0.25, 0.75, 1.0)
        expectClose(
            try TSLTestGPU.vector4(unpackUnorm4x8(packUnorm4x8(value))),
            SIMD4<Double>(0.0, 0.25, 0.75, 1.0),
            1e-2,
        )
    }

    @Test("packNormalToRGB <-> unpackRGBToNormal round trip and known values")
    func normalRGBRoundTrip() throws {
        expectClose(
            try TSLTestGPU.vector3(packNormalToRGB(vec3(0, 0, 1))),
            SIMD3<Double>(0.5, 0.5, 1.0),
            1e-6,
        )
        expectClose(
            try TSLTestGPU.vector3(packNormalToRGB(vec3(-1, -1, -1))),
            SIMD3<Double>(0, 0, 0),
            1e-6,
        )

        let normal = vec3(0.6, -0.8, 0.0)
        expectClose(
            try TSLTestGPU.vector3(unpackRGBToNormal(packNormalToRGB(normal))),
            SIMD3<Double>(0.6, -0.8, 0.0),
            1e-5,
        )
    }

    @Test("unpackNormal reconstructs Z on the unit hemisphere")
    func unpackNormalValues() throws {
        expectClose(
            try TSLTestGPU.vector3(unpackNormal(vec2(0, 0))),
            SIMD3<Double>(0, 0, 1),
            1e-6,
        )
        expectClose(
            try TSLTestGPU.vector3(unpackNormal(vec2(0.6, 0.8))),
            SIMD3<Double>(0.6, 0.8, 0),
            1e-5,
        )

        let outside = unpackNormal(vec2(2, 0))
        expectClose(
            try TSLTestGPU.vector3(outside),
            SIMD3<Double>(2, 0, 0),
            1e-6,
        )
        expectClose(try TSLTestGPU.float(dot(outside, outside).sqrt()), 2, 1e-5)
    }

    @Test("hash output stays in [0, 1)")
    func hashRange() throws {
        for seed in 1...8 {
            let value = try TSLTestGPU.float(hash(float(CGFloat(seed))))
            #expect(value >= 0)
            #expect(value < 1)
        }
    }

    @Test("hash is a pure function of its seed")
    func hashPure() throws {
        let seed = float(1.5)
        let first = try TSLTestGPU.float(hash(seed))
        let second = try TSLTestGPU.float(hash(seed))
        expectClose(first, second, 0)
    }

    @Test("hash is sensitive to its seed")
    func hashSensitive() throws {
        let a = try TSLTestGPU.float(hash(float(1)))
        let b = try TSLTestGPU.float(hash(float(100000)))
        let difference = a >= b ? a - b : b - a
        #expect(difference > 1e-6)
    }
}
