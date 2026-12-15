import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMath

@MainActor
@Suite("MeshletGeometryUtils")
struct MeshletGeometryUtilsTests {
    @Test("Builds meshlet chunks and bounds")
    func meshlets() throws {
        #expect(MeshletGeometryUtils.MESHLET_SIZE == 64)
        #expect(MeshletGeometryUtils.MAX_LODS == 6)
        let geometry = BoxGeometry(1, 1, 1)
        let data = try MeshletGeometryUtils.createMeshlets(geometry)
        #expect(data.chunkCount == 1)
        #expect(data.chunkArray.count == 8)
        #expect(data.indexArray.count == 36)
        #expect(data.stride == 2)
        #expect(!data.vertexArray.isEmpty)
        #expect(data.lodOffsets.count == 6)
        #expect(data.lodCount == 6)
        #expect(data.lodOffsets[0].y == 12)
        #expect(data.lodTriangleEnds == [12])
        #expect(data.hasAttribute("position"))
        #expect(!data.hasAttribute("tangent"))
        #expect(data.geometry === geometry)
        #expect(data.boundingBox.max.x > 0)
        #expect(data.boundingSphere.radius > 0)
        let p = data.position(0)
        #expect(p.length() > 0)
        #expect(data.normal(0).length() > 0)
        let uv = data.uv(0)
        #expect(uv.x.isFinite && uv.y.isFinite)
        let bounds = data.chunkBounds(0)
        #expect(bounds.w > 0)
        let cone = data.chunkCone(0)
        #expect(cone.w > 0)
        #expect(data.layoutKey.hasSuffix("|"))

        var group = GeometryGroup(start: 0, count: 6, materialIndex: 0)
        let subset = try MeshletGeometryUtils.createMeshlets(geometry, group: group)
        #expect(subset.indexArray.count == 6)
        group.count = 100
        let clamped = try MeshletGeometryUtils.createMeshlets(geometry, group: group)
        #expect(clamped.indexArray.count == 36)
        let empty = BufferGeometry()
        #expect(throws: MeshletGeometryError.self) {
            try MeshletGeometryUtils.createMeshlets(empty)
        }
    }
}
