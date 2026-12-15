import CoreGraphics
import Foundation

/// Class representing a 4D vector.
///
/// ```js
/// const a = new THREE.Vector4( 0, 1, 0, 0 );
/// const b = new THREE.Vector4();
/// const d = a.dot( b );
/// ```
///
/// ```swift
/// var a = Vector4(0, 1, 0, 0)
/// let b = Vector4()
/// let d = a.dot(b)
/// ```
public struct Vector4: Sendable, Equatable, Hashable, Sequence {
    private var storage: SIMD4<Double>

    /// The x value of this vector.
    public var x: CGFloat {
        get { storage.x }
        set { storage.x = newValue }
    }

    /// The y value of this vector.
    public var y: CGFloat {
        get { storage.y }
        set { storage.y = newValue }
    }

    /// The z value of this vector.
    public var z: CGFloat {
        get { storage.z }
        set { storage.z = newValue }
    }

    /// The w value of this vector.
    public var w: CGFloat {
        get { storage.w }
        set { storage.w = newValue }
    }

    /// Alias for `z`.
    public var width: CGFloat {
        get { storage.z }
        set { storage.z = newValue }
    }

    /// Alias for `w`.
    public var height: CGFloat {
        get { storage.w }
        set { storage.w = newValue }
    }

    /// The type flag corresponding to Three.js `isVector4`.
    public var isVector4: Bool { true }

    public init(_ x: CGFloat = 0, _ y: CGFloat = 0, _ z: CGFloat = 0, _ w: CGFloat = 1) {
        storage = SIMD4<Double>(x, y, z, w)
    }

    @discardableResult
    public mutating func set(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ w: CGFloat) -> Self {
        storage = SIMD4<Double>(x, y, z, w)
        return self
    }

    @discardableResult
    public mutating func setScalar(_ scalar: CGFloat) -> Self {
        storage = SIMD4<Double>(repeating: scalar)
        return self
    }

    @discardableResult
    public mutating func setX(_ x: CGFloat) -> Self {
        storage.x = x
        return self
    }

    @discardableResult
    public mutating func setY(_ y: CGFloat) -> Self {
        storage.y = y
        return self
    }

    @discardableResult
    public mutating func setZ(_ z: CGFloat) -> Self {
        storage.z = z
        return self
    }

    @discardableResult
    public mutating func setW(_ w: CGFloat) -> Self {
        storage.w = w
        return self
    }

    @discardableResult
    public mutating func setComponent(_ index: Int, _ value: CGFloat) throws -> Self {
        switch index {
        case 0: storage.x = value
        case 1: storage.y = value
        case 2: storage.z = value
        case 3: storage.w = value
        default: throw ComponentIndexError(typeName: "Vector4", index: index)
        }
        return self
    }

    public func getComponent(_ index: Int) throws -> CGFloat {
        switch index {
        case 0: return storage.x
        case 1: return storage.y
        case 2: return storage.z
        case 3: return storage.w
        default: throw ComponentIndexError(typeName: "Vector4", index: index)
        }
    }

    public func clone() -> Vector4 {
        Vector4(storage.x, storage.y, storage.z, storage.w)
    }

    @discardableResult
    public mutating func copy(_ v: Vector4) -> Self {
        storage = v.storage
        return self
    }

    @discardableResult
    public mutating func copy(_ v: Vector3) -> Self {
        storage = SIMD4<Double>(v.x, v.y, v.z, 1)
        return self
    }

    @discardableResult
    public mutating func add(_ v: Vector4) -> Self {
        storage += v.storage
        return self
    }

    @discardableResult
    public mutating func addScalar(_ s: CGFloat) -> Self {
        storage += SIMD4<Double>(repeating: s)
        return self
    }

    @discardableResult
    public mutating func addVectors(_ a: Vector4, _ b: Vector4) -> Self {
        storage = a.storage + b.storage
        return self
    }

    @discardableResult
    public mutating func addScaledVector(_ v: Vector4, _ s: CGFloat) -> Self {
        storage += v.storage * s
        return self
    }

    @discardableResult
    public mutating func addScaledVector(_ v: Vector3, _ s: CGFloat) -> Self {
        storage.x += v.x * s
        storage.y += v.y * s
        storage.z += v.z * s
        return self
    }

    @discardableResult
    public mutating func sub(_ v: Vector4) -> Self {
        storage -= v.storage
        return self
    }

    @discardableResult
    public mutating func subScalar(_ s: CGFloat) -> Self {
        storage -= SIMD4<Double>(repeating: s)
        return self
    }

    @discardableResult
    public mutating func subVectors(_ a: Vector4, _ b: Vector4) -> Self {
        storage = a.storage - b.storage
        return self
    }

    @discardableResult
    public mutating func multiply(_ v: Vector4) -> Self {
        storage *= v.storage
        return self
    }

    @discardableResult
    public mutating func multiplyScalar(_ scalar: CGFloat) -> Self {
        storage *= scalar
        return self
    }

