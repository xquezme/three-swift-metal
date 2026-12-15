import CoreGraphics
import Testing
import ThreeMath

@testable import ThreeCurves

@MainActor
@Suite("QuadraticBezierCurve3")
struct QuadraticBezierCurve3Tests {
    private func makeCurve() -> QuadraticBezierCurve3 {
        QuadraticBezierCurve3(
            Vector3(-10, 0, 2),
            Vector3(20, 15, -5),
            Vector3(10, 0, 10),
        )
    }

    @Test("Extending")
    func extending() {
        let object = QuadraticBezierCurve3()
        #expect(object is Curve<Vector3>)
    }

    @Test("Instancing")
    func instancing() {
        let object = QuadraticBezierCurve3()
        #expect(object.type == "QuadraticBezierCurve3")
    }

    @Test("type")
    func type() {
        let object = QuadraticBezierCurve3()
        #expect(object.type == "QuadraticBezierCurve3")
    }

    @Test("isQuadraticBezierCurve3")
    func isQuadraticBezierCurve3() {
        let object = QuadraticBezierCurve3()
        #expect(object.isQuadraticBezierCurve3)
    }

    @Test("Simple curve")
    func simpleCurve() {
        let curve = makeCurve()
        let expectedPoints = [
            Vector3(-10, 0, 2),
            Vector3(2.5, 5.625, -0.125),
            Vector3(10, 7.5, 0.5),
            Vector3(12.5, 5.625, 3.875),
            Vector3(10, 0, 10),
        ]
        var points = curve.getPoints(expectedPoints.count - 1)
        #expect(points.count == expectedPoints.count)
        for i in 0..<expectedPoints.count {
            expectClose(points[i], expectedPoints[i])
        }

        let curveRev = QuadraticBezierCurve3(curve.v2, curve.v1, curve.v0)
        points = curveRev.getPoints(expectedPoints.count - 1)
        #expect(points.count == expectedPoints.count)
        for i in 0..<expectedPoints.count {
            expectClose(points[i], expectedPoints[expectedPoints.count - 1 - i])
        }
    }

    @Test("getLength/getLengths")
    func getLengthGetLengths() {
        let curve = makeCurve()
        expectClose(curve.getLength(), 35.47294274967861)

        let expectedLengths: [CGFloat] = [
            0,
            13.871057998581074,
            21.62710402732536,
            26.226696400568883,
            34.91037361704809,
        ]
        let lengths = curve.getLengths(expectedLengths.count - 1)
        #expect(lengths.count == expectedLengths.count)
        for i in 0..<expectedLengths.count {
            expectClose(lengths[i], expectedLengths[i])
        }
    }

    @Test("getPointAt")
    func getPointAt() {
        let curve = makeCurve()
        let expectedPoints = [
            Vector3(-10, 0, 2),
            Vector3(-0.4981634504454243, 4.427089043881476, 0.19308849757196012),
            Vector3(6.149415812887238, 6.838853310980195, -0.20278120208668637),
            Vector3(10, 0, 10),
        ]
        let values: [CGFloat] = [0, 0.3, 0.5, 1]
        for i in 0..<values.count {
            expectClose(curve.getPointAt(values[i]), expectedPoints[i])
        }
    }

