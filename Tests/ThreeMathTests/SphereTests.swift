import CoreGraphics
import Foundation
import Testing

@testable import ThreeMath

@Suite("Sphere")
struct SphereTests {
    @Test("Instancing")
    func instancing() {
        var a = Sphere()
        #expect(a.center.equals(zero3))
        #expect(a.radius == -1)

        a = Sphere(one3.clone(), 1)
        #expect(a.center.equals(one3))
        #expect(a.radius == 1)
    }

    @Test("isSphere")
    func isSphere() {
        let a = Sphere()
        #expect(a.isSphere == true)
    }

    @Test("set")
    func set() {
        let a = Sphere()
        #expect(a.center.equals(zero3))
        #expect(a.radius == -1)

        var b = a
        b.set(one3, 1)
        #expect(b.center.equals(one3))
        #expect(b.radius == 1)
    }

    @Test("setFromPoints")
    func setFromPoints() {
        var a = Sphere()
        let expectedCenter = Vector3(0.9330126941204071, 0, 0)
        var expectedRadius: CGFloat = 1.3676668773461689
        let optionalCenter = Vector3(1, 1, 1)
        let points = [
            Vector3(1, 1, 0), Vector3(1, 1, 0),
            Vector3(1, 1, 0), Vector3(1, 1, 0),
            Vector3(1, 1, 0), Vector3(0.8660253882408142, 0.5, 0),
            Vector3(-0, 0.5, 0.8660253882408142), Vector3(1.8660253882408142, 0.5, 0),
            Vector3(0, 0.5, -0.8660253882408142), Vector3(0.8660253882408142, 0.5, -0),
            Vector3(0.8660253882408142, -0.5, 0), Vector3(-0, -0.5, 0.8660253882408142),
            Vector3(1.8660253882408142, -0.5, 0), Vector3(0, -0.5, -0.8660253882408142),
            Vector3(0.8660253882408142, -0.5, -0), Vector3(-0, -1, 0),
            Vector3(-0, -1, 0), Vector3(0, -1, 0),
            Vector3(0, -1, -0), Vector3(-0, -1, -0),
        ]

        a.setFromPoints(points)
        expectClose(a.center.x, expectedCenter.x, tolerance: eps)
        expectClose(a.center.y, expectedCenter.y, tolerance: eps)
        expectClose(a.center.z, expectedCenter.z, tolerance: eps)
        expectClose(a.radius, expectedRadius, tolerance: eps)

        expectedRadius = 2.5946195770400102
        a.setFromPoints(points, optionalCenter)
        expectClose(a.center.x, optionalCenter.x, tolerance: eps)
        expectClose(a.center.y, optionalCenter.y, tolerance: eps)
        expectClose(a.center.z, optionalCenter.z, tolerance: eps)
        expectClose(a.radius, expectedRadius, tolerance: eps)
    }

    @Test("copy")
    func copy() {
        let a = Sphere(one3.clone(), 1)
        var b = Sphere()
        b.copy(a)

        #expect(b.center.equals(one3))
        #expect(b.radius == 1)

        var c = a
        c.center = zero3
        c.radius = 0
        #expect(b.center.equals(one3))
        #expect(b.radius == 1)
    }

    @Test("isEmpty")
    func isEmpty() {
        var a = Sphere()
        #expect(a.isEmpty())

        a.set(one3, 1)
        #expect(!a.isEmpty())

        a.set(one3, -1)
        #expect(a.isEmpty())

        a.set(one3, 0)
        #expect(!a.isEmpty())
    }

    @Test("makeEmpty")
    func makeEmpty() {
        var a = Sphere(one3.clone(), 1)
        #expect(!a.isEmpty())

        a.makeEmpty()
        #expect(a.isEmpty())
        #expect(a.center.equals(zero3))
    }

    @Test("containsPoint")
    func containsPoint() {
        let a = Sphere(one3.clone(), 1)

        #expect(!a.containsPoint(zero3))
        #expect(a.containsPoint(one3))

        var b = a
        b.set(zero3, 0)
        #expect(b.containsPoint(b.center))
    }

    @Test("distanceToPoint")
    func distanceToPoint() {
        let a = Sphere(one3.clone(), 1)

        #expect((a.distanceToPoint(zero3) - 0.7320) < 0.001)
        #expect(a.distanceToPoint(one3) == -1)
    }

    @Test("intersectsSphere")
    func intersectsSphere() {
        let a = Sphere(one3.clone(), 1)
        let b = Sphere(zero3.clone(), 1)
        let c = Sphere(zero3.clone(), 0.25)

        #expect(a.intersectsSphere(b))
        #expect(!a.intersectsSphere(c))
    }

