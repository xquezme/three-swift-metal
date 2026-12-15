import CoreGraphics
import Foundation
import Testing

@testable import ThreeMath

private struct MockBoundsObject: Object3DBoundsSource {
    var matrixWorld = Matrix4()
    var boundsIsMesh = false
    var boundsIsInstancedMesh = false
    var boundsIsBatchedMesh = false
    var boundsChildren: [any Object3DBoundsSource] = []
    var boundsBoundingBox: Box3?
    var boundsGeometryBoundingBox: Box3?
    var boundsBoundingSphere: Sphere?
    var boundsGeometryBoundingSphere: Sphere?
    var boundsPositionAttribute: (any BufferAttributeReadable)?
}

@Suite("Box3")
struct Box3Tests {
    @Test("Instancing")
    func instancing() {
        var a = Box3()
        #expect(a.min.equals(posInf3))
        #expect(a.max.equals(negInf3))

        a = Box3(zero3.clone(), zero3.clone())
        #expect(a.min.equals(zero3))
        #expect(a.max.equals(zero3))

        a = Box3(zero3.clone(), one3.clone())
        #expect(a.min.equals(zero3))
        #expect(a.max.equals(one3))
    }

    @Test("isBox3")
    func isBox3() {
        let a = Box3()
        #expect(a.isBox3 == true)
    }

    @Test("set")
    func set() {
        var a = Box3()
        a.set(zero3, one3)
        #expect(a.min.equals(zero3))
        #expect(a.max.equals(one3))
    }

    @Test("setFromArray")
    func setFromArray() {
        var a = Box3()
        a.setFromArray([0, 0, 0, 1, 1, 1, 2, 2, 2])
        #expect(a.min.equals(zero3))
        #expect(a.max.equals(two3))
    }

    @Test("setFromBufferAttribute")
    func setFromBufferAttribute() {
        var a = Box3(zero3.clone(), one3.clone())
        let bigger = TestBufferAttribute([-2, -2, -2, 2, 2, 2, 1.5, 1.5, 1.5, 0, 0, 0], 3)
        let smaller = TestBufferAttribute([-0.5, -0.5, -0.5, 0.5, 0.5, 0.5, 0, 0, 0], 3)
        var newMin = Vector3(-2, -2, -2)
        var newMax = Vector3(2, 2, 2)

        a.setFromBufferAttribute(bigger)
        #expect(a.min.equals(newMin))
        #expect(a.max.equals(newMax))

        newMin.set(-0.5, -0.5, -0.5)
        newMax.set(0.5, 0.5, 0.5)

        a.setFromBufferAttribute(smaller)
        #expect(a.min.equals(newMin))
        #expect(a.max.equals(newMax))
    }

    @Test("setFromPoints")
    func setFromPoints() {
        var a = Box3()
        a.setFromPoints([zero3, one3, two3])
        #expect(a.min.equals(zero3))
        #expect(a.max.equals(two3))

        a.setFromPoints([one3])
        #expect(a.min.equals(one3))
        #expect(a.max.equals(one3))

        a.setFromPoints([])
        #expect(a.isEmpty())
    }

    @Test("setFromCenterAndSize")
    func setFromCenterAndSize() {
        var a = Box3(zero3.clone(), one3.clone())
        let b = a.clone()
        var centerA = Vector3()
        var sizeA = Vector3()
        var sizeB = Vector3()
        let newCenter = one3
        let newSize = two3

        a.getCenter(&centerA)
        a.getSize(&sizeA)
        a.setFromCenterAndSize(centerA, sizeA)
        #expect(a.equals(b))

        a.setFromCenterAndSize(newCenter, sizeA)
        a.getCenter(&centerA)
        a.getSize(&sizeA)
        b.getSize(&sizeB)

        #expect(centerA.equals(newCenter))
        #expect(sizeA.equals(sizeB))
        #expect(!a.equals(b))

        a.setFromCenterAndSize(centerA, newSize)
        a.getCenter(&centerA)
        a.getSize(&sizeA)
        #expect(centerA.equals(newCenter))
        #expect(sizeA.equals(newSize))
        #expect(!a.equals(b))
    }

