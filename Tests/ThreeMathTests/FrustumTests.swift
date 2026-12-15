import CoreGraphics
import Foundation
import Testing

@testable import ThreeMath

private let unit3 = Vector3(1, 0, 0)

private struct MockFrustumObject: Object3DBoundsSource {
    var matrixWorld = Matrix4()
    var boundsGeometryBoundingSphere: Sphere?
}

private struct MockSprite: SpriteFrustumSource {
    var center = Vector2(0.5, 0.5)
    var matrixWorld = Matrix4()
}

@Suite("Frustum")
struct FrustumTests {
    @Test("Instancing")
    func instancing() {
        var a = Frustum()
        #expect(a.planes.count == 6)

        let pDefault = Plane()
        for i in 0..<6 {
            #expect(a.planes[i].equals(pDefault))
        }

        let p0 = Plane(unit3, -1)
        let p1 = Plane(unit3, 1)
        let p2 = Plane(unit3, 2)
        let p3 = Plane(unit3, 3)
        let p4 = Plane(unit3, 4)
        let p5 = Plane(unit3, 5)

        a = Frustum(p0, p1, p2, p3, p4, p5)
        #expect(a.planes[0].equals(p0))
        #expect(a.planes[1].equals(p1))
        #expect(a.planes[2].equals(p2))
        #expect(a.planes[3].equals(p3))
        #expect(a.planes[4].equals(p4))
        #expect(a.planes[5].equals(p5))
    }

    @Test("set")
    func set() {
        var a = Frustum()
        let p0 = Plane(unit3, -1)
        let p1 = Plane(unit3, 1)
        let p2 = Plane(unit3, 2)
        let p3 = Plane(unit3, 3)
        let p4 = Plane(unit3, 4)
        let p5 = Plane(unit3, 5)

        a.set(p0, p1, p2, p3, p4, p5)

        #expect(a.planes[0].equals(p0))
        #expect(a.planes[1].equals(p1))
        #expect(a.planes[2].equals(p2))
        #expect(a.planes[3].equals(p3))
        #expect(a.planes[4].equals(p4))
        #expect(a.planes[5].equals(p5))
    }

    @Test("clone")
    func clone() {
        let p0 = Plane(unit3, -1)
        let p1 = Plane(unit3, 1)
        let p2 = Plane(unit3, 2)
        let p3 = Plane(unit3, 3)
        let p4 = Plane(unit3, 4)
        let p5 = Plane(unit3, 5)

        let b = Frustum(p0, p1, p2, p3, p4, p5)
        var a = b.clone()
        #expect(a.planes[0].equals(p0))
        #expect(a.planes[1].equals(p1))
        #expect(a.planes[2].equals(p2))
        #expect(a.planes[3].equals(p3))
        #expect(a.planes[4].equals(p4))
        #expect(a.planes[5].equals(p5))

        a.planes[0].copy(p1)
        #expect(b.planes[0].equals(p0))
    }

    @Test("copy")
    func copy() {
        let p0 = Plane(unit3, -1)
        let p1 = Plane(unit3, 1)
        let p2 = Plane(unit3, 2)
        let p3 = Plane(unit3, 3)
        let p4 = Plane(unit3, 4)
        let p5 = Plane(unit3, 5)

        let b = Frustum(p0, p1, p2, p3, p4, p5)
        var a = Frustum()
        a.copy(b)
        #expect(a.planes[0].equals(p0))
        #expect(a.planes[1].equals(p1))
        #expect(a.planes[2].equals(p2))
        #expect(a.planes[3].equals(p3))
        #expect(a.planes[4].equals(p4))
        #expect(a.planes[5].equals(p5))

        var c = b
        c.planes[0] = p1
        #expect(a.planes[0].equals(p0))
    }

    @Test("setFromProjectionMatrix/makeOrthographic/containsPoint")
    func setFromProjectionMatrixOrthographicContainsPoint() {
        var m = Matrix4()
        m.makeOrthographic(-1, 1, 1, -1, 1, 100)
        let a = withValue(Frustum()) { $0.setFromProjectionMatrix(m) }

        #expect(!a.containsPoint(Vector3(0, 0, 0)))
        #expect(a.containsPoint(Vector3(0, 0, -50)))
        #expect(a.containsPoint(Vector3(0, 0, -1.001)))
        #expect(a.containsPoint(Vector3(-1, -1, -1.001)))
        #expect(!a.containsPoint(Vector3(-1.1, -1.1, -1.001)))
        #expect(a.containsPoint(Vector3(1, 1, -1.001)))
        #expect(!a.containsPoint(Vector3(1.1, 1.1, -1.001)))
        #expect(a.containsPoint(Vector3(0, 0, -99.999)))
        #expect(a.containsPoint(Vector3(-0.999, -0.999, -99.999)))
        #expect(!a.containsPoint(Vector3(-1.1, -1.1, -100.1)))
        #expect(a.containsPoint(Vector3(0.999, 0.999, -99.999)))
        #expect(!a.containsPoint(Vector3(1.1, 1.1, -100.1)))
        #expect(!a.containsPoint(Vector3(0, 0, -101)))
    }

