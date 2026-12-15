import CoreGraphics
import Testing

@testable import ThreeMath

@Suite("Box2")
struct Box2Tests {
    @Test("Instancing")
    func instancing() {
        var a = Box2()
        #expect(a.min.equals(posInf2))
        #expect(a.max.equals(negInf2))

        a = Box2(zero2.clone(), zero2.clone())
        #expect(a.min.equals(zero2))
        #expect(a.max.equals(zero2))

        a = Box2(zero2.clone(), one2.clone())
        #expect(a.min.equals(zero2))
        #expect(a.max.equals(one2))
    }

    @Test("isBox2")
    func isBox2() {
        let a = Box2()
        #expect(a.isBox2 == true)
    }

    @Test("set")
    func set() {
        var a = Box2()
        a.set(zero2, one2)
        #expect(a.min.equals(zero2))
        #expect(a.max.equals(one2))
    }

    @Test("setFromPoints")
    func setFromPoints() {
        var a = Box2()
        a.setFromPoints([zero2, one2, two2])
        #expect(a.min.equals(zero2))
        #expect(a.max.equals(two2))

        a.setFromPoints([one2])
        #expect(a.min.equals(one2))
        #expect(a.max.equals(one2))

        a.setFromPoints([])
        #expect(a.isEmpty())
    }

    @Test("setFromCenterAndSize")
    func setFromCenterAndSize() {
        var a = Box2()
        a.setFromCenterAndSize(zero2, two2)
        #expect(a.min.equals(negOne2))
        #expect(a.max.equals(one2))

        a.setFromCenterAndSize(one2, two2)
        #expect(a.min.equals(zero2))
        #expect(a.max.equals(two2))

        a.setFromCenterAndSize(zero2, zero2)
        #expect(a.min.equals(zero2))
        #expect(a.max.equals(zero2))
    }

    @Test("clone")
    func clone() {
        var a = Box2(zero2, zero2)
        var b = a.clone()
        #expect(b.min.equals(zero2))
        #expect(b.max.equals(zero2))

        a = Box2()
        b = a.clone()
        #expect(b.min.equals(posInf2))
        #expect(b.max.equals(negInf2))
    }

    @Test("copy")
    func copy() {
        let a = Box2(zero2.clone(), one2.clone())
        let b = withValue(Box2()) { $0.copy(a) }
        #expect(b.min.equals(zero2))
        #expect(b.max.equals(one2))

        var c = a
        c.min = zero2
        c.max = one2
        #expect(b.min.equals(zero2))
        #expect(b.max.equals(one2))
    }

    @Test("empty/makeEmpty")
    func emptyMakeEmpty() {
        var a = Box2()
        #expect(a.isEmpty())

        a = Box2(zero2.clone(), one2.clone())
        #expect(!a.isEmpty())

        a.makeEmpty()
        #expect(a.isEmpty())
    }

    @Test("isEmpty")
    func isEmpty() {
        var a = Box2(zero2.clone(), zero2.clone())
        #expect(!a.isEmpty())

        a = Box2(zero2.clone(), one2.clone())
        #expect(!a.isEmpty())

        a = Box2(two2.clone(), one2.clone())
        #expect(a.isEmpty())

        a = Box2(posInf2.clone(), negInf2.clone())
        #expect(a.isEmpty())
    }

    @Test("getCenter")
    func getCenter() {
        var a = Box2(zero2.clone(), zero2.clone())
        var center = Vector2()
        #expect(a.getCenter(&center).equals(zero2))

        a = Box2(zero2, one2)
        let midpoint = withValue(one2) { $0.multiplyScalar(0.5) }
        #expect(a.getCenter(&center).equals(midpoint))
    }

    @Test("getSize")
    func getSize() {
        var a = Box2(zero2.clone(), zero2.clone())
        var size = Vector2()
        #expect(a.getSize(&size).equals(zero2))

        a = Box2(zero2.clone(), one2.clone())
        #expect(a.getSize(&size).equals(one2))
    }

    @Test("expandByPoint")
    func expandByPoint() {
        var a = Box2(zero2.clone(), zero2.clone())
        var size = Vector2()
        var center = Vector2()

        a.expandByPoint(zero2)
        #expect(a.getSize(&size).equals(zero2))

        a.expandByPoint(one2)
        #expect(a.getSize(&size).equals(one2))

        a.expandByPoint(withValue(one2) { $0.negate() })
        #expect(a.getSize(&size).equals(withValue(one2) { $0.multiplyScalar(2) }))
        #expect(a.getCenter(&center).equals(zero2))
    }

