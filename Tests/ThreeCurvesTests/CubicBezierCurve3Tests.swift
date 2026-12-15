import CoreGraphics
import Testing
import ThreeMath

@testable import ThreeCurves

@MainActor
@Suite("CubicBezierCurve3")
struct CubicBezierCurve3Tests {
    private func makeCurve() -> CubicBezierCurve3 {
        CubicBezierCurve3(
            Vector3(-10, 0, 2),
            Vector3(-5, 15, 4),
            Vector3(20, 15, -5),
            Vector3(10, 0, 10),
        )
    }

    @Test("Extending")
    func extending() {
        let object = CubicBezierCurve3()
        #expect(object is Curve<Vector3>)
    }

    @Test("Instancing")
    func instancing() {
        let object = CubicBezierCurve3()
        #expect(object.type == "CubicBezierCurve3")
    }

    @Test("type")
    func type() {
        let object = CubicBezierCurve3()
        #expect(object.type == "CubicBezierCurve3")
    }

    @Test("isCubicBezierCurve3")
    func isCubicBezierCurve3() {
        let object = CubicBezierCurve3()
        #expect(object.isCubicBezierCurve3)
    }

    @Test("Simple curve")
    func simpleCurve() {
        let curve = makeCurve()
        let expectedPoints = [
            Vector3(-10, 0, 2),
            Vector3(-3.359375, 8.4375, 1.984375),
            Vector3(5.625, 11.25, 1.125),
            Vector3(11.796875, 8.4375, 2.703125),
            Vector3(10, 0, 10),
        ]
        var points = curve.getPoints(expectedPoints.count - 1)
        #expect(points.count == expectedPoints.count)
        for i in 0..<expectedPoints.count {
            expectClose(points[i], expectedPoints[i])
        }

        let curveRev = CubicBezierCurve3(curve.v3, curve.v2, curve.v1, curve.v0)
        points = curveRev.getPoints(expectedPoints.count - 1)
        #expect(points.count == expectedPoints.count)
        for i in 0..<expectedPoints.count {
            expectClose(points[i], expectedPoints[expectedPoints.count - 1 - i])
        }
    }

    @Test("getLength/getLengths")
    func getLengthGetLengths() {
        let curve = makeCurve()
        expectClose(curve.getLength(), 39.58103024989427)

        let expectedLengths: [CGFloat] = [
            0,
            10.73729718231036,
            20.19074500737662,
            27.154413277853756,
            38.453287150114214,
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
            Vector3(-2.591880240484318, 8.908333501170798, 1.8953420625251136),
            Vector3(4.866251460832755, 11.22787914038507, 1.150832855206874),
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
            Vector3(0.3138715439944244, 0.9411440474105875, 0.12542940601858074),
            Vector3(0.8351825262580098, 0.54174002562179, -0.09480449605683638),
            Vector3(0.9997531780538501, 0, -0.02221672728433752),
            Vector3(0.40693407933981185, -0.7512629496079668, 0.5196235518317053),
            Vector3(-0.42632467075185815, -0.6396469221230213, 0.6396085444448543),
        ]
        for i in 0..<values.count {
            expectClose(curve.getTangent(values[i]), expectedTangents[i], tolerance: 1e-3)
        }

        let expectedAt = [
            Vector3(0.3138715439944244, 0.9411440474105875, 0.12542940601858074),
            Vector3(0.8016539573770751, 0.5918626760037707, -0.08396133262002324),
            Vector3(0.997337559412928, 0.05740742907719314, -0.044968652092444425),
            Vector3(0.1389373097746809, -0.7882209938358005, 0.5995032016837588),
            Vector3(-0.42632467075185815, -0.6396469221230213, 0.6396085444448543),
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
        expectClose(somewhere, 0.021163245321323316)
    }

    @Test("getSpacedPoints")
    func getSpacedPoints() {
        let curve = makeCurve()
        let expectedPoints = [
            Vector3(-10, 0, 2),
            Vector3(-5.756524515061918, 6.568020242700483, 2.22116711170301),
            Vector3(1.0003511895116906, 10.49656064587831, 1.4727101010850698),
            Vector3(8.767656412295171, 10.784286845278622, 1.2873599519775174),
            Vector3(12.306772513558396, 5.545103788071547, 4.909948454535794),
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
            Vector3(-0.9486358543207215, 0.316370061632252, -6.938893903907228e-18),
            Vector3(-0.05491430765311864, 0.9969838307670049, 0.054842137122173326),
            Vector3(0.5944656510461876, 0.334836503700931, 0.7310917216844742),
        ]
        let expectedNormals = [
            Vector3(0.03968210891259515, 0.11898683173537697, -0.9921025471723304),
            Vector3(-0.047981365124836806, 0.05222670079466692, -0.9974819097732357),
            Vector3(0.6818048583242511, -0.6919077473246573, -0.23749906180354932),
        ]
        let expectedTangents = [
            Vector3(0.3138715439944244, 0.9411440474105875, 0.12542940601858074),
            Vector3(0.9973375594129282, 0.05740742907719315, -0.04496865209244443),
            Vector3(-0.42632467075185815, -0.6396469221230213, 0.6396085444448543),
        ]

        #expect(frames.binormals.count == 3)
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
        expectClose(copy.v3, curve.v3)

        let restored = CubicBezierCurve3().fromJSON(curve.toJSON())
        expectClose(restored.v0, curve.v0)
        expectClose(restored.v1, curve.v1)
        expectClose(restored.v2, curve.v2)
        expectClose(restored.v3, curve.v3)
    }
}
