import CoreGraphics
import Foundation
import Testing

@testable import ThreeMath

@Suite("MathUtils")
struct MathUtilsTests {
    @Test("generateUUID")
    func generateUUID() {
        let a = MathUtils.generateUUID()
        let pattern = #"^[A-F0-9]{8}-[A-F0-9]{4}-4[A-F0-9]{3}-[A-F0-9]{4}-[A-F0-9]{12}$"#
        #expect(a.range(of: pattern, options: [.regularExpression, .caseInsensitive]) != nil)
    }

    @Test("clamp")
    func clamp() {
        #expect(MathUtils.clamp(0.5, 0, 1) == 0.5)
        #expect(MathUtils.clamp(0, 0, 1) == 0)
        #expect(MathUtils.clamp(-0.1, 0, 1) == 0)
        #expect(MathUtils.clamp(1.1, 0, 1) == 1)
    }

    @Test("euclideanModulo")
    func euclideanModulo() {
        #expect(MathUtils.euclideanModulo(6, 0).isNaN)
        #expect(MathUtils.euclideanModulo(6, 1) == 0)
        #expect(MathUtils.euclideanModulo(6, 2) == 0)
        #expect(MathUtils.euclideanModulo(6, 5) == 1)
        #expect(MathUtils.euclideanModulo(6, 6) == 0)
        #expect(MathUtils.euclideanModulo(6, 7) == 6)
    }

    @Test("mapLinear")
    func mapLinear() {
        expectClose(MathUtils.mapLinear(0.5, 0, 1, 0, 10), 5)
        expectClose(MathUtils.mapLinear(0.0, 0, 1, 0, 10), 0)
        expectClose(MathUtils.mapLinear(1.0, 0, 1, 0, 10), 10)
    }

    @Test("inverseLerp")
    func inverseLerp() {
        #expect(MathUtils.inverseLerp(1, 2, 1.5) == 0.5)
        #expect(MathUtils.inverseLerp(1, 2, 2) == 1)
        #expect(MathUtils.inverseLerp(1, 2, 1) == 0)
        #expect(MathUtils.inverseLerp(1, 1, 1) == 0)
    }

    @Test("lerp")
    func lerp() {
        #expect(MathUtils.lerp(1, 2, 0) == 1)
        #expect(MathUtils.lerp(1, 2, 1) == 2)
        expectClose(MathUtils.lerp(1, 2, 0.4), 1.4)
    }

    @Test("damp")
    func damp() {
        #expect(MathUtils.damp(1, 2, 0, 0.016) == 1)
        expectClose(MathUtils.damp(1, 2, 10, 0.016), 1.1478562110337887)
    }

    @Test("pingpong")
    func pingpong() {
        expectClose(MathUtils.pingpong(2.5), 0.5)
        expectClose(MathUtils.pingpong(2.5, 2), 1.5)
        expectClose(MathUtils.pingpong(-1.5), 0.5)
    }

    @Test("smoothstep")
    func smoothstep() {
        #expect(MathUtils.smoothstep(-1, 0, 2) == 0)
        #expect(MathUtils.smoothstep(0, 0, 2) == 0)
        #expect(MathUtils.smoothstep(0.5, 0, 2) == 0.15625)
        #expect(MathUtils.smoothstep(1, 0, 2) == 0.5)
        #expect(MathUtils.smoothstep(1.5, 0, 2) == 0.84375)
        #expect(MathUtils.smoothstep(2, 0, 2) == 1)
        #expect(MathUtils.smoothstep(3, 0, 2) == 1)
    }

    @Test("smootherstep")
    func smootherstep() {
        #expect(MathUtils.smootherstep(-1, 0, 2) == 0)
        #expect(MathUtils.smootherstep(0, 0, 2) == 0)
        #expect(MathUtils.smootherstep(0.5, 0, 2) == 0.103515625)
        #expect(MathUtils.smootherstep(1, 0, 2) == 0.5)
        #expect(MathUtils.smootherstep(1.5, 0, 2) == 0.896484375)
        #expect(MathUtils.smootherstep(2, 0, 2) == 1)
        #expect(MathUtils.smootherstep(3, 0, 2) == 1)
    }

    @Test("randInt")
    func randInt() {
        let low = 1
        let high = 3
        let a = MathUtils.randInt(low, high)
        #expect(a >= low)
        #expect(a <= high)
    }

