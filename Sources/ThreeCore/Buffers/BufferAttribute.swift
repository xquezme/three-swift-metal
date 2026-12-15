import CoreGraphics
import Foundation
import ThreeMacros
import ThreeMath

/// A range of components to update on the GPU.
///
/// ```js
/// attribute.addUpdateRange( 0, 12 );
/// ```
///
/// ```swift
/// attribute.addUpdateRange(0, 12)
/// ```
@ThreeMemberwiseInit
public struct UpdateRange: Sendable, Equatable {
    public var start: Int
    public var count: Int
}

/// Stores typed array data for a geometry attribute, such as vertex positions,
/// indices, normals, colors, UVs, or custom attributes.
///
/// ```js
/// const attribute = new THREE.BufferAttribute( new Float32Array( [ 0, 0, 0, 1, 0, 0 ] ), 3 );
/// const x = attribute.getX( 0 );
/// ```
///
/// ```swift
/// let attribute = BufferAttribute(TypedArray([0, 0, 0, 1, 0, 0], kind: .float32), 3)
/// let x = attribute.getX(0)
/// ```
@MainActor
@ThreeFlag("isBufferAttribute")
open class BufferAttribute: EventDispatcher {
    /// The ID of the buffer attribute.
    public let id: Int

    /// The name of the buffer attribute.
    public var name: String = ""

    /// The typed array holding the attribute data.
    public var array: TypedArray

    /// The number of values associated with each vertex.
    public var itemSize: Int

    /// The number of items this buffer attribute stores.
    public private(set) var count: Int

    /// Whether integer data is normalized into the `[0, 1]` or `[-1, 1]` range.
    public var normalized: Bool

    /// Whether the attribute data uses a packed encoding.
    public var isPacked: Bool = false

    /// The name of the packing method used for the attribute data.
    public var packingMethod: String?

    /// The byte size of the packed attribute data.
    public var bytes: Int?

    /// The intended usage pattern of the data store.
    public var usage: Usage = StaticDrawUsage

    /// Ranges of data marked for partial GPU upload.
    public var updateRanges: [UpdateRange] = []

    /// The bound GPU type for shader integer attributes.
    public var gpuType: TextureDataType = FloatType

    /// Incremented whenever `needsUpdate` is set to `true`.
    public var version: Int = 0

    /// A callback executed after the renderer transfers data to the GPU.
    public var onUploadCallback: (() -> Void)?

    public init(_ array: TypedArray = TypedArray(), _ itemSize: Int = 1, _ normalized: Bool = false) {
        id = IDCounters.bufferAttribute.next()
        self.array = array
        self.itemSize = itemSize
        count = itemSize > 0 ? array.length / itemSize : 0
        self.normalized = normalized
        super.init()
    }

    /// Indicates the attribute data needs to be uploaded to the GPU.
    public var needsUpdate: Bool {
        get { false }
        set {
            if newValue { version += 1 }
        }
    }

    /// Sets the usage of this buffer attribute.
    @discardableResult
    public func setUsage(_ value: Usage) -> Self {
        usage = value
        return self
    }

    /// Adds a range of components to be updated on the GPU.
    public func addUpdateRange(_ start: Int, _ count: Int) {
        updateRanges.append(UpdateRange(start: start, count: count))
    }

    /// Clears all update ranges.
    public func clearUpdateRanges() {
        updateRanges.removeAll()
    }

    /// Copies the values of the given buffer attribute to this instance.
    @discardableResult
    open func copy(_ source: BufferAttribute) -> Self {
        name = source.name
        array = source.array.copy()
        itemSize = source.itemSize
        count = source.count
        normalized = source.normalized
        isPacked = source.isPacked
        packingMethod = source.packingMethod
        bytes = source.bytes
        usage = source.usage
        gpuType = source.gpuType
        return self
    }

    /// Copies one vector from the given attribute into this attribute.
    @discardableResult
    public func copyAt(_ index1: Int, _ attribute: BufferAttribute, _ index2: Int) -> Self {
        let destination = index1 * itemSize
        let source = index2 * attribute.itemSize
        for index in 0..<itemSize {
            array[destination + index] = attribute.array[source + index]
        }
        return self
    }

