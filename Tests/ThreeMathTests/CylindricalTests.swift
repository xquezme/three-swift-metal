import Testing

@testable import ThreeMath

@Suite("Cylindrical")
struct CylindricalTests {
    @Test("Instancing")
    func instancing() {
        var c = Cylindrical()
        #expect(c.radius == 1)
        #expect(c.theta == 0)
        #expect(c.y == 0)

        c = Cylindrical(10, 0.5, 20)
        #expect(c.radius == 10)
        #expect(c.theta == 0.5)
        #expect(c.y == 20)
    }

    @Test("set/copy/clone")
    func setCopyClone() {
        var c = Cylindrical()
        c.set(2, 0.25, 3)
        #expect(c.radius == 2)
        #expect(c.theta == 0.25)
        #expect(c.y == 3)

        let copy = c.clone()
        #expect(copy == c)
        var copied = Cylindrical()
        copied.copy(c)
        #expect(copied == c)
    }

    @Test("setFromVector3")
    func setFromVector3() {
        var c = Cylindrical()
        c.setFromVector3(Vector3(0, 5, 1))
        expectClose(c.radius, 1)
        expectClose(c.theta, 0)
        #expect(c.y == 5)

        var fromCoords = Cylindrical()
        fromCoords.setFromCartesianCoords(1, 2, 0)
        expectClose(fromCoords.radius, 1)
        expectClose(fromCoords.theta, .pi / 2)
        #expect(fromCoords.y == 2)
    }
}
