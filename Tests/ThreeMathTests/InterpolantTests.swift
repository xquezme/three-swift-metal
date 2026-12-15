import CoreGraphics
import Testing

@testable import ThreeMath

private enum MockCall: Equatable, Hashable {
    case intervalChanged(Int, CGFloat, CGFloat)
    case interpolate(Int, CGFloat, CGFloat, CGFloat)
}

private struct MockInterpolant: Interpolant {
    var parameterPositions: [CGFloat]
    var _cachedIndex: Int
    var resultBuffer: [CGFloat]
    var sampleValues: [CGFloat]
    var valueSize: Int
    var settings: InterpolantSettings?
    var calls: [MockCall] = []

    init(
        _ parameterPositions: [CGFloat],
        _ sampleValues: [CGFloat],
        _ sampleSize: Int,
        _ resultBuffer: [CGFloat]? = nil,
    ) {
        self.parameterPositions = parameterPositions
        self._cachedIndex = 0
        self.resultBuffer = resultBuffer ?? Array(repeating: 0, count: sampleSize)
        self.sampleValues = sampleValues
        self.valueSize = sampleSize
        self.settings = nil
    }

    mutating func intervalChanged_(_ i1: Int, _ t0: CGFloat, _ t1: CGFloat) {
        calls.append(.intervalChanged(i1, t0, t1))
    }

    mutating func interpolate_(_ i1: Int, _ t0: CGFloat, _ t: CGFloat, _ t1: CGFloat) -> [CGFloat] {
        calls.append(.interpolate(i1, t0, t, t1))
        return copySampleValue_(i1 - 1)
    }
}

private func checkEvaluate(
    _ interpolant: inout MockInterpolant,
    _ t: CGFloat,
    _ expected: [MockCall],
    sourceLocation: SourceLocation = #_sourceLocation,
) {
    interpolant.calls = []
    _ = interpolant.evaluate(t)
    #expect(interpolant.calls == expected, sourceLocation: sourceLocation)
}

@Suite("Interpolant")
struct InterpolantTests {
    @Test("Instancing")
    func instancing() {
        let interpolant = MockInterpolant([], [1, 11, 2, 22, 3, 33], 2, [])
        let typed: any Interpolant = interpolant
        #expect(typed.valueSize == 2)
        #expect(typed.sampleValues == [1, 11, 2, 22, 3, 33])
    }

    @Test("copySampleValue_")
    func copySampleValue() {
        var interpolant = MockInterpolant([], [1, 11, 2, 22, 3, 33], 2, [])

        #expect(interpolant.copySampleValue_(0) == [1, 11])
        #expect(interpolant.copySampleValue_(1) == [2, 22])
        #expect(interpolant.copySampleValue_(2) == [3, 33])
    }

    @Test("evaluate -> intervalChanged_ / interpolate_")
    func evaluateCalls() {
        var interpolant = MockInterpolant([11, 22, 33, 44, 55, 66, 77, 88, 99], [], 0, nil)

        checkEvaluate(
            &interpolant,
            11,
            [
                .intervalChanged(1, 11, 22),
                .interpolate(1, 11, 11, 22),
            ],
        )

        checkEvaluate(
            &interpolant,
            12,
            [
                .interpolate(1, 11, 12, 22)
            ],
        )

        checkEvaluate(
            &interpolant,
            22,
            [
                .intervalChanged(2, 22, 33),
                .interpolate(2, 22, 22, 33),
            ],
        )

        checkEvaluate(
            &interpolant,
            21,
            [
                .intervalChanged(1, 11, 22),
                .interpolate(1, 11, 21, 22),
            ],
        )

        checkEvaluate(
            &interpolant,
            20,
            [
                .interpolate(1, 11, 20, 22)
            ],
        )

        checkEvaluate(
            &interpolant,
            43,
            [
                .intervalChanged(3, 33, 44),
                .interpolate(3, 33, 43, 44),
            ],
        )

        checkEvaluate(
            &interpolant,
            12,
            [
                .intervalChanged(1, 11, 22),
                .interpolate(1, 11, 12, 22),
            ],
        )

        checkEvaluate(
            &interpolant,
            77,
            [
                .intervalChanged(7, 77, 88),
                .interpolate(7, 77, 77, 88),
            ],
        )

        checkEvaluate(
            &interpolant,
            80,
            [
                .interpolate(7, 77, 80, 88)
            ],
        )

        checkEvaluate(
            &interpolant,
            36,
            [
                .intervalChanged(3, 33, 44),
                .interpolate(3, 33, 36, 44),
            ],
        )

        checkEvaluate(
            &interpolant,
            24,
            [
                .intervalChanged(2, 22, 33),
                .interpolate(2, 22, 24, 33),
            ],
        )

        checkEvaluate(
            &interpolant,
            16,
            [
                .intervalChanged(1, 11, 22),
                .interpolate(1, 11, 16, 22),
            ],
        )
    }

