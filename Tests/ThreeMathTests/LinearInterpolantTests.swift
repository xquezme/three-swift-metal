import Testing

@testable import ThreeMath

@Suite("LinearInterpolant")
struct LinearInterpolantTests {
    @Test("Extending")
    func extending() {
        let object = LinearInterpolant([], [1, 11, 2, 22, 3, 33], 2, [])
        let typed: any Interpolant = object
        #expect(typed.valueSize == 2)
    }

    @Test("Instancing")
    func instancing() {
        let object = LinearInterpolant([], [1, 11, 2, 22, 3, 33], 2, [])
        #expect(object.valueSize == 2)
        #expect(object.resultBuffer == [])
        #expect(object.settings == nil)
    }

    @Test("evaluate")
    func evaluate() {
        var interpolant = LinearInterpolant([0, 1, 2], [0, 0, 2, 4, 4, 8], 2)

        #expect(interpolant.evaluate(0.5) == [1, 2])
        #expect(interpolant.evaluate(1.5) == [3, 6])
        #expect(interpolant.evaluate(-1) == [0, 0])
        #expect(interpolant.evaluate(3) == [4, 8])
    }
}
