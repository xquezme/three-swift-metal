import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("SculptorMeshAndTools")
struct SculptorMeshAndToolsTests {
    private func makeOctahedron() -> BufferGeometry {
        let geometry = BufferGeometry()
        let positions: [CGFloat] = [
            1, 0, 0,
            -1, 0, 0,
            0, 1, 0,
            0, -1, 0,
            0, 0, 1,
            0, 0, -1,
        ]
        let indices = [
            0, 2, 4,
            2, 1, 4,
            1, 3, 4,
            3, 0, 4,
            2, 0, 5,
            1, 2, 5,
            3, 1, 5,
            0, 3, 5,
        ]
        geometry.setAttribute("position", Float32BufferAttribute(positions, 3))
        geometry.setIndex(indices)
        return geometry
    }

    private func makeSculptor(mesh: Mesh, camera: PerspectiveCamera) -> Sculptor {
        let sculptor = Sculptor(mesh: mesh, camera: camera)
        sculptor.setViewportRect(CGRect(x: 0, y: 0, width: 100, height: 100))
        return sculptor
    }

    @Test("Initializes sculpt mesh and applies tools")
    func sculptor() {
        let geometry = BoxGeometry(2, 2, 2)
        let mesh = SculptorMesh()
        mesh.initFromGeometry(geometry)
        #expect(mesh.getNbVertices() == geometry.attributes["position"]?.count)
        #expect(mesh.getNbFaces() > 0)
        #expect(mesh.getNormals().count == mesh.getVertices().count)
        #expect(mesh.getTopologyVersion() == 1)
        let verts = Array(Set(mesh.faces.prefix(3))).sorted()
        let center = SculptorTools.areaCenter(mesh, verts)
        #expect(center.length() >= 0)
        let normal = SculptorTools.areaNormal(mesh, verts)
        #expect(normal != nil)
        let front = SculptorTools.getFrontVertices(mesh, verts, Vector3(0, 0, 1))
        #expect(front.count <= verts.count)
        let before = mesh.getVertices()
        SculptorTools.toolBrush(
            mesh,
            verts,
            aNormal: normal,
            center: center,
            radiusSq: 100,
            strength: 1,
            negative: false,
        )
        #expect(mesh.getVertices() != before)
        SculptorTools.toolFlatten(
            mesh,
            verts,
            aNormal: normal,
            aCenter2: center,
            center: center,
            radiusSq: 100,
            strength: 0.5,
            negative: false,
        )
        SculptorTools.toolInflate(mesh, verts, center: center, radiusSq: 100, strength: 0.5, negative: true)
        SculptorTools.toolSmooth(mesh, verts, strength: 0.5)
        SculptorTools.toolPinch(mesh, verts, center: center, radiusSq: 100, strength: 0.5, negative: false)
        SculptorTools.toolCrease(
            mesh,
            verts,
            aNormal: normal,
            center: center,
            radiusSq: 100,
            strength: 0.5,
            negative: false,
        )
        SculptorTools.toolDrag(mesh, verts, center: center, radiusSq: 100, dragDir: Vector3(0.1, 0, 0))
        SculptorTools.toolScale(mesh, verts, center: center, radiusSq: 100, deltaScale: 0.1)
        let tris = Array(0..<mesh.getNbTriangles())
        let subdivided = SculptorTools.subdivisionPass(mesh, tris, center: center, radius2: 4, detail2: 1)
        #expect(!subdivided.isEmpty)
        #expect(subdivided.count >= tris.count)
        #expect(mesh.getNbTriangles() > tris.count)
        let sourceVertexCount = geometry.attributes["position"]?.count ?? 0
        #expect(mesh.getNbVertices() > sourceVertexCount)
        let decimated = SculptorTools.decimationPass(mesh, subdivided, center: center, radius2: 4, detail2: 1)
        #expect(!decimated.isEmpty)
        let version = mesh.getTopologyVersion()
        mesh.markTopologyChanged()
        #expect(mesh.getTopologyVersion() == version + 1)
        #expect(mesh.nextTagFlag() > 1)
        #expect(mesh.nextSculptFlag() == 1)
        #expect(mesh.getVerticesFromFaces([0]).count >= 1)
        #expect(!mesh.getFacesFromVertices([0]).isEmpty)
    }

