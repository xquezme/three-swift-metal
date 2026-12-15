import CoreGraphics
import Foundation
import simd

/// A quaternion. Quaternions represent rotations.
///
/// ```js
/// const quaternion = new THREE.Quaternion();
/// quaternion.setFromAxisAngle( new THREE.Vector3( 0, 1, 0 ), Math.PI / 2 );
/// const vector = new THREE.Vector3( 1, 0, 0 );
/// vector.applyQuaternion( quaternion );
/// ```
///
/// ```swift
/// var quaternion = Quaternion()
/// quaternion.setFromAxisAngle(Vector3(0, 1, 0), .pi / 2)
/// var vector = Vector3(1, 0, 0)
/// vector.applyQuaternion(quaternion)
/// ```
public struct Quaternion: Sendable, Equatable, Hashable, Sequence {
    private var storage: simd_quatd

    /// The x value of this quaternion.
    public var x: CGFloat {
        get { storage.imag.x }
        set { storage = simd_quatd(ix: newValue, iy: storage.imag.y, iz: storage.imag.z, r: storage.real) }
    }

    /// The y value of this quaternion.
    public var y: CGFloat {
        get { storage.imag.y }
        set { storage = simd_quatd(ix: storage.imag.x, iy: newValue, iz: storage.imag.z, r: storage.real) }
    }

    /// The z value of this quaternion.
    public var z: CGFloat {
        get { storage.imag.z }
        set { storage = simd_quatd(ix: storage.imag.x, iy: storage.imag.y, iz: newValue, r: storage.real) }
    }

    /// The w value of this quaternion.
    public var w: CGFloat {
        get { storage.real }
        set { storage = simd_quatd(ix: storage.imag.x, iy: storage.imag.y, iz: storage.imag.z, r: newValue) }
    }

    /// The type flag corresponding to Three.js `isQuaternion`.
    public var isQuaternion: Bool { true }

    public init(_ x: CGFloat = 0, _ y: CGFloat = 0, _ z: CGFloat = 0, _ w: CGFloat = 1) {
        storage = simd_quatd(ix: x, iy: y, iz: z, r: w)
    }

    /// Interpolates between two quaternions via SLERP in flat arrays.
    public static func slerpFlat(
        _ dst: inout [CGFloat],
        _ dstOffset: Int,
        _ src0: [CGFloat],
        _ srcOffset0: Int,
        _ src1: [CGFloat],
        _ srcOffset1: Int,
        _ t: CGFloat,
    ) {
        var x0 = src0[srcOffset0 + 0]
        var y0 = src0[srcOffset0 + 1]
        var z0 = src0[srcOffset0 + 2]
        var w0 = src0[srcOffset0 + 3]

        var x1 = src1[srcOffset1 + 0]
        var y1 = src1[srcOffset1 + 1]
        var z1 = src1[srcOffset1 + 2]
        var w1 = src1[srcOffset1 + 3]

        if w0 != w1 || x0 != x1 || y0 != y1 || z0 != z1 {
            var dot = x0 * x1 + y0 * y1 + z0 * z1 + w0 * w1

            if dot < 0 {
                x1 = -x1
                y1 = -y1
                z1 = -z1
                w1 = -w1
                dot = -dot
            }

            var s = 1 - t
            var tValue = t

            if dot < 0.9995 {
                let theta = acos(dot)
                let sinTheta = sin(theta)

                s = sin(s * theta) / sinTheta
                tValue = sin(tValue * theta) / sinTheta

                x0 = x0 * s + x1 * tValue
                y0 = y0 * s + y1 * tValue
                z0 = z0 * s + z1 * tValue
                w0 = w0 * s + w1 * tValue
            } else {
                x0 = x0 * s + x1 * tValue
                y0 = y0 * s + y1 * tValue
                z0 = z0 * s + z1 * tValue
                w0 = w0 * s + w1 * tValue

                let f = 1 / (x0 * x0 + y0 * y0 + z0 * z0 + w0 * w0).squareRoot()

                x0 *= f
                y0 *= f
                z0 *= f
                w0 *= f
            }
        }

        dst.ensureSize(dstOffset + 4)
        dst[dstOffset] = x0
        dst[dstOffset + 1] = y0
        dst[dstOffset + 2] = z0
        dst[dstOffset + 3] = w0
    }

