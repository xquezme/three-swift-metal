import CoreGraphics
import Foundation
import Testing

@testable import ThreeMath

@Suite("Ray")
struct RayTests {
    @Test("Instancing")
    func instancing() {
        var a = Ray()
        #expect(a.origin.equals(zero3))
        #expect(a.direction.equals(Vector3(0, 0, -1)))

        a = Ray(two3.clone(), one3.clone())
        #expect(a.origin.equals(two3))
        #expect(a.direction.equals(one3))
    }

    @Test("set")
    func set() {
        var a = Ray()
        a.set(one3, one3)
        #expect(a.origin.equals(one3))
        #expect(a.direction.equals(one3))
    }

    @Test("recast/clone")
    func recastClone() {
        var a = Ray(one3.clone(), Vector3(0, 0, 1))

        #expect(a.recast(0).equals(a))

        let b = a.clone()
        var b1 = b.clone()
        b1.recast(-1)
        #expect(b1.equals(Ray(Vector3(1, 1, 0), Vector3(0, 0, 1))))

        let c = a.clone()
        var c1 = c.clone()
        c1.recast(1)
        #expect(c1.equals(Ray(Vector3(1, 1, 2), Vector3(0, 0, 1))))

        let d = a.clone()
        var e = d.clone()
        e.recast(1)
        #expect(d.equals(a))
        #expect(!e.equals(d))
        #expect(e.equals(c1))
    }

    @Test("copy/equals")
    func copyEquals() {
        let a = Ray(zero3.clone(), one3.clone())
        var b = Ray()
        b.copy(a)
        #expect(b.origin.equals(zero3))
        #expect(b.direction.equals(one3))

        var c = a
        c.origin = zero3
        c.direction = one3
        #expect(b.origin.equals(zero3))
        #expect(b.direction.equals(one3))
    }

    @Test("at")
    func at() {
        let a = Ray(one3.clone(), Vector3(0, 0, 1))
        var point = Vector3()

        a.at(0, &point)
        #expect(point.equals(one3))
        a.at(-1, &point)
        #expect(point.equals(Vector3(1, 1, 0)))
        a.at(1, &point)
        #expect(point.equals(Vector3(1, 1, 2)))
    }

    @Test("lookAt")
    func lookAt() {
        var a = Ray(two3.clone(), one3.clone())
        let target = one3.clone()
        var expected = target.clone()
        expected.sub(two3)
        expected.normalize()

        a.lookAt(target)
        #expect(a.direction.equals(expected))
    }

    @Test("closestPointToPoint")
    func closestPointToPoint() {
        let a = Ray(one3.clone(), Vector3(0, 0, 1))
        var point = Vector3()

        a.closestPointToPoint(zero3, &point)
        #expect(point.equals(one3))

        a.closestPointToPoint(Vector3(0, 0, 50), &point)
        #expect(point.equals(Vector3(1, 1, 50)))

        a.closestPointToPoint(one3, &point)
        #expect(point.equals(one3))
    }

    @Test("distanceToPoint")
    func distanceToPoint() {
        let a = Ray(one3.clone(), Vector3(0, 0, 1))

        expectClose(a.distanceToPoint(zero3), CGFloat(3).squareRoot())
        expectClose(a.distanceToPoint(Vector3(0, 0, 50)), CGFloat(2).squareRoot())
        expectClose(a.distanceToPoint(one3), 0)
    }

    @Test("distanceSqToPoint")
    func distanceSqToPoint() {
        let a = Ray(one3.clone(), Vector3(0, 0, 1))

        expectClose(a.distanceSqToPoint(zero3), 3)
        expectClose(a.distanceSqToPoint(Vector3(0, 0, 50)), 2)
        expectClose(a.distanceSqToPoint(one3), 0)
    }

