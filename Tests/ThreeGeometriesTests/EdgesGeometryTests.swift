import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeGeometries

@MainActor
private func createIndexedBufferGeometry(_ vertList: [Vector3], _ idxList: [Int]) -> BufferGeometry {
    let geometry = BufferGeometry()
    var indexTable: [Int: Int] = [:]
    var numVerts = 0
    var indices: [UInt32] = []
    var vertices: [CGFloat] = []

    for i in 0..<(idxList.count / 3) {
        for j in 0..<3 {
            let idx = idxList[3 * i + j]
            if let mapped = indexTable[idx] {
                indices.append(UInt32(mapped))
            } else {
                let v = vertList[idx]
                vertices.append(v.x)
                vertices.append(v.y)
                vertices.append(v.z)
                indexTable[idx] = numVerts
                indices.append(UInt32(numVerts))
                numVerts += 1
            }
        }
    }

    geometry.setIndex(BufferAttribute(TypedArray.uint32(indices), 1))
    geometry.setAttribute("position", BufferAttribute(TypedArray(vertices, kind: .float32), 3))
    return geometry
}

@MainActor
private func addDrawCalls(_ geometry: BufferGeometry) -> BufferGeometry {
    let numTris = (geometry.index?.count ?? 0) / 3
    for i in 0..<numTris {
        geometry.addGroup(i * 3, 3)
    }
    return geometry
}

@MainActor
private func countEdges(_ geometry: BufferGeometry) -> Int {
    if (geometry as Any) is EdgesGeometry {
        return (geometry.getAttribute("position")?.count ?? 0) / 2
    }
    if let indices = geometry.index {
        return indices.count
    }
    return geometry.getAttribute("position")?.count ?? 0
}

@MainActor
private func testEdges(_ vertList: [Vector3], _ idxList: [Int], _ numAfter: Int) {
    let geomIB = createIndexedBufferGeometry(vertList, idxList)
    let geoms = [geomIB, addDrawCalls(geomIB.clone())]
    for geom in geoms {
        let numBefore = idxList.count
        #expect(countEdges(geom) == numBefore, "Edges before!")
        let egeom = EdgesGeometry(geom)
        #expect(countEdges(egeom) == numAfter, "Edges after!")
    }
}

@MainActor
@Suite("EdgesGeometry")
struct EdgesGeometryTests {
    private let vertList: [Vector3] = [
        Vector3(0, 0, 0),
        Vector3(1, 0, 0),
        Vector3(1, 1, 0),
        Vector3(0, 1, 0),
        Vector3(1, 1, 1),
    ]

    @Test("Extending")
    func extending() {
        #expect((EdgesGeometry() as Any) is BufferGeometry, "EdgesGeometry extends from BufferGeometry")
    }

    @Test("Instancing")
    func instancing() {
        #expect(EdgesGeometry().type == "EdgesGeometry")
    }

    @Test("type")
    func type() {
        #expect(EdgesGeometry().type == "EdgesGeometry", "EdgesGeometry.type should be EdgesGeometry")
    }

    @Test("defaults")
    func defaults() {
        let geometry = EdgesGeometry()
        #expect(geometry.isEdgesGeometry)
        #expect(geometry.parameters.geometry == nil)
        #expect(geometry.parameters.thresholdAngle == 1)
        #expect(geometry.getAttribute("position") == nil)
    }

    @Test("singularity")
    func singularity() {
        testEdges(vertList, [1, 1, 1], 0)
    }

    @Test("needle")
    func needle() {
        testEdges(vertList, [0, 0, 1], 0)
    }

    @Test("single triangle")
    func singleTriangle() {
        testEdges(vertList, [0, 1, 2], 3)
    }

    @Test("two isolated triangles")
    func twoIsolatedTriangles() {
        let vertList = [
            Vector3(0, 0, 0),
            Vector3(1, 0, 0),
            Vector3(1, 1, 0),
            Vector3(0, 0, 1),
            Vector3(1, 0, 1),
            Vector3(1, 1, 1),
        ]
        testEdges(vertList, [0, 1, 2, 3, 4, 5], 6)
    }

    @Test("two flat triangles")
    func twoFlatTriangles() {
        testEdges(vertList, [0, 1, 2, 0, 2, 3], 4)
    }

    @Test("two flat triangles, inverted")
    func twoFlatTrianglesInverted() {
        testEdges(vertList, [0, 1, 2, 0, 3, 2], 5)
    }

    @Test("two non-coplanar triangles")
    func twoNonCoplanarTriangles() {
        testEdges(vertList, [0, 1, 2, 0, 4, 2], 5)
    }

    @Test("three triangles, coplanar first")
    func threeTrianglesCoplanarFirst() {
        testEdges(vertList, [0, 2, 3, 0, 1, 2, 0, 4, 2], 7)
    }

    @Test("three triangles, coplanar last")
    func threeTrianglesCoplanarLast() {
        testEdges(vertList, [0, 1, 2, 0, 4, 2, 0, 2, 3], 6)
    }

    @Test("tetrahedron")
    func tetrahedron() {
        testEdges(vertList, [0, 1, 2, 0, 1, 4, 0, 4, 2, 1, 2, 4], 6)
    }

    @Test("box threshold angle")
    func boxThresholdAngle() {
        let edges = EdgesGeometry(BoxGeometry())
        #expect(countEdges(edges) == 12)
        let allEdges = EdgesGeometry(BoxGeometry(), 0)
        #expect(countEdges(allEdges) == 18)

        let copy = edges.clone()
        #expect((copy as Any) is EdgesGeometry)
        #expect(copy.id != edges.id)
        #expect(copy.parameters.thresholdAngle == 1)
    }
}