    @Test("randFloat")
    func randFloat() {
        let low: CGFloat = 1
        let high: CGFloat = 3
        let a = MathUtils.randFloat(low, high)
        #expect(a >= low)
        #expect(a <= high)
    }

    @Test("randFloatSpread")
    func randFloatSpread() {
        let a = MathUtils.randFloatSpread(3)
        #expect(a > -3 / 2)
        #expect(a < 3 / 2)
    }

    @Test("degToRad")
    func degToRad() {
        #expect(MathUtils.degToRad(0) == 0)
        expectClose(MathUtils.degToRad(90), .pi / 2)
        expectClose(MathUtils.degToRad(180), .pi)
        expectClose(MathUtils.degToRad(360), .pi * 2)
    }

    @Test("radToDeg")
    func radToDeg() {
        #expect(MathUtils.radToDeg(0) == 0)
        expectClose(MathUtils.radToDeg(.pi / 2), 90)
        expectClose(MathUtils.radToDeg(.pi), 180)
        expectClose(MathUtils.radToDeg(.pi * 2), 360)
    }

    @Test("isPowerOfTwo")
    func isPowerOfTwo() {
        #expect(!MathUtils.isPowerOfTwo(0))
        #expect(MathUtils.isPowerOfTwo(1))
        #expect(MathUtils.isPowerOfTwo(2))
        #expect(!MathUtils.isPowerOfTwo(3))
        #expect(MathUtils.isPowerOfTwo(4))
        #expect(MathUtils.isPowerOfTwo(CGFloat(1 << 40)))
        #expect(!MathUtils.isPowerOfTwo(CGFloat(3 * (1 << 32))))
    }

    @Test("ceilPowerOfTwo")
    func ceilPowerOfTwo() {
        #expect(MathUtils.ceilPowerOfTwo(1) == 1)
        #expect(MathUtils.ceilPowerOfTwo(3) == 4)
        #expect(MathUtils.ceilPowerOfTwo(4) == 4)
    }

    @Test("floorPowerOfTwo")
    func floorPowerOfTwo() {
        #expect(MathUtils.floorPowerOfTwo(1) == 1)
        #expect(MathUtils.floorPowerOfTwo(3) == 2)
        #expect(MathUtils.floorPowerOfTwo(4) == 4)
    }

    @Test("seededRandom")
    func seededRandom() {
        MathUtils.seededRandom(12345)
        let a = MathUtils.seededRandom()
        MathUtils.seededRandom(12345)
        let b = MathUtils.seededRandom()
        #expect(a == b)
        #expect(a >= 0 && a < 1)
    }

    @Test("normalize")
    func normalize() {
        #expect(MathUtils.normalize(0.5, .float32) == 0.5)
        #expect(MathUtils.normalize(0.5, .uint8) == 128)
        #expect(MathUtils.normalize(0.5, .uint16) == 32768)
        #expect(MathUtils.normalize(0.5, .int8) == 64)
    }

    @Test("denormalize")
    func denormalize() {
        #expect(MathUtils.denormalize(0.5, .float32) == 0.5)
        expectClose(MathUtils.denormalize(255, .uint8), 1)
        expectClose(MathUtils.denormalize(-255, .uint8), -1)
    }

    @Test("getNormalizationScale")
    func getNormalizationScale() {
        #expect(MathUtils.getNormalizationScale(.float32) == nil)
        #expect(MathUtils.getNormalizationScale(.uint8) == 255)
        #expect(MathUtils.getNormalizationScale(.uint8Clamped) == 255)
        #expect(MathUtils.getNormalizationScale(.uint16) == 65535)
        #expect(MathUtils.getNormalizationScale(.int16) == 32767)
        #expect(MathUtils.getNormalizationScale(.int8) == 127)
    }

    @Test("setQuaternionFromProperEuler")
    func setQuaternionFromProperEuler() {
        var q = Quaternion()
        MathUtils.setQuaternionFromProperEuler(&q, .pi / 2, 0, 0, .xyx)
        expectClose(q.x, CGFloat(sin(Double.pi / 4)))
        expectClose(q.y, 0)
        expectClose(q.z, 0)
        expectClose(q.w, CGFloat(cos(Double.pi / 4)))
    }
}