    @Test("setFromObject/BufferGeometry")
    func setFromObjectBufferGeometry() {
        var a = Box3(zero3.clone(), one3.clone())
        let child = MockBoundsObject(
            boundsGeometryBoundingBox: Box3(Vector3(-0.5, -0.5, -0.5), Vector3(0.5, 0.5, 0.5))
        )
        let object = MockBoundsObject(
            boundsChildren: [child],
            boundsGeometryBoundingBox: Box3(Vector3(-1, -1, -1), Vector3(1, 1, 1)),
        )

        a.setFromObject(object)
        #expect(a.min.equals(Vector3(-1, -1, -1)))
        #expect(a.max.equals(Vector3(1, 1, 1)))
    }

    @Test("setFromObject/Precise")
    func setFromObjectPrecise() {
        let s = CGFloat(2).squareRoot()
        let vertices = TestBufferAttribute(
            [
                s, -s, 0,
                -s, s, 0,
                s, s, 0,
                -s, -s, 0,
                0, 0, 2,
                0, 0, -2,
            ],
            3,
        )
        var rotation = Matrix4()
        rotation.makeRotationZ(.pi / 4)
        let object = MockBoundsObject(
            matrixWorld: rotation,
            boundsGeometryBoundingBox: Box3(Vector3(-2, -2, -2), Vector3(2, 2, 2)),
            boundsPositionAttribute: vertices,
        )

        var a = Box3(zero3.clone(), one3.clone())
        a.setFromObject(object)
        let sqrt2: CGFloat = 2 * CGFloat(2).squareRoot()
        let rotatedBox = Box3(
            Vector3(-sqrt2, -sqrt2, -2),
            Vector3(sqrt2, sqrt2, 2),
        )
        #expect(compareBox(a, rotatedBox))

        a.setFromObject(object, true)
        let rotatedMinBox = Box3(
            Vector3(-2, -2, -2),
            Vector3(2, 2, 2),
        )
        #expect(compareBox(a, rotatedMinBox))
    }

    @Test("setFromObject/Precise/BatchedMesh")
    func setFromObjectPreciseBatchedMesh() {
        var translation = Matrix4()
        translation.makeTranslation(0, 5, 0)
        let object = MockBoundsObject(
            matrixWorld: translation,
            boundsIsBatchedMesh: true,
            boundsGeometryBoundingBox: Box3(Vector3(9, -1, -1), Vector3(21, 1, 1)),
        )

        let box = withValue(Box3()) { $0.setFromObject(object, true) }
        #expect(box.min.equals(Vector3(9, 4, -1)))
        #expect(box.max.equals(Vector3(21, 6, 1)))
    }

    @Test("clone")
    func clone() {
        var a = Box3(zero3.clone(), one3.clone())
        var b = a.clone()
        #expect(b.min.equals(zero3))
        #expect(b.max.equals(one3))

        a = Box3()
        b = a.clone()
        #expect(b.min.equals(posInf3))
        #expect(b.max.equals(negInf3))
    }

    @Test("copy")
    func copy() {
        let a = Box3(zero3.clone(), one3.clone())
        var b = Box3()
        b.copy(a)
        #expect(b.min.equals(zero3))
        #expect(b.max.equals(one3))

        var c = a
        c.min = zero3
        c.max = one3
        #expect(b.min.equals(zero3))
        #expect(b.max.equals(one3))
    }

    @Test("empty/makeEmpty")
    func emptyMakeEmpty() {
        var a = Box3()
        #expect(a.isEmpty())

        a = Box3(zero3.clone(), one3.clone())
        #expect(!a.isEmpty())

        a.makeEmpty()
        #expect(a.isEmpty())
    }

    @Test("isEmpty")
    func isEmpty() {
        var a = Box3(zero3.clone(), zero3.clone())
        #expect(!a.isEmpty())

        a = Box3(zero3.clone(), one3.clone())
        #expect(!a.isEmpty())

        a = Box3(two3.clone(), one3.clone())
        #expect(a.isEmpty())

        a = Box3(posInf3.clone(), negInf3.clone())
        #expect(a.isEmpty())
    }

