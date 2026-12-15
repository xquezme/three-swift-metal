import CoreGraphics
import Foundation
import simd

/// An oriented bounding box in 3D space.
///
/// ```js
/// const obb = new OBB();
/// ```
///
/// ```swift
/// let obb = OBB()
/// ```
@MainActor
public final class OBB {
    /// The center of the box.
    public var center: Vector3
    /// The positive half-width extents along each local axis.
    public var halfSize: Vector3
    /// The rotation of the box.
    public var rotation: Matrix3

    /// Creates an oriented bounding box.
    public init(
        center: Vector3 = Vector3(),
        halfSize: Vector3 = Vector3(),
        rotation: Matrix3 = Matrix3(),
    ) {
        self.center = center
        self.halfSize = halfSize
        self.rotation = rotation
    }

    /// Sets the box components and returns this box.
    @discardableResult
    public func set(center: Vector3, halfSize: Vector3, rotation: Matrix3) -> Self {
        self.center = center
        self.halfSize = halfSize
        self.rotation = rotation
        return self
    }

    /// Copies the values of another box into this box.
    @discardableResult
    public func copy(_ obb: OBB) -> Self {
        center.copy(obb.center)
        halfSize.copy(obb.halfSize)
        rotation.copy(obb.rotation)
        return self
    }

    /// Returns a copy of this box.
    public func clone() -> OBB {
        OBB().copy(self)
    }

    /// Stores the full size of the box in the target vector.
    @discardableResult
    public func getSize(_ target: inout Vector3) -> Vector3 {
        target.copy(halfSize)
        target.multiplyScalar(2)
        return target
    }

    /// Clamps a point to the bounds of this box.
    @discardableResult
    public func clampPoint(_ point: Vector3, _ target: inout Vector3) -> Vector3 {
        var delta = Vector3()
        delta.subVectors(point, center)
        var xAxis = Vector3()
        var yAxis = Vector3()
        var zAxis = Vector3()
        rotation.extractBasis(&xAxis, &yAxis, &zAxis)
        target.copy(center)
        let x = MathUtils.clamp(delta.dot(xAxis), -halfSize.x, halfSize.x)
        xAxis.multiplyScalar(x)
        target.add(xAxis)
        let y = MathUtils.clamp(delta.dot(yAxis), -halfSize.y, halfSize.y)
        yAxis.multiplyScalar(y)
        target.add(yAxis)
        let z = MathUtils.clamp(delta.dot(zAxis), -halfSize.z, halfSize.z)
        zAxis.multiplyScalar(z)
        target.add(zAxis)
        return target
    }

    /// Returns whether a point lies inside this box.
    public func containsPoint(_ point: Vector3) -> Bool {
        var delta = Vector3()
        delta.subVectors(point, center)
        var xAxis = Vector3()
        var yAxis = Vector3()
        var zAxis = Vector3()
        rotation.extractBasis(&xAxis, &yAxis, &zAxis)
        return abs(delta.dot(xAxis)) <= halfSize.x
            && abs(delta.dot(yAxis)) <= halfSize.y
            && abs(delta.dot(zAxis)) <= halfSize.z
    }

    /// Returns whether an axis-aligned box intersects this box.
    public func intersectsBox3(_ box3: Box3) -> Bool {
        intersectsOBB(OBB().fromBox3(box3))
    }

    /// Returns whether a bounding sphere intersects this box.
    public func intersectsSphere(_ sphere: Sphere) -> Bool {
        var closestPoint = Vector3()
        clampPoint(sphere.center, &closestPoint)
        return closestPoint.distanceToSquared(sphere.center) <= sphere.radius * sphere.radius
    }

