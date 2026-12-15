import CoreGraphics
import Testing
import ThreeCurves
import ThreeMath

@MainActor
@Suite("NURBS")
struct NURBSTests {
    private func makeCurve() -> NURBSCurve {
        let degree = 3
        var knots = [CGFloat](repeating: 0, count: degree + 1)
        var controlPoints: [Vector4] = []
        let count = 20
        for i in 0..<count {
            controlPoints.append(
                Vector4(
                    CGFloat((i * 7) % 13) / 13,
                    CGFloat((i * 5) % 11) / 11,
                    CGFloat((i * 3) % 7) / 7,
                    1,
                )
            )
            let knot = CGFloat(i + 1) / CGFloat(count - degree)
            knots.append(MathUtils.clamp(knot, 0, 1))
        }
        return NURBSCurve(degree: degree, knots: knots, controlPoints: controlPoints)
    }

    @Test("Clone copies properties without sharing storage")
    func clone() {
        let curve = makeCurve()
        let clone = curve.clone() as! NURBSCurve
        #expect(clone.degree == curve.degree)
        #expect(clone.knots == curve.knots)
        #expect(clone.controlPoints == curve.controlPoints)
        #expect(clone.startKnot == curve.startKnot)
        #expect(clone.endKnot == curve.endKnot)
        #expect(clone.controlPoints[0].x == curve.controlPoints[0].x)
        let pointA = curve.getPoint(0.5)
        let pointB = clone.getPoint(0.5)
        #expect(abs(pointA.x - pointB.x) < 1e-5)
    }

    @Test("toJSON and fromJSON round trip")
    func json() {
        let curve = makeCurve()
        let json = curve.toJSON()
        #expect((json["degree"] as? Int) == curve.degree)
        #expect((json["knots"] as? [CGFloat]) == curve.knots)
        #expect((json["startKnot"] as? Int) == curve.startKnot)
        let restored = NURBSCurve().fromJSON(json) as! NURBSCurve
        #expect(restored.degree == curve.degree)
        #expect(restored.knots == curve.knots)
        #expect(restored.controlPoints.map { $0.toArray() } == curve.controlPoints.map { $0.toArray() })
        #expect(restored.startKnot == curve.startKnot)
        #expect(restored.endKnot == curve.endKnot)
    }

    @Test("Tangent is normalized")
    func tangent() {
        let curve = makeCurve()
        let tangent = curve.getTangent(0.5)
        #expect(abs(tangent.length() - 1) < 1e-4)
    }

    @Test("Surface and volume evaluate planar grids")
    func surfaceAndVolume() {
        let knots: [CGFloat] = [0, 0, 1, 1]
        let controlPoints = [
            [Vector4(0, 0, 0, 1), Vector4(0, 1, 0, 1)],
            [Vector4(1, 0, 0, 1), Vector4(1, 1, 0, 1)],
        ]
        let surface = NURBSSurface(degree1: 1, degree2: 1, knots1: knots, knots2: knots, controlPoints: controlPoints)
        let point = surface.getPoint(0.25, 0.75)
        #expect(abs(point.x - 0.25) < 1e-4)
        #expect(abs(point.y - 0.75) < 1e-4)
        let volumePoints = [
            [[Vector4(0, 0, 0, 1), Vector4(0, 0, 1, 1)], [Vector4(0, 1, 0, 1), Vector4(0, 1, 1, 1)]],
            [[Vector4(1, 0, 0, 1), Vector4(1, 0, 1, 1)], [Vector4(1, 1, 0, 1), Vector4(1, 1, 1, 1)]],
        ]
        let volume = NURBSVolume(
            degree1: 1,
            degree2: 1,
            degree3: 1,
            knots1: knots,
            knots2: knots,
            knots3: knots,
            controlPoints: volumePoints,
        )
        let volumePoint = volume.getPoint(0.5, 0.25, 0.75)
        #expect(abs(volumePoint.x - 0.5) < 1e-4)
        #expect(abs(volumePoint.y - 0.25) < 1e-4)
        #expect(abs(volumePoint.z - 0.75) < 1e-4)
    }
}