    @Test("getCenter")
    func getCenter() {
        var a = Box3(zero3.clone(), zero3.clone())
        var center = Vector3()
        #expect(a.getCenter(&center).equals(zero3))

        a = Box3(zero3.clone(), one3.clone())
        let midpoint = withValue(one3.clone()) { $0.multiplyScalar(0.5) }
        #expect(a.getCenter(&center).equals(midpoint))
    }

    @Test("getSize")
    func getSize() {
        var a = Box3(zero3.clone(), zero3.clone())
        var size = Vector3()
        #expect(a.getSize(&size).equals(zero3))

        a = Box3(zero3.clone(), one3.clone())
        #expect(a.getSize(&size).equals(one3))
    }

    @Test("expandByPoint")
    func expandByPoint() {
        var a = Box3(zero3.clone(), zero3.clone())
        var center = Vector3()
        var size = Vector3()

        a.expandByPoint(zero3)
        #expect(a.getSize(&size).equals(zero3))

        a.expandByPoint(one3)
        #expect(a.getSize(&size).equals(one3))

        a.expandByPoint(withValue(one3) { $0.negate() })
        #expect(a.getSize(&size).equals(withValue(one3) { $0.multiplyScalar(2) }))
        #expect(a.getCenter(&center).equals(zero3))
    }

    @Test("expandByVector")
    func expandByVector() {
        var a = Box3(zero3.clone(), zero3.clone())
        var center = Vector3()
        var size = Vector3()

        a.expandByVector(zero3)
        #expect(a.getSize(&size).equals(zero3))

        a.expandByVector(one3)
        #expect(a.getSize(&size).equals(withValue(one3) { $0.multiplyScalar(2) }))
        #expect(a.getCenter(&center).equals(zero3))
    }

    @Test("expandByScalar")
    func expandByScalar() {
        var a = Box3(zero3.clone(), zero3.clone())
        var center = Vector3()
        var size = Vector3()

        a.expandByScalar(0)
        #expect(a.getSize(&size).equals(zero3))

        a.expandByScalar(1)
        #expect(a.getSize(&size).equals(withValue(one3) { $0.multiplyScalar(2) }))
        #expect(a.getCenter(&center).equals(zero3))
    }

    @Test("expandByObject")
    func expandByObject() {
        let a = Box3(zero3.clone(), one3.clone())
        let b = a.clone()
        var bigger = MockBoundsObject(boundsGeometryBoundingBox: Box3(Vector3(-1, -1, -1), Vector3(1, 1, 1)))
        let child = MockBoundsObject(
            boundsGeometryBoundingBox: Box3(Vector3(-0.5, -0.5, -0.5), Vector3(0.5, 0.5, 0.5))
        )

        var result = withValue(a) { $0.expandByObject(bigger) }
        #expect(result.min.equals(Vector3(-1, -1, -1)))
        #expect(result.max.equals(Vector3(1, 1, 1)))

        result = b.clone()
        var translation = Matrix4()
        translation.makeTranslation(2, 0, 0)
        bigger.matrixWorld = translation
        result.expandByObject(bigger)
        #expect(result.min.equals(Vector3(0, -1, -1)))
        #expect(result.max.equals(Vector3(3, 1, 1)))

        result = b.clone()
        var parentTranslation = Matrix4()
        parentTranslation.makeTranslation(2, 0, 0)
        var translatedParentChild = child
        translatedParentChild.matrixWorld = parentTranslation
        bigger.boundsChildren = [translatedParentChild]
        result.expandByObject(bigger)
        #expect(result.min.equals(Vector3(0, -1, -1)))
        #expect(result.max.equals(Vector3(3, 1, 1)))

        result = b.clone()
        var childTranslation = Matrix4()
        childTranslation.makeTranslation(4, 0, 0)
        var translatedChild = child
        translatedChild.matrixWorld = childTranslation
        bigger.boundsChildren = [translatedChild]
        result.expandByObject(bigger)
        #expect(result.min.equals(Vector3(0, -1, -1)))
        #expect(result.max.equals(Vector3(4.5, 1, 1)))

        result = b.clone()
        let smaller = MockBoundsObject(
            boundsGeometryBoundingBox: Box3(Vector3(-0.25, -0.25, -0.25), Vector3(0.25, 0.25, 0.25))
        )
        result.expandByObject(smaller)
        #expect(result.min.equals(Vector3(-0.25, -0.25, -0.25)))
        #expect(result.max.equals(Vector3(1, 1, 1)))

        let empty = MockBoundsObject(boundsGeometryBoundingBox: Box3())
        #expect(withValue(Box3()) { $0.expandByObject(empty) }.isEmpty())
    }