    /// Copies the given typed array data into this buffer attribute.
    @discardableResult
    public func copyArray(_ array: TypedArray) -> Self {
        self.array.set(array)
        return self
    }

    /// Copies the given array data into this buffer attribute.
    @discardableResult
    public func copyArray(_ values: [CGFloat]) -> Self {
        array.set(values)
        return self
    }

    /// Applies the given 3x3 matrix to the attribute (item sizes 2 and 3).
    @discardableResult
    public func applyMatrix3(_ m: Matrix3) -> Self {
        if itemSize == 2 {
            for index in 0..<count {
                var vector = Vector2()
                vector.fromBufferAttribute(self, index)
                vector.applyMatrix3(m)
                setXY(index, vector.x, vector.y)
            }
        } else if itemSize == 3 {
            for index in 0..<count {
                var vector = Vector3()
                vector.fromBufferAttribute(self, index)
                vector.applyMatrix3(m)
                setXYZ(index, vector.x, vector.y, vector.z)
            }
        }
        return self
    }

    /// Applies the given 4x4 matrix to the attribute (item size 3).
    @discardableResult
    public func applyMatrix4(_ m: Matrix4) -> Self {
        for index in 0..<count {
            var vector = Vector3()
            vector.fromBufferAttribute(self, index)
            vector.applyMatrix4(m)
            setXYZ(index, vector.x, vector.y, vector.z)
        }
        return self
    }

    /// Applies the given 3x3 normal matrix to the attribute (item size 3).
    @discardableResult
    public func applyNormalMatrix(_ m: Matrix3) -> Self {
        for index in 0..<count {
            var vector = Vector3()
            vector.fromBufferAttribute(self, index)
            vector.applyNormalMatrix(m)
            setXYZ(index, vector.x, vector.y, vector.z)
        }
        return self
    }

    /// Applies the given 4x4 matrix as a direction transform (item size 3).
    @discardableResult
    public func transformDirection(_ m: Matrix4) -> Self {
        for index in 0..<count {
            var vector = Vector3()
            vector.fromBufferAttribute(self, index)
            vector.transformDirection(m)
            setXYZ(index, vector.x, vector.y, vector.z)
        }
        return self
    }

    /// Sets array data in this buffer attribute without normalization.
    @discardableResult
    public func set(_ value: TypedArray, offset: Int = 0) -> Self {
        array.set(value, offset: offset)
        return self
    }

    /// Sets array data in this buffer attribute without normalization.
    @discardableResult
    public func set(_ value: [CGFloat], offset: Int = 0) -> Self {
        array.set(value, offset: offset)
        return self
    }

    /// Copies array data into this attribute from a typed array.
    @discardableResult
    public func fromArray(_ value: TypedArray, _ offset: Int = 0) -> Self {
        set(value, offset: offset)
    }

    /// Copies array data into this attribute from an array of floats.
    @discardableResult
    public func fromArray(_ value: [CGFloat], _ offset: Int = 0) -> Self {
        set(value, offset: offset)
    }

    /// Returns the attribute data as an array of floats.
    public func toArray() -> [CGFloat] {
        array.toArray()
    }

    /// Returns the attribute data as an array of floats, writing into the target.
    public func toArray(_ target: inout [CGFloat], _ offset: Int = 0) -> [CGFloat] {
        if target.count < offset + array.length {
            target.append(contentsOf: [CGFloat](repeating: 0, count: offset + array.length - target.count))
        }
        for index in 0..<array.length {
            target[offset + index] = array[index]
        }
        return target
    }

    /// Returns `true` if the given attribute has the same layout and values.
    public func equals(_ attribute: BufferAttribute) -> Bool {
        itemSize == attribute.itemSize
            && normalized == attribute.normalized
            && array == attribute.array
    }

    /// Returns the component at the given index and component offset.
    public func getComponent(_ index: Int, _ component: Int) -> CGFloat {
        var value = array[index * itemSize + component]
        if normalized { value = denormalizeValue(value) }
        return value
    }

