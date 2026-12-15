import CoreGraphics
import Testing

@testable import ThreeMath

@Suite("CubicInterpolant")
struct CubicInterpolantTests {
    @Test("Extending")
    func extending() {
        let object = CubicInterpolant([], [1, 11, 2, 22, 3, 33], 2, [])
        let typed: any Interpolant = object
        #expect(typed.valueSize == 2)
    }

    @Test("Instancing")
    func instancing() {
        let object = CubicInterpolant([], [1, 11, 2, 22, 3, 33], 2, [])
        #expect(object.valueSize == 2)
        #expect(object.resultBuffer == [])
        #expect(object.settings == nil)
    }

    @Test("evaluate")
    func evaluate() {
        var interpolant = CubicInterpolant([0, 1, 2], [0, 1, 2], 1)

        expectClose(interpolant.evaluate(0)[0], 0)
        expectClose(interpolant.evaluate(0.5)[0], 0.5)
        expectClose(interpolant.evaluate(1.5)[0], 1.5)
        expectClose(interpolant.evaluate(1)[0], 1)
        expectClose(interpolant.evaluate(2)[0], 2)
        expectClose(interpolant.evaluate(-1)[0], 0)
        expectClose(interpolant.evaluate(3)[0], 2)
    }

    @Test("evaluate/ending modes")
    func evaluateEndingModes() {
        let positions: [CGFloat] = [0, 1, 2, 3]
        let values: [CGFloat] = [1, 2, 4, 3]

        for ending in [ZeroCurvatureEnding, ZeroSlopeEnding, WrapAroundEnding] {
            var interpolant = CubicInterpolant(positions, values, 1)
            interpolant.settings = InterpolantSettings(endingStart: ending, endingEnd: ending)

            let start = interpolant.evaluate(0)[0]
            let end = interpolant.evaluate(3)[0]
            #expect(start == 1)
            #expect(end == 3)

            for t: CGFloat in [0.25, 0.75, 1.5, 2.25, 2.75] {
                let value = interpolant.evaluate(t)[0]
                #expect(!value.isNaN)
            }
        }
    }
}
