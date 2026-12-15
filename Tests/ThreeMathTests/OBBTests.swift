import CoreGraphics
import Testing
import ThreeMath

@MainActor
@Suite("OBB")
struct OBBTests {
    @Test("Containment and clamped point")
    func containment() {
        let obb = OBB(center: Vector3(1, 2, 3), halfSize: Vector3(1, 1, 1))
        #expect(obb.containsPoint(Vector3(1, 2, 3)))
        #expect(obb.containsPoint(Vector3(2, 3, 4)))
        #expect(!obb.containsPoint(Vector3(2.1, 2, 3)))
        var clamped = Vector3()
        obb.clampPoint(Vector3(5, 2, 3), &clamped)
        #expect(clamped.equals(Vector3(2, 2, 3)))
        var size = Vector3()
        obb.getSize(&size)
        #expect(size.equals(Vector3(2, 2, 2)))
    }

    @Test("AABB, sphere, plane, and ray intersections")
    func intersections() {
        let obb = OBB(center: Vector3(0, 0, 0), halfSize: Vector3(1, 1, 1))
        var hit = Vector3()
        let ray = Ray(Vector3(-3, 0, 0), Vector3(1, 0, 0))
        #expect(obb.intersectsRay(ray))
        #expect(obb.intersectRay(ray, &hit) != nil)
        #expect(abs(hit.x - -1) < 1e-5)
        #expect(obb.intersectsSphere(Sphere(Vector3(1.5, 0, 0), 0.6)))
        #expect(!obb.intersectsSphere(Sphere(Vector3(3, 0, 0), 1)))
        #expect(obb.intersectsBox3(Box3(Vector3(0.5, 0.5, 0.5), Vector3(1.5, 1.5, 1.5))))
        #expect(!obb.intersectsBox3(Box3(Vector3(2, 2, 2), Vector3(3, 3, 3))))
        #expect(obb.intersectsPlane(Plane(Vector3(1, 0, 0), 1)))
        #expect(!obb.intersectsPlane(Plane(Vector3(1, 0, 0), 2)))
        #expect(!obb.intersectsRay(Ray(Vector3(-3, 2, 0), Vector3(1, 0, 0))))
    }

    @Test("Rotation and transformation")
    func rotationAndTransform() {
        var rotationMatrix = Matrix4()
        rotationMatrix.makeRotationZ(CGFloat.pi / 4)
        var rotation = Matrix3()
        rotation.setFromMatrix4(rotationMatrix)
        let rotated = OBB(center: Vector3(), halfSize: Vector3(1, 1, 1), rotation: rotation)
        #expect(rotated.containsPoint(Vector3(1.3, 0, 0)))
        let aabb = OBB(center: Vector3(), halfSize: Vector3(1, 1, 1))
        #expect(rotated.intersectsOBB(aabb))
        var translated = OBB(center: Vector3(0.9, 0, 0), halfSize: Vector3(1, 1, 1))
        #expect(rotated.intersectsOBB(translated))
        translated.center.set(3, 0, 0)
        #expect(!rotated.intersectsOBB(translated))
        var matrix = Matrix4()
        matrix.makeTranslation(2, 0, 0)
        let copy = OBB(center: Vector3(), halfSize: Vector3(1, 1, 1), rotation: rotation)
        copy.applyMatrix4(matrix)
        #expect(copy.center.equals(Vector3(2, 0, 0)))
        var box = Box3(Vector3(-2, -1, -1), Vector3(2, 1, 1))
        let fromBox = OBB().fromBox3(box)
        #expect(fromBox.center.equals(Vector3(0, 0, 0)))
        #expect(fromBox.halfSize.equals(Vector3(2, 1, 1)))
        #expect(fromBox.clone().equals(fromBox))
        _ = box
    }
}
