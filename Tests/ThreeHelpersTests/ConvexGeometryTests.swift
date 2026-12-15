import Testing
import ThreeCore
import ThreeHelpers
import ThreeMath

@MainActor
@Suite("ConvexGeometry")
struct ConvexGeometryTests {
    @Test("Builds convex hull faces")
    func geometry() {
        let points = [
            Vector3(1, 1, 1), Vector3(-1, -1, 1),
            Vector3(-1, 1, -1), Vector3(1, -1, -1),
        ]
        let geometry = ConvexGeometry(points)
        #expect(geometry.type == "ConvexGeometry")
        #expect((geometry.attributes["position"]?.count ?? 0) >= 9)
        #expect(geometry.attributes["normal"] != nil)
        #expect(geometry.attributes["position"]?.count == geometry.attributes["normal"]?.count)
        #expect(geometry.boundingBox != nil)
        #expect(geometry.boundingSphere != nil)
        let rebuilt = ConvexGeometry().setFromPoints(points)
        #expect(rebuilt === rebuilt)
        #expect(geometry.attributes["position"]?.count == rebuilt.attributes["position"]?.count)
        let empty = ConvexGeometry()
        #expect((empty.attributes["position"]?.count ?? 0) == 0)
    }
}