    @Test("setFromProjectionMatrix/makePerspective/containsPoint")
    func setFromProjectionMatrixPerspectiveContainsPoint() {
        var m = Matrix4()
        m.makePerspective(-1, 1, 1, -1, 1, 100)
        let a = withValue(Frustum()) { $0.setFromProjectionMatrix(m) }

        #expect(!a.containsPoint(Vector3(0, 0, 0)))
        #expect(a.containsPoint(Vector3(0, 0, -50)))
        #expect(a.containsPoint(Vector3(0, 0, -1.001)))
        #expect(a.containsPoint(Vector3(-1, -1, -1.001)))
        #expect(!a.containsPoint(Vector3(-1.1, -1.1, -1.001)))
        #expect(a.containsPoint(Vector3(1, 1, -1.001)))
        #expect(!a.containsPoint(Vector3(1.1, 1.1, -1.001)))
        #expect(a.containsPoint(Vector3(0, 0, -99.999)))
        #expect(a.containsPoint(Vector3(-99.999, -99.999, -99.999)))
        #expect(!a.containsPoint(Vector3(-100.1, -100.1, -100.1)))
        #expect(a.containsPoint(Vector3(99.999, 99.999, -99.999)))
        #expect(!a.containsPoint(Vector3(100.1, 100.1, -100.1)))
        #expect(!a.containsPoint(Vector3(0, 0, -101)))
    }

    @Test("setFromProjectionMatrix/makePerspective/intersectsSphere")
    func setFromProjectionMatrixPerspectiveIntersectsSphere() {
        var m = Matrix4()
        m.makePerspective(-1, 1, 1, -1, 1, 100)
        let a = withValue(Frustum()) { $0.setFromProjectionMatrix(m) }

        #expect(!a.intersectsSphere(Sphere(Vector3(0, 0, 0), 0)))
        #expect(!a.intersectsSphere(Sphere(Vector3(0, 0, 0), 0.9)))
        #expect(a.intersectsSphere(Sphere(Vector3(0, 0, 0), 1.1)))
        #expect(a.intersectsSphere(Sphere(Vector3(0, 0, -50), 0)))
        #expect(a.intersectsSphere(Sphere(Vector3(0, 0, -1.001), 0)))
        #expect(a.intersectsSphere(Sphere(Vector3(-1, -1, -1.001), 0)))
        #expect(!a.intersectsSphere(Sphere(Vector3(-1.1, -1.1, -1.001), 0)))
        #expect(a.intersectsSphere(Sphere(Vector3(-1.1, -1.1, -1.001), 0.5)))
        #expect(a.intersectsSphere(Sphere(Vector3(1, 1, -1.001), 0)))
        #expect(!a.intersectsSphere(Sphere(Vector3(1.1, 1.1, -1.001), 0)))
        #expect(a.intersectsSphere(Sphere(Vector3(1.1, 1.1, -1.001), 0.5)))
        #expect(a.intersectsSphere(Sphere(Vector3(0, 0, -99.999), 0)))
        #expect(a.intersectsSphere(Sphere(Vector3(-99.999, -99.999, -99.999), 0)))
        #expect(!a.intersectsSphere(Sphere(Vector3(-100.1, -100.1, -100.1), 0)))
        #expect(a.intersectsSphere(Sphere(Vector3(-100.1, -100.1, -100.1), 0.5)))
        #expect(a.intersectsSphere(Sphere(Vector3(99.999, 99.999, -99.999), 0)))
        #expect(!a.intersectsSphere(Sphere(Vector3(100.1, 100.1, -100.1), 0)))
        #expect(a.intersectsSphere(Sphere(Vector3(100.1, 100.1, -100.1), 0.2)))
        #expect(!a.intersectsSphere(Sphere(Vector3(0, 0, -101), 0)))
        #expect(a.intersectsSphere(Sphere(Vector3(0, 0, -101), 1.1)))
    }

    @Test("intersectsObject")
    func intersectsObject() {
        var m = Matrix4()
        m.makePerspective(-1, 1, 1, -1, 1, 100)
        let a = withValue(Frustum()) { $0.setFromProjectionMatrix(m) }
        let radius = CGFloat(3).squareRoot() * 0.5
        var object = MockFrustumObject(boundsGeometryBoundingSphere: Sphere(zero3, radius))

        #expect(!a.intersectsObject(object))

        object.matrixWorld.makeTranslation(-1, -1, -1)
        #expect(a.intersectsObject(object))

        object.matrixWorld.makeTranslation(1, 1, 1)
        #expect(!a.intersectsObject(object))
    }

    @Test("intersectsSprite")
    func intersectsSprite() {
        var m = Matrix4()
        m.makePerspective(-1, 1, 1, -1, 1, 100)
        let a = withValue(Frustum()) { $0.setFromProjectionMatrix(m) }
        var sprite = MockSprite()

        #expect(!a.intersectsSprite(sprite))

        sprite.matrixWorld.makeTranslation(-1, -1, -1)
        #expect(a.intersectsSprite(sprite))
    }

    @Test("intersectsBox")
    func intersectsBox() {
        var m = Matrix4()
        m.makePerspective(-1, 1, 1, -1, 1, 100)
        let a = withValue(Frustum()) { $0.setFromProjectionMatrix(m) }
        var box = Box3(zero3.clone(), one3.clone())

        #expect(!a.intersectsBox(box))

        box.translate(Vector3(-1 - eps, -1 - eps, -1 - eps))
        #expect(a.intersectsBox(box))
    }

    @Test("setFromProjectionMatrix/webGPU/reversedDepth")
    func setFromProjectionMatrixReversedDepth() {
        var m = Matrix4()
        m.makePerspective(-1, 1, 1, -1, 1, 100, WebGPUCoordinateSystem, true)
        let a = withValue(Frustum()) { $0.setFromProjectionMatrix(m, WebGPUCoordinateSystem, true) }
        #expect(a.containsPoint(Vector3(0, 0, -50)))
        #expect(!a.containsPoint(Vector3(0, 0, 0)))
    }
}
