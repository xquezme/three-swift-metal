import Testing

@testable import ThreeMath

@Suite("Triangle")
struct TriangleTests {
    @Test("Instancing")
    func instancing() {
        var a = Triangle()
        #expect(a.a.equals(zero3))
        #expect(a.b.equals(zero3))
        #expect(a.c.equals(zero3))

        a = Triangle(withValue(one3) { $0.negate() }, one3.clone(), two3.clone())
        #expect(a.a.equals(withValue(one3) { $0.negate() }))
        #expect(a.b.equals(one3))
        #expect(a.c.equals(two3))
    }

    @Test("set")
    func set() {
        var a = Triangle()
        a.set(withValue(one3) { $0.negate() }, one3, two3)
        #expect(a.a.equals(withValue(one3) { $0.negate() }))
        #expect(a.b.equals(one3))
        #expect(a.c.equals(two3))
    }

    @Test("setFromPointsAndIndices")
    func setFromPointsAndIndices() {
        var a = Triangle()
        let points = [one3, withValue(one3) { $0.negate() }, two3]
        a.setFromPointsAndIndices(points, 1, 0, 2)
        #expect(a.a.equals(withValue(one3) { $0.negate() }))
        #expect(a.b.equals(one3))
        #expect(a.c.equals(two3))
    }

    @Test("setFromAttributeAndIndices")
    func setFromAttributeAndIndices() {
        var a = Triangle()
        let attribute = TestBufferAttribute([1, 1, 1, -1, -1, -1, 2, 2, 2], 3)

        a.setFromAttributeAndIndices(attribute, 1, 0, 2)
        #expect(a.a.equals(withValue(one3) { $0.negate() }))
        #expect(a.b.equals(one3))
        #expect(a.c.equals(two3))
    }

    @Test("copy")
    func copy() {
        let a = Triangle(withValue(one3) { $0.negate() }, one3.clone(), two3.clone())
        var b = Triangle()
        b.copy(a)
        #expect(b.a.equals(withValue(one3) { $0.negate() }))
        #expect(b.b.equals(one3))
        #expect(b.c.equals(two3))

        var c = a
        c.a = one3
        c.b = zero3
        c.c = zero3
        #expect(b.a.equals(withValue(one3) { $0.negate() }))
        #expect(b.b.equals(one3))
        #expect(b.c.equals(two3))
    }

    @Test("getArea")
    func getArea() {
        var a = Triangle()
        #expect(a.getArea() == 0)

        a = Triangle(Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(0, 1, 0))
        #expect(a.getArea() == 0.5)

        a = Triangle(Vector3(2, 0, 0), Vector3(0, 0, 0), Vector3(0, 0, 2))
        #expect(a.getArea() == 2)

        a = Triangle(Vector3(2, 0, 0), Vector3(0, 0, 0), Vector3(3, 0, 0))
        #expect(a.getArea() == 0)
    }

    @Test("getMidpoint")
    func getMidpoint() {
        var a = Triangle()
        var midpoint = Vector3()

        #expect(a.getMidpoint(&midpoint).equals(Vector3(0, 0, 0)))

        a = Triangle(Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(0, 1, 0))
        expectClose(a.getMidpoint(&midpoint), Vector3(1.0 / 3, 1.0 / 3, 0))

        a = Triangle(Vector3(2, 0, 0), Vector3(0, 0, 0), Vector3(0, 0, 2))
        expectClose(a.getMidpoint(&midpoint), Vector3(2.0 / 3, 0, 2.0 / 3))
    }

    @Test("getNormal")
    func getNormal() {
        var a = Triangle()
        var normal = Vector3()

        #expect(a.getNormal(&normal).equals(Vector3(0, 0, 0)))

        a = Triangle(Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(0, 1, 0))
        #expect(a.getNormal(&normal).equals(Vector3(0, 0, 1)))

        a = Triangle(Vector3(2, 0, 0), Vector3(0, 0, 0), Vector3(0, 0, 2))
        #expect(a.getNormal(&normal).equals(Vector3(0, 1, 0)))
    }

