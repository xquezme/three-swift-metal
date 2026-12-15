import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("TubePainter")
struct TubePainterTests {
    @Test("Paints tubes and updates geometry buffers")
    func paintsTubes() {
        let painter = TubePainter()
        #expect(painter.mesh.frustumCulled == false)
        let material = painter.mesh.material as? MeshStandardMaterial
        #expect(material?.vertexColors == true)
        let geometry = painter.mesh.geometry
        #expect(geometry.drawRange.count == 0)
        painter.moveTo(Vector3(0, 0, 0))
        painter.setSize(10)
        painter.setColor(Color(1, 0, 0))
        painter.lineTo(Vector3(0, 0, -1))
        let geometryRef = painter.mesh.geometry
        #expect(geometryRef.drawRange.count > 0)
        let firstCount = geometryRef.drawRange.count
        let positions = geometryRef.attributes["position"] as? BufferAttribute
        let normals = geometryRef.attributes["normal"] as? BufferAttribute
        let colors = geometryRef.attributes["color"] as? BufferAttribute
        #expect(positions?.count == 1_000_000)
        #expect(normals?.count == 1_000_000)
        #expect(colors?.count == 1_000_000)
        #expect(positions?.usage == DynamicDrawUsage)
        painter.update()
        #expect(positions?.updateRanges.isEmpty == false)
        painter.lineTo(Vector3(0, 0, -2))
        #expect(geometryRef.drawRange.count > firstCount)
        painter.update()
        let color = colors?.getX(0)
        #expect(abs((color ?? 0) - 1) < 1e-4)
    }

    @Test("MoveTo resets the stroke caps")
    func moveToResets() {
        let painter = TubePainter()
        painter.moveTo(Vector3(0, 0, 0))
        painter.lineTo(Vector3(1, 0, 0))
        painter.update()
        let geometryRef = painter.mesh.geometry
        let before = geometryRef.drawRange.count
        painter.moveTo(Vector3(5, 0, 0))
        painter.lineTo(Vector3(5, 1, 0))
        painter.update()
        #expect(geometryRef.drawRange.count > before)
    }
}
