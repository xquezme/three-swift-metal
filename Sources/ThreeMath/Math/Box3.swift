import CoreGraphics
import Foundation
import ThreeMacros

/// An axis-aligned bounding box in 3D space.
///
/// ```js
/// const box = new THREE.Box3();
/// box.setFromCenterAndSize( new THREE.Vector3( 0, 0, 0 ), new THREE.Vector3( 2, 2, 2 ) );
/// const center = box.getCenter( new THREE.Vector3() );
/// ```
///
/// ```swift
/// var box = Box3()
/// box.setFromCenterAndSize(Vector3(0, 0, 0), Vector3(2, 2, 2))
/// var center = Vector3()
/// box.getCenter(&center)
/// ```
@ThreeMemberwiseInit
public struct Box3: Sendable, Equatable, Hashable {
    /// A serialized representation of a bounding box.
    ///
    /// ```js
    /// const json = box.toJSON();
    /// ```
    ///
    /// ```swift
    /// let json = box.toJSON()
    /// ```
    @ThreeMemberwiseInit
    public struct JSON: Sendable, Equatable, Hashable {
        public var min: [CGFloat]
        public var max: [CGFloat]
    }

    /// The type flag corresponding to Three.js `isBox3`.
    public var isBox3: Bool { true }

    /// The lower boundary of the box.
    @ThreeInit(label: "_", default: Vector3(CGFloat.infinity, CGFloat.infinity, CGFloat.infinity))
    public var min: Vector3

    /// The upper boundary of the box.
    @ThreeInit(label: "_", default: Vector3(-CGFloat.infinity, -CGFloat.infinity, -CGFloat.infinity))
    public var max: Vector3

    @discardableResult
    public mutating func set(_ min: Vector3, _ max: Vector3) -> Self {
        self.min.copy(min)
        self.max.copy(max)
        return self
    }

    @discardableResult
    public mutating func setFromArray(_ array: [CGFloat]) -> Self {
        makeEmpty()
        var i = 0
        while i < array.count {
            var point = Vector3()
            point.fromArray(array, i)
            expandByPoint(point)
            i += 3
        }
        return self
    }

    @discardableResult
    public mutating func setFromBufferAttribute(_ attribute: any BufferAttributeReadable) -> Self {
        makeEmpty()
        for i in 0..<attribute.count {
            var point = Vector3()
            point.fromBufferAttribute(attribute, i)
            expandByPoint(point)
        }
        return self
    }

    @discardableResult
    public mutating func setFromPoints(_ points: [Vector3]) -> Self {
        makeEmpty()
        for point in points {
            expandByPoint(point)
        }
        return self
    }

    @discardableResult
    public mutating func setFromCenterAndSize(_ center: Vector3, _ size: Vector3) -> Self {
        var halfSize = size.clone()
        halfSize.multiplyScalar(0.5)
        min.copy(center)
        min.sub(halfSize)
        max.copy(center)
        max.add(halfSize)
        return self
    }

    @discardableResult
    public mutating func setFromObject(_ object: any Object3DBoundsSource, _ precise: Bool = false) -> Self {
        makeEmpty()
        return expandByObject(object, precise)
    }

    public func clone() -> Box3 {
        var box = Box3()
        box.copy(self)
        return box
    }

    @discardableResult
    public mutating func copy(_ box: Box3) -> Self {
        min.copy(box.min)
        max.copy(box.max)
        return self
    }

    @discardableResult
    public mutating func makeEmpty() -> Self {
        min.set(CGFloat.infinity, CGFloat.infinity, CGFloat.infinity)
        max.set(-CGFloat.infinity, -CGFloat.infinity, -CGFloat.infinity)
        return self
    }

    public func isEmpty() -> Bool {
        max.x < min.x || max.y < min.y || max.z < min.z
    }

    @discardableResult
    public func getCenter(_ target: inout Vector3) -> Vector3 {
        if isEmpty() {
            return target.set(0, 0, 0)
        }
        target.addVectors(min, max)
        return target.multiplyScalar(0.5)
    }

    @discardableResult
    public func getSize(_ target: inout Vector3) -> Vector3 {
        if isEmpty() {
            return target.set(0, 0, 0)
        }
        return target.subVectors(max, min)
    }