    @Test("distanceSqToSegment")
    func distanceSqToSegment() {
        let a = Ray(one3.clone(), Vector3(0, 0, 1))
        var ptOnLine = Vector3()
        var ptOnSegment = Vector3()

        var v0 = Vector3(3, 5, 50)
        var v1 = Vector3(50, 50, 50)
        var distSqr = a.distanceSqToSegment(v0, v1, &ptOnLine, &ptOnSegment)

        #expect(ptOnSegment.distanceTo(v0) < 0.0001)
        #expect(ptOnLine.distanceTo(Vector3(1, 1, 50)) < 0.0001)
        #expect(abs(distSqr - 20) < 0.0001)

        v0 = Vector3(-50, -50, -50)
        v1 = Vector3(-3, -5, -4)
        distSqr = a.distanceSqToSegment(v0, v1, &ptOnLine, &ptOnSegment)

        #expect(ptOnSegment.distanceTo(v1) < 0.0001)
        #expect(ptOnLine.distanceTo(one3) < 0.0001)
        #expect(abs(distSqr - 77) < 0.0001)

        v0 = Vector3(-50, -50, -50)
        v1 = Vector3(50, 50, 50)
        distSqr = a.distanceSqToSegment(v0, v1, &ptOnLine, &ptOnSegment)

        #expect(ptOnSegment.distanceTo(one3) < 0.0001)
        #expect(ptOnLine.distanceTo(one3) < 0.0001)
        #expect(abs(distSqr) < 0.0001)
    }

    @Test("intersectSphere")
    func intersectSphere() {
        var point = Vector3()

        let a0 = Ray(zero3.clone(), Vector3(0, 0, -1))
        let a1 = Ray(one3.clone(), Vector3(-1, 0, 0))

        var b = Sphere(Vector3(0, 0, 3), 2)
        a0.intersectSphere(b, &point)
        point = posInf3.clone()
        a0.intersectSphere(b, &point)
        #expect(point.equals(posInf3))

        b = Sphere(Vector3(3, 0, -1), 2)
        point = posInf3.clone()
        a0.intersectSphere(b, &point)
        #expect(point.equals(posInf3))

        b = Sphere(Vector3(1, -2, 1), 2)
        point = posInf3.clone()
        a1.intersectSphere(b, &point)
        #expect(point.equals(posInf3))

        b = Sphere(Vector3(-1, 1, 1), 1)
        a1.intersectSphere(b, &point)
        #expect(point.distanceTo(Vector3(0, 1, 1)) < 0.0001)

        b = Sphere(Vector3(0, 0, -2), 1)
        a0.intersectSphere(b, &point)
        #expect(point.distanceTo(Vector3(0, 0, -1)) < 0.0001)

        b = Sphere(Vector3(2, 0, -1), 2)
        a0.intersectSphere(b, &point)
        #expect(point.distanceTo(Vector3(0, 0, -1)) < 0.0001)

        b = Sphere(Vector3(2.01, 0, -1), 2)
        point = posInf3.clone()
        a0.intersectSphere(b, &point)
        #expect(point.equals(posInf3))

        b = Sphere(zero3.clone(), 1)
        a0.intersectSphere(b, &point)
        #expect(point.distanceTo(Vector3(0, 0, -1)) < 0.0001)

        b = Sphere(Vector3(0, 0, 1), 4)
        a0.intersectSphere(b, &point)
        #expect(point.distanceTo(Vector3(0, 0, -3)) < 0.0001)

        b = Sphere(Vector3(0, 0, -1), 4)
        a0.intersectSphere(b, &point)
        #expect(point.distanceTo(Vector3(0, 0, -5)) < 0.0001)

        b = Sphere(Vector3(0, 0, -1), -1)
        point = posInf3.clone()
        #expect(a0.intersectSphere(b, &point) == nil)
        #expect(point.equals(posInf3))
    }

    @Test("intersectsSphere")
    func intersectsSphere() {
        let a = Ray(one3.clone(), Vector3(0, 0, 1))
        let b = Sphere(zero3, 0.5)
        let c = Sphere(zero3, 1.5)
        let d = Sphere(one3, 0.1)
        let e = Sphere(two3, 0.1)
        let f = Sphere(two3, 1)

        #expect(!a.intersectsSphere(b))
        #expect(!a.intersectsSphere(c))
        #expect(a.intersectsSphere(d))
        #expect(!a.intersectsSphere(e))
        #expect(!a.intersectsSphere(f))
    }

