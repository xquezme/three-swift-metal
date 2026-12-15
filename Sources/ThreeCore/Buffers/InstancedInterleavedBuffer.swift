import ThreeMacros

/// An instanced version of an interleaved buffer.
///
/// ```js
/// const buffer = new THREE.InstancedInterleavedBuffer( new Float32Array( 12 ), 3, 2 );
/// ```
///
/// ```swift
/// let buffer = InstancedInterleavedBuffer(TypedArray([1, 2, 3, 4, 5, 6], kind: .float32), 3, 2)
/// ```
@MainActor
@ThreeFlag("isInstancedInterleavedBuffer")
public final class InstancedInterleavedBuffer: InterleavedBuffer {
    /// How often a value is repeated for consecutive instances.
    public var meshPerAttribute: Int

    public init(
        _ array: TypedArray = TypedArray(),
        _ stride: Int = 1,
        _ meshPerAttribute: Int = 1,
    ) {
        self.meshPerAttribute = meshPerAttribute
        super.init(array, stride)
    }

    @discardableResult
    public override func copy(_ source: InterleavedBuffer) -> Self {
        super.copy(source)
        if let source = source as? InstancedInterleavedBuffer {
            meshPerAttribute = source.meshPerAttribute
        }
        return self
    }

    public override func clone() -> InstancedInterleavedBuffer {
        let copied = InstancedInterleavedBuffer(array, stride, meshPerAttribute)
        return copied.copy(self)
    }

    public override func clone(_ data: inout InterleavedBuffer.CloneData) -> InterleavedBuffer {
        let base = super.clone(&data)
        return InstancedInterleavedBuffer(base.array, base.stride, meshPerAttribute)
    }

    public override func toJSON() -> [String: Any] {
        var json = super.toJSON()
        json["isInstancedInterleavedBuffer"] = true
        json["meshPerAttribute"] = meshPerAttribute
        return json
    }
}
