import CoreGraphics
import Testing
import ThreeMath

@testable import ThreeCurves

@MainActor
@Suite("CatmullRomCurve3")
struct CatmullRomCurve3Tests {
    private let positions = [
        Vector3(-60, -100, 60),
        Vector3(-60, 20, 60),
        Vector3(-60, 120, 60),
        Vector3(60, 20, -60),
        Vector3(60, -100, -60),
    ]

    @Test("Extending")
    func extending() {
        let object = CatmullRomCurve3()
        #expect(object is Curve<Vector3>)
    }

    @Test("Instancing")
    func instancing() {
        let object = CatmullRomCurve3()
        #expect(object.type == "CatmullRomCurve3")
        #expect(object.closed == false)
        #expect(object.curveType == .centripetal)
        #expect(object.tension == 0.5)
    }

    @Test("type")
    func type() {
        let object = CatmullRomCurve3()
        #expect(object.type == "CatmullRomCurve3")
    }

    @Test("isCatmullRomCurve3")
    func isCatmullRomCurve3() {
        let object = CatmullRomCurve3()
        #expect(object.isCatmullRomCurve3)
    }

    @Test("catmullrom check")
    func catmullromCheck() {
        let curve = CatmullRomCurve3(positions)
        curve.curveType = .catmullrom

        let expectedPoints = [
            Vector3(-60, -100, 60),
            Vector3(-60, -51.04, 60),
            Vector3(-60, -2.7199999999999998, 60),
            Vector3(-61.92, 44.48, 61.92),
            Vector3(-68.64, 95.36000000000001, 68.64),
            Vector3(-60, 120, 60),
            Vector3(-14.880000000000017, 95.36000000000001, 14.880000000000017),
            Vector3(41.75999999999997, 44.48000000000003, -41.75999999999997),
            Vector3(67.68, -2.720000000000023, -67.68),
            Vector3(65.75999999999999, -51.04000000000001, -65.75999999999999),
            Vector3(60, -100, -60),
        ]

        let points = curve.getPoints(10)
        #expect(points.count == expectedPoints.count)
        for i in 0..<expectedPoints.count {
            expectClose(points[i], expectedPoints[i])
        }
    }

    @Test("chordal basic check")
    func chordalBasicCheck() {
        let curve = CatmullRomCurve3(positions)
        curve.curveType = .chordal

        let expectedPoints = [
            Vector3(-60, -100, 60),
            Vector3(-60, -52, 60),
            Vector3(-60, -4, 60),
            Vector3(-60.656435889910924, 41.62455386421379, 60.656435889910924),
            Vector3(-62.95396150459915, 87.31049238896205, 62.95396150459915),
            Vector3(-60, 120, 60),
            Vector3(-16.302568199486444, 114.1500463116312, 16.302568199486444),
            Vector3(42.998098664956586, 54.017050116427455, -42.998098664956586),
            Vector3(63.542500175682434, -1.137153397546383, -63.542500175682434),
            Vector3(62.65687513176183, -49.85286504815978, -62.65687513176183),
            Vector3(60.00000000000001, -100, -60.00000000000001),
        ]

        let points = curve.getPoints(10)
        #expect(points.count == expectedPoints.count)
        for i in 0..<expectedPoints.count {
            expectClose(points[i], expectedPoints[i])
        }
    }

    @Test("centripetal basic check")
    func centripetalBasicCheck() {
        let curve = CatmullRomCurve3(positions)
        curve.curveType = .centripetal

        let expectedPoints = [
            Vector3(-60, -100, 60),
            Vector3(-60, -51.47527724919028, 60),
            Vector3(-60, -3.300369665587032, 60),
            Vector3(-61.13836565863938, 42.86306307781241, 61.13836565863938),
            Vector3(-65.1226454638772, 90.69743905511538, 65.1226454638772),
            Vector3(-60, 120, 60),
            Vector3(-15.620412575504497, 103.10790870179872, 15.620412575504497),
            Vector3(42.384384731047874, 48.35477686933143, -42.384384731047874),
            Vector3(65.25545512241153, -1.646250966068339, -65.25545512241153),
            Vector3(63.94159134180865, -50.234688224551256, -63.94159134180865),
            Vector3(59.99999999999999, -100, -59.99999999999999),
        ]

        let points = curve.getPoints(10)
        #expect(points.count == expectedPoints.count)
        for i in 0..<expectedPoints.count {
            expectClose(points[i], expectedPoints[i])
        }
    }

