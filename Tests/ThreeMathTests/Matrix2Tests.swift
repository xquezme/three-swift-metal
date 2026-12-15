import Testing

@testable import ThreeMath

@Suite("Matrix2")
struct Matrix2Tests {
    @Test("Instancing")
    func instancing() {
        let a = Matrix2()
        #expect(a.elements == [1, 0, 0, 1])
        #expect(a.isMatrix2)

        let b = Matrix2(1, 2, 3, 4)
        #expect(b.elements == [1, 3, 2, 4])
    }

    @Test("set")
    func set() {
        var m = Matrix2()
        m.set(1, 2, 3, 4)
        #expect(m.elements == [1, 3, 2, 4])
    }

    @Test("identity")
    func identity() {
        var m = Matrix2(1, 2, 3, 4)
        m.identity()
        #expect(m.elements == [1, 0, 0, 1])
    }

    @Test("fromArray")
    func fromArray() {
        var m = Matrix2()
        m.fromArray([1, 2, 3, 4])
        #expect(m.elements == [1, 2, 3, 4])
        m.fromArray([9, 1, 2, 3, 4], 1)
        #expect(m.elements == [1, 2, 3, 4])
    }

    @Test("equals/hash")
    func equalsHash() {
        let a = Matrix2(1, 2, 3, 4)
        let b = Matrix2(1, 2, 3, 4)
        let c = Matrix2(4, 3, 2, 1)
        #expect(a == b)
        #expect(a.hashValue == b.hashValue)
        #expect(a != c)
    }
}