    @Test("intersectsBox")
    func intersectsBox() {
        let a = Sphere(zero3, 1)
        let b = Sphere(Vector3(-5, -5, -5), 1)
        let box = Box3(zero3, one3)

        #expect(a.intersectsBox(box) == true)
        #expect(b.intersectsBox(box) == false)
    }

    @Test("intersectsPlane")
    func intersectsPlane() {
        let a = Sphere(zero3.clone(), 1)
        let b = Plane(Vector3(0, 1, 0), 1)
        let c = Plane(Vector3(0, 1, 0), 1.25)
        let d = Plane(Vector3(0, -1, 0), 1.25)

        #expect(a.intersectsPlane(b))
        #expect(!a.intersectsPlane(c))
        #expect(!a.intersectsPlane(d))
    }

    @Test("clampPoint")
    func clampPoint() {
        let a = Sphere(one3.clone(), 1)
        var point = Vector3()

        a.clampPoint(Vector3(1, 1, 3), &point)
        #expect(point.equals(Vector3(1, 1, 2)))
        a.clampPoint(Vector3(1, 1, -3), &point)
        #expect(point.equals(Vector3(1, 1, 0)))
    }

    @Test("getBoundingBox")
    func getBoundingBox() {
        var a = Sphere(one3.clone(), 1)
        var aabb = Box3()

        a.getBoundingBox(&aabb)
        #expect(aabb.equals(Box3(zero3, two3)))

        a.set(zero3, 0)
        a.getBoundingBox(&aabb)
        #expect(aabb.equals(Box3(zero3, zero3)))

        a.makeEmpty()
        a.getBoundingBox(&aabb)
        #expect(aabb.isEmpty())
    }

    @Test("applyMatrix4")
    func applyMatrix4() {
        let a = Sphere(one3.clone(), 1)
        var m = Matrix4()
        m.makeTranslation(1, -2, 1)
        var aabb1 = Box3()
        var aabb2 = Box3()

        withValue(a.clone()) { $0.applyMatrix4(m) }.getBoundingBox(&aabb1)
        a.getBoundingBox(&aabb2)

        #expect(aabb1.equals(withValue(aabb2) { $0.applyMatrix4(m) }))
    }

    @Test("translate")
    func translate() {
        var a = Sphere(one3.clone(), 1)
        a.translate(withValue(one3) { $0.negate() })
        #expect(a.center.equals(zero3))
    }

    @Test("expandByPoint")
    func expandByPoint() {
        var a = Sphere(zero3.clone(), 1)
        let p = Vector3(2, 0, 0)

        #expect(a.containsPoint(p) == false)

        a.expandByPoint(p)

        #expect(a.containsPoint(p) == true)
        #expect(a.center.equals(Vector3(0.5, 0, 0)))
        #expect(a.radius == 1.5)
    }

    @Test("union")
    func union() {
        var a = Sphere(zero3.clone(), 1)
        let b = Sphere(Vector3(2, 0, 0), 1)

        a.union(b)

        #expect(a.center.equals(Vector3(1, 0, 0)))
        #expect(a.radius == 2)

        var c = Sphere(Vector3(), 1)
        let d = Sphere(Vector3(1, 0, 0), 4)

        c.union(d)

        #expect(c.center.equals(Vector3(1, 0, 0)))
        #expect(c.radius == 4)

        var e = Sphere(Vector3(), 1)
        let f = Sphere(Vector3(), 4)

        e.union(f)

        #expect(e.center.equals(Vector3(0, 0, 0)))
        #expect(e.radius == 4)
    }

    @Test("equals")
    func equals() {
        let a = Sphere()
        let b = Sphere(Vector3(1, 0, 0))
        let c = Sphere(Vector3(1, 0, 0), 1.0)

        #expect(a.equals(b) == false)
        #expect(a.equals(c) == false)
        #expect(b.equals(c) == false)

        var d = a
        d.copy(b)
        #expect(d.equals(b) == true)
    }

    @Test("toJSON/fromJSON")
    func toJSONFromJSON() {
        let sphere = Sphere(Vector3(1, 2, 3), 4)
        let json = sphere.toJSON()
        #expect(json.radius == 4)
        #expect(json.center == [1, 2, 3])

        let decoded = withValue(Sphere()) { $0.fromJSON(json) }
        #expect(decoded.equals(sphere))
    }
}
