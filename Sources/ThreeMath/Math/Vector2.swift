import CoreGraphics
import Foundation

/// Class representing a 2D vector.
///
/// ```js
/// const a = new THREE.Vector2( 0, 1 );
/// const b = new THREE.Vector2();
/// const d = a.distanceTo( b );
/// ```
///
/// ```swift
/// var a = Vector2(0, 1)
/// let b = Vector2()
/// let d = a.distanceTo(b)
/// ```
public struct Vector2: Sendable, Equatable, Hashable, Sequence {
    private var storage: SIMD2<Double>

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

    /// Alias for `x`.
    public var width: CGFloat {
        get { storage.x }
        set { storage.x = newValue }
    }

    /// Alias for `y`.
    public var height: CGFloat {
        get { storage.y }
        set { storage.y = newValue }
    }

    /// The type flag corresponding to Three.js `isVector2`.
    public var isVector2: Bool { true }

    public init(_ x: CGFloat = 0, _ y: CGFloat = 0) {
        storage = SIMD2<Double>(x, y)
    }

    @discardableResult
    public mutating func set(_ x: CGFloat, _ y: CGFloat) -> Self {
        storage = SIMD2<Double>(x, y)
        return self
    }

    @discardableResult
    public mutating func setScalar(_ scalar: CGFloat) -> Self {
        storage = SIMD2<Double>(repeating: scalar)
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
    public mutating func setComponent(_ index: Int, _ value: CGFloat) throws -> Self {
        switch index {
        case 0: storage.x = value
        case 1: storage.y = value
        default: throw ComponentIndexError(typeName: "Vector2", index: index)
        }
        return self
    }

    public func getComponent(_ index: Int) throws -> CGFloat {
        switch index {
        case 0: return storage.x
        case 1: return storage.y
        default: throw ComponentIndexError(typeName: "Vector2", index: index)
        }
    }

    public func clone() -> Vector2 {
        Vector2(storage.x, storage.y)
    }

    @discardableResult
    public mutating func copy(_ v: Vector2) -> Self {
        storage = v.storage
        return self
    }

    @discardableResult
    public mutating func add(_ v: Vector2) -> Self {
        storage += v.storage
        return self
    }

    @discardableResult
    public mutating func addScalar(_ s: CGFloat) -> Self {
        storage += SIMD2<Double>(repeating: s)
        return self
    }

    @discardableResult
    public mutating func addVectors(_ a: Vector2, _ b: Vector2) -> Self {
        storage = a.storage + b.storage
        return self
    }

    @discardableResult
    public mutating func addScaledVector(_ v: Vector2, _ s: CGFloat) -> Self {
        storage += v.storage * s
        return self
    }

    @discardableResult
    public mutating func sub(_ v: Vector2) -> Self {
        storage -= v.storage
        return self
    }

    @discardableResult
    public mutating func subScalar(_ s: CGFloat) -> Self {
        storage -= SIMD2<Double>(repeating: s)
        return self
    }

    @discardableResult
    public mutating func subVectors(_ a: Vector2, _ b: Vector2) -> Self {
        storage = a.storage - b.storage
        return self
    }

    @discardableResult
    public mutating func multiply(_ v: Vector2) -> Self {
        storage *= v.storage
        return self
    }

    @discardableResult
    public mutating func multiplyScalar(_ scalar: CGFloat) -> Self {
        storage *= scalar
        return self
    }

    @discardableResult
    public mutating func divide(_ v: Vector2) -> Self {
        storage /= v.storage
        return self
    }

    @discardableResult
    public mutating func divideScalar(_ scalar: CGFloat) -> Self {
        multiplyScalar(1 / scalar)
    }

    @discardableResult
    public mutating func applyMatrix3(_ m: Matrix3) -> Self {
        let x = storage.x
        let y = storage.y
        let e = m.elements

        storage.x = e[0] * x + e[3] * y + e[6]
        storage.y = e[1] * x + e[4] * y + e[7]

        return self
    }

    @discardableResult
    public mutating func min(_ v: Vector2) -> Self {
        storage = SIMD2<Double>(Swift.min(storage.x, v.x), Swift.min(storage.y, v.y))
        return self
    }

    @discardableResult
    public mutating func max(_ v: Vector2) -> Self {
        storage = SIMD2<Double>(Swift.max(storage.x, v.x), Swift.max(storage.y, v.y))
        return self
    }

    @discardableResult
    public mutating func clamp(_ min: Vector2, _ max: Vector2) -> Self {
        storage.x = MathUtils.clamp(storage.x, min.x, max.x)
        storage.y = MathUtils.clamp(storage.y, min.y, max.y)
        return self
    }

    @discardableResult
    public mutating func clampScalar(_ minVal: CGFloat, _ maxVal: CGFloat) -> Self {
        storage.x = MathUtils.clamp(storage.x, minVal, maxVal)
        storage.y = MathUtils.clamp(storage.y, minVal, maxVal)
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
        storage = SIMD2<Double>(storage.x.rounded(.down), storage.y.rounded(.down))
        return self
    }

    @discardableResult
    public mutating func ceil() -> Self {
        storage = SIMD2<Double>(storage.x.rounded(.up), storage.y.rounded(.up))
        return self
    }

    @discardableResult
    public mutating func round() -> Self {
        storage = SIMD2<Double>(jsRound(storage.x), jsRound(storage.y))
        return self
    }

    @discardableResult
    public mutating func roundToZero() -> Self {
        storage = SIMD2<Double>(storage.x.rounded(.towardZero), storage.y.rounded(.towardZero))
        return self
    }

    @discardableResult
    public mutating func negate() -> Self {
        storage = -storage
        return self
    }

    public func dot(_ v: Vector2) -> CGFloat {
        storage.x * v.x + storage.y * v.y
    }

    public func cross(_ v: Vector2) -> CGFloat {
        storage.x * v.y - storage.y * v.x
    }

    public func lengthSq() -> CGFloat {
        storage.x * storage.x + storage.y * storage.y
    }

    public func length() -> CGFloat {
        lengthSq().squareRoot()
    }

    public func manhattanLength() -> CGFloat {
        abs(storage.x) + abs(storage.y)
    }

    @discardableResult
    public mutating func normalize() -> Self {
        let length = self.length()
        return divideScalar((length == 0 || length.isNaN) ? 1 : length)
    }

    public func angle() -> CGFloat {
        atan2(-storage.y, -storage.x) + .pi
    }

    public func angleTo(_ v: Vector2) -> CGFloat {
        let denominator = (lengthSq() * v.lengthSq()).squareRoot()
        if denominator == 0 { return .pi / 2 }
        let theta = dot(v) / denominator
        return acos(MathUtils.clamp(theta, -1, 1))
    }

    public func distanceTo(_ v: Vector2) -> CGFloat {
        distanceToSquared(v).squareRoot()
    }

    public func distanceToSquared(_ v: Vector2) -> CGFloat {
        let dx = storage.x - v.x
        let dy = storage.y - v.y
        return dx * dx + dy * dy
    }

    public func manhattanDistanceTo(_ v: Vector2) -> CGFloat {
        abs(storage.x - v.x) + abs(storage.y - v.y)
    }

    @discardableResult
    public mutating func setLength(_ length: CGFloat = .nan) -> Self {
        normalize()
        return multiplyScalar(length)
    }

    @discardableResult
    public mutating func lerp(_ v: Vector2, _ alpha: CGFloat) -> Self {
        storage.x += (v.x - storage.x) * alpha
        storage.y += (v.y - storage.y) * alpha
        return self
    }

    @discardableResult
    public mutating func lerpVectors(_ v1: Vector2, _ v2: Vector2, _ alpha: CGFloat) -> Self {
        storage.x = v1.x + (v2.x - v1.x) * alpha
        storage.y = v1.y + (v2.y - v1.y) * alpha
        return self
    }

    public func equals(_ v: Vector2) -> Bool {
        v.x == x && v.y == y
    }

    @discardableResult
    public mutating func fromArray(_ array: [CGFloat], _ offset: Int = 0) -> Self {
        storage.x = array[offset]
        storage.y = array[offset + 1]
        return self
    }

    @discardableResult
    public func toArray(_ array: inout [CGFloat], _ offset: Int = 0) -> [CGFloat] {
        array.ensureSize(offset + 2)
        array[offset] = storage.x
        array[offset + 1] = storage.y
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
        return self
    }

    @discardableResult
    public mutating func rotateAround(_ center: Vector2, _ angle: CGFloat) -> Self {
        let c = cos(angle)
        let s = sin(angle)
        let x = storage.x - center.x
        let y = storage.y - center.y
        storage.x = x * c - y * s + center.x
        storage.y = x * s + y * c + center.y
        return self
    }

    @discardableResult
    public mutating func random() -> Self {
        storage = SIMD2<Double>(CGFloat.random(in: 0..<1), CGFloat.random(in: 0..<1))
        return self
    }

    public func makeIterator() -> IndexingIterator<[CGFloat]> {
        [storage.x, storage.y].makeIterator()
    }
}