    @Test("getPlane")
    func getPlane() {
        var a = Triangle()
        var plane = Plane()
        var normal = Vector3()

        a.getPlane(&plane)
        #expect(!plane.distanceToPoint(a.a).isNaN)
        #expect(!plane.distanceToPoint(a.b).isNaN)
        #expect(!plane.distanceToPoint(a.c).isNaN)

        a = Triangle(Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(0, 1, 0))
        a.getPlane(&plane)
        a.getNormal(&normal)
        expectClose(plane.distanceToPoint(a.a), 0)
        expectClose(plane.distanceToPoint(a.b), 0)
        expectClose(plane.distanceToPoint(a.c), 0)
        expectClose(plane.normal, normal)

        a = Triangle(Vector3(2, 0, 0), Vector3(0, 0, 0), Vector3(0, 0, 2))
        a.getPlane(&plane)
        a.getNormal(&normal)
        expectClose(plane.distanceToPoint(a.a), 0)
        expectClose(plane.distanceToPoint(a.b), 0)
        expectClose(plane.distanceToPoint(a.c), 0)
        expectClose(withValue(plane.normal.clone()) { $0.normalize() }, normal)
    }

    @Test("getBarycoord")
    func getBarycoord() {
        var a = Triangle()
        var barycoord = Vector3()
        var midpoint = Vector3()

        #expect(a.getBarycoord(a.a, &barycoord) == nil)
        #expect(a.getBarycoord(a.b, &barycoord) == nil)
        #expect(a.getBarycoord(a.c, &barycoord) == nil)

        a = Triangle(Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(0, 1, 0))
        a.getMidpoint(&midpoint)

        a.getBarycoord(a.a, &barycoord)
        #expect(barycoord.equals(Vector3(1, 0, 0)))
        a.getBarycoord(a.b, &barycoord)
        #expect(barycoord.equals(Vector3(0, 1, 0)))
        a.getBarycoord(a.c, &barycoord)
        #expect(barycoord.equals(Vector3(0, 0, 1)))
        a.getBarycoord(midpoint, &barycoord)
        expectClose(barycoord, Vector3(1.0 / 3, 1.0 / 3, 1.0 / 3), tolerance: 1e-4)

        a = Triangle(Vector3(2, 0, 0), Vector3(0, 0, 0), Vector3(0, 0, 2))
        a.getMidpoint(&midpoint)

        a.getBarycoord(a.a, &barycoord)
        #expect(barycoord.equals(Vector3(1, 0, 0)))
        a.getBarycoord(a.b, &barycoord)
        #expect(barycoord.equals(Vector3(0, 1, 0)))
        a.getBarycoord(a.c, &barycoord)
        #expect(barycoord.equals(Vector3(0, 0, 1)))
        a.getBarycoord(midpoint, &barycoord)
        expectClose(barycoord, Vector3(1.0 / 3, 1.0 / 3, 1.0 / 3), tolerance: 1e-4)
    }

    @Test("containsPoint")
    func containsPoint() {
        var a = Triangle()
        var midpoint = Vector3()

        #expect(!a.containsPoint(a.a))
        #expect(!a.containsPoint(a.b))
        #expect(!a.containsPoint(a.c))

        a = Triangle(Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(0, 1, 0))
        a.getMidpoint(&midpoint)
        #expect(a.containsPoint(a.a))
        #expect(a.containsPoint(a.b))
        #expect(a.containsPoint(a.c))
        #expect(a.containsPoint(midpoint))
        #expect(!a.containsPoint(Vector3(-1, -1, -1)))

        a = Triangle(Vector3(2, 0, 0), Vector3(0, 0, 0), Vector3(0, 0, 2))
        a.getMidpoint(&midpoint)
        #expect(a.containsPoint(a.a))
        #expect(a.containsPoint(a.b))
        #expect(a.containsPoint(a.c))
        #expect(a.containsPoint(midpoint))
        #expect(!a.containsPoint(Vector3(-1, -1, -1)))
    }

    @Test("intersectsBox")
    func intersectsBox() {
        let a = Box3(one3.clone(), two3.clone())
        let b = Triangle(Vector3(1.5, 1.5, 2.5), Vector3(2.5, 1.5, 1.5), Vector3(1.5, 2.5, 1.5))
        let c = Triangle(Vector3(1.5, 1.5, 3.5), Vector3(3.5, 1.5, 1.5), Vector3(1.5, 1.5, 1.5))
        let d = Triangle(Vector3(1.5, 1.75, 3), Vector3(3, 1.75, 1.5), Vector3(1.5, 2.5, 1.5))
        let e = Triangle(Vector3(1.5, 1.8, 3), Vector3(3, 1.8, 1.5), Vector3(1.5, 2.5, 1.5))
        let f = Triangle(Vector3(1.5, 2.5, 3), Vector3(3, 2.5, 1.5), Vector3(1.5, 2.5, 1.5))

        #expect(b.intersectsBox(a))
        #expect(c.intersectsBox(a))
        #expect(d.intersectsBox(a))
        #expect(!e.intersectsBox(a))
        #expect(!f.intersectsBox(a))
    }

