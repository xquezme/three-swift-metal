import CoreGraphics
import Foundation
import Testing

@testable import ThreeMath

@Suite("Plane")
struct PlaneTests {
    @Test("Instancing")
    func instancing() {
        var a = Plane()
        #expect(a.normal.x == 1)
        #expect(a.normal.y == 0)
        #expect(a.normal.z == 0)
        #expect(a.constant == 0)

        a = Plane(one3.clone(), 0)
        #expect(a.normal.x == 1)
        #expect(a.normal.y == 1)
        #expect(a.normal.z == 1)
        #expect(a.constant == 0)

        a = Plane(one3.clone(), 1)
        #expect(a.normal.x == 1)
        #expect(a.normal.y == 1)
        #expect(a.normal.z == 1)
        #expect(a.constant == 1)
    }

    @Test("isPlane")
    func isPlane() {
        let a = Plane()
        #expect(a.isPlane == true)
    }

    @Test("set")
    func set() {
        let a = Plane()
        #expect(a.normal.x == 1)
        #expect(a.normal.y == 0)
        #expect(a.normal.z == 0)
        #expect(a.constant == 0)

        let b = withValue(a.clone()) { $0.set(Vector3(x, y, z), w) }
        #expect(b.normal.x == x)
        #expect(b.normal.y == y)
        #expect(b.normal.z == z)
        #expect(b.constant == w)
    }

    @Test("setComponents")
    func setComponents() {
        let a = Plane()
        #expect(a.normal.x == 1)
        #expect(a.normal.y == 0)
        #expect(a.normal.z == 0)
        #expect(a.constant == 0)

        let b = withValue(a.clone()) { $0.setComponents(x, y, z, w) }
        #expect(b.normal.x == x)
        #expect(b.normal.y == y)
        #expect(b.normal.z == z)
        #expect(b.constant == w)
    }

    @Test("setFromNormalAndCoplanarPoint")
    func setFromNormalAndCoplanarPoint() {
        let normal = withValue(one3.clone()) { $0.normalize() }
        let a = withValue(Plane()) { $0.setFromNormalAndCoplanarPoint(normal, zero3) }

        #expect(a.normal.equals(normal))
        #expect(a.constant == 0)
    }

    @Test("setFromCoplanarPoints")
    func setFromCoplanarPoints() {
        var a = Plane()
        let v1 = Vector3(2.0, 0.5, 0.25)
        let v2 = Vector3(2.0, -0.5, 1.25)
        let v3 = Vector3(2.0, -3.5, 2.2)
        let normal = Vector3(1, 0, 0)
        let constant: CGFloat = -2

        a.setFromCoplanarPoints(v1, v2, v3)

        expectClose(a.normal, normal, tolerance: eps)
        expectClose(a.constant, constant, tolerance: eps)
    }

    @Test("clone")
    func clone() {
        let a = Plane(Vector3(2.0, 0.5, 0.25))
        let b = a.clone()
        #expect(a.equals(b))
    }

    @Test("copy")
    func copy() {
        let a = Plane(Vector3(x, y, z), w)
        var b = Plane()
        b.copy(a)
        #expect(b.normal.x == x)
        #expect(b.normal.y == y)
        #expect(b.normal.z == z)
        #expect(b.constant == w)

        var c = a
        c.normal.x = 0
        c.normal.y = -1
        c.normal.z = -2
        c.constant = -3
        #expect(b.normal.x == x)
        #expect(b.normal.y == y)
        #expect(b.normal.z == z)
        #expect(b.constant == w)
    }

    @Test("normalize")
    func normalize() {
        var a = Plane(Vector3(2, 0, 0), 2)
        a.normalize()
        #expect(a.normal.length() == 1)
        #expect(a.normal.equals(Vector3(1, 0, 0)))
        #expect(a.constant == 1)
    }

    @Test("negate/distanceToPoint")
    func negateDistanceToPoint() {
        var a = Plane(Vector3(2, 0, 0), -2)
        a.normalize()
        #expect(a.distanceToPoint(Vector3(4, 0, 0)) == 3)
        #expect(a.distanceToPoint(Vector3(1, 0, 0)) == 0)

        a.negate()
        #expect(a.distanceToPoint(Vector3(4, 0, 0)) == -3)
        #expect(a.distanceToPoint(Vector3(1, 0, 0)) == 0)
    }

    @Test("distanceToPoint")
    func distanceToPoint() {
        var a = Plane(Vector3(2, 0, 0), -2)
        var point = Vector3()

        a.normalize()
        a.projectPoint(zero3.clone(), &point)
        #expect(a.distanceToPoint(point) == 0)
        #expect(a.distanceToPoint(Vector3(4, 0, 0)) == 3)
    }

    @Test("distanceToSphere")
    func distanceToSphere() {
        let a = Plane(Vector3(1, 0, 0), 0)
        let b = Sphere(Vector3(2, 0, 0), 1)
        #expect(a.distanceToSphere(b) == 1)

        var c = a
        c.set(Vector3(1, 0, 0), 2)
        #expect(c.distanceToSphere(b) == 3)
        c.set(Vector3(1, 0, 0), -2)
        #expect(c.distanceToSphere(b) == -1)
    }

