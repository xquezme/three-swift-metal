import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("FatLineObjects")
struct FatLineObjectsTests {
    @Test("Builds fat line materials, segment meshes, and wireframes")
    func fatLines() {
        let material = LineMaterial()
        #expect(material.type == "LineMaterial")
        material.linewidth = 4
        material.dashed = true
        material.dashScale = 2
        material.dashSize = 3
        material.gapSize = 1
        material.dashOffset = 0.5
        material.worldUnits = true
        material.resolution = Vector2(320, 240)
        #expect(material.linewidth == 4 && material.dashed)
        #expect(material.resolution.x == 320)

        let segments = LineSegments2(geometry: LineSegmentsGeometry(), material: material)
        #expect(segments.isLineSegments2)
        segments.setPositions([0, 0, 0, 3, 0, 0, 3, 0, 0, 3, 4, 0])
        let geometry = segments.geometry as? LineSegmentsGeometry
        #expect(geometry?.attributes["instanceStart"] != nil)
        #expect(geometry?.attributes["instanceEnd"] != nil)
        #expect(geometry?.attributes["instanceDistanceStart"] != nil)
        #expect(geometry?.attributes["instanceDistanceEnd"] != nil)
        #expect(segments.lineDistances.count == 4)
        #expect(segments.lineDistances.last ?? 0 == 7)
        segments.setColors([1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 1, 0])
        #expect(geometry?.attributes["instanceColorStart"] != nil)

        let line = Line2(points: [Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(1, 1, 0)])
        #expect(line.isLine2)
        let lineGeometry = line.geometry as? LineGeometry
        #expect((lineGeometry?.attributes["instanceStart"] as? InterleavedBufferAttribute)?.count == 2)
        #expect(line.lineDistances.last ?? 0 > 1.9)

        let wire = Wireframe(geometry: BoxGeometry(1, 1, 1), material: material)
        #expect(wire.isWireframe)
        #expect(wire.geometry is WireframeGeometry2)
        #expect(wire.geometry.attributes["instanceStart"] != nil)
    }
}