    @Test("closestPointToPoint")
    func closestPointToPoint() {
        var a = Triangle(Vector3(-1, 0, 0), Vector3(1, 0, 0), Vector3(0, 1, 0))
        var point = Vector3()

        a.closestPointToPoint(Vector3(0, 0.5, 0), &point)
        #expect(point.equals(Vector3(0, 0.5, 0)))

        a.closestPointToPoint(a.a, &point)
        #expect(point.equals(a.a))

        a.closestPointToPoint(a.b, &point)
        #expect(point.equals(a.b))

        a.closestPointToPoint(a.c, &point)
        #expect(point.equals(a.c))

        a.closestPointToPoint(zero3.clone(), &point)
        #expect(point.equals(zero3.clone()))

        a.closestPointToPoint(Vector3(-2, 0, 0), &point)
        #expect(point.equals(Vector3(-1, 0, 0)))

        a.closestPointToPoint(Vector3(2, 0, 0), &point)
        #expect(point.equals(Vector3(1, 0, 0)))

        a.closestPointToPoint(Vector3(0, 2, 0), &point)
        #expect(point.equals(Vector3(0, 1, 0)))

        a.closestPointToPoint(Vector3(0, -2, 0), &point)
        #expect(point.equals(Vector3(0, 0, 0)))

        a.set(zero3, zero3, Vector3(2, 0, 0))
        a.closestPointToPoint(Vector3(1, 1, 0), &point)
        #expect(point.equals(Vector3(1, 0, 0)))
    }

    @Test("isFrontFacing")
    func isFrontFacing() {
        var a = Triangle()
        var dir = Vector3()
        #expect(!a.isFrontFacing(dir))

        a = Triangle(Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(0, 1, 0))
        dir = Vector3(0, 0, -1)
        #expect(a.isFrontFacing(dir))

        a = Triangle(Vector3(0, 0, 0), Vector3(0, 1, 0), Vector3(1, 0, 0))
        #expect(!a.isFrontFacing(dir))
    }

    @Test("equals")
    func equals() {
        let a = Triangle(Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1))
        let b = Triangle(Vector3(0, 0, 1), Vector3(0, 1, 0), Vector3(1, 0, 0))
        let c = Triangle(Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1))

        #expect(a.equals(a))
        #expect(!a.equals(b))
        #expect(!a.equals(c))
        #expect(!b.equals(c))

        var d = a
        d.copy(b)
        #expect(d.equals(b))
    }

    @Test("getInterpolation")
    func getInterpolation() {
        let triangle = Triangle(Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(0, 1, 0))
        var result = Vector3()
        let v1 = Vector3(1, 0, 0)
        let v2 = Vector3(0, 1, 0)
        let v3 = Vector3(0, 0, 1)

        triangle.getInterpolation(Vector3(0, 0, 0), v1, v2, v3, &result)
        expectClose(result, Vector3(1, 0, 0))

        var result4 = Vector4()
        triangle.getInterpolation(
            Vector3(0, 0, 0),
            Vector4(1, 0, 0, 0),
            Vector4(0, 1, 0, 0),
            Vector4(0, 0, 1, 0),
            &result4,
        )

        let degenerate = Triangle()
        var zero = Vector3()
        #expect(degenerate.getInterpolation(zero3, v1, v2, v3, &zero) == nil)
        #expect(zero.equals(zero3))
    }

    @Test("getInterpolatedAttribute")
    func getInterpolatedAttribute() {
        let attribute = TestBufferAttribute(
            [
                1, 0, 0, 0,
                0, 1, 0, 0,
                0, 0, 1, 0,
            ],
            4,
        )
        var target = Vector3()
        Triangle.getInterpolatedAttribute(
            attribute,
            0,
            1,
            2,
            Vector3(1.0 / 3, 1.0 / 3, 1.0 / 3),
            &target,
        )
        expectClose(target, Vector3(1.0 / 3, 1.0 / 3, 1.0 / 3))
    }
}
