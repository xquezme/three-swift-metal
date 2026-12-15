import Testing
import ThreeMath

@testable import ThreeCurves

@MainActor
@Suite("ArcCurve")
struct ArcCurveTests {
    @Test("Extending")
    func extending() {
        let object = ArcCurve()
        #expect(object is EllipseCurve)
    }

    @Test("Instancing")
    func instancing() {
        let object = ArcCurve()
        #expect(object is EllipseCurve)
        #expect(object.type == "ArcCurve")
    }

    @Test("type")
    func type() {
        let object = ArcCurve()
        #expect(object.type == "ArcCurve")
    }

    @Test("isArcCurve")
    func isArcCurve() {
        let object = ArcCurve()
        #expect(object.isArcCurve)
        #expect(object.isEllipseCurve)
    }

    @Test("Arc defaults to a full circle radius")
    func arcDefaults() {
        let curve = ArcCurve(2, 3, 5, 0, .pi, false)
        #expect(curve.aX == 2)
        #expect(curve.aY == 3)
        #expect(curve.xRadius == 5)
        #expect(curve.yRadius == 5)
        #expect(curve.aClockwise == false)
    }
}