    @Test("expandByVector")
    func expandByVector() {
        var a = Box2(zero2.clone(), zero2.clone())
        var size = Vector2()
        var center = Vector2()

        a.expandByVector(zero2)
        #expect(a.getSize(&size).equals(zero2))

        a.expandByVector(one2)
        #expect(a.getSize(&size).equals(withValue(one2) { $0.multiplyScalar(2) }))
        #expect(a.getCenter(&center).equals(zero2))
    }

    @Test("expandByScalar")
    func expandByScalar() {
        var a = Box2(zero2.clone(), zero2.clone())
        var size = Vector2()
        var center = Vector2()

        a.expandByScalar(0)
        #expect(a.getSize(&size).equals(zero2))

        a.expandByScalar(1)
        #expect(a.getSize(&size).equals(withValue(one2) { $0.multiplyScalar(2) }))
        #expect(a.getCenter(&center).equals(zero2))
    }

    @Test("containsPoint")
    func containsPoint() {
        var a = Box2(zero2.clone(), zero2.clone())

        #expect(a.containsPoint(zero2))
        #expect(!a.containsPoint(one2))

        a.expandByScalar(1)
        #expect(a.containsPoint(zero2))
        #expect(a.containsPoint(one2))
        #expect(a.containsPoint(withValue(one2) { $0.negate() }))
    }

    @Test("containsBox")
    func containsBox() {
        let a = Box2(zero2.clone(), zero2.clone())
        let b = Box2(zero2.clone(), one2.clone())
        let c = Box2(withValue(one2) { $0.negate() }, one2.clone())

        #expect(a.containsBox(a))
        #expect(!a.containsBox(b))
        #expect(!a.containsBox(c))

        #expect(b.containsBox(a))
        #expect(c.containsBox(a))
        #expect(!b.containsBox(c))
    }

    @Test("getParameter")
    func getParameter() {
        let a = Box2(zero2.clone(), one2.clone())
        let b = Box2(withValue(one2) { $0.negate() }, one2.clone())
        var parameter = Vector2()

        a.getParameter(zero2, &parameter)
        #expect(parameter.equals(zero2))
        a.getParameter(one2, &parameter)
        #expect(parameter.equals(one2))

        b.getParameter(withValue(one2) { $0.negate() }, &parameter)
        #expect(parameter.equals(zero2))
        b.getParameter(zero2, &parameter)
        #expect(parameter.equals(Vector2(0.5, 0.5)))
        b.getParameter(one2, &parameter)
        #expect(parameter.equals(one2))
    }

    @Test("intersectsBox")
    func intersectsBox() {
        let a = Box2(zero2.clone(), zero2.clone())
        var b = Box2(zero2.clone(), one2.clone())
        let c = Box2(withValue(one2) { $0.negate() }, one2.clone())

        #expect(a.intersectsBox(a))
        #expect(a.intersectsBox(b))
        #expect(a.intersectsBox(c))

        #expect(b.intersectsBox(a))
        #expect(c.intersectsBox(a))
        #expect(b.intersectsBox(c))

        b.translate(two2)
        #expect(!a.intersectsBox(b))
        #expect(!b.intersectsBox(a))
        #expect(!b.intersectsBox(c))
    }

    @Test("clampPoint")
    func clampPoint() {
        let a = Box2(zero2.clone(), zero2.clone())
        let b = Box2(withValue(one2) { $0.negate() }, one2.clone())
        var point = Vector2()

        a.clampPoint(zero2, &point)
        #expect(point.equals(Vector2(0, 0)))
        a.clampPoint(one2, &point)
        #expect(point.equals(Vector2(0, 0)))
        a.clampPoint(withValue(one2) { $0.negate() }, &point)
        #expect(point.equals(Vector2(0, 0)))

        b.clampPoint(two2, &point)
        #expect(point.equals(Vector2(1, 1)))
        b.clampPoint(one2, &point)
        #expect(point.equals(Vector2(1, 1)))
        b.clampPoint(zero2, &point)
        #expect(point.equals(Vector2(0, 0)))
        b.clampPoint(withValue(one2) { $0.negate() }, &point)
        #expect(point.equals(Vector2(-1, -1)))
        b.clampPoint(withValue(two2) { $0.negate() }, &point)
        #expect(point.equals(Vector2(-1, -1)))
    }

