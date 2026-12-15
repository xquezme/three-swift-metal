import CoreGraphics
import Foundation
import ThreeMacros
import ThreeMath

/// An attribute view into an `InterleavedBuffer`.
///
/// ```js
/// const attribute = new THREE.InterleavedBufferAttribute( buffer, 3, 0 );
/// ```
///
/// ```swift
/// let attribute = InterleavedBufferAttribute(buffer, 3, 0)
/// ```
@MainActor
@ThreeFlag("isInterleavedBufferAttribute")
public final class InterleavedBufferAttribute {
    /// The name of the buffer attribute.
    public var name: String = ""

    /// The buffer holding the interleaved data.
    public var data: InterleavedBuffer

    /// The item size.
    public var itemSize: Int

    /// The attribute offset into the buffer.
    public var offset: Int

    /// Whether the data are normalized.
    public var normalized: Bool

    public init(
        _ interleavedBuffer: InterleavedBuffer = InterleavedBuffer(),
        _ itemSize: Int = 1,
        _ offset: Int = 0,
        _ normalized: Bool = false,
    ) {
        data = interleavedBuffer
        self.itemSize = itemSize
        self.offset = offset
        self.normalized = normalized
    }

    /// The number of items in this attribute.
    public var count: Int {
        data.count
    }

    /// The array holding the interleaved buffer attribute data.
    public var array: TypedArray {
        data.array
    }

    /// Indicates the attribute data needs to be uploaded to the GPU.
    public var needsUpdate: Bool {
        get { false }
        set { data.needsUpdate = newValue }
    }

