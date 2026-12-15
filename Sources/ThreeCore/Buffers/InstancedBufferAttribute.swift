import ThreeMacros

/// An instanced version of a buffer attribute.
///
/// ```js
/// const attribute = new THREE.InstancedBufferAttribute( new Float32Array( 16 ), 4, false, 2 );
/// ```
///
/// ```swift
/// let attribute = InstancedBufferAttribute(TypedArray([1, 2, 3, 4], kind: .float32), 4, false, 2)
/// ```
@MainActor
@ThreeFlag("isInstancedBufferAttribute")
public final class InstancedBufferAttribute: BufferAttribute {
    /// How often a value is repeated for consecutive instances.
    public var meshPerAttribute: Int

    public init(
        _ array: TypedArray = TypedArray(),
        _ itemSize: Int = 1,
        _ normalized: Bool = false,
        _ meshPerAttribute: Int = 1,
    ) {
        self.meshPerAttribute = meshPerAttribute
        super.init(array, itemSize, normalized)
    }

    @discardableResult
    public override func copy(_ source: BufferAttribute) -> Self {
        super.copy(source)
        if let source = source as? InstancedBufferAttribute {
            meshPerAttribute = source.meshPerAttribute
        }
        return self
    }

    public override func clone() -> InstancedBufferAttribute {
        let copied = InstancedBufferAttribute(array, itemSize, normalized, meshPerAttribute)
        return copied.copy(self)
    }

    public override func toJSON() -> [String: Any] {
        var json = super.toJSON()
        json["meshPerAttribute"] = meshPerAttribute
        json["isInstancedBufferAttribute"] = true
        return json
    }
}