    @Test("closed catmullrom basic check")
    func closedCatmullromBasicCheck() {
        let curve = CatmullRomCurve3(positions)
        curve.curveType = .catmullrom
        curve.closed = true

        let expectedPoints = [
            Vector3(-60, -100, 60),
            Vector3(-67.5, -46.25, 67.5),
            Vector3(-60, 20, 60),
            Vector3(-67.5, 83.75, 67.5),
            Vector3(-60, 120, 60),
            Vector3(0, 83.75, 0),
            Vector3(60, 20, -60),
            Vector3(75, -46.25, -75),
            Vector3(60, -100, -60),
            Vector3(0, -115, 0),
            Vector3(-60, -100, 60),
        ]

        let points = curve.getPoints(10)
        #expect(points.count == expectedPoints.count)
        for i in 0..<expectedPoints.count {
            expectClose(points[i], expectedPoints[i])
        }
    }

    @Test("getLength/getLengths")
    func getLengthGetLengths() {
        let curve = CatmullRomCurve3(positions)
        curve.curveType = .catmullrom

        expectClose(curve.getLength(), 551.549686276872)

        let expectedLengths: [CGFloat] = [
            0,
            120,
            220,
            416.9771560359221,
            536.9771560359221,
        ]
        let lengths = curve.getLengths(expectedLengths.count - 1)
        #expect(lengths.count == expectedLengths.count)
        for i in 0..<expectedLengths.count {
            expectClose(lengths[i], expectedLengths[i])
        }
    }

    @Test("getPointAt")
    func getPointAt() {
        let curve = CatmullRomCurve3(positions)
        curve.curveType = .catmullrom

        let expectedPoints = [
            Vector3(-60, -100, 60),
            Vector3(-64.84177333183106, 64.86956465359813, 64.84177333183106),
            Vector3(-28.288507045700854, 104.83101184518996, 28.288507045700854),
            Vector3(60, -100, -60),
        ]
        let values: [CGFloat] = [0, 0.3, 0.5, 1]
        for i in 0..<values.count {
            expectClose(curve.getPointAt(values[i]), expectedPoints[i])
        }
    }

    @Test("getTangent/getTangentAt")
    func getTangentGetTangentAt() {
        let curve = CatmullRomCurve3(positions)
        curve.curveType = .catmullrom

        let values: [CGFloat] = [0, 0.25, 0.5, 0.75, 1]
        let expectedTangents = [
            Vector3(0, 1, 0),
            Vector3(-0.0001090274561657922, 0.9999999881130137, 0.0001090274561657922),
            Vector3(0.7071067811865475, -2.0930381713877622e-13, -0.7071067811865475),
            Vector3(0.43189437062802816, -0.7917919583070032, -0.43189437062802816),
            Vector3(-0.00019991333100812723, -0.9999999600346592, 0.00019991333100812723),
        ]
        for i in 0..<values.count {
            let tangent = curve.getTangent(values[i])
            expectClose(tangent.x, expectedTangents[i].x, tolerance: 1e-3)
            expectClose(tangent.y, expectedTangents[i].y, tolerance: 1e-3)
        }

        let expectedAt = [
            Vector3(0, 1, 0),
            Vector3(-0.10709018822205997, 0.9884651653817284, 0.10709018822205997),
            Vector3(0.6396363672964268, -0.4262987629159402, -0.6396363672964268),
            Vector3(0.5077298411616501, -0.6960034603275557, -0.5077298411616501),
            Vector3(-0.00019991333100812723, -0.9999999600346592, 0.00019991333100812723),
        ]
        for i in 0..<values.count {
            let tangent = curve.getTangentAt(values[i])
            expectClose(tangent.x, expectedAt[i].x, tolerance: 1e-3)
            expectClose(tangent.y, expectedAt[i].y, tolerance: 1e-3)
        }
    }