    @discardableResult
    public mutating func applyMatrix4(_ m: Matrix4) -> Self {
        let x = storage.x
        let y = storage.y
        let z = storage.z
        let w = storage.w
        let e = m.elements

        storage.x = e[0] * x + e[4] * y + e[8] * z + e[12] * w
        storage.y = e[1] * x + e[5] * y + e[9] * z + e[13] * w
        storage.z = e[2] * x + e[6] * y + e[10] * z + e[14] * w
        storage.w = e[3] * x + e[7] * y + e[11] * z + e[15] * w
        return self
    }

    @discardableResult
    public mutating func divide(_ v: Vector4) -> Self {
        storage /= v.storage
        return self
    }

    @discardableResult
    public mutating func divideScalar(_ scalar: CGFloat) -> Self {
        multiplyScalar(1 / scalar)
    }

    @discardableResult
    public mutating func setAxisAngleFromQuaternion(_ q: Quaternion) -> Self {
        storage.w = 2 * acos(q.w)

        let s = (1 - q.w * q.w).squareRoot()

        if s < 0.0001 {
            storage.x = 1
            storage.y = 0
            storage.z = 0
        } else {
            storage.x = q.x / s
            storage.y = q.y / s
            storage.z = q.z / s
        }
        return self
    }

    @discardableResult
    public mutating func setAxisAngleFromRotationMatrix(_ m: Matrix4) -> Self {
        let epsilon: CGFloat = 0.01
        let epsilon2: CGFloat = 0.1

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

        var angle: CGFloat
        var x: CGFloat
        var y: CGFloat
        var z: CGFloat

        if abs(m12 - m21) < epsilon
            && abs(m13 - m31) < epsilon
            && abs(m23 - m32) < epsilon
        {
            if abs(m12 + m21) < epsilon2
                && abs(m13 + m31) < epsilon2
                && abs(m23 + m32) < epsilon2
                && abs(m11 + m22 + m33 - 3) < epsilon2
            {
                set(1, 0, 0, 0)
                return self
            }

            angle = .pi

            let xx = (m11 + 1) / 2
            let yy = (m22 + 1) / 2
            let zz = (m33 + 1) / 2
            let xy = (m12 + m21) / 4
            let xz = (m13 + m31) / 4
            let yz = (m23 + m32) / 4

            if xx > yy && xx > zz {
                if xx < epsilon {
                    x = 0
                    y = 0.707106781
                    z = 0.707106781
                } else {
                    x = xx.squareRoot()
                    y = xy / x
                    z = xz / x
                }
            } else if yy > zz {
                if yy < epsilon {
                    x = 0.707106781
                    y = 0
                    z = 0.707106781
                } else {
                    y = yy.squareRoot()
                    x = xy / y
                    z = yz / y
                }
            } else {
                if zz < epsilon {
                    x = 0.707106781
                    y = 0.707106781
                    z = 0
                } else {
                    z = zz.squareRoot()
                    x = xz / z
                    y = yz / z
                }
            }

            set(x, y, z, angle)
            return self
        }

        var s =
            ((m32 - m23) * (m32 - m23)
            + (m13 - m31) * (m13 - m31)
            + (m21 - m12) * (m21 - m12)).squareRoot()

        if abs(s) < 0.001 { s = 1 }

        storage.x = (m32 - m23) / s
        storage.y = (m13 - m31) / s
        storage.z = (m21 - m12) / s
        storage.w = acos((m11 + m22 + m33 - 1) / 2)
        return self
    }

    @discardableResult
    public mutating func setFromMatrixPosition(_ m: Matrix4) -> Self {
        let e = m.elements
        storage.x = e[12]
        storage.y = e[13]
        storage.z = e[14]
        storage.w = e[15]
        return self
    }

    @discardableResult
    public mutating func min(_ v: Vector4) -> Self {
        storage = SIMD4<Double>(
            Swift.min(storage.x, v.x),
            Swift.min(storage.y, v.y),
            Swift.min(storage.z, v.z),
            Swift.min(storage.w, v.w),
        )
        return self
    }

    @discardableResult
    public mutating func max(_ v: Vector4) -> Self {
        storage = SIMD4<Double>(
            Swift.max(storage.x, v.x),
            Swift.max(storage.y, v.y),
            Swift.max(storage.z, v.z),
            Swift.max(storage.w, v.w),
        )
        return self
    }

    @discardableResult
    public mutating func clamp(_ min: Vector4, _ max: Vector4) -> Self {
        storage.x = MathUtils.clamp(storage.x, min.x, max.x)
        storage.y = MathUtils.clamp(storage.y, min.y, max.y)
        storage.z = MathUtils.clamp(storage.z, min.z, max.z)
        storage.w = MathUtils.clamp(storage.w, min.w, max.w)
        return self
    }

