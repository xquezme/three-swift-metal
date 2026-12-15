import Foundation

/// A frustum used to test what is inside a camera's field of view.
///
/// ```js
/// const frustum = new THREE.Frustum();
/// frustum.setFromProjectionMatrix( camera.projectionMatrix );
/// const visible = frustum.intersectsSphere( sphere );
/// ```
///
/// ```swift
/// var frustum = Frustum()
/// frustum.setFromProjectionMatrix(camera.projectionMatrix)
/// let visible = frustum.intersectsSphere(sphere)
/// ```
public struct Frustum: Sendable, Equatable, Hashable {
    /// The six planes that enclose the frustum.
    public var planes: [Plane]

    public init(
        _ p0: Plane = Plane(),
        _ p1: Plane = Plane(),
        _ p2: Plane = Plane(),
        _ p3: Plane = Plane(),
        _ p4: Plane = Plane(),
        _ p5: Plane = Plane(),
    ) {
        planes = [p0, p1, p2, p3, p4, p5]
    }

    @discardableResult
    public mutating func set(
        _ p0: Plane,
        _ p1: Plane,
        _ p2: Plane,
        _ p3: Plane,
        _ p4: Plane,
        _ p5: Plane,
    ) -> Self {
        planes[0].copy(p0)
        planes[1].copy(p1)
        planes[2].copy(p2)
        planes[3].copy(p3)
        planes[4].copy(p4)
        planes[5].copy(p5)
        return self
    }

    @discardableResult
    public mutating func copy(_ frustum: Frustum) -> Self {
        for i in 0..<6 {
            planes[i].copy(frustum.planes[i])
        }
        return self
    }

    @discardableResult
    public mutating func setFromProjectionMatrix(
        _ m: Matrix4,
        _ coordinateSystem: CoordinateSystem = WebGLCoordinateSystem,
        _ reversedDepth: Bool = false,
    ) -> Self {
        let me = m.elements
        let me0 = me[0]
        let me1 = me[1]
        let me2 = me[2]
        let me3 = me[3]
        let me4 = me[4]
        let me5 = me[5]
        let me6 = me[6]
        let me7 = me[7]
        let me8 = me[8]
        let me9 = me[9]
        let me10 = me[10]
        let me11 = me[11]
        let me12 = me[12]
        let me13 = me[13]
        let me14 = me[14]
        let me15 = me[15]

        planes[0].setComponents(me3 - me0, me7 - me4, me11 - me8, me15 - me12)
        planes[0].normalize()
        planes[1].setComponents(me3 + me0, me7 + me4, me11 + me8, me15 + me12)
        planes[1].normalize()
        planes[2].setComponents(me3 + me1, me7 + me5, me11 + me9, me15 + me13)
        planes[2].normalize()
        planes[3].setComponents(me3 - me1, me7 - me5, me11 - me9, me15 - me13)
        planes[3].normalize()

        if reversedDepth {
            planes[4].setComponents(me2, me6, me10, me14)
            planes[4].normalize()
            planes[5].setComponents(me3 - me2, me7 - me6, me11 - me10, me15 - me14)
            planes[5].normalize()
        } else {
            planes[4].setComponents(me3 - me2, me7 - me6, me11 - me10, me15 - me14)
            planes[4].normalize()

            switch coordinateSystem {
            case .webGL:
                planes[5].setComponents(me3 + me2, me7 + me6, me11 + me10, me15 + me14)
            case .webGPU:
                planes[5].setComponents(me2, me6, me10, me14)
            }
            planes[5].normalize()
        }

        return self
    }

    public func intersectsObject(_ object: any Object3DBoundsSource) -> Bool {
        var sphere = Sphere()
        if let boundingSphere = object.boundsBoundingSphere {
            sphere.copy(boundingSphere)
        } else if let geometryBoundingSphere = object.boundsGeometryBoundingSphere {
            sphere.copy(geometryBoundingSphere)
        } else {
            return false
        }
        sphere.applyMatrix4(object.matrixWorld)
        return intersectsSphere(sphere)
    }

    public func intersectsSprite(_ sprite: any SpriteFrustumSource) -> Bool {
        var sphere = Sphere()
        sphere.center.set(0, 0, 0)

        let defaultCenter = Vector2(0.5, 0.5)
        let offset = defaultCenter.distanceTo(sprite.center)
        sphere.radius = 0.7071067811865476 + offset
        sphere.applyMatrix4(sprite.matrixWorld)

        return intersectsSphere(sphere)
    }

    public func intersectsSphere(_ sphere: Sphere) -> Bool {
        let center = sphere.center
        let negRadius = -sphere.radius

        for i in 0..<6 {
            let distance = planes[i].distanceToPoint(center)
            if distance < negRadius {
                return false
            }
        }

        return true
    }

    public func intersectsBox(_ box: Box3) -> Bool {
        var vector = Vector3()
        for i in 0..<6 {
            let plane = planes[i]
            vector.x = plane.normal.x > 0 ? box.max.x : box.min.x
            vector.y = plane.normal.y > 0 ? box.max.y : box.min.y
            vector.z = plane.normal.z > 0 ? box.max.z : box.min.z

            if plane.distanceToPoint(vector) < 0 {
                return false
            }
        }
        return true
    }

    public func containsPoint(_ point: Vector3) -> Bool {
        for i in 0..<6 where planes[i].distanceToPoint(point) < 0 {
            return false
        }
        return true
    }

    public func clone() -> Frustum {
        var frustum = Frustum()
        frustum.copy(self)
        return frustum
    }
}
