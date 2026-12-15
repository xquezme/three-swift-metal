import Testing
import ThreeCore
import ThreeGeometries

@MainActor
@Suite("TeapotGeometry")
struct TeapotGeometryTests {
    @Test("Tessellates patches and removes degenerate triangles")
    func tessellatesPatches() {
        let geometry = TeapotGeometry()
        let index = geometry.index as? BufferAttribute
        let position = geometry.attributes["position"] as? BufferAttribute
        let normal = geometry.attributes["normal"] as? BufferAttribute
        let uv = geometry.attributes["uv"] as? BufferAttribute
        #expect(index?.count == 6320 * 3)
        #expect(position?.count == 32 * 11 * 11)
        #expect(normal?.count == 32 * 11 * 11)
        #expect(uv?.count == 32 * 11 * 11)
        #expect(geometry.boundingSphere != nil)
        #expect((geometry.boundingSphere?.radius ?? 0) > 20)
    }

    @Test("Honors segment and surface options")
    func surfaceOptions() {
        let full = TeapotGeometry(size: 10, segments: 2)
        #expect(full.index?.count == 240 * 3)
        let bodyOnly = TeapotGeometry(size: 10, segments: 2, bottom: false, lid: false, body: true)
        #expect(bodyOnly.index?.count == 160 * 3)
        let clamped = TeapotGeometry(size: 1, segments: 0, fitLid: false, blinn: false)
        #expect((clamped.index?.count ?? 0) > 0)
        #expect(clamped.attributes["normal"] != nil)
    }
}