    @Test("intersectPlane")
    func intersectPlane() {
        let a = Ray(one3.clone(), Vector3(0, 0, 1))
        var point = Vector3()

        let b = withValue(Plane()) { $0.setFromNormalAndCoplanarPoint(Vector3(0, 0, 1), Vector3(1, 1, -1)) }
        point = posInf3.clone()
        a.intersectPlane(b, &point)
        #expect(point.equals(posInf3))

        let c = withValue(Plane()) { $0.setFromNormalAndCoplanarPoint(Vector3(0, 0, 1), Vector3(1, 1, 0)) }
        point = posInf3.clone()
        a.intersectPlane(c, &point)
        #expect(point.equals(posInf3))

        let d = withValue(Plane()) { $0.setFromNormalAndCoplanarPoint(Vector3(0, 0, 1), Vector3(1, 1, 1)) }
        point = posInf3.clone()
        a.intersectPlane(d, &point)
        #expect(point.equals(a.origin))

        let e = withValue(Plane()) { $0.setFromNormalAndCoplanarPoint(Vector3(1, 0, 0), one3) }
        point = posInf3.clone()
        a.intersectPlane(e, &point)
        #expect(point.equals(a.origin))

        let f = withValue(Plane()) { $0.setFromNormalAndCoplanarPoint(Vector3(1, 0, 0), zero3) }
        point = posInf3.clone()
        a.intersectPlane(f, &point)
        #expect(point.equals(posInf3))
    }

    @Test("intersectsPlane")
    func intersectsPlane() {
        let a = Ray(one3.clone(), Vector3(0, 0, 1))

        let b = withValue(Plane()) {
            $0.setFromNormalAndCoplanarPoint(Vector3(0, 0, 1), withValue(one3.clone()) { $0.sub(Vector3(0, 0, -1)) })
        }
        #expect(a.intersectsPlane(b))

        let c = withValue(Plane()) {
            $0.setFromNormalAndCoplanarPoint(Vector3(0, 0, 1), withValue(one3.clone()) { $0.sub(Vector3(0, 0, 0)) })
        }
        #expect(a.intersectsPlane(c))

        let d = withValue(Plane()) {
            $0.setFromNormalAndCoplanarPoint(Vector3(0, 0, 1), withValue(one3.clone()) { $0.sub(Vector3(0, 0, 1)) })
        }
        #expect(!a.intersectsPlane(d))

        let e = withValue(Plane()) { $0.setFromNormalAndCoplanarPoint(Vector3(1, 0, 0), one3) }
        #expect(a.intersectsPlane(e))

        let f = withValue(Plane()) { $0.setFromNormalAndCoplanarPoint(Vector3(1, 0, 0), zero3) }
        #expect(!a.intersectsPlane(f))
    }

    @Test("intersectBox")
    func intersectBox() {
        let box = Box3(Vector3(-1, -1, -1), Vector3(1, 1, 1))
        var point = Vector3()

        let a = Ray(Vector3(-2, 0, 0), Vector3(1, 0, 0))
        #expect(a.intersectsBox(box) == true)
        a.intersectBox(box, &point)
        #expect(point.distanceTo(Vector3(-1, 0, 0)) < 0.0001)

        let b = Ray(Vector3(-2, 0, 0), Vector3(-1, 0, 0))
        #expect(b.intersectsBox(box) == false)
        point = posInf3.clone()
        b.intersectBox(box, &point)
        #expect(point.equals(posInf3))

        let c = Ray(Vector3(0, 0, 0), Vector3(1, 0, 0))
        #expect(c.intersectsBox(box) == true)
        c.intersectBox(box, &point)
        #expect(point.distanceTo(Vector3(1, 0, 0)) < 0.0001)

        let d = Ray(Vector3(0, 2, 1), withValue(Vector3(0, -1, -1)) { $0.normalize() })
        #expect(d.intersectsBox(box) == true)
        d.intersectBox(box, &point)
        #expect(point.distanceTo(Vector3(0, 1, 0)) < 0.0001)

        let e = Ray(Vector3(1, -2, 1), withValue(Vector3(0, 1, 0)) { $0.normalize() })
        #expect(e.intersectsBox(box) == true)
        e.intersectBox(box, &point)
        #expect(point.distanceTo(Vector3(1, -1, 1)) < 0.0001)

        let f = Ray(Vector3(1, -2, 0), withValue(Vector3(0, -1, 0)) { $0.normalize() })
        #expect(f.intersectsBox(box) == false)
        point = posInf3.clone()
        f.intersectBox(box, &point)
        #expect(point.equals(posInf3))
    }