    /// Multiplies two quaternions stored in flat arrays.
    @discardableResult
    public static func multiplyQuaternionsFlat(
        _ dst: inout [CGFloat],
        _ dstOffset: Int,
        _ src0: [CGFloat],
        _ srcOffset0: Int,
        _ src1: [CGFloat],
        _ srcOffset1: Int,
    ) -> [CGFloat] {
        let x0 = src0[srcOffset0]
        let y0 = src0[srcOffset0 + 1]
        let z0 = src0[srcOffset0 + 2]
        let w0 = src0[srcOffset0 + 3]

        let x1 = src1[srcOffset1]
        let y1 = src1[srcOffset1 + 1]
        let z1 = src1[srcOffset1 + 2]
        let w1 = src1[srcOffset1 + 3]

        dst.ensureSize(dstOffset + 4)
        dst[dstOffset] = x0 * w1 + w0 * x1 + y0 * z1 - z0 * y1
        dst[dstOffset + 1] = y0 * w1 + w0 * y1 + z0 * x1 - x0 * z1
        dst[dstOffset + 2] = z0 * w1 + w0 * z1 + x0 * y1 - y0 * x1
        dst[dstOffset + 3] = w0 * w1 - x0 * x1 - y0 * y1 - z0 * z1

        return dst
    }

    @discardableResult
    public mutating func set(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ w: CGFloat) -> Self {
        storage = simd_quatd(ix: x, iy: y, iz: z, r: w)
        return self
    }

    public func clone() -> Quaternion {
        Quaternion(x, y, z, w)
    }

    @discardableResult
    public mutating func copy(_ quaternion: Quaternion) -> Self {
        storage = quaternion.storage
        return self
    }

    @discardableResult
    public mutating func setFromEuler(_ euler: Euler, _ update: Bool = true) -> Self {
        let x = euler.x
        let y = euler.y
        let z = euler.z
        let order = euler.order

        let c1 = cos(x / 2)
        let c2 = cos(y / 2)
        let c3 = cos(z / 2)

        let s1 = sin(x / 2)
        let s2 = sin(y / 2)
        let s3 = sin(z / 2)

        let nx: CGFloat
        let ny: CGFloat
        let nz: CGFloat
        let nw: CGFloat

        switch order {
        case .xyz:
            nx = s1 * c2 * c3 + c1 * s2 * s3
            ny = c1 * s2 * c3 - s1 * c2 * s3
            nz = c1 * c2 * s3 + s1 * s2 * c3
            nw = c1 * c2 * c3 - s1 * s2 * s3
        case .yxz:
            nx = s1 * c2 * c3 + c1 * s2 * s3
            ny = c1 * s2 * c3 - s1 * c2 * s3
            nz = c1 * c2 * s3 - s1 * s2 * c3
            nw = c1 * c2 * c3 + s1 * s2 * s3
        case .zxy:
            nx = s1 * c2 * c3 - c1 * s2 * s3
            ny = c1 * s2 * c3 + s1 * c2 * s3
            nz = c1 * c2 * s3 + s1 * s2 * c3
            nw = c1 * c2 * c3 - s1 * s2 * s3
        case .zyx:
            nx = s1 * c2 * c3 - c1 * s2 * s3
            ny = c1 * s2 * c3 + s1 * c2 * s3
            nz = c1 * c2 * s3 - s1 * s2 * c3
            nw = c1 * c2 * c3 + s1 * s2 * s3
        case .yzx:
            nx = s1 * c2 * c3 + c1 * s2 * s3
            ny = c1 * s2 * c3 + s1 * c2 * s3
            nz = c1 * c2 * s3 - s1 * s2 * c3
            nw = c1 * c2 * c3 - s1 * s2 * s3
        case .xzy:
            nx = s1 * c2 * c3 - c1 * s2 * s3
            ny = c1 * s2 * c3 - s1 * c2 * s3
            nz = c1 * c2 * s3 + s1 * s2 * c3
            nw = c1 * c2 * c3 + s1 * s2 * s3
        }

        storage = simd_quatd(ix: nx, iy: ny, iz: nz, r: nw)
        return self
    }

