import CoreGraphics
import Foundation
import Testing

@testable import ThreeMath

@Suite("Line3")
struct Line3Tests {
    @Test("Instancing")
    func instancing() {
        var a = Line3()
        #expect(a.start.equals(zero3))
        #expect(a.end.equals(zero3))

        a = Line3(two3.clone(), one3.clone())
        #expect(a.start.equals(two3))
        #expect(a.end.equals(one3))
    }

    @Test("set")
    func set() {
        var a = Line3()
        a.set(one3, one3)
        #expect(a.start.equals(one3))
        #expect(a.end.equals(one3))
    }

    @Test("copy/equals")
    func copyEquals() {
        let a = Line3(zero3.clone(), one3.clone())
        var b = Line3()
        b.copy(a)
        #expect(b.start.equals(zero3))
        #expect(b.end.equals(one3))

        var c = a
        c.start = zero3
        c.end = one3
        #expect(b.start.equals(zero3))
        #expect(b.end.equals(one3))
    }

    @Test("clone/equal")
    func cloneEqual() {
        var a = Line3()
        let b = Line3(zero3, Vector3(1, 1, 1))
        let c = Line3(zero3, Vector3(1, 1, 0))

        #expect(!a.equals(b))
        #expect(!a.equals(c))
        #expect(!b.equals(c))

        a = b.clone()
        #expect(a.equals(b))
        #expect(!a.equals(c))

        a.set(zero3, zero3)
        #expect(!a.equals(b))
    }

    @Test("getCenter")
    func getCenter() {
        var center = Vector3()
        let a = Line3(zero3.clone(), two3.clone())
        #expect(a.getCenter(&center).equals(one3.clone()))
    }

    @Test("delta")
    func delta() {
        var delta = Vector3()
        let a = Line3(zero3.clone(), two3.clone())
        #expect(a.delta(&delta).equals(two3.clone()))
    }

    @Test("distanceSq")
    func distanceSq() {
        let a = Line3(zero3, zero3)
        let b = Line3(zero3, one3)
        let c = Line3(withValue(one3) { $0.negate() }, one3)
        let d = Line3(withValue(two3) { $0.multiplyScalar(-2) }, withValue(two3) { $0.negate() })

        expectClose(a.distanceSq(), 0)
        expectClose(b.distanceSq(), 3)
        expectClose(c.distanceSq(), 12)
        expectClose(d.distanceSq(), 12)
    }

    @Test("distance")
    func distance() {
        let a = Line3(zero3, zero3)
        let b = Line3(zero3, one3)
        let c = Line3(withValue(one3) { $0.negate() }, one3)
        let d = Line3(withValue(two3) { $0.multiplyScalar(-2) }, withValue(two3) { $0.negate() })

        expectClose(a.distance(), 0)
        expectClose(b.distance(), CGFloat(3).squareRoot())
        expectClose(c.distance(), CGFloat(12).squareRoot())
        expectClose(d.distance(), CGFloat(12).squareRoot())
    }

    @Test("at")
    func at() {
        let a = Line3(one3.clone(), Vector3(1, 1, 2))
        var point = Vector3()

        a.at(-1, &point)
        expectClose(point, Vector3(1, 1, 0), tolerance: 1e-4)
        a.at(0, &point)
        expectClose(point, one3.clone(), tolerance: 1e-4)
        a.at(1, &point)
        expectClose(point, Vector3(1, 1, 2), tolerance: 1e-4)
        a.at(2, &point)
        expectClose(point, Vector3(1, 1, 3), tolerance: 1e-4)
    }