    @Test("containsPoint")
    func containsPoint() {
        var a = Box3(zero3.clone(), zero3.clone())

        #expect(a.containsPoint(zero3))
        #expect(!a.containsPoint(one3))

        a.expandByScalar(1)
        #expect(a.containsPoint(zero3))
        #expect(a.containsPoint(one3))
        #expect(a.containsPoint(withValue(one3) { $0.negate() }))
    }

    @Test("containsBox")
    func containsBox() {
        let a = Box3(zero3.clone(), zero3.clone())
        let b = Box3(zero3.clone(), one3.clone())
        let c = Box3(withValue(one3) { $0.negate() }, one3.clone())

        #expect(a.containsBox(a))
        #expect(!a.containsBox(b))
        #expect(!a.containsBox(c))

        #expect(b.containsBox(a))
        #expect(c.containsBox(a))
        #expect(!b.containsBox(c))
    }

    @Test("getParameter")
    func getParameter() {
        let a = Box3(zero3.clone(), one3.clone())
        let b = Box3(withValue(one3) { $0.negate() }, one3.clone())
        var parameter = Vector3()

        a.getParameter(zero3, &parameter)
        #expect(parameter.equals(zero3))
        a.getParameter(one3, &parameter)
        #expect(parameter.equals(one3))

        b.getParameter(withValue(one3) { $0.negate() }, &parameter)
        #expect(parameter.equals(zero3))
        b.getParameter(zero3, &parameter)
        #expect(parameter.equals(Vector3(0.5, 0.5, 0.5)))
        b.getParameter(one3, &parameter)
        #expect(parameter.equals(one3))
    }

    @Test("intersectsBox")
    func intersectsBox() {
        let a = Box3(zero3.clone(), zero3.clone())
        var b = Box3(zero3.clone(), one3.clone())
        let c = Box3(withValue(one3) { $0.negate() }, one3.clone())

        #expect(a.intersectsBox(a))
        #expect(a.intersectsBox(b))
        #expect(a.intersectsBox(c))

        #expect(b.intersectsBox(a))
        #expect(c.intersectsBox(a))
        #expect(b.intersectsBox(c))

        b.translate(Vector3(2, 2, 2))
        #expect(!a.intersectsBox(b))
        #expect(!b.intersectsBox(a))
        #expect(!b.intersectsBox(c))
    }

    @Test("intersectsSphere")
    func intersectsSphere() {
        let a = Box3(zero3.clone(), one3.clone())
        var b = Sphere(zero3.clone(), 1)

        #expect(a.intersectsSphere(b))

        b.translate(Vector3(2, 2, 2))
        #expect(!a.intersectsSphere(b))
    }

    @Test("intersectsPlane")
    func intersectsPlane() {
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

        #expect(!a.intersectsPlane(b))
        #expect(!a.intersectsPlane(c))
        #expect(!a.intersectsPlane(d))
        #expect(!a.intersectsPlane(e))
        #expect(a.intersectsPlane(f))
        #expect(a.intersectsPlane(g))
        #expect(a.intersectsPlane(h))
        #expect(a.intersectsPlane(i))
        #expect(!a.intersectsPlane(j))
    }