    @discardableResult
    public mutating func expandByPoint(_ point: Vector3) -> Self {
        min.min(point)
        max.max(point)
        return self
    }

    @discardableResult
    public mutating func expandByVector(_ vector: Vector3) -> Self {
        min.sub(vector)
        max.add(vector)
        return self
    }

    @discardableResult
    public mutating func expandByScalar(_ scalar: CGFloat) -> Self {
        min.addScalar(-scalar)
        max.addScalar(scalar)
        return self
    }

    @discardableResult
    public mutating func expandByObject(_ object: any Object3DBoundsSource, _ precise: Bool = false) -> Self {
        object.updateBoundsWorldMatrix(false, false)

        if precise,
            let positionAttribute = object.boundsPositionAttribute,
            !object.boundsIsInstancedMesh,
            !object.boundsIsBatchedMesh
        {
            for i in 0..<positionAttribute.count {
                var point = Vector3()
                if object.boundsIsMesh {
                    object.boundsVertexPosition(i, &point)
                } else {
                    point.fromBufferAttribute(positionAttribute, i)
                }
                point.applyMatrix4(object.matrixWorld)
                expandByPoint(point)
            }
        } else if let box = object.boundsBoundingBox ?? object.boundsGeometryBoundingBox {
            var transformed = box
            transformed.applyMatrix4(object.matrixWorld)
            union(transformed)
        }

        for child in object.boundsChildren {
            expandByObject(child, precise)
        }

        return self
    }

    public func containsPoint(_ point: Vector3) -> Bool {
        point.x >= min.x && point.x <= max.x && point.y >= min.y && point.y <= max.y && point.z >= min.z
            && point.z <= max.z
    }

    public func containsBox(_ box: Box3) -> Bool {
        min.x <= box.min.x && box.max.x <= max.x && min.y <= box.min.y && box.max.y <= max.y && min.z <= box.min.z
            && box.max.z <= max.z
    }

    @discardableResult
    public func getParameter(_ point: Vector3, _ target: inout Vector3) -> Vector3 {
        target.set(
            (point.x - min.x) / (max.x - min.x),
            (point.y - min.y) / (max.y - min.y),
            (point.z - min.z) / (max.z - min.z),
        )
        return target
    }

    public func intersectsBox(_ box: Box3) -> Bool {
        box.max.x >= min.x && box.min.x <= max.x && box.max.y >= min.y && box.min.y <= max.y && box.max.z >= min.z
            && box.min.z <= max.z
    }

    public func intersectsSphere(_ sphere: Sphere) -> Bool {
        var point = Vector3()
        clampPoint(sphere.center, &point)
        return point.distanceToSquared(sphere.center) <= sphere.radius * sphere.radius
    }

    public func intersectsPlane(_ plane: Plane) -> Bool {
        var min: CGFloat = 0
        var max: CGFloat = 0

        if plane.normal.x > 0 {
            min = plane.normal.x * self.min.x
            max = plane.normal.x * self.max.x
        } else {
            min = plane.normal.x * self.max.x
            max = plane.normal.x * self.min.x
        }

        if plane.normal.y > 0 {
            min += plane.normal.y * self.min.y
            max += plane.normal.y * self.max.y
        } else {
            min += plane.normal.y * self.max.y
            max += plane.normal.y * self.min.y
        }

        if plane.normal.z > 0 {
            min += plane.normal.z * self.min.z
            max += plane.normal.z * self.max.z
        } else {
            min += plane.normal.z * self.max.z
            max += plane.normal.z * self.min.z
        }

        return min <= -plane.constant && max >= -plane.constant
    }