    /// Sets the component at the given index and component offset.
    @discardableResult
    public func setComponent(_ index: Int, _ component: Int, _ value: CGFloat) -> Self {
        var value = value
        if normalized { value = normalizeValue(value) }
        array.setElement(at: index * itemSize + component, value)
        return self
    }

    /// Returns the x component of the vector at the given index.
    public func getX(_ index: Int) -> CGFloat {
        var value = array[index * itemSize]
        if normalized { value = denormalizeValue(value) }
        return value
    }

    /// Sets the x component of the vector at the given index.
    @discardableResult
    public func setX(_ index: Int, _ x: CGFloat) -> Self {
        var value = x
        if normalized { value = normalizeValue(value) }
        array.setElement(at: index * itemSize, value)
        return self
    }

    /// Returns the y component of the vector at the given index.
    public func getY(_ index: Int) -> CGFloat {
        var value = array[index * itemSize + 1]
        if normalized { value = denormalizeValue(value) }
        return value
    }

    /// Sets the y component of the vector at the given index.
    @discardableResult
    public func setY(_ index: Int, _ y: CGFloat) -> Self {
        var value = y
        if normalized { value = normalizeValue(value) }
        array.setElement(at: index * itemSize + 1, value)
        return self
    }

    /// Returns the z component of the vector at the given index.
    public func getZ(_ index: Int) -> CGFloat {
        var value = array[index * itemSize + 2]
        if normalized { value = denormalizeValue(value) }
        return value
    }

    /// Sets the z component of the vector at the given index.
    @discardableResult
    public func setZ(_ index: Int, _ z: CGFloat) -> Self {
        var value = z
        if normalized { value = normalizeValue(value) }
        array.setElement(at: index * itemSize + 2, value)
        return self
    }

    /// Returns the w component of the vector at the given index.
    public func getW(_ index: Int) -> CGFloat {
        var value = array[index * itemSize + 3]
        if normalized { value = denormalizeValue(value) }
        return value
    }

    /// Sets the w component of the vector at the given index.
    @discardableResult
    public func setW(_ index: Int, _ w: CGFloat) -> Self {
        var value = w
        if normalized { value = normalizeValue(value) }
        array.setElement(at: index * itemSize + 3, value)
        return self
    }

    /// Sets the x and y components of the vector at the given index.
    @discardableResult
    public func setXY(_ index: Int, _ x: CGFloat, _ y: CGFloat) -> Self {
        let offset = index * itemSize
        var x = x
        var y = y
        if normalized {
            x = normalizeValue(x)
            y = normalizeValue(y)
        }
        array.setElement(at: offset, x)
        array.setElement(at: offset + 1, y)
        return self
    }