    @Test("getTangent/getTangentAt")
    func getTangentGetTangentAt() {
        let curve = makeCurve()
        let values: [CGFloat] = [0, 0.25, 0.5, 0.75, 1]
        let expectedTangents = [
            Vector3(0.8755715084258769, 0.4377711603816079, -0.2042815331129452),
            Vector3(0.9340289249885844, 0.3502608468707904, -0.07005216937416067),
            Vector3(0.9284766908853163, 0, 0.37139067635396156),
            Vector3(-3.669031233375946e-13, -0.6196442885791218, 0.7848827655333463),
            Vector3(-0.4263618889888853, -0.6396068005601663, 0.6396238584473043),
        ]
        for i in 0..<values.count {
            expectClose(curve.getTangent(values[i]), expectedTangents[i], tolerance: 1e-3)
        }

        let expectedAt = [
            Vector3(0.8755715084258769, 0.4377711603816079, -0.2042815331129452),
            Vector3(0.9060725703490549, 0.3984742932857448, -0.14230507668907377),
            Vector3(0.9621604167456882, 0.2688562845452628, 0.044312872940942424),
            Vector3(0.016586454041780826, -0.6163270940470614, 0.7873155674098058),
            Vector3(-0.4263618889888853, -0.6396068005601663, 0.6396238584473043),
        ]
        for i in 0..<values.count {
            expectClose(curve.getTangentAt(values[i]), expectedAt[i], tolerance: 1e-3)
        }
    }

    @Test("getUtoTmapping")
    func getUtoTmapping() {
        let curve = makeCurve()
        let start = curve.getUtoTmapping(0, 0)
        let end = curve.getUtoTmapping(0, curve.getLength())
        let somewhere = curve.getUtoTmapping(0.5, 1)
        #expect(start == 0)
        #expect(end == 1)
        expectClose(somewhere, 0.014760890927167196)
    }

    @Test("getSpacedPoints")
    func getSpacedPoints() {
        let curve = makeCurve()
        let expectedPoints = [
            Vector3(-10, 0, 2),
            Vector3(-3.712652983516992, 3.015179001762753, 0.6957120710270492),
            Vector3(2.7830973773262975, 5.730399338061483, -0.1452668772806931),
            Vector3(9.575825284074465, 7.48754187603603, 0.3461104039841496),
            Vector3(12.345199937734154, 4.575759904730531, 5.142117429101656),
            Vector3(10, 0, 10),
        ]
        let points = curve.getSpacedPoints()
        #expect(points.count == expectedPoints.count)
        for i in 0..<expectedPoints.count {
            expectClose(points[i], expectedPoints[i])
        }
    }

    @Test("computeFrenetFrames")
    func computeFrenetFrames() {
        let curve = makeCurve()
        let frames = curve.computeFrenetFrames(2, false)
        let expectedBinormals = [
            Vector3(-0.447201668889759, 0.8944331542056199, 0),
            Vector3(-0.2684231751110917, 0.9631753839815436, -0.01556209353802903),
            Vector3(0.3459273556592433, 0.53807011680075, 0.7686447905324219),
        ]
        let expectedNormals = [
            Vector3(-0.18271617600817133, -0.09135504253146765, -0.9789121795283909),
            Vector3(0.046865035058597876, -0.003078628350883253, -0.9988964863970807),
            Vector3(0.8357929194629689, -0.5489842348221077, 0.008155102228190641),
        ]
        let expectedTangents = [
            Vector3(0.8755715084258767, 0.4377711603816078, -0.20428153311294514),
            Vector3(0.9621604167456884, 0.26885628454526284, 0.04431287294094243),
            Vector3(-0.4263618889888853, -0.6396068005601663, 0.6396238584473043),
        ]
        for i in 0..<3 {
            expectClose(frames.binormals[i], expectedBinormals[i], tolerance: 1e-3)
            expectClose(frames.normals[i], expectedNormals[i], tolerance: 1e-3)
            expectClose(frames.tangents[i], expectedTangents[i], tolerance: 1e-3)
        }
    }

    @Test("copy, clone and JSON")
    func copyAndJSON() {
        let curve = makeCurve()
        let copy = curve.clone()
        #expect(copy !== curve)
        expectClose(copy.v0, curve.v0)
        expectClose(copy.v1, curve.v1)
        expectClose(copy.v2, curve.v2)

        let restored = QuadraticBezierCurve3().fromJSON(curve.toJSON())
        expectClose(restored.v0, curve.v0)
        expectClose(restored.v1, curve.v1)
        expectClose(restored.v2, curve.v2)
    }
}