    @Test("getSettings_")
    func getSettings() {
        var interpolant = MockInterpolant([], [], 1, nil)
        #expect(interpolant.getSettings_().endingStart == ZeroCurvatureEnding)
        #expect(interpolant.getSettings_().endingEnd == ZeroCurvatureEnding)

        interpolant.settings = InterpolantSettings(endingStart: ZeroSlopeEnding, endingEnd: WrapAroundEnding)
        #expect(interpolant.getSettings_().endingStart == ZeroSlopeEnding)
        #expect(interpolant.getSettings_().endingEnd == WrapAroundEnding)
    }
}

private struct CubicSplineInterpolant: Interpolant {
    var parameterPositions: [CGFloat]
    var _cachedIndex: Int
    var resultBuffer: [CGFloat]
    var sampleValues: [CGFloat]
    var valueSize: Int
    var settings: InterpolantSettings?

    init(
        _ parameterPositions: [CGFloat],
        _ sampleValues: [CGFloat],
        _ sampleSize: Int,
        _ resultBuffer: [CGFloat]? = nil,
    ) {
        self.parameterPositions = parameterPositions
        self._cachedIndex = 0
        self.resultBuffer = resultBuffer ?? Array(repeating: 0, count: sampleSize)
        self.sampleValues = sampleValues
        self.valueSize = sampleSize
        self.settings = nil
    }

    mutating func copySampleValue_(_ index: Int) -> [CGFloat] {
        let stride = valueSize
        let offset = index * stride * 3 + stride
        resultBuffer.ensureSize(stride)
        let values = sampleValues
        for i in 0..<stride {
            resultBuffer[i] = values[offset + i]
        }
        return resultBuffer
    }

    mutating func interpolate_(_ i1: Int, _ t0: CGFloat, _ t: CGFloat, _ t1: CGFloat) -> [CGFloat] {
        let stride = valueSize
        let values = sampleValues
        let stride2 = stride * 2
        let stride3 = stride * 3
        let td = t1 - t0
        let p = (t - t0) / td
        let pp = p * p
        let ppp = pp * p
        let offset1 = i1 * stride3
        let offset0 = offset1 - stride3
        let s2 = -2 * ppp + 3 * pp
        let s3 = ppp - pp
        let s0 = 1 - s2
        let s1 = s3 - pp + p

        resultBuffer.ensureSize(stride)
        for i in 0..<stride {
            let p0 = values[offset0 + i + stride]
            let m0 = values[offset0 + i + stride2] * td
            let p1 = values[offset1 + i + stride]
            let m1 = values[offset1 + i] * td
            resultBuffer[i] = s0 * p0 + s1 * m0 + s2 * p1 + s3 * m1
        }
        return resultBuffer
    }
}

@Suite("CustomInterpolant")
struct CustomInterpolantTests {
    @Test("Extending")
    func extending() {
        let object = CubicSplineInterpolant([0, 1], [0, 0, 0, 0, 0, 0], 1, [])
        let typed: any Interpolant = object
        #expect(typed.valueSize == 1)
    }

    @Test("evaluate")
    func evaluate() {
        let positions: [CGFloat] = [0, 1]
        let values: [CGFloat] = [0, 0, 1, -1, 1, 0]
        var interpolant = CubicSplineInterpolant(positions, values, 1, [0])

        #expect(interpolant.evaluate(0) == [0])
        #expect(interpolant.evaluate(1) == [1])
        #expect(interpolant.evaluate(0.5) == [0.75])
        #expect(interpolant.evaluate(-1) == [0])
        #expect(interpolant.evaluate(2) == [1])
    }
}