    @Test("intersectsTriangle")
    func intersectsTriangle() {
        let a = Box3(one3.clone(), two3.clone())
        let b = Triangle(Vector3(1.5, 1.5, 2.5), Vector3(2.5, 1.5, 1.5), Vector3(1.5, 2.5, 1.5))
        let c = Triangle(Vector3(1.5, 1.5, 3.5), Vector3(3.5, 1.5, 1.5), Vector3(1.5, 1.5, 1.5))
        let d = Triangle(Vector3(1.5, 1.75, 3), Vector3(3, 1.75, 1.5), Vector3(1.5, 2.5, 1.5))
        let e = Triangle(Vector3(1.5, 1.8, 3), Vector3(3, 1.8, 1.5), Vector3(1.5, 2.5, 1.5))
        let f = Triangle(Vector3(1.5, 2.5, 3), Vector3(3, 2.5, 1.5), Vector3(1.5, 2.5, 1.5))

        #expect(a.intersectsTriangle(b))
        #expect(a.intersectsTriangle(c))
        #expect(a.intersectsTriangle(d))
        #expect(!a.intersectsTriangle(e))
        #expect(!a.intersectsTriangle(f))
    }

    @Test("clampPoint")
    func clampPoint() {
        let a = Box3(zero3.clone(), zero3.clone())
        let b = Box3(withValue(one3) { $0.negate() }, one3.clone())
        var point = Vector3()

        a.clampPoint(zero3, &point)
        #expect(point.equals(zero3))
        a.clampPoint(one3, &point)
        #expect(point.equals(zero3))
        a.clampPoint(withValue(one3) { $0.negate() }, &point)
        #expect(point.equals(zero3))

        b.clampPoint(Vector3(2, 2, 2), &point)
        #expect(point.equals(one3))
        b.clampPoint(one3, &point)
        #expect(point.equals(one3))
        b.clampPoint(zero3, &point)
        #expect(point.equals(zero3))
        b.clampPoint(withValue(one3) { $0.negate() }, &point)
        #expect(point.equals(withValue(one3) { $0.negate() }))
        b.clampPoint(Vector3(-2, -2, -2), &point)
        #expect(point.equals(withValue(one3) { $0.negate() }))
    }

    @Test("distanceToPoint")
    func distanceToPoint() {
        let a = Box3(zero3.clone(), zero3.clone())
        let b = Box3(withValue(one3) { $0.negate() }, one3.clone())

        #expect(a.distanceToPoint(Vector3(0, 0, 0)) == 0)
        expectClose(a.distanceToPoint(Vector3(1, 1, 1)), CGFloat(3).squareRoot())
        expectClose(a.distanceToPoint(Vector3(-1, -1, -1)), CGFloat(3).squareRoot())

        expectClose(b.distanceToPoint(Vector3(2, 2, 2)), CGFloat(3).squareRoot())
        #expect(b.distanceToPoint(Vector3(1, 1, 1)) == 0)
        #expect(b.distanceToPoint(Vector3(0, 0, 0)) == 0)
        #expect(b.distanceToPoint(Vector3(-1, -1, -1)) == 0)
        expectClose(b.distanceToPoint(Vector3(-2, -2, -2)), CGFloat(3).squareRoot())
    }

    @Test("getBoundingSphere")
    func getBoundingSphere() {
        let a = Box3(zero3.clone(), zero3.clone())
        let b = Box3(zero3.clone(), one3.clone())
        let c = Box3(withValue(one3) { $0.negate() }, one3.clone())
        var sphere = Sphere()

        #expect(a.getBoundingSphere(&sphere).equals(Sphere(zero3, 0)))
        #expect(
            b.getBoundingSphere(&sphere).equals(
                Sphere(withValue(one3) { $0.multiplyScalar(0.5) }, CGFloat(3).squareRoot() * 0.5)
            )
        )
        #expect(c.getBoundingSphere(&sphere).equals(Sphere(zero3, CGFloat(12).squareRoot() * 0.5)))