    /// Sets the x, y, and z components of the vector at the given index.
    @discardableResult
    public func setXYZ(_ index: Int, _ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> Self {
        let offset = index * itemSize
        var x = x
        var y = y
        var z = z
        if normalized {
            x = normalizeValue(x)
            y = normalizeValue(y)
            z = normalizeValue(z)
        }
        array.setElement(at: offset, x)
        array.setElement(at: offset + 1, y)
        array.setElement(at: offset + 2, z)
        return self
    }

    /// Sets the x, y, z, and w components of the vector at the given index.
    @discardableResult
    public func setXYZW(_ index: Int, _ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ w: CGFloat) -> Self {
        let offset = index * itemSize
        var x = x
        var y = y
        var z = z
        var w = w
        if normalized {
            x = normalizeValue(x)
            y = normalizeValue(y)
            z = normalizeValue(z)
            w = normalizeValue(w)
        }
        array.setElement(at: offset, x)
        array.setElement(at: offset + 1, y)
        array.setElement(at: offset + 2, z)
        array.setElement(at: offset + 3, w)
        return self
    }

    /// Sets the callback executed after GPU upload.
    @discardableResult
    public func onUpload(_ callback: @escaping () -> Void) -> Self {
        onUploadCallback = callback
        return self
    }

    /// Returns a new buffer attribute with copied values from this instance.
    open func clone() -> BufferAttribute {
        let copied = BufferAttribute(array, itemSize, normalized)
        return copied.copy(self)
    }

    /// Serializes the buffer attribute into a JSON-compatible dictionary.
    public func toJSON() -> [String: Any] {
        [
            "itemSize": itemSize,
            "type": array.kind.constructorName,
            "array": array.elements,
            "normalized": normalized,
            "name": name,
            "usage": usage.rawValue,
            "gpuType": gpuType.rawValue,
        ]
    }

    /// Dispatches a `dispose` event for GPU resources associated with this attribute.
    public func dispose() {
        dispatchEvent("dispose")
    }

    func denormalizeValue(_ value: CGFloat) -> CGFloat {
        guard let scale = MathUtils.getNormalizationScale(array.kind) else { return value }
        return max(value / scale, -1.0)
    }

    func normalizeValue(_ value: CGFloat) -> CGFloat {
        guard let scale = MathUtils.getNormalizationScale(array.kind) else { return value }
        return (value * scale + 0.5).rounded(.down)
    }
}

extension BufferAttribute: @MainActor BufferAttributeReadable {}

/// Convenience attribute backed by 8-bit signed integer storage.
///
/// ```js
/// const attribute = new THREE.Int8BufferAttribute( [ 1, 2, 3, 4 ], 2 );
/// ```
///
/// ```swift
/// let attribute = Int8BufferAttribute([1, 2, 3, 4], itemSize: 2)
/// ```
@MainActor
public final class Int8BufferAttribute: BufferAttribute {
    public init(_ values: [Int8] = [], _ itemSize: Int = 1, _ normalized: Bool = false) {
        super.init(TypedArray.int8(values), itemSize, normalized)
    }

    public override func clone() -> Int8BufferAttribute {
        let copied = Int8BufferAttribute([], itemSize, normalized)
        return copied.copy(self)
    }
}

/// Convenience attribute backed by 8-bit unsigned integer storage.
///
/// ```js
/// const attribute = new THREE.Uint8BufferAttribute( [ 1, 2, 3, 4 ], 2 );
/// ```
///
/// ```swift
/// let attribute = Uint8BufferAttribute([1, 2, 3, 4], itemSize: 2)
/// ```
@MainActor
public final class Uint8BufferAttribute: BufferAttribute {
    public init(_ values: [UInt8] = [], _ itemSize: Int = 1, _ normalized: Bool = false) {
        super.init(TypedArray.uint8(values), itemSize, normalized)
    }

    public override func clone() -> Uint8BufferAttribute {
        let copied = Uint8BufferAttribute([], itemSize, normalized)
        return copied.copy(self)
    }
}

/// Convenience attribute backed by 8-bit clamped unsigned integer storage.
///
/// ```js
/// const attribute = new THREE.Uint8ClampedBufferAttribute( [ 1, 2, 3, 4 ], 2 );
/// ```
///
/// ```swift
/// let attribute = Uint8ClampedBufferAttribute([1, 2, 3, 4], itemSize: 2)
/// ```
@MainActor
public final class Uint8ClampedBufferAttribute: BufferAttribute {
    public init(_ values: [CGFloat] = [], _ itemSize: Int = 1, _ normalized: Bool = false) {
        super.init(TypedArray(values, kind: .uint8Clamped), itemSize, normalized)
    }

    public override func clone() -> Uint8ClampedBufferAttribute {
        let copied = Uint8ClampedBufferAttribute([], itemSize, normalized)
        return copied.copy(self)
    }
}

/// Convenience attribute backed by 16-bit signed integer storage.
///
/// ```js
/// const attribute = new THREE.Int16BufferAttribute( [ 1, 2, 3, 4 ], 2 );
/// ```
///
/// ```swift
/// let attribute = Int16BufferAttribute([1, 2, 3, 4], itemSize: 2)
/// ```
@MainActor
public final class Int16BufferAttribute: BufferAttribute {
    public init(_ values: [Int16] = [], _ itemSize: Int = 1, _ normalized: Bool = false) {
        super.init(TypedArray.int16(values), itemSize, normalized)
    }