    @discardableResult
    public mutating func clampScalar(_ minVal: CGFloat, _ maxVal: CGFloat) -> Self {
        storage.x = MathUtils.clamp(storage.x, minVal, maxVal)
        storage.y = MathUtils.clamp(storage.y, minVal, maxVal)
        storage.z = MathUtils.clamp(storage.z, minVal, maxVal)
        storage.w = MathUtils.clamp(storage.w, minVal, maxVal)
        return self
    }

    @discardableResult
    public mutating func clampLength(_ min: CGFloat, _ max: CGFloat) -> Self {
        let length = self.length()
        let divisor = (length == 0 || length.isNaN) ? 1 : length
        divideScalar(divisor)
        return multiplyScalar(MathUtils.clamp(length, min, max))
    }

    @discardableResult
    public mutating func floor() -> Self {
        storage = SIMD4<Double>(
            storage.x.rounded(.down),
            storage.y.rounded(.down),
            storage.z.rounded(.down),
            storage.w.rounded(.down),
        )
        return self
    }

    @discardableResult
    public mutating func ceil() -> Self {
        storage = SIMD4<Double>(
            storage.x.rounded(.up),
            storage.y.rounded(.up),
            storage.z.rounded(.up),
            storage.w.rounded(.up),
        )
        return self
    }

    @discardableResult
    public mutating func round() -> Self {
        storage = SIMD4<Double>(jsRound(storage.x), jsRound(storage.y), jsRound(storage.z), jsRound(storage.w))
        return self
    }

    @discardableResult
    public mutating func roundToZero() -> Self {
        storage = SIMD4<Double>(
            storage.x.rounded(.towardZero),
            storage.y.rounded(.towardZero),
            storage.z.rounded(.towardZero),
            storage.w.rounded(.towardZero),
        )
        return self
    }

    @discardableResult
    public mutating func negate() -> Self {
        storage = -storage
        return self
    }

    public func dot(_ v: Vector4) -> CGFloat {
        storage.x * v.x + storage.y * v.y + storage.z * v.z + storage.w * v.w
    }

    public func lengthSq() -> CGFloat {
        storage.x * storage.x + storage.y * storage.y + storage.z * storage.z + storage.w * storage.w
    }

    public func length() -> CGFloat {
        lengthSq().squareRoot()
    }

    public func manhattanLength() -> CGFloat {
        abs(storage.x) + abs(storage.y) + abs(storage.z) + abs(storage.w)
    }

    @discardableResult
    public mutating func normalize() -> Self {
        let length = self.length()
        return divideScalar((length == 0 || length.isNaN) ? 1 : length)
    }

    @discardableResult
    public mutating func setLength(_ length: CGFloat = .nan) -> Self {
        normalize()
        return multiplyScalar(length)
    }

    @discardableResult
    public mutating func lerp(_ v: Vector4, _ alpha: CGFloat) -> Self {
        storage.x += (v.x - storage.x) * alpha
        storage.y += (v.y - storage.y) * alpha
        storage.z += (v.z - storage.z) * alpha
        storage.w += (v.w - storage.w) * alpha
        return self
    }

    @discardableResult
    public mutating func lerpVectors(_ v1: Vector4, _ v2: Vector4, _ alpha: CGFloat) -> Self {
        storage.x = v1.x + (v2.x - v1.x) * alpha
        storage.y = v1.y + (v2.y - v1.y) * alpha
        storage.z = v1.z + (v2.z - v1.z) * alpha
        storage.w = v1.w + (v2.w - v1.w) * alpha
        return self
    }

    public func equals(_ v: Vector4) -> Bool {
        v.x == x && v.y == y && v.z == z && v.w == w
    }

    @discardableResult
    public mutating func fromArray(_ array: [CGFloat], _ offset: Int = 0) -> Self {
        storage.x = array[offset]
        storage.y = array[offset + 1]
        storage.z = array[offset + 2]
        storage.w = array[offset + 3]
        return self
    }

    @discardableResult
    public func toArray(_ array: inout [CGFloat], _ offset: Int = 0) -> [CGFloat] {
        array.ensureSize(offset + 4)
        array[offset] = storage.x
        array[offset + 1] = storage.y
        array[offset + 2] = storage.z
        array[offset + 3] = storage.w
        return array
    }

    public func toArray() -> [CGFloat] {
        var array: [CGFloat] = []
        return toArray(&array)
    }

    @discardableResult
    public mutating func fromBufferAttribute(_ attribute: BufferAttributeReadable, _ index: Int) -> Self {
        storage.x = attribute.getX(index)
        storage.y = attribute.getY(index)
        storage.z = attribute.getZ(index)
        storage.w = attribute.getW(index)
        return self
    }

    @discardableResult
    public mutating func random() -> Self {
        storage = SIMD4<Double>(
            CGFloat.random(in: 0..<1),
            CGFloat.random(in: 0..<1),
            CGFloat.random(in: 0..<1),
            CGFloat.random(in: 0..<1),
        )
        return self
    }

    public func makeIterator() -> IndexingIterator<[CGFloat]> {
        [storage.x, storage.y, storage.z, storage.w].makeIterator()
    }
}