    @Test("computeFrenetFrames")
    func computeFrenetFrames() {
        let curve = CatmullRomCurve3(positions)
        curve.curveType = .catmullrom

        let frames = curve.computeFrenetFrames(2, false)
        let expectedBinormals = [
            Vector3(-1, 0, 0),
            Vector3(-0.28685061854203, 0.6396363672964267, -0.7131493814579701),
            Vector3(-1.9982670528160395e-8, -0.0001999133310081272, -0.9999999800173295),
        ]
        let expectedNormals = [
            Vector3(0, 0, -1),
            Vector3(-0.7131493814579699, -0.6396363672964268, -0.2868506185420297),
            Vector3(-0.9999999800173294, 0.00019991333100810582, -1.99826701852146e-8),
        ]
        let expectedTangents = [
            Vector3(0, 1, 0),
            Vector3(0.6396363672964269, -0.4262987629159403, -0.6396363672964269),
            Vector3(-0.0001999133310081273, -0.9999999600346594, 0.0001999133310081273),
        ]

        #expect(frames.binormals.count == 3)
        for i in 0..<3 {
            expectClose(frames.binormals[i], expectedBinormals[i], tolerance: 1e-3)
            expectClose(frames.normals[i], expectedNormals[i], tolerance: 1e-3)
            expectClose(frames.tangents[i], expectedTangents[i], tolerance: 1e-3)
        }
    }

    @Test("getUtoTmapping")
    func getUtoTmapping() {
        let curve = CatmullRomCurve3(positions)
        curve.curveType = .catmullrom

        let start = curve.getUtoTmapping(0, 0)
        let end = curve.getUtoTmapping(0, curve.getLength())
        let somewhere = curve.getUtoTmapping(0.5, 500)
        #expect(start == 0)
        #expect(end == 1)
        expectClose(somewhere, 0.8964116382083199, tolerance: 1e-4)
    }

    @Test("getSpacedPoints")
    func getSpacedPoints() {
        let curve = CatmullRomCurve3(positions)
        curve.curveType = .catmullrom

        let expectedPoints = [
            Vector3(-60, -100, 60),
            Vector3(-60, 10.311489426555056, 60),
            Vector3(-65.05889864636504, 117.99691802595966, 65.05889864636504),
            Vector3(6.054276900088592, 78.7153118386369, -6.054276900088592),
            Vector3(64.9991491385602, 8.386980812799566, -64.9991491385602),
            Vector3(60, -100, -60),
        ]
        let points = curve.getSpacedPoints()
        #expect(points.count == expectedPoints.count)
        for i in 0..<expectedPoints.count {
            expectClose(points[i], expectedPoints[i], tolerance: 1e-4)
        }
    }

    @Test("two points")
    func twoPoints() {
        let curve = CatmullRomCurve3(
            [
                Vector3(0, 0, 0),
                Vector3(10, 0, 0),
            ],
            false,
            .catmullrom,
        )
        let expectedPoints = [
            Vector3(0, 0, 0),
            Vector3(5, 0, 0),
            Vector3(10, 0, 0),
        ]
        let points = curve.getPoints(2)
        #expect(points.count == expectedPoints.count)
        for i in 0..<expectedPoints.count {
            expectClose(points[i], expectedPoints[i])
        }
    }

    @Test("copy, clone and JSON")
    func copyAndJSON() {
        let curve = CatmullRomCurve3(positions, true, .chordal, 0.75)
        let copy = curve.clone()
        #expect(copy !== curve)
        #expect(copy.type == "CatmullRomCurve3")
        #expect(copy.closed == true)
        #expect(copy.curveType == .chordal)
        #expect(copy.tension == 0.75)
        #expect(copy.points.count == positions.count)
        for i in 0..<positions.count {
            expectClose(copy.points[i], positions[i])
        }

        let json = curve.toJSON()
        #expect(json["closed"] as? Bool == true)
        #expect(json["curveType"] as? String == "chordal")
        #expect(json["tension"] as? CGFloat == 0.75)
        let restored = CatmullRomCurve3().fromJSON(json)
        #expect(restored.closed)
        #expect(restored.curveType == .chordal)
        #expect(restored.tension == 0.75)
        for i in 0..<positions.count {
            expectClose(restored.points[i], positions[i])
        }
    }

    @Test("closed Frenet frames align")
    func closedFrenetFrames() {
        let curve = CatmullRomCurve3(
            [
                Vector3(1, 0, 0),
                Vector3(0, 0, 1),
                Vector3(-1, 0, 0),
                Vector3(0, 0, -1),
            ],
            true,
            .centripetal,
        )
        let frames = curve.computeFrenetFrames(8, true)
        #expect(frames.tangents.count == 9)
        #expect(frames.normals.count == 9)
        #expect(frames.binormals.count == 9)
        expectClose(frames.tangents[0], frames.tangents[8], tolerance: 5e-3)
        expectClose(frames.normals[0], frames.normals[8], tolerance: 5e-3)
        expectClose(frames.binormals[0], frames.binormals[8], tolerance: 5e-3)
    }
}