    @discardableResult
    public mutating func setFromAxisAngle(_ axis: Vector3, _ angle: CGFloat) -> Self {
        let halfAngle = angle / 2
        let s = sin(halfAngle)

        storage = simd_quatd(ix: axis.x * s, iy: axis.y * s, iz: axis.z * s, r: cos(halfAngle))
        return self
    }

    @discardableResult
    public mutating func setFromRotationMatrix(_ m: Matrix4) -> Self {
        let te = m.elements

        let m11 = te[0]
        let m12 = te[4]
        let m13 = te[8]
        let m21 = te[1]
        let m22 = te[5]
        let m23 = te[9]
        let m31 = te[2]
        let m32 = te[6]
        let m33 = te[10]

        let trace = m11 + m22 + m33

        let nx: CGFloat
        let ny: CGFloat
        let nz: CGFloat
        let nw: CGFloat

        if trace > 0 {
            let s = 0.5 / (trace + 1.0).squareRoot()

            nw = 0.25 / s
            nx = (m32 - m23) * s
            ny = (m13 - m31) * s
            nz = (m21 - m12) * s
        } else if m11 > m22 && m11 > m33 {
            let s = 2.0 * (1.0 + m11 - m22 - m33).squareRoot()

            nw = (m32 - m23) / s
            nx = 0.25 * s
            ny = (m12 + m21) / s
            nz = (m13 + m31) / s
        } else if m22 > m33 {
            let s = 2.0 * (1.0 + m22 - m11 - m33).squareRoot()

            nw = (m13 - m31) / s
            nx = (m12 + m21) / s
            ny = 0.25 * s
            nz = (m23 + m32) / s
        } else {
            let s = 2.0 * (1.0 + m33 - m11 - m22).squareRoot()

            nw = (m21 - m12) / s
            nx = (m13 + m31) / s
            ny = (m23 + m32) / s
            nz = 0.25 * s
        }

        storage = simd_quatd(ix: nx, iy: ny, iz: nz, r: nw)
        return self
    }

    @discardableResult
    public mutating func setFromUnitVectors(_ vFrom: Vector3, _ vTo: Vector3) -> Self {
        var r = vFrom.dot(vTo) + 1

        if r < 1e-8 {
            r = 0

            if abs(vFrom.x) > abs(vFrom.z) {
                storage = simd_quatd(ix: -vFrom.y, iy: vFrom.x, iz: 0, r: r)
            } else {
                storage = simd_quatd(ix: 0, iy: -vFrom.z, iz: vFrom.y, r: r)
            }
        } else {
            storage = simd_quatd(
                ix: vFrom.y * vTo.z - vFrom.z * vTo.y,
                iy: vFrom.z * vTo.x - vFrom.x * vTo.z,
                iz: vFrom.x * vTo.y - vFrom.y * vTo.x,
                r: r,
            )
        }

        return normalize()
    }

    public func angleTo(_ q: Quaternion) -> CGFloat {
        2 * acos(abs(MathUtils.clamp(dot(q), -1, 1)))
    }

    @discardableResult
    public mutating func rotateTowards(_ q: Quaternion, _ step: CGFloat) -> Self {
        let angle = angleTo(q)
        if angle == 0 { return self }

        let t = Swift.min(1, step / angle)
        slerp(q, t)
        return self
    }

    @discardableResult
    public mutating func identity() -> Self {
        set(0, 0, 0, 1)
    }

    @discardableResult
    public mutating func invert() -> Self {
        conjugate()
    }

    @discardableResult
    public mutating func conjugate() -> Self {
        storage = simd_quatd(ix: -x, iy: -y, iz: -z, r: w)
        return self
    }

    public func dot(_ v: Quaternion) -> CGFloat {
        x * v.x + y * v.y + z * v.z + w * v.w
    }

    public func lengthSq() -> CGFloat {
        x * x + y * y + z * z + w * w
    }

    public func length() -> CGFloat {
        lengthSq().squareRoot()
    }

    @discardableResult
    public mutating func normalize() -> Self {
        var l = length()

        if l == 0 {
            storage = simd_quatd(ix: 0, iy: 0, iz: 0, r: 1)
        } else {
            l = 1 / l
            storage = simd_quatd(ix: x * l, iy: y * l, iz: z * l, r: w * l)
        }

        return self
    }

    @discardableResult
    public mutating func multiply(_ q: Quaternion) -> Self {
        let a = self
        return multiplyQuaternions(a, q)
    }