    @Test("distanceToPoint")
    func distanceToPoint() {
        let a = Box2(zero2.clone(), zero2.clone())
        let b = Box2(withValue(one2) { $0.negate() }, one2.clone())

        #expect(a.distanceToPoint(Vector2(0, 0)) == 0)
        expectClose(a.distanceToPoint(Vector2(1, 1)), CGFloat(2).squareRoot())
        expectClose(a.distanceToPoint(Vector2(-1, -1)), CGFloat(2).squareRoot())

        expectClose(b.distanceToPoint(Vector2(2, 2)), CGFloat(2).squareRoot())
        #expect(b.distanceToPoint(Vector2(1, 1)) == 0)
        #expect(b.distanceToPoint(Vector2(0, 0)) == 0)
        #expect(b.distanceToPoint(Vector2(-1, -1)) == 0)
        expectClose(b.distanceToPoint(Vector2(-2, -2)), CGFloat(2).squareRoot())
    }

    @Test("intersect")
    func intersect() {
        let a = Box2(zero2.clone(), zero2.clone())
        let b = Box2(zero2.clone(), one2.clone())
        let c = Box2(withValue(one2) { $0.negate() }, one2.clone())

        #expect(withValue(a.clone()) { $0.intersect(a) }.equals(a))
        #expect(withValue(a.clone()) { $0.intersect(b) }.equals(a))
        #expect(withValue(b.clone()) { $0.intersect(b) }.equals(b))
        #expect(withValue(a.clone()) { $0.intersect(c) }.equals(a))
        #expect(withValue(b.clone()) { $0.intersect(c) }.equals(b))
        #expect(withValue(c.clone()) { $0.intersect(c) }.equals(c))

        let d = Box2(withValue(one2) { $0.negate() }, zero2.clone())
        let e = withValue(Box2(one2.clone(), two2.clone())) { $0.intersect(d) }
        #expect(e.min.equals(posInf2) && e.max.equals(negInf2))
    }

    @Test("union")
    func union() {
        let a = Box2(zero2.clone(), zero2.clone())
        let b = Box2(zero2.clone(), one2.clone())
        let c = Box2(withValue(one2) { $0.negate() }, one2.clone())

        #expect(withValue(a.clone()) { $0.union(a) }.equals(a))
        #expect(withValue(a.clone()) { $0.union(b) }.equals(b))
        #expect(withValue(a.clone()) { $0.union(c) }.equals(c))
        #expect(withValue(b.clone()) { $0.union(c) }.equals(c))
    }

    @Test("translate")
    func translate() {
        let a = Box2(zero2.clone(), zero2.clone())
        let b = Box2(zero2.clone(), one2.clone())
        let c = Box2(withValue(one2) { $0.negate() }, zero2.clone())

        #expect(withValue(a.clone()) { $0.translate(one2) }.equals(Box2(one2, one2)))
        #expect(
            withValue(withValue(a.clone()) { $0.translate(one2) }) { $0.translate(withValue(one2) { $0.negate() }) }
                .equals(a)
        )
        #expect(withValue(c.clone()) { $0.translate(one2) }.equals(b))
        #expect(withValue(b.clone()) { $0.translate(withValue(one2) { $0.negate() }) }.equals(c))
    }

    @Test("equals")
    func equals() {
        var a = Box2()
        var b = Box2()
        #expect(b.equals(a))
        #expect(a.equals(b))

        a = Box2(one2, two2)
        b = Box2(one2, two2)
        #expect(b.equals(a))
        #expect(a.equals(b))

        a = Box2(one2, two2)
        b = a.clone()
        #expect(b.equals(a))
        #expect(a.equals(b))

        a = Box2(one2, two2)
        b = Box2(one2, one2)
        #expect(!b.equals(a))
        #expect(!a.equals(b))

        a = Box2()
        b = Box2(one2, one2)
        #expect(!b.equals(a))
        #expect(!a.equals(b))

        a = Box2(one2, two2)
        b = Box2(one2, one2)
        #expect(!b.equals(a))
        #expect(!a.equals(b))
    }
}