    /// Returns whether another oriented box intersects this box.
    public func intersectsOBB(_ obb: OBB, epsilon: CGFloat = .ulpOfOne) -> Bool {
        var a0 = Vector3()
        var a1 = Vector3()
        var a2 = Vector3()
        var b0 = Vector3()
        var b1 = Vector3()
        var b2 = Vector3()
        rotation.extractBasis(&a0, &a1, &a2)
        obb.rotation.extractBasis(&b0, &b1, &b2)
        let aU = [a0, a1, a2]
        let bU = [b0, b1, b2]
        let aE = [halfSize.x, halfSize.y, halfSize.z]
        let bE = [obb.halfSize.x, obb.halfSize.y, obb.halfSize.z]
        var r = [[CGFloat]](repeating: [0, 0, 0], count: 3)
        var absR = [[CGFloat]](repeating: [0, 0, 0], count: 3)
        for i in 0..<3 {
            for j in 0..<3 {
                r[i][j] = aU[i].dot(bU[j])
                absR[i][j] = abs(r[i][j]) + epsilon
            }
        }
        var delta = Vector3()
        delta.subVectors(obb.center, center)
        let t = [delta.dot(aU[0]), delta.dot(aU[1]), delta.dot(aU[2])]
        for i in 0..<3 {
            let ra = aE[i]
            let rb = bE[0] * absR[i][0] + bE[1] * absR[i][1] + bE[2] * absR[i][2]
            if abs(t[i]) > ra + rb { return false }
        }
        for i in 0..<3 {
            let ra = aE[0] * absR[0][i] + aE[1] * absR[1][i] + aE[2] * absR[2][i]
            let rb = bE[i]
            if abs(t[0] * r[0][i] + t[1] * r[1][i] + t[2] * r[2][i]) > ra + rb { return false }
        }
        var ra = aE[1] * absR[2][0] + aE[2] * absR[1][0]
        var rb = bE[1] * absR[0][2] + bE[2] * absR[0][1]
        if abs(t[2] * r[1][0] - t[1] * r[2][0]) > ra + rb { return false }
        ra = aE[1] * absR[2][1] + aE[2] * absR[1][1]
        rb = bE[0] * absR[0][2] + bE[2] * absR[0][0]
        if abs(t[2] * r[1][1] - t[1] * r[2][1]) > ra + rb { return false }
        ra = aE[1] * absR[2][2] + aE[2] * absR[1][2]
        rb = bE[0] * absR[0][1] + bE[1] * absR[0][0]
        if abs(t[2] * r[1][2] - t[1] * r[2][2]) > ra + rb { return false }
        ra = aE[0] * absR[2][0] + aE[2] * absR[0][0]
        rb = bE[1] * absR[1][2] + bE[2] * absR[1][1]
        if abs(t[0] * r[2][0] - t[2] * r[0][0]) > ra + rb { return false }
        ra = aE[0] * absR[2][1] + aE[2] * absR[0][1]
        rb = bE[0] * absR[1][2] + bE[2] * absR[1][0]
        if abs(t[0] * r[2][1] - t[2] * r[0][1]) > ra + rb { return false }
        ra = aE[0] * absR[2][2] + aE[2] * absR[0][2]
        rb = bE[0] * absR[1][1] + bE[1] * absR[1][0]
        if abs(t[0] * r[2][2] - t[2] * r[0][2]) > ra + rb { return false }
        ra = aE[0] * absR[1][0] + aE[1] * absR[0][0]
        rb = bE[1] * absR[2][2] + bE[2] * absR[2][1]
        if abs(t[1] * r[0][0] - t[0] * r[1][0]) > ra + rb { return false }
        ra = aE[0] * absR[1][1] + aE[1] * absR[0][1]
        rb = bE[0] * absR[2][2] + bE[2] * absR[2][0]
        if abs(t[1] * r[0][1] - t[0] * r[1][1]) > ra + rb { return false }
        ra = aE[0] * absR[1][2] + aE[1] * absR[0][2]
        rb = bE[0] * absR[2][1] + bE[1] * absR[2][0]
        if abs(t[1] * r[0][2] - t[0] * r[1][2]) > ra + rb { return false }
        return true
    }

    /// Returns whether a plane intersects this box.
    public func intersectsPlane(_ plane: Plane) -> Bool {
        var xAxis = Vector3()
        var yAxis = Vector3()
        var zAxis = Vector3()
        rotation.extractBasis(&xAxis, &yAxis, &zAxis)
        let radius =
            halfSize.x * abs(plane.normal.dot(xAxis))
            + halfSize.y * abs(plane.normal.dot(yAxis))
            + halfSize.z * abs(plane.normal.dot(zAxis))
        return abs(plane.distanceToPoint(center)) <= radius
    }

    /// Returns the intersection point of a ray and this box, or `nil`.
    public func intersectRay(_ ray: Ray, _ target: inout Vector3) -> Vector3? {
        var size = Vector3()
        getSize(&size)
        var aabb = Box3()
        aabb.setFromCenterAndSize(Vector3(), size)
        var matrix = Matrix4()
        matrix.setFromMatrix3(rotation)
        matrix.setPosition(center)
        var inverse = matrix.clone()
        inverse.invert()
        var localRay = ray.clone()
        localRay.applyMatrix4(inverse)
        guard localRay.intersectBox(aabb, &target) != nil else { return nil }
        target.applyMatrix4(matrix)
        return target
    }

    /// Returns whether a ray intersects this box.
    public func intersectsRay(_ ray: Ray) -> Bool {
        var target = Vector3()
        return intersectRay(ray, &target) != nil
    }

    /// Configures this box from an axis-aligned box.
    @discardableResult
    public func fromBox3(_ box3: Box3) -> Self {
        box3.getCenter(&center)
        box3.getSize(&halfSize)
        halfSize.multiplyScalar(0.5)
        rotation.identity()
        return self
    }

    /// Returns whether two boxes are equal.
    public func equals(_ obb: OBB) -> Bool {
        obb.center.equals(center) && obb.halfSize.equals(halfSize) && obb.rotation.equals(rotation)
    }

    /// Applies a transformation matrix to this box.
    @discardableResult
    public func applyMatrix4(_ matrix: Matrix4) -> Self {
        let e = matrix.elements
        var scale = Vector3(e[0], e[1], e[2])
        var sx = scale.length()
        scale.set(e[4], e[5], e[6])
        let sy = scale.length()
        scale.set(e[8], e[9], e[10])
        let sz = scale.length()
        if matrix.determinant() < 0 { sx = -sx }
        var rotationMatrix = Matrix3()
        rotationMatrix.setFromMatrix4(matrix)
        var elements = rotationMatrix.elements
        let invSX = 1 / sx
        let invSY = 1 / sy
        let invSZ = 1 / sz
        elements[0] *= invSX
        elements[1] *= invSX
        elements[2] *= invSX
        elements[3] *= invSY
        elements[4] *= invSY
        elements[5] *= invSY
        elements[6] *= invSZ
        elements[7] *= invSZ
        elements[8] *= invSZ
        rotationMatrix.elements = elements
        rotation.premultiply(rotationMatrix)
        halfSize.x *= abs(sx)
        halfSize.y *= sy
        halfSize.z *= sz
        var position = Vector3()
        position.setFromMatrixPosition(matrix)
        center.add(position)
        return self
    }
}