    @Test("closestPointToPoint/closestPointToPointParameter")
    func closestPointToPointParameter() {
        let a = Line3(one3.clone(), Vector3(1, 1, 2))
        var point = Vector3()

        expectClose(a.closestPointToPointParameter(zero3.clone(), true), 0)
        a.closestPointToPoint(zero3.clone(), true, &point)
        expectClose(point, Vector3(1, 1, 1), tolerance: 1e-4)

        expectClose(a.closestPointToPointParameter(zero3.clone(), false), -1)
        a.closestPointToPoint(zero3.clone(), false, &point)
        expectClose(point, Vector3(1, 1, 0), tolerance: 1e-4)

        expectClose(a.closestPointToPointParameter(Vector3(1, 1, 5), true), 1)
        a.closestPointToPoint(Vector3(1, 1, 5), true, &point)
        expectClose(point, Vector3(1, 1, 2), tolerance: 1e-4)

        expectClose(a.closestPointToPointParameter(one3.clone(), true), 0)
        a.closestPointToPoint(one3.clone(), true, &point)
        expectClose(point, one3.clone(), tolerance: 1e-4)

        let b = Line3(one3.clone(), one3.clone())
        expectClose(b.closestPointToPointParameter(zero3.clone(), true), 0)
        b.closestPointToPoint(zero3.clone(), true, &point)
        expectClose(point, one3.clone(), tolerance: 1e-4)
    }

    @Test("applyMatrix4")
    func applyMatrix4() {
        var a = Line3(zero3.clone(), two3.clone())
        var b = Vector4(two3.x, two3.y, two3.z, 1)
        var m = Matrix4()
        m.makeTranslation(x, y, z)
        let v = Vector3(x, y, z)

        a.applyMatrix4(m)
        #expect(a.start.equals(v))
        #expect(a.end.equals(Vector3(2 + x, 2 + y, 2 + z)))

        a.set(zero3.clone(), two3.clone())
        m.makeRotationX(CGFloat.pi)

        a.applyMatrix4(m)
        b.applyMatrix4(m)

        #expect(a.start.equals(zero3))
        expectClose(a.end.x, b.x / b.w)
        expectClose(a.end.y, b.y / b.w)
        expectClose(a.end.z, b.z / b.w)

        a.set(zero3.clone(), two3.clone())
        b.set(two3.x, two3.y, two3.z, 1)
        m.setPosition(v)

        a.applyMatrix4(m)
        b.applyMatrix4(m)

        #expect(a.start.equals(v))
        expectClose(a.end.x, b.x / b.w)
        expectClose(a.end.y, b.y / b.w)
        expectClose(a.end.z, b.z / b.w)
    }

    @Test("equals")
    func equals() {
        let a = Line3(zero3.clone(), zero3.clone())
        let b = Line3()
        #expect(a.equals(b))
    }

    @Test("distanceSqToLine3")
    func distanceSqToLine3() {
        var line1 = Line3()
        line1.start.set(0, 0, 0)
        line1.end.set(2, 0, 0)

        var line2 = Line3()
        line2.start.set(1, 10, 0)
        line2.end.set(1, -2, 0)

        expectClose(line1.distanceSqToLine3(line2), 0)

        line2.start.set(-2, 0, 2)
        line2.end.set(20, 0, 2)
        expectClose(line1.distanceSqToLine3(line2), 4)

        line1.start.set(0, 4, 0)
        line1.end.set(2, 2, 0)
        line2.start.set(0, 0, 0)
        line2.end.set(4, 0, 0)
        expectClose(line1.distanceSqToLine3(line2), 4)

        line1.start.set(0, 4, 0)
        line1.end.set(3, 1, 0)
        line2.start.set(0, 0, 0)
        line2.end.set(1, 0, 0)
        expectClose(line1.distanceSqToLine3(line2), 4.5)

        line1.start.set(0, 4, 0)
        line1.end.set(2, 2, 0)
        line2.start.set(0, 0, 0)
        line2.end.set(1, 0, 0)
        expectClose(line1.distanceSqToLine3(line2), 5)

        line1.start.set(4, 0, 0)
        line1.end.set(-4, 0, 0)
        line2.start.set(0, 4, 0)
        line2.end.set(0, 0, 4)
        expectClose(line1.distanceSqToLine3(line2), 8)

        line1.set(one3, one3)
        line2.set(two3, two3)

        var c1 = Vector3()
        var c2 = Vector3()
        expectClose(line1.distanceSqToLine3(line2, &c1, &c2), 3)
        #expect(c1.equals(one3))
        #expect(c2.equals(two3))
    }
}