    @discardableResult
    public mutating func premultiply(_ q: Quaternion) -> Self {
        let b = self
        return multiplyQuaternions(q, b)
    }

    @discardableResult
    public mutating func multiplyQuaternions(_ a: Quaternion, _ b: Quaternion) -> Self {
        let qax = a.x
        let qay = a.y
        let qaz = a.z
        let qaw = a.w
        let qbx = b.x
        let qby = b.y
        let qbz = b.z
        let qbw = b.w

        storage = simd_quatd(
            ix: qax * qbw + qaw * qbx + qay * qbz - qaz * qby,
            iy: qay * qbw + qaw * qby + qaz * qbx - qax * qbz,
            iz: qaz * qbw + qaw * qbz + qax * qby - qay * qbx,
            r: qaw * qbw - qax * qbx - qay * qby - qaz * qbz,
        )
        return self
    }

    @discardableResult
    public mutating func slerp(_ qb: Quaternion, _ t: CGFloat) -> Self {
        var x = qb.x
        var y = qb.y
        var z = qb.z
        var w = qb.w

        var dot = dot(qb)

        if dot < 0 {
            x = -x
            y = -y
            z = -z
            w = -w
            dot = -dot
        }

        var s = 1 - t
        var tValue = t

        if dot < 0.9995 {
            let theta = acos(dot)
            let sinTheta = sin(theta)

            s = sin(s * theta) / sinTheta
            tValue = sin(tValue * theta) / sinTheta

            storage = simd_quatd(
                ix: self.x * s + x * tValue,
                iy: self.y * s + y * tValue,
                iz: self.z * s + z * tValue,
                r: self.w * s + w * tValue,
            )
        } else {
            storage = simd_quatd(
                ix: self.x * s + x * tValue,
                iy: self.y * s + y * tValue,
                iz: self.z * s + z * tValue,
                r: self.w * s + w * tValue,
            )
            normalize()
        }

        return self
    }

    @discardableResult
    public mutating func slerpQuaternions(_ qa: Quaternion, _ qb: Quaternion, _ t: CGFloat) -> Self {
        copy(qa)
        return slerp(qb, t)
    }

    @discardableResult
    public mutating func random() -> Self {
        let theta1 = 2 * .pi * CGFloat.random(in: 0..<1)
        let theta2 = 2 * .pi * CGFloat.random(in: 0..<1)

        let x0 = CGFloat.random(in: 0..<1)
        let r1 = (1 - x0).squareRoot()
        let r2 = x0.squareRoot()

        return set(
            r1 * sin(theta1),
            r1 * cos(theta1),
            r2 * sin(theta2),
            r2 * cos(theta2),
        )
    }

    public func equals(_ quaternion: Quaternion) -> Bool {
        quaternion.x == x && quaternion.y == y && quaternion.z == z && quaternion.w == w
    }

    @discardableResult
    public mutating func fromArray(_ array: [CGFloat], _ offset: Int = 0) -> Self {
        set(
            array[offset],
            array[offset + 1],
            array[offset + 2],
            array[offset + 3],
        )
    }

    @discardableResult
    public func toArray(_ array: inout [CGFloat], _ offset: Int = 0) -> [CGFloat] {
        array.ensureSize(offset + 4)
        array[offset] = x
        array[offset + 1] = y
        array[offset + 2] = z
        array[offset + 3] = w
        return array
    }

    public func toArray() -> [CGFloat] {
        var array: [CGFloat] = []
        return toArray(&array)
    }

    @discardableResult
    public mutating func fromBufferAttribute(_ attribute: BufferAttributeReadable, _ index: Int) -> Self {
        set(
            attribute.getX(index),
            attribute.getY(index),
            attribute.getZ(index),
            attribute.getW(index),
        )
    }

    public func toJSON() -> [CGFloat] {
        toArray()
    }

    public func makeIterator() -> IndexingIterator<[CGFloat]> {
        [x, y, z, w].makeIterator()
    }

    public static func == (lhs: Quaternion, rhs: Quaternion) -> Bool {
        lhs.x == rhs.x && lhs.y == rhs.y && lhs.z == rhs.z && lhs.w == rhs.w
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(x)
        hasher.combine(y)
        hasher.combine(z)
        hasher.combine(w)
    }
}
