import Foundation
import Testing
import ThreeCore
import ThreeCurves
import ThreeMath

@testable import ThreeGeometries

@MainActor
@Suite("TubeGeometry")
struct TubeGeometryTests {
    private func makeGeometries() -> [TubeGeometry] {
        let path = LineCurve3(Vector3(0, 0, 0), Vector3(0, 1, 0))
        return [
            TubeGeometry(),
            TubeGeometry(path),
            TubeGeometry(path, 16),
            TubeGeometry(path, 16, 2),
            TubeGeometry(path, 16, 2, 4),
            TubeGeometry(path, 16, 2, 4, true),
        ]
    }

    @Test("Extending")
    func extending() {
        #expect((TubeGeometry() as Any) is BufferGeometry)
    }

    @Test("Instancing")
    func instancing() {
        #expect(TubeGeometry().type == "TubeGeometry")
    }

    @Test("type")
    func type() {
        #expect(TubeGeometry().type == "TubeGeometry")
    }

    @Test("Standard geometry tests")
    func standardGeometryTests() {
        runStandardGeometryTests(makeGeometries())
    }

    @Test("attributes and bounds")
    func attributesAndBounds() {
        let path = LineCurve3(Vector3(0, 0, 0), Vector3(0, 1, 0))
        let geometry = TubeGeometry(path)
        #expect(geometry.isTubeGeometry)
        #expect(geometry.parameters.tubularSegments == 64)
        #expect(geometry.parameters.radius == 1)
        #expect(geometry.parameters.radialSegments == 8)
        #expect(geometry.parameters.closed == false)
        #expect(geometry.getAttribute("position")?.count == 65 * 9)
        #expect(geometry.getAttribute("normal")?.count == 65 * 9)
        #expect(geometry.getAttribute("uv")?.count == 65 * 9)
        #expect(geometry.getIndex()?.count == 64 * 8 * 6)
        #expect(geometry.groups.isEmpty)
        #expect(geometry.tangents.count == 65)
        #expect(geometry.normals.count == 65)
        #expect(geometry.binormals.count == 65)

        geometry.computeBoundingBox()
        expectClose(geometry.boundingBox!.min, Vector3(-1, 0, -1), tolerance: 0.001)
        expectClose(geometry.boundingBox!.max, Vector3(1, 1, 1), tolerance: 0.001)

        let normals = geometry.getAttribute("normal")!
        for i in 0..<normals.count {
            let x = normals.getX(i)
            let y = normals.getY(i)
            let z = normals.getZ(i)
            expectClose(sqrt(x * x + y * y + z * z), 1, tolerance: 0.001)
        }

        let uvs = geometry.getAttribute("uv")!.array.toArray()
        #expect(uvs.prefix(2).map { $0 } == [0, 0])
        #expect(uvs.suffix(2).map { $0 } == [1, 1])
    }

    @Test("radial segments and radius")
    func radialSegmentsAndRadius() {
        let path = LineCurve3(Vector3(0, 0, 0), Vector3(0, 1, 0))
        let geometry = TubeGeometry(path, 4, 0.5, 4, false)
        #expect(geometry.getAttribute("position")?.count == 5 * 5)
        #expect(geometry.getIndex()?.count == 4 * 4 * 6)

        geometry.computeBoundingBox()
        expectClose(geometry.boundingBox!.min.x, -0.5, tolerance: 0.001)
        expectClose(geometry.boundingBox!.max.x, 0.5, tolerance: 0.001)
    }

    @Test("closed tube duplicates first ring")
    func closedTube() {
        let path = LineCurve3(Vector3(0, 0, 0), Vector3(0, 1, 0))
        let geometry = TubeGeometry(path, 4, 1, 4, true)
        #expect(geometry.getAttribute("position")?.count == 5 * 5)
        let positions = geometry.getAttribute("position")!.array.toArray()
        let ringSize = 5 * 3
        let firstRing = Array(positions[0..<ringSize])
        let lastRing = Array(positions[(positions.count - ringSize)...])
        expectElementsClose(firstRing, lastRing, tolerance: 0.0001)
    }

    @Test("default path is a quadratic bezier")
    func defaultPath() {
        let geometry = TubeGeometry()
        #expect(geometry.parameters.path is QuadraticBezierCurve3)
        let path = geometry.parameters.path as! QuadraticBezierCurve3
        #expect(path.v0 == Vector3(-1, -1, 0))
        #expect(path.v1 == Vector3(-1, 1, 0))
        #expect(path.v2 == Vector3(1, 1, 0))
        expectClose(path.v0, Vector3(-1, -1, 0))
    }
}