        let d = withValue(Box3()) { $0.makeEmpty() }
        #expect(d.getBoundingSphere(&sphere).isEmpty())
    }

    @Test("intersect")
    func intersect() {
        let a = Box3(zero3.clone(), zero3.clone())
        let b = Box3(zero3.clone(), one3.clone())
        let c = Box3(withValue(one3) { $0.negate() }, one3.clone())

        #expect(withValue(a.clone()) { $0.intersect(a) }.equals(a))
        #expect(withValue(a.clone()) { $0.intersect(b) }.equals(a))
        #expect(withValue(b.clone()) { $0.intersect(b) }.equals(b))
        #expect(withValue(a.clone()) { $0.intersect(c) }.equals(a))
        #expect(withValue(b.clone()) { $0.intersect(c) }.equals(b))
        #expect(withValue(c.clone()) { $0.intersect(c) }.equals(c))
    }

    @Test("union")
    func union() {
        let a = Box3(zero3.clone(), zero3.clone())
        let b = Box3(zero3.clone(), one3.clone())
        let c = Box3(withValue(one3) { $0.negate() }, one3.clone())

        #expect(withValue(a.clone()) { $0.union(a) }.equals(a))
        #expect(withValue(a.clone()) { $0.union(b) }.equals(b))
        #expect(withValue(a.clone()) { $0.union(c) }.equals(c))
        #expect(withValue(b.clone()) { $0.union(c) }.equals(c))
    }

    @Test("applyMatrix4")
    func applyMatrix4() {
        let a = Box3(zero3.clone(), zero3.clone())
        let b = Box3(zero3.clone(), one3.clone())
        let c = Box3(withValue(one3) { $0.negate() }, one3.clone())
        let d = Box3(withValue(one3) { $0.negate() }, zero3.clone())

        var m = Matrix4()
        m.makeTranslation(1, -2, 1)
        let t1 = Vector3(1, -2, 1)

        #expect(compareBox(withValue(a.clone()) { $0.applyMatrix4(m) }, withValue(a.clone()) { $0.translate(t1) }))
        #expect(compareBox(withValue(b.clone()) { $0.applyMatrix4(m) }, withValue(b.clone()) { $0.translate(t1) }))
        #expect(compareBox(withValue(c.clone()) { $0.applyMatrix4(m) }, withValue(c.clone()) { $0.translate(t1) }))
        #expect(compareBox(withValue(d.clone()) { $0.applyMatrix4(m) }, withValue(d.clone()) { $0.translate(t1) }))
    }

    @Test("translate")
    func translate() {
        let a = Box3(zero3.clone(), zero3.clone())
        let b = Box3(zero3.clone(), one3.clone())
        let c = Box3(withValue(one3) { $0.negate() }, zero3.clone())

        #expect(withValue(a.clone()) { $0.translate(one3) }.equals(Box3(one3, one3)))
        #expect(
            withValue(withValue(a.clone()) { $0.translate(one3) }) { $0.translate(withValue(one3) { $0.negate() }) }
                .equals(a)
        )
        #expect(withValue(c.clone()) { $0.translate(one3) }.equals(b))
        #expect(withValue(b.clone()) { $0.translate(withValue(one3) { $0.negate() }) }.equals(c))
    }

    @Test("equals")
    func equals() {
        var a = Box3()
        var b = Box3()
        #expect(b.equals(a))
        #expect(a.equals(b))

        a = Box3(one3, two3)
        b = Box3(one3, two3)
        #expect(b.equals(a))
        #expect(a.equals(b))

        a = Box3(one3, two3)
        b = a.clone()
        #expect(b.equals(a))
        #expect(a.equals(b))

        a = Box3(one3, two3)
        b = Box3(one3, one3)
        #expect(!b.equals(a))
        #expect(!a.equals(b))

        a = Box3()
        b = Box3(one3, one3)
        #expect(!b.equals(a))
        #expect(!a.equals(b))
    }

    @Test("toJSON/fromJSON")
    func toJSONFromJSON() {
        let box = Box3(Vector3(-1, -2, -3), Vector3(4, 5, 6))
        let json = box.toJSON()
        #expect(json.min == [-1, -2, -3])
        #expect(json.max == [4, 5, 6])

        let decoded = withValue(Box3()) { $0.fromJSON(json) }
        #expect(decoded.equals(box))
    }
}
