import Testing
import ThreeCore
import ThreeGeometries
import ThreeMath
import ThreeObjects

@MainActor
@Suite("LineSegments")
struct LineSegmentsTests {
    @Test("Extending")
    func extending() {
        let lineSegments = LineSegments()
        let root: Object3D = lineSegments
        let line: Line = lineSegments
        #expect(root === lineSegments)
        #expect(line === lineSegments)
    }

    @Test("Instancing")
    func instancing() {
        let object = LineSegments()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = LineSegments()
        #expect(object.type == "LineSegments")
    }

    @Test("isLineSegments")
    func isLineSegments() {
        let object = LineSegments()
        #expect(object.isLineSegments)
    }

    @Test("computeLineDistances")
    func computeLineDistances() {
        let geometry = BufferGeometry()
        geometry.setAttribute(
            "position",
            Float32BufferAttribute([0, 0, 0, 2, 0, 0, 5, 0, 0, 5, 3, 0], 3),
        )
        let segments = LineSegments(geometry)
        segments.computeLineDistances()
        guard let attr = geometry.attributes["lineDistance"] as? BufferAttribute else {
            Issue.record("missing lineDistance")
            return
        }
        #expect(attr.count == 4)
        expectClose(attr.getX(0), 0)
        expectClose(attr.getX(1), 2)
        expectClose(attr.getX(2), 2)
        expectClose(attr.getX(3), 5)
    }
}