    public func intersectsTriangle(_ triangle: Triangle) -> Bool {
        if isEmpty() {
            return false
        }

        var center = Vector3()
        getCenter(&center)
        var extents = Vector3()
        extents.subVectors(max, center)

        var v0 = Vector3()
        v0.subVectors(triangle.a, center)
        var v1 = Vector3()
        v1.subVectors(triangle.b, center)
        var v2 = Vector3()
        v2.subVectors(triangle.c, center)

        var f0 = Vector3()
        f0.subVectors(v1, v0)
        var f1 = Vector3()
        f1.subVectors(v2, v1)
        var f2 = Vector3()
        f2.subVectors(v0, v2)

        var axes: [CGFloat] = [
            0, -f0.z, f0.y, 0, -f1.z, f1.y, 0, -f2.z, f2.y,
            f0.z, 0, -f0.x, f1.z, 0, -f1.x, f2.z, 0, -f2.x,
            -f0.y, f0.x, 0, -f1.y, f1.x, 0, -f2.y, f2.x, 0,
        ]
        if !Box3.satForAxes(axes, v0, v1, v2, extents) {
            return false
        }

        axes = [1, 0, 0, 0, 1, 0, 0, 0, 1]
        if !Box3.satForAxes(axes, v0, v1, v2, extents) {
            return false
        }

        var triangleNormal = Vector3()
        triangleNormal.crossVectors(f0, f1)
        axes = [triangleNormal.x, triangleNormal.y, triangleNormal.z]

        return Box3.satForAxes(axes, v0, v1, v2, extents)
    }

    private static func satForAxes(
        _ axes: [CGFloat],
        _ v0: Vector3,
        _ v1: Vector3,
        _ v2: Vector3,
        _ extents: Vector3,
    ) -> Bool {
        var i = 0
        let last = axes.count - 3
        while i <= last {
            var testAxis = Vector3()
            testAxis.fromArray(axes, i)
            let r = extents.x * abs(testAxis.x) + extents.y * abs(testAxis.y) + extents.z * abs(testAxis.z)
            let p0 = v0.dot(testAxis)
            let p1 = v1.dot(testAxis)
            let p2 = v2.dot(testAxis)
            let projectedMax = Swift.max(p0, Swift.max(p1, p2))
            let projectedMin = Swift.min(p0, Swift.min(p1, p2))
            if Swift.max(-projectedMax, projectedMin) > r {
                return false
            }
            i += 3
        }
        return true
    }

    @discardableResult
    public func clampPoint(_ point: Vector3, _ target: inout Vector3) -> Vector3 {
        target.copy(point)
        return target.clamp(min, max)
    }

    public func distanceToPoint(_ point: Vector3) -> CGFloat {
        var target = Vector3()
        clampPoint(point, &target)
        return target.distanceTo(point)
    }

    @discardableResult
    public func getBoundingSphere(_ target: inout Sphere) -> Sphere {
        if isEmpty() {
            target.makeEmpty()
        } else {
            getCenter(&target.center)
            var size = Vector3()
            getSize(&size)
            target.radius = size.length() * 0.5
        }
        return target
    }

    @discardableResult
    public mutating func intersect(_ box: Box3) -> Self {
        min.max(box.min)
        max.min(box.max)
        if isEmpty() { makeEmpty() }
        return self
    }

    @discardableResult
    public mutating func union(_ box: Box3) -> Self {
        min.min(box.min)
        max.max(box.max)
        return self
    }

    @discardableResult
    public mutating func applyMatrix4(_ matrix: Matrix4) -> Self {
        if isEmpty() { return self }

        var points = [
            Vector3(min.x, min.y, min.z),
            Vector3(min.x, min.y, max.z),
            Vector3(min.x, max.y, min.z),
            Vector3(min.x, max.y, max.z),
            Vector3(max.x, min.y, min.z),
            Vector3(max.x, min.y, max.z),
            Vector3(max.x, max.y, min.z),
            Vector3(max.x, max.y, max.z),
        ]
        for index in points.indices {
            points[index].applyMatrix4(matrix)
        }
        return setFromPoints(points)
    }

    @discardableResult
    public mutating func translate(_ offset: Vector3) -> Self {
        min.add(offset)
        max.add(offset)
        return self
    }

    public func equals(_ box: Box3) -> Bool {
        box.min.equals(min) && box.max.equals(max)
    }

    public func toJSON() -> JSON {
        JSON(min: min.toArray(), max: max.toArray())
    }

    @discardableResult
    public mutating func fromJSON(_ json: JSON) -> Self {
        min.fromArray(json.min)
        max.fromArray(json.max)
        return self
    }
}