    public override func clone() -> Int16BufferAttribute {
        let copied = Int16BufferAttribute([], itemSize, normalized)
        return copied.copy(self)
    }
}

/// Convenience attribute backed by 16-bit unsigned integer storage.
///
/// ```js
/// const attribute = new THREE.Uint16BufferAttribute( [ 1, 2, 3, 4 ], 2 );
/// ```
///
/// ```swift
/// let attribute = Uint16BufferAttribute([1, 2, 3, 4], itemSize: 2)
/// ```
@MainActor
public final class Uint16BufferAttribute: BufferAttribute {
    public init(_ values: [UInt16] = [], _ itemSize: Int = 1, _ normalized: Bool = false) {
        super.init(TypedArray.uint16(values), itemSize, normalized)
    }

    public override func clone() -> Uint16BufferAttribute {
        let copied = Uint16BufferAttribute([], itemSize, normalized)
        return copied.copy(self)
    }
}

/// Convenience attribute backed by 32-bit signed integer storage.
///
/// ```js
/// const attribute = new THREE.Int32BufferAttribute( [ 1, 2, 3, 4 ], 2 );
/// ```
///
/// ```swift
/// let attribute = Int32BufferAttribute([1, 2, 3, 4], itemSize: 2)
/// ```
@MainActor
public final class Int32BufferAttribute: BufferAttribute {
    public init(_ values: [Int32] = [], _ itemSize: Int = 1, _ normalized: Bool = false) {
        super.init(TypedArray.int32(values), itemSize, normalized)
    }

    public override func clone() -> Int32BufferAttribute {
        let copied = Int32BufferAttribute([], itemSize, normalized)
        return copied.copy(self)
    }
}

/// Convenience attribute backed by 32-bit unsigned integer storage.
///
/// ```js
/// const attribute = new THREE.Uint32BufferAttribute( [ 1, 2, 3, 4 ], 2 );
/// ```
///
/// ```swift
/// let attribute = Uint32BufferAttribute([1, 2, 3, 4], itemSize: 2)
/// ```
@MainActor
public final class Uint32BufferAttribute: BufferAttribute {
    public init(_ values: [UInt32] = [], _ itemSize: Int = 1, _ normalized: Bool = false) {
        super.init(TypedArray.uint32(values), itemSize, normalized)
    }

    public override func clone() -> Uint32BufferAttribute {
        let copied = Uint32BufferAttribute([], itemSize, normalized)
        return copied.copy(self)
    }
}

/// Convenience attribute backed by 16-bit half-float storage encoded as `UInt16`.
///
/// ```js
/// const attribute = new THREE.Float16BufferAttribute( new Uint16Array( [ 15360 ] ), 1 );
/// ```
///
/// ```swift
/// let attribute = Float16BufferAttribute([0x3C00], itemSize: 1)
/// ```
@MainActor
@ThreeFlag("isFloat16BufferAttribute")
public final class Float16BufferAttribute: BufferAttribute {
    public override func clone() -> Float16BufferAttribute {
        let copied = Float16BufferAttribute([], itemSize, normalized)
        return copied.copy(self)
    }

    public init(_ values: [UInt16] = [], _ itemSize: Int = 1, _ normalized: Bool = false) {
        super.init(TypedArray.uint16(values), itemSize, normalized)
    }

    private func fromHalfFloat(_ value: UInt16) -> CGFloat {
        CGFloat(Float16(bitPattern: value))
    }

    private func toHalfFloat(_ value: CGFloat) -> UInt16 {
        let clamped = max(-65504, min(65504, value))
        return Float16(clamped).bitPattern
    }

    public override func getX(_ index: Int) -> CGFloat {
        var value = fromHalfFloat(UInt16(array[index * itemSize]))
        if normalized { value = denormalizeValue(value) }
        return value
    }