    @Test("Subdivides long edges and keeps topology consistent")
    func subdividesClosedMesh() {
        let geometry = makeOctahedron()
        let mesh = SculptorMesh()
        mesh.initFromGeometry(geometry)
        #expect(mesh.getNbVertices() == 6)
        #expect(mesh.getNbFaces() == 8)
        let initialFaces = Array(0..<mesh.getNbTriangles())
        let result = SculptorTools.subdivisionPass(mesh, initialFaces, center: Vector3(), radius2: 100, detail2: 1.5)
        #expect(result.count > initialFaces.count)
        #expect(mesh.getNbVertices() > 6)
        #expect(mesh.getNbFaces() > 8)
        #expect(mesh.getTopologyVersion() > 1)
        let vertexCount = mesh.getNbVertices()
        let faceCount = mesh.getNbFaces()
        #expect(mesh.faces.count == faceCount * 4)
        #expect(mesh.vertices.count == vertexCount * 3)
        #expect(mesh.verticesRingVert.isEmpty == false)
        for face in 0..<faceCount {
            let base = face * 4
            #expect(mesh.faces[base] >= 0 && mesh.faces[base] < vertexCount)
            #expect(mesh.faces[base + 1] >= 0 && mesh.faces[base + 1] < vertexCount)
            #expect(mesh.faces[base + 2] >= 0 && mesh.faces[base + 2] < vertexCount)
            #expect(mesh.faces[base + 3] == Int(SculptorUtils.TRI_INDEX))
        }
        let allFaces = Array(0..<faceCount)
        mesh.updateTopology(allFaces, Array(0..<vertexCount))
        for face in 0..<faceCount {
            let base = face * 4
            #expect(mesh.triangles[face * 3] == mesh.faces[base])
            #expect(mesh.triangles[face * 3 + 1] == mesh.faces[base + 1])
            #expect(mesh.triangles[face * 3 + 2] == mesh.faces[base + 2])
        }
    }

    @Test("Skips subdivision when no edge is inside the radius")
    func subdivisionRadius() {
        let mesh = SculptorMesh()
        mesh.initFromGeometry(makeOctahedron())
        let version = mesh.getTopologyVersion()
        let faces = Array(0..<mesh.getNbTriangles())
        let result = SculptorTools.subdivisionPass(mesh, faces, center: Vector3(), radius2: 0, detail2: 0.01)
        #expect(result == faces)
        #expect(mesh.getNbFaces() == 8)
        #expect(mesh.getNbVertices() == 6)
        #expect(mesh.getTopologyVersion() == version)
    }

    @Test("Decimates short edges on a closed mesh")
    func decimatesClosedMesh() {
        let mesh = SculptorMesh()
        mesh.initFromGeometry(makeOctahedron())
        let version = mesh.getTopologyVersion()
        let faces = Array(0..<mesh.getNbTriangles())
        let result = SculptorTools.decimationPass(mesh, faces, center: Vector3(), radius2: 100, detail2: 100)
        #expect(!result.isEmpty)
        #expect(mesh.getNbFaces() < 8)
        #expect(mesh.getNbVertices() < 6)
        #expect(mesh.getTopologyVersion() > version)
        let vertexCount = mesh.getNbVertices()
        let faceCount = mesh.getNbFaces()
        #expect(mesh.faces.count == faceCount * 4)
        #expect(mesh.vertices.count == vertexCount * 3)
        for face in 0..<faceCount {
            let base = face * 4
            #expect(mesh.faces[base] >= 0 && mesh.faces[base] < vertexCount)
            #expect(mesh.faces[base + 1] >= 0 && mesh.faces[base + 1] < vertexCount)
            #expect(mesh.faces[base + 2] >= 0 && mesh.faces[base + 2] < vertexCount)
            #expect(mesh.faces[base + 3] == Int(SculptorUtils.TRI_INDEX))
        }
    }

    @Test("Sculptor remeshes during strokes and freezes at detail zero")
    func sculptorDynamicTopology() throws {
        let geometry = makeOctahedron()
        geometry.computeVertexNormals()
        let mesh = Mesh(geometry, MeshBasicMaterial())
        let scene = Scene()
        scene.add(mesh)
        let camera = PerspectiveCamera(50, 1, 0.1, 100)
        camera.position.set(0, 0, 5)
        try camera.lookAt(Vector3())
        camera.updateMatrixWorld()
        let sculptor = makeSculptor(mesh: mesh, camera: camera)
        sculptor.setTool("brush")
        sculptor.setStrength(0.5)
        let initialDistribution = mesh.geometry.attributes["position"]?.count ?? 0
        let ray = Ray(Vector3(0, 0, 5), Vector3(0, 0, -1))
        #expect(sculptor.strokeFromRay(ray, worldRadius: 0.75))
        let remeshedDistribution = mesh.geometry.attributes["position"]?.count ?? 0
        #expect(remeshedDistribution > initialDistribution)
        sculptor.endStroke()
        let frozenGeometry = makeOctahedron()
        frozenGeometry.computeVertexNormals()
        let frozenMesh = Mesh(frozenGeometry, MeshBasicMaterial())
        scene.add(frozenMesh)
        let frozen = makeSculptor(mesh: frozenMesh, camera: camera)
        frozen.setTool("brush")
        frozen.setDetail(0)
        let frozenInitial = frozenMesh.geometry.attributes["position"]?.count ?? 0
        #expect(frozen.strokeFromRay(ray, worldRadius: 0.75))
        #expect((frozenMesh.geometry.attributes["position"]?.count ?? 0) == frozenInitial)
        let copy = sculptor.getGeometry()
        #expect(copy.attributes["position"]?.count == remeshedDistribution)
        #expect(copy.index != nil)
        sculptor.dispose()
        frozen.dispose()
    }
}
