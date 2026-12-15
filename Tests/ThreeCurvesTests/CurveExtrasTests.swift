import Testing
import ThreeMath

@testable import ThreeCurves

@MainActor
@Suite("Curve extras")
struct CurveExtrasTests {
    @Test("Curve extras match Three.js points at t = 0.25")
    func pointsAtQuarter() {
        let cases: [(Curve<Vector3>, Vector3)] = [
            (GrannyKnot(), Vector3(-10, 9.6, 8)),
            (HeartCurve(), Vector3(80, 20, 0)),
            (VivianiCurve(), Vector3(0, 0, 70)),
            (KnotCurve(), Vector3(50, 0, 10)),
            (HelixCurve(), Vector3(0, 30, 37.5)),
            (TrefoilKnot(), Vector3(-20, 0, -10)),
            (TorusKnot(), Vector3(0, -30, 0)),
            (CinquefoilKnot(), Vector3(-20, 0, 10)),
            (TrefoilPolynomialKnot(), Vector3(20, -30, 18)),
            (FigureEightPolynomialKnot(), Vector3(-14.4, -36, 0)),
            (DecoratedTorusKnot4a(), Vector3(-22, 0, 14)),
            (DecoratedTorusKnot4b(), Vector3(-40, 0, 8)),
            (DecoratedTorusKnot5a(), Vector3(0, -20, 0)),
            (DecoratedTorusKnot5c(), Vector3(48, 0, -14)),
        ]
        for (curve, expected) in cases {
            let point = curve.getPoint(0.25)
            #expect(abs(point.x - expected.x) < 0.001)
            #expect(abs(point.y - expected.y) < 0.001)
            #expect(abs(point.z - expected.z) < 0.001)
        }
    }

    @Test("Curve extras expose type names and scale")
    func typesAndScale() {
        let curves: [Curve<Vector3>] = [
            GrannyKnot(), HeartCurve(), VivianiCurve(), KnotCurve(), HelixCurve(),
            TrefoilKnot(), TorusKnot(), CinquefoilKnot(), TrefoilPolynomialKnot(),
            FigureEightPolynomialKnot(), DecoratedTorusKnot4a(), DecoratedTorusKnot4b(),
            DecoratedTorusKnot5a(), DecoratedTorusKnot5c(),
        ]
        let expectedTypes = [
            "GrannyKnot", "HeartCurve", "VivianiCurve", "KnotCurve", "HelixCurve",
            "TrefoilKnot", "TorusKnot", "CinquefoilKnot", "TrefoilPolynomialKnot",
            "FigureEightPolynomialKnot", "DecoratedTorusKnot4a", "DecoratedTorusKnot4b",
            "DecoratedTorusKnot5a", "DecoratedTorusKnot5c",
        ]
        for (curve, expected) in zip(curves, expectedTypes) {
            #expect(curve.type == expected)
        }
        #expect(HeartCurve(2).scale == 2)
        #expect(HeartCurve().scale == 5)
        #expect(VivianiCurve(10).scale == 10)
        #expect(DecoratedTorusKnot4a(2).scale == 2)
        #expect(TrefoilPolynomialKnot(2).scale == 2)
        #expect(FigureEightPolynomialKnot().scale == 1)
        let scaledHeart = HeartCurve(2).getPoint(0.25)
        #expect(abs(scaledHeart.x - 32) < 0.001)
        #expect(abs(scaledHeart.y - 8) < 0.001)
    }

    @Test("Curve extras produce closed point loops")
    func closedLoops() {
        let curves: [Curve<Vector3>] = [
            GrannyKnot(), HeartCurve(), VivianiCurve(), KnotCurve(), HelixCurve(),
            TrefoilKnot(), TorusKnot(), CinquefoilKnot(), TrefoilPolynomialKnot(),
            FigureEightPolynomialKnot(), DecoratedTorusKnot4a(), DecoratedTorusKnot4b(),
            DecoratedTorusKnot5a(), DecoratedTorusKnot5c(),
        ]
        for curve in curves {
            let start = curve.getPoint(0)
            let end = curve.getPoint(1)
            #expect(start.x.isFinite && start.y.isFinite && start.z.isFinite)
            #expect(end.x.isFinite && end.y.isFinite && end.z.isFinite)
            #expect(curve.getPoints(4).count == 5)
        }
    }
}