    @Test("intersectTriangle")
    func intersectTriangle() {
        var ray = Ray()
        var a = Vector3(1, 1, 0)
        var b = Vector3(0, 1, 1)
        let c = Vector3(1, 0, 1)
        var point = Vector3()

        let rayOrigin = ray.origin
        ray.set(rayOrigin, zero3.clone())
        point = posInf3.clone()
        ray.intersectTriangle(a, b, c, false, &point)
        #expect(point.equals(posInf3))

        ray.set(rayOrigin, one3.clone())
        point = posInf3.clone()
        ray.intersectTriangle(a, b, c, true, &point)
        #expect(point.equals(posInf3))

        ray.set(rayOrigin, one3.clone())
        ray.intersectTriangle(a, b, c, false, &point)
        #expect(abs(point.x - 2.0 / 3) <= eps)
        #expect(abs(point.y - 2.0 / 3) <= eps)
        #expect(abs(point.z - 2.0 / 3) <= eps)

        b.multiplyScalar(-1)
        point = posInf3.clone()
        ray.intersectTriangle(a, b, c, false, &point)
        #expect(point.equals(posInf3))

        a.multiplyScalar(-1)
        point = posInf3.clone()
        ray.intersectTriangle(a, b, c, false, &point)
        #expect(point.equals(posInf3))

        b.multiplyScalar(-1)
        point = posInf3.clone()
        ray.intersectTriangle(a, b, c, false, &point)
        #expect(point.equals(posInf3))

        a.multiplyScalar(-1)
        b.multiplyScalar(-1)
        ray.direction.multiplyScalar(-1)
        point = posInf3.clone()
        ray.intersectTriangle(a, b, c, false, &point)
        #expect(point.equals(posInf3))
    }

    @Test("intersectTriangle (watertight at shared edges)")
    func intersectTriangleWatertight() {
        let t1a = Vector3(-2, -2, 2)
        let t1b = Vector3(-2, -2, -2)
        let t1c = Vector3(2, -2, 2)

        let t2a = Vector3(-2, -2, -2)
        let t2b = Vector3(2, -2, -2)
        let t2c = Vector3(2, -2, 2)

        let seam = Vector3(0, -2, 0)
        let origin = Vector3(-4, -9, 0.4)
        let directionVector = withValue(Vector3()) { $0.subVectors(seam, origin) }
        let direction = withValue(directionVector) { $0.normalize() }
        let ray = Ray(origin, direction)

        var p1 = Vector3()
        var p2 = Vector3()
        let hit1 = ray.intersectTriangle(t1a, t1b, t1c, false, &p1)
        let hit2 = ray.intersectTriangle(t2a, t2b, t2c, false, &p2)

        #expect(hit1 != nil || hit2 != nil)
        let hit = hit1 != nil ? p1 : p2
        #expect(hit.distanceTo(seam) <= eps)
    }

    @Test("applyMatrix4")
    func applyMatrix4() {
        var a = Ray(one3.clone(), Vector3(0, 0, 1))
        var m = Matrix4()

        #expect(withValue(a.clone()) { $0.applyMatrix4(m) }.equals(a))

        a = Ray(zero3.clone(), Vector3(0, 0, 1))
        m.makeRotationZ(.pi)
        #expect(withValue(a.clone()) { $0.applyMatrix4(m) }.equals(a))

        m.makeRotationX(.pi)
        let b = withValue(a.clone()) { $0.direction.negate() }
        var a2 = withValue(a.clone()) { $0.applyMatrix4(m) }
        #expect(a2.origin.distanceTo(b.origin) < 0.0001)
        #expect(a2.direction.distanceTo(b.direction) < 0.0001)

        a.origin = Vector3(0, 0, 1)
        var b2 = b
        b2.origin = Vector3(0, 0, -1)
        a2 = withValue(a.clone()) { $0.applyMatrix4(m) }
        #expect(a2.origin.distanceTo(b2.origin) < 0.0001)
        #expect(a2.direction.distanceTo(b2.direction) < 0.0001)
    }
}
