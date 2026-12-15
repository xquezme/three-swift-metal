import CoreGraphics
import Foundation
import Testing

@testable import ThreeMath

@Suite("Spherical")
struct SphericalTests {
    @Test("Instancing")
    func instancing() {
        var s = Spherical()
        #expect(s.radius == 1)
        #expect(s.phi == 0)
        #expect(s.theta == 0)

        s = Spherical(10, 0.5, 1.0)
        #expect(s.radius == 10)
        #expect(s.phi == 0.5)
        #expect(s.theta == 1.0)
    }

    @Test("set/copy/clone")
    func setCopyClone() {
        var s = Spherical()
        s.set(2, 0.25, 0.5)
        #expect(s.radius == 2)
        #expect(s.phi == 0.25)
        #expect(s.theta == 0.5)

        let copy = s.clone()
        #expect(copy == s)
        var copied = Spherical()
        copied.copy(s)
        #expect(copied == s)
    }

    @Test("makeSafe")
    func makeSafe() {
        var s = Spherical(1, -1, 0)
        s.makeSafe()
        #expect(s.phi == 0.000001)

        s = Spherical(1, CGFloat.pi, 0)
        s.makeSafe()
        expectClose(s.phi, CGFloat.pi - 0.000001, tolerance: 1e-5)
    }

    @Test("setFromVector3")
    func setFromVector3() {
        var s = Spherical()
        s.setFromVector3(Vector3(0, 1, 0))
        expectClose(s.radius, 1)
        expectClose(s.phi, 0)
        expectClose(s.theta, 0)

        var fromCoords = Spherical()
        fromCoords.setFromCartesianCoords(1, 0, 0)
        expectClose(fromCoords.radius, 1)
        expectClose(fromCoords.phi, .pi / 2)
        expectClose(fromCoords.theta, .pi / 2)
    }
}
