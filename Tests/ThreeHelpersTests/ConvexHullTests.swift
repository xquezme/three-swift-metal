import CoreGraphics
import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("ConvexHull")
struct ConvexHullTests {
    @Test("Builds tetrahedron and cube hulls")
    func hulls() {
        let tetraPoints = [
            Vector3(1, 1, 1), Vector3(-1, -1, 1), Vector3(-1, 1, -1), Vector3(1, -1, -1),
        ]
        let tetra = ConvexHull().setFromPoints(tetraPoints)
        #expect(tetra.vertices.count == 4)
        #expect(tetra.faces.count == 4)
        #expect(tetra.containsPoint(Vector3(0, 0, 0)))
        #expect(!tetra.containsPoint(Vector3(5, 5, 5)))
        #expect(tetra.intersectsRay(Ray(Vector3(0, 0, 10), Vector3(0, 0, -1))))
        var hit = Vector3()
        let result = tetra.intersectRay(Ray(Vector3(0, 0, 10), Vector3(0, 0, -1)), &hit)
        #expect(result != nil)
        #expect(abs(hit.z - 1) < 0.01)

        var cubePoints: [Vector3] = []
        for x in [-1.0, 1.0] {
            for y in [-1.0, 1.0] {
                for z in [-1.0, 1.0] {
                    cubePoints.append(Vector3(CGFloat(x), CGFloat(y), CGFloat(z)))
                }
            }
        }
        let cube = ConvexHull().setFromPoints(cubePoints)
        #expect(cube.faces.count == 12)
        #expect(cube.containsPoint(Vector3(0.5, 0.5, 0.5)))
        #expect(!cube.containsPoint(Vector3(1.5, 0, 0)))
        var cubeHit = Vector3()
        #expect(cube.intersectRay(Ray(Vector3(0, 0, 5), Vector3(0, 0, -1)), &cubeHit) != nil)
        #expect(abs(cubeHit.z - 1) < 0.001)
        #expect(cube.intersectsRay(Ray(Vector3(0, 0, 5), Vector3(0, 1, 0))) == false)

        let mesh = Mesh(BoxGeometry(2, 2, 2), MeshBasicMaterial())
        let fromObject = ConvexHull().setFromObject(mesh)
        #expect(fromObject.faces.count == 12)
        #expect(fromObject.containsPoint(Vector3(0, 0, 0)))
        #expect(!fromObject.containsPoint(Vector3(2, 0, 0)))

        let empty = ConvexHull().setFromPoints([Vector3(), Vector3(1, 0, 0)])
        #expect(empty.makeEmpty().faces.isEmpty)
    }
}