    @discardableResult
    public override func setX(_ index: Int, _ x: CGFloat) -> Self {
        var value = x
        if normalized { value = normalizeValue(value) }
        array.setElement(at: index * itemSize, CGFloat(toHalfFloat(value)))
        return self
    }

    public override func getY(_ index: Int) -> CGFloat {
        var value = fromHalfFloat(UInt16(array[index * itemSize + 1]))
        if normalized { value = denormalizeValue(value) }
        return value
    }

    @discardableResult
    public override func setY(_ index: Int, _ y: CGFloat) -> Self {
        var value = y
        if normalized { value = normalizeValue(value) }
        array.setElement(at: index * itemSize + 1, CGFloat(toHalfFloat(value)))
        return self
    }

    public override func getZ(_ index: Int) -> CGFloat {
        var value = fromHalfFloat(UInt16(array[index * itemSize + 2]))
        if normalized { value = denormalizeValue(value) }
        return value
    }

    @discardableResult
    public override func setZ(_ index: Int, _ z: CGFloat) -> Self {
        var value = z
        if normalized { value = normalizeValue(value) }
        array.setElement(at: index * itemSize + 2, CGFloat(toHalfFloat(value)))
        return self
    }

    public override func getW(_ index: Int) -> CGFloat {
        var value = fromHalfFloat(UInt16(array[index * itemSize + 3]))
        if normalized { value = denormalizeValue(value) }
        return value
    }

    @discardableResult
    public override func setW(_ index: Int, _ w: CGFloat) -> Self {
        var value = w
        if normalized { value = normalizeValue(value) }
        array.setElement(at: index * itemSize + 3, CGFloat(toHalfFloat(value)))
        return self
    }

    @discardableResult
    public override func setXY(_ index: Int, _ x: CGFloat, _ y: CGFloat) -> Self {
        let offset = index * itemSize
        var x = x
        var y = y
        if normalized {
            x = normalizeValue(x)
            y = normalizeValue(y)
        }
        array.setElement(at: offset, CGFloat(toHalfFloat(x)))
        array.setElement(at: offset + 1, CGFloat(toHalfFloat(y)))
        return self
    }

    @discardableResult
    public override func setXYZ(_ index: Int, _ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> Self {
        let offset = index * itemSize
        var x = x
        var y = y
        var z = z
        if normalized {
            x = normalizeValue(x)
            y = normalizeValue(y)
            z = normalizeValue(z)
        }
        array.setElement(at: offset, CGFloat(toHalfFloat(x)))
        array.setElement(at: offset + 1, CGFloat(toHalfFloat(y)))
        array.setElement(at: offset + 2, CGFloat(toHalfFloat(z)))
        return self
    }

    @discardableResult
    public override func setXYZW(_ index: Int, _ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ w: CGFloat) -> Self {
        let offset = index * itemSize
        var x = x
        var y = y
        var z = z
        var w = w
        if normalized {
            x = normalizeValue(x)
            y = normalizeValue(y)
            z = normalizeValue(z)
            w = normalizeValue(w)
        }
        array.setElement(at: offset, CGFloat(toHalfFloat(x)))
        array.setElement(at: offset + 1, CGFloat(toHalfFloat(y)))
        array.setElement(at: offset + 2, CGFloat(toHalfFloat(z)))
        array.setElement(at: offset + 3, CGFloat(toHalfFloat(w)))
        return self
    }
}

/// Convenience attribute backed by 32-bit float storage.
///
/// ```js
/// const attribute = new THREE.Float32BufferAttribute( [ 1, 2, 3, 4 ], 2 );
/// ```
///
/// ```swift
/// let attribute = Float32BufferAttribute([1, 2, 3, 4], itemSize: 2)
/// ```
@MainActor
public final class Float32BufferAttribute: BufferAttribute {
    public init(_ values: [CGFloat] = [], _ itemSize: Int = 1, _ normalized: Bool = false) {
        super.init(TypedArray(values, kind: .float32), itemSize, normalized)
    }

    public override func clone() -> Float32BufferAttribute {
        let copied = Float32BufferAttribute([], itemSize, normalized)
        return copied.copy(self)
    }
}
