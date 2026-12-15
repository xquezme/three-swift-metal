import Testing

@testable import ThreeMath

@Suite("DiscreteInterpolant")
struct DiscreteInterpolantTests {
    @Test("Extending")
    func extending() {
        let object = DiscreteInterpolant([], [1, 11, 2, 22, 3, 33], 2, [])
        let typed: any Interpolant = object
        #expect(typed.valueSize == 2)
    }

    @Test("Instancing")
    func instancing() {
        let object = DiscreteInterpolant([], [1, 11, 2, 22, 3, 33], 2, [])
        #expect(object.valueSize == 2)
        #expect(object.resultBuffer == [])
        #expect(object.settings == nil)
    }

    @Test("evaluate")
    func evaluate() {
        var interpolant = DiscreteInterpolant([0, 1, 2], [1, 11, 2, 22, 3, 33], 2)

        #expect(interpolant.evaluate(0.5) == [1, 11])
        #expect(interpolant.evaluate(1) == [2, 22])
        #expect(interpolant.evaluate(1.5) == [2, 22])
        #expect(interpolant.evaluate(2.5) == [3, 33])
        #expect(interpolant.evaluate(-1) == [1, 11])
    }
}