    /// Applies the given 4x4 matrix to the attribute (item size 3).
    @discardableResult
    public func applyMatrix4(_ m: Matrix4) -> Self {
        for index in 0..<data.count {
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

    /// Returns the component at the given index and component offset.
    public func getComponent(_ index: Int, _ component: Int) -> CGFloat {
        var value = data.array[index * data.stride + offset + component]
        if normalized { value = denormalizeValue(value) }
        return value
    }

    /// Sets the component at the given index and component offset.
    @discardableResult
    public func setComponent(_ index: Int, _ component: Int, _ value: CGFloat) -> Self {
        var value = value
        if normalized { value = normalizeValue(value) }
        data.array.setElement(at: index * data.stride + offset + component, value)
        return self
    }

    /// Returns the x component of the vector at the given index.
    public func getX(_ index: Int) -> CGFloat {
        var value = data.array[index * data.stride + offset]
        if normalized { value = denormalizeValue(value) }
        return value
    }

    /// Sets the x component of the vector at the given index.
    @discardableResult
    public func setX(_ index: Int, _ x: CGFloat) -> Self {
        var value = x
        if normalized { value = normalizeValue(value) }
        data.array.setElement(at: index * data.stride + offset, value)
        return self
    }

    /// Returns the y component of the vector at the given index.
    public func getY(_ index: Int) -> CGFloat {
        var value = data.array[index * data.stride + offset + 1]
        if normalized { value = denormalizeValue(value) }
        return value
    }

    /// Sets the y component of the vector at the given index.
    @discardableResult
    public func setY(_ index: Int, _ y: CGFloat) -> Self {
        var value = y
        if normalized { value = normalizeValue(value) }
        data.array.setElement(at: index * data.stride + offset + 1, value)
        return self
    }

    /// Returns the z component of the vector at the given index.
    public func getZ(_ index: Int) -> CGFloat {
        var value = data.array[index * data.stride + offset + 2]
        if normalized { value = denormalizeValue(value) }
        return value
    }

    /// Sets the z component of the vector at the given index.
    @discardableResult
    public func setZ(_ index: Int, _ z: CGFloat) -> Self {
        var value = z
        if normalized { value = normalizeValue(value) }
        data.array.setElement(at: index * data.stride + offset + 2, value)
        return self
    }

    /// Returns the w component of the vector at the given index.
    public func getW(_ index: Int) -> CGFloat {
        var value = data.array[index * data.stride + offset + 3]
        if normalized { value = denormalizeValue(value) }
        return value
    }

    /// Sets the w component of the vector at the given index.
    @discardableResult
    public func setW(_ index: Int, _ w: CGFloat) -> Self {
        var value = w
        if normalized { value = normalizeValue(value) }
        data.array.setElement(at: index * data.stride + offset + 3, value)
        return self
    }

    /// Sets the x and y components of the vector at the given index.
    @discardableResult
    public func setXY(_ index: Int, _ x: CGFloat, _ y: CGFloat) -> Self {
        let base = index * data.stride + offset
        var x = x
        var y = y
        if normalized {
            x = normalizeValue(x)
            y = normalizeValue(y)
        }
        data.array.setElement(at: base, x)
        data.array.setElement(at: base + 1, y)
        return self
    }

    /// Sets the x, y, and z components of the vector at the given index.
    @discardableResult
    public func setXYZ(_ index: Int, _ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> Self {
        let base = index * data.stride + offset
        var x = x
        var y = y
        var z = z
        if normalized {
            x = normalizeValue(x)
            y = normalizeValue(y)
            z = normalizeValue(z)
        }
        data.array.setElement(at: base, x)
        data.array.setElement(at: base + 1, y)
        data.array.setElement(at: base + 2, z)
        return self
    }

    /// Sets the x, y, z, and w components of the vector at the given index.
    @discardableResult
    public func setXYZW(_ index: Int, _ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ w: CGFloat) -> Self {
        let base = index * data.stride + offset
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
        data.array.setElement(at: base, x)
        data.array.setElement(at: base + 1, y)
        data.array.setElement(at: base + 2, z)
        data.array.setElement(at: base + 3, w)
        return self
    }

    /// Returns a de-interleaved buffer attribute with copied values.
    public func clone() -> BufferAttribute {
        let length = count * itemSize
        let flattened = TypedArray(kind: data.array.kind, length: length)
        for index in 0..<count {
            let source = index * data.stride + offset
            for component in 0..<itemSize {
                flattened.setElement(at: index * itemSize + component, data.array[source + component])
            }
        }
        return BufferAttribute(flattened, itemSize, normalized)
    }

    /// Returns a cloned interleaved attribute retaining shared interleaved buffers.
    public func clone(_ context: inout InterleavedBuffer.CloneData) -> InterleavedBufferAttribute {
        let clonedBuffer: InterleavedBuffer
        if let existing = context.interleavedBuffers[data.uuid] {
            clonedBuffer = existing
        } else {
            let clone = data.clone(&context)
            context.interleavedBuffers[data.uuid] = clone
            clonedBuffer = clone
        }
        return InterleavedBufferAttribute(clonedBuffer, itemSize, offset, normalized)
    }

    /// Serializes the attribute into a de-interleaved JSON-compatible dictionary.
    public func toJSON() -> [String: Any] {
        let length = count * itemSize
        var flattened: [CGFloat] = []
        flattened.reserveCapacity(length)
        for index in 0..<count {
            let source = index * data.stride + offset
            for component in 0..<itemSize {
                flattened.append(data.array[source + component])
            }
        }
        return [
            "itemSize": itemSize,
            "type": data.array.kind.constructorName,
            "array": flattened,
            "normalized": normalized,
        ]
    }

    /// Serializes the attribute as a true interleaved attribute.
    public func toJSON(_ context: inout InterleavedBuffer.CloneData) -> [String: Any] {
        if context.interleavedBuffers[data.uuid] == nil {
            let clone = data.clone(&context)
            context.interleavedBuffers[data.uuid] = clone
        }
        return [
            "isInterleavedBufferAttribute": true,
            "itemSize": itemSize,
            "data": data.uuid,
            "offset": offset,
            "normalized": normalized,
        ]
    }

    private func denormalizeValue(_ value: CGFloat) -> CGFloat {
        guard let scale = MathUtils.getNormalizationScale(data.array.kind) else { return value }
        return max(value / scale, -1.0)
    }

    private func normalizeValue(_ value: CGFloat) -> CGFloat {
        guard let scale = MathUtils.getNormalizationScale(data.array.kind) else { return value }
        return (value * scale + 0.5).rounded(.down)
    }
}

extension InterleavedBufferAttribute: @MainActor BufferAttributeReadable {}
