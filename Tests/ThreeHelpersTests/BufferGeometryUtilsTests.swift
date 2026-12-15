import CoreGraphics
import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("BufferGeometryUtils")
struct BufferGeometryUtilsTests {
    @Test("Merges compatible indexed geometries")
    func mergesGeometries() {
        let a = BoxGeometry(1, 1, 1)
        let b = BoxGeometry(2, 2, 2)
        b.translate(4, 0, 0)
        let merged = BufferGeometryUtils.mergeGeometries([a, b])
        #expect(merged != nil)
        #expect(merged?.index?.count == (a.index?.count ?? 0) + (b.index?.count ?? 0))
        #expect(
            merged?.attributes["position"]?.count == (a.attributes["position"]?.count ?? 0)
                + (b.attributes["position"]?.count ?? 0)
        )
        #expect(merged?.attributes["normal"] != nil)
        #expect(merged?.attributes["uv"] != nil)
        let grouped = BufferGeometryUtils.mergeGeometries([a, b], useGroups: true)
        #expect(grouped?.groups.count == 2)
        #expect(grouped?.groups[0].count == a.index?.count)
        let nonIndexed = BoxGeometry(1, 1, 1).toNonIndexed()
        #expect(BufferGeometryUtils.mergeGeometries([a, nonIndexed]) == nil)
    }

    @Test("Merges compatible attributes")
    func mergesAttributes() {
        let a = BufferAttribute(TypedArray([1, 2, 3, 4, 5, 6], kind: .float32), 3)
        let b = BufferAttribute(TypedArray([7, 8, 9], kind: .float32), 3)
        let merged = BufferGeometryUtils.mergeAttributes([a, b])
        #expect(merged?.count == 3)
        #expect(merged?.itemSize == 3)
        #expect(merged?.getX(0) == 1)
        #expect(merged?.getZ(1) == 6)
        #expect(merged?.getX(2) == 7)
        let bad = BufferAttribute(TypedArray([1, 2, 3, 4], kind: .float32), 2)
        #expect(BufferGeometryUtils.mergeAttributes([a, bad]) == nil)
        let int = BufferAttribute(TypedArray([1, 2, 3], kind: .uint16), 3)
        #expect(BufferGeometryUtils.mergeAttributes([a, int]) == nil)
    }

    @Test("Clones and interleaves attributes")
    func clonesAndInterleaves() {
        let positions = BufferAttribute(TypedArray([0, 0, 0, 1, 2, 3], kind: .float32), 3)
        positions.name = "position"
        let normals = BufferAttribute(TypedArray([0, 1, 0, 0, 0, 1], kind: .float32), 3)
        let clone = BufferGeometryUtils.deepCloneAttribute(positions)
        #expect(clone !== positions)
        #expect(clone.count == positions.count)
        #expect(clone.getY(1) == 2)
        let interleaved = BufferGeometryUtils.interleaveAttributes([positions, normals])
        #expect(interleaved?.count == 2)
        #expect(interleaved?[0].getY(1) == 2)
        #expect(interleaved?[1].getZ(1) == 1)
        #expect(interleaved?[0].data === interleaved?[1].data)
        let deinterleaved = BufferGeometryUtils.deinterleaveAttribute(interleaved![0])
        #expect(deinterleaved.itemSize == 3)
        #expect(deinterleaved.getZ(1) == 3)
        interleaved?[0].name = "position"
        let named = BufferGeometryUtils.deinterleaveAttribute(interleaved![0])
        #expect(named.name == "position")
        let geometry = BufferGeometry()
        geometry.setAttribute("position", interleaved![0])
        geometry.setAttribute("normal", interleaved![1])
        BufferGeometryUtils.deinterleaveGeometry(geometry)
        let position = geometry.attributes["position"] as? BufferAttribute
        #expect(position != nil)
        #expect(position?.getX(1) == 1)
        #expect((geometry.attributes["position"] as? InterleavedBufferAttribute) == nil)
    }

    @Test("Estimates byte usage and merges vertices")
    func estimatesAndMergesVertices() {
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute([0, 0, 0, 1, 0, 0, 0, 1, 0], 3))
        geometry.setIndex([0, 1, 2])
        #expect(BufferGeometryUtils.estimateBytesUsed(geometry) == 36 + 6)
        let duplicated = BufferGeometry()
        duplicated.setAttribute(
            "position",
            Float32BufferAttribute(
                [
                    0, 0, 0, 1, 0, 0, 0, 1, 0,
                    1, 0, 0, 1, 1, 0, 0, 1, 0,
                ],
                3,
            ),
        )
        let merged = BufferGeometryUtils.mergeVertices(duplicated)
        #expect(merged.attributes["position"]?.count == 4)
        #expect(merged.index?.count == 6)
        #expect(merged.index?.getX(0) == 0)
    }

    @Test("Converts strips and fans to triangles")
    func convertsDrawMode() {
        func makeGeometry(_ indices: [Int]) -> BufferGeometry {
            let geometry = BufferGeometry()
            geometry.setAttribute(
                "position",
                Float32BufferAttribute(
                    [
                        0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 1, 0,
                    ],
                    3,
                ),
            )
            geometry.setIndex(indices)
            return geometry
        }
        let strip = BufferGeometryUtils.toTrianglesDrawMode(
            makeGeometry([0, 1, 2, 3]),
            drawMode: TriangleStripDrawMode,
        )
        #expect(strip.index?.count == 6)
        #expect((0..<6).map { Int(strip.index?.getX($0) ?? -1) } == [0, 1, 2, 3, 2, 1])
        let fan = BufferGeometryUtils.toTrianglesDrawMode(makeGeometry([0, 1, 2, 3]), drawMode: TriangleFanDrawMode)
        #expect((0..<6).map { Int(fan.index?.getX($0) ?? -1) } == [0, 1, 2, 0, 2, 3])
        let triangles = makeGeometry([0, 1, 2])
        let same = BufferGeometryUtils.toTrianglesDrawMode(triangles, drawMode: TrianglesDrawMode)
        #expect(same === triangles)
        let nonIndexed = BufferGeometry()
        nonIndexed.setAttribute("position", Float32BufferAttribute([0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 1, 0], 3))
        let converted = BufferGeometryUtils.toTrianglesDrawMode(nonIndexed, drawMode: TriangleStripDrawMode)
        #expect(converted.index?.count == 6)
    }

    @Test("Computes morphed attributes")
    func morphedAttributes() {
        let geometry = BufferGeometry()
        geometry.morphTargetsRelative = true
        geometry.setAttribute("position", Float32BufferAttribute([0, 0, 0, 1, 0, 0, 0, 1, 0], 3))
        geometry.setAttribute("normal", Float32BufferAttribute([0, 0, 1, 0, 0, 1, 0, 0, 1], 3))
        geometry.morphAttributes["position"] = [Float32BufferAttribute([0, 0, 1, 0, 0, 1, 0, 0, 1], 3)]
        geometry.morphAttributes["normal"] = [Float32BufferAttribute([0, 0, 0, 0, 0, 0, 0, 0, 0], 3)]
        let mesh = Mesh(geometry, MeshBasicMaterial())
        mesh.morphTargetInfluences = [0.5]
        let result = BufferGeometryUtils.computeMorphedAttributes(mesh)
        #expect(result.morphedPositionAttribute.count == 3)
        #expect(result.morphedNormalAttribute.count == 3)
        #expect(abs(result.morphedPositionAttribute.getZ(0) - 0.5) < 1e-5)
        #expect(result.morphedPositionAttribute.getX(1) == 1)
        #expect(result.positionAttribute != nil)
        #expect(result.positionAttribute === geometry.attributes["position"])
    }

    @Test("Merges groups by material")
    func mergesGroups() {
        let geometry = BufferGeometry()
        geometry.setAttribute(
            "position",
            Float32BufferAttribute(
                [
                    0, 0, 0, 1, 0, 0, 0, 1, 0,
                    0, 1, 0, 1, 1, 0, 1, 0, 0,
                ],
                3,
            ),
        )
        geometry.setIndex([0, 1, 2, 3, 4, 5, 0, 2, 1])
        geometry.addGroup(0, 3, 0)
        geometry.addGroup(3, 3, 1)
        geometry.addGroup(6, 3, 0)
        let merged = BufferGeometryUtils.mergeGroups(geometry)
        #expect(merged.groups.count == 2)
        #expect(merged.groups[0].materialIndex == 0)
        #expect(merged.groups[0].start == 0)
        #expect(merged.groups[0].count == 6)
        #expect(merged.groups[1].materialIndex == 1)
        #expect(merged.groups[1].start == 6)
        #expect(merged.groups[1].count == 3)
        #expect((0..<9).map { Int(merged.index?.getX($0) ?? -1) } == [0, 1, 2, 0, 2, 1, 3, 4, 5])
    }

    @Test("Builds creased normals")
    func creasedNormals() {
        let cube = BufferGeometryUtils.toCreasedNormals(BoxGeometry(1, 1, 1), creaseAngle: CGFloat.pi / 3)
        let position = cube.attributes["position"]
        let normal = cube.attributes["normal"] as? BufferAttribute
        #expect(position?.count == 36)
        #expect(normal?.count == 36)
        for index in 0..<(normal?.count ?? 0) {
            let x = normal?.getX(index) ?? 0
            let y = normal?.getY(index) ?? 0
            let z = normal?.getZ(index) ?? 0
            #expect(abs(abs(x) + abs(y) + abs(z) - 1) < 1e-4)
        }
    }

    @Test("Remaps attributes in source order")
    func remapsAttributes() {
        let attribute = BufferAttribute(TypedArray([10, 20, 30, 40, 50, 60], kind: .float32), 3)
        attribute.name = "position"
        let remapped = BufferGeometryUtils.remapAttribute(attribute, [1, 0]) as? BufferAttribute
        #expect(remapped?.count == 2)
        #expect(remapped?.getX(0) == 40)
        #expect(remapped?.getZ(1) == 30)
        #expect(remapped?.name == "position")
    }

    @Test("Computes tangents for indexed geometry")
    func computesTangents() {
        let geometry = BoxGeometry(1, 1, 1)
        let result = BufferGeometryUtils.computeMikkTSpaceTangents(geometry)
        #expect(result === geometry)
        let tangent = geometry.attributes["tangent"] as? BufferAttribute
        #expect(tangent != nil)
        #expect(tangent?.count == 36)
        #expect(tangent?.itemSize == 4)
    }

    @Test("MikkTSpace tangents match a planar quad and sign convention")
    func mikkTSpaceQuad() {
        let geometry = BufferGeometry()
        let positions: [CGFloat] = [
            0, 0, 0, 1, 0, 0, 1, 1, 0,
            0, 0, 0, 1, 1, 0, 0, 1, 0,
        ]
        let normals: [CGFloat] = [
            0, 0, 1, 0, 0, 1, 0, 0, 1,
            0, 0, 1, 0, 0, 1, 0, 0, 1,
        ]
        let uvs: [CGFloat] = [
            0, 0, 1, 0, 1, 1,
            0, 0, 1, 1, 0, 1,
        ]
        geometry.setAttribute("position", BufferAttribute(TypedArray(positions, kind: .float32), 3))
        geometry.setAttribute("normal", BufferAttribute(TypedArray(normals, kind: .float32), 3))
        geometry.setAttribute("uv", BufferAttribute(TypedArray(uvs, kind: .float32), 2))
        BufferGeometryUtils.computeMikkTSpaceTangents(geometry)
        let tangent = geometry.attributes["tangent"] as? BufferAttribute
        #expect(tangent?.count == 6)
        for i in 0..<6 {
            #expect(abs((tangent?.getX(i) ?? 0) - 1) < 1e-6)
            #expect(abs((tangent?.getY(i) ?? 1)) < 1e-6)
            #expect(abs((tangent?.getZ(i) ?? 1)) < 1e-6)
            #expect(abs((tangent?.getW(i) ?? 0) + 1) < 1e-6)
        }
    }
}