    @Test("projectPoint")
    func projectPoint() {
        var a = Plane(Vector3(1, 0, 0), 0)
        var point = Vector3()

        a.projectPoint(Vector3(10, 0, 0), &point)
        #expect(point.equals(zero3))
        a.projectPoint(Vector3(-10, 0, 0), &point)
        #expect(point.equals(zero3))

        a = Plane(Vector3(0, 1, 0), -1)
        a.projectPoint(Vector3(0, 0, 0), &point)
        #expect(point.equals(Vector3(0, 1, 0)))
        a.projectPoint(Vector3(0, 1, 0), &point)
        #expect(point.equals(Vector3(0, 1, 0)))
    }

    @Test("intersectLine")
    func intersectLine() {
        var a = Plane(Vector3(1, 0, 0), 0)
        var point = Vector3()

        let l1 = Line3(Vector3(-10, 0, 0), Vector3(10, 0, 0))
        a.intersectLine(l1, &point)
        #expect(point.equals(Vector3(0, 0, 0)))

        a = Plane(Vector3(1, 0, 0), -3)
        a.intersectLine(l1, &point)
        #expect(point.equals(Vector3(3, 0, 0)))

        a = Plane(Vector3(1, 0, 0), -20)
        let l2 = Line3(Vector3(-10, 0, 0), Vector3(10, 0, 0))

        #expect(a.intersectLine(l2, &point) == nil)
        #expect(a.intersectLine(l2, &point, true) == nil)

        let result = a.intersectLine(l2, &point, false)
        #expect(result != nil)
        #expect(point.equals(Vector3(20, 0, 0)))
    }

    @Test("intersectsBox")
    func intersectsBox() {
        let a = Box3(zero3.clone(), one3.clone())
        let b = Plane(Vector3(0, 1, 0), 1)
        let c = Plane(Vector3(0, 1, 0), 1.25)
        let d = Plane(Vector3(0, -1, 0), 1.25)
        let e = Plane(Vector3(0, 1, 0), 0.25)
        let f = Plane(Vector3(0, 1, 0), -0.25)
        let g = Plane(Vector3(0, 1, 0), -0.75)
        let h = Plane(Vector3(0, 1, 0), -1)
        let i = Plane(withValue(Vector3(1, 1, 1)) { $0.normalize() }, -1.732)
        let j = Plane(withValue(Vector3(1, 1, 1)) { $0.normalize() }, -1.733)

        #expect(!b.intersectsBox(a))
        #expect(!c.intersectsBox(a))
        #expect(!d.intersectsBox(a))
        #expect(!e.intersectsBox(a))
        #expect(f.intersectsBox(a))
        #expect(g.intersectsBox(a))
        #expect(h.intersectsBox(a))
        #expect(i.intersectsBox(a))
        #expect(!j.intersectsBox(a))
    }

    @Test("intersectsSphere")
    func intersectsSphere() {
        let a = Sphere(zero3.clone(), 1)
        let b = Plane(Vector3(0, 1, 0), 1)
        let c = Plane(Vector3(0, 1, 0), 1.25)
        let d = Plane(Vector3(0, -1, 0), 1.25)

        #expect(b.intersectsSphere(a))
        #expect(!c.intersectsSphere(a))
        #expect(!d.intersectsSphere(a))
    }

    @Test("coplanarPoint")
    func coplanarPoint() {
        var point = Vector3()

        var a = Plane(Vector3(1, 0, 0), 0)
        a.coplanarPoint(&point)
        #expect(a.distanceToPoint(point) == 0)

        a = Plane(Vector3(0, 1, 0), -1)
        a.coplanarPoint(&point)
        #expect(a.distanceToPoint(point) == 0)
    }

    @Test("applyMatrix4/translate")
    func applyMatrix4Translate() {
        var a = Plane(Vector3(1, 0, 0), 0)
        var m = Matrix4()
        m.makeRotationZ(.pi * 0.5)

        #expect(comparePlane(withValue(a.clone()) { $0.applyMatrix4(m) }, Plane(Vector3(0, 1, 0), 0)))

        a = Plane(Vector3(0, 1, 0), -1)
        #expect(comparePlane(withValue(a.clone()) { $0.applyMatrix4(m) }, Plane(Vector3(-1, 0, 0), -1)))

        m.makeTranslation(1, 1, 1)
        #expect(
            comparePlane(
                withValue(a.clone()) { $0.applyMatrix4(m) },
                withValue(a.clone()) { $0.translate(Vector3(1, 1, 1)) },
            )
        )
    }

    @Test("equals")
    func equals() {
        let a = Plane(Vector3(1, 0, 0), 0)
        let b = Plane(Vector3(1, 0, 0), 1)
        let c = Plane(Vector3(0, 1, 0), 0)

        #expect(a.normal.equals(b.normal))
        #expect(!a.normal.equals(c.normal))

        #expect(a.constant != b.constant)
        #expect(a.constant == c.constant)

        #expect(!a.equals(b))
        #expect(!a.equals(c))

        var d = a
        d.copy(b)
        #expect(d.normal.equals(b.normal))
        #expect(d.constant == b.constant)
        #expect(d.equals(b))
    }

    @Test("toJSON/fromJSON")
    func toJSONFromJSON() {
        let plane = Plane(Vector3(0, 1, 0), -3)
        let json = plane.toJSON()
        #expect(json.normal == [0, 1, 0])
        #expect(json.constant == -3)

        let decoded = withValue(Plane()) { $0.fromJSON(json) }
        #expect(decoded.equals(plane))
    }
}
