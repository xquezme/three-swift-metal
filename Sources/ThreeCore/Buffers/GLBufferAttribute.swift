import ThreeMacros

/// A buffer attribute with externally managed GPU buffer state.
///
/// ```js
/// const attribute = new THREE.GLBufferAttribute( buffer, gl.FLOAT, 3, 4, count, false );
/// ```
///
/// ```swift
/// let attribute = GLBufferAttribute(buffer, 0, 3, 4, count, false)
/// ```
@MainActor
@ThreeFlag("isGLBufferAttribute")
public final class GLBufferAttribute {
    /// The name of the buffer attribute.
    public var name: String = ""

    /// The external buffer handle.
    public var buffer: AnyObject?

    /// The native data type.
    public var type: Int

    /// The item size.
    public var itemSize: Int

    /// The corresponding size in bytes for `type`.
    public var elementSize: Int

    /// The expected number of vertices in the buffer.
    public var count: Int

    /// Whether integer data is normalized.
    public var normalized: Bool

    /// Incremented whenever `needsUpdate` is set to `true`.
    public var version: Int = 0

    public init(
        _ buffer: AnyObject? = nil,
        _ type: Int = 0,
        _ itemSize: Int = 1,
        _ elementSize: Int = 0,
        _ count: Int = 0,
        _ normalized: Bool = false,
    ) {
        self.buffer = buffer
        self.type = type
        self.itemSize = itemSize
        self.elementSize = elementSize
        self.count = count
        self.normalized = normalized
    }

    /// Indicates the attribute data needs to be uploaded to the GPU.
    public var needsUpdate: Bool {
        get { false }
        set {
            if newValue { version += 1 }
        }
    }

    /// Sets the native buffer handle.
    @discardableResult
    public func setBuffer(_ buffer: AnyObject?) -> Self {
        self.buffer = buffer
        return self
    }

    /// Sets the native data type and element size.
    @discardableResult
    public func setType(_ type: Int, _ elementSize: Int) -> Self {
        self.type = type
        self.elementSize = elementSize
        return self
    }

    /// Sets the item size.
    @discardableResult
    public func setItemSize(_ itemSize: Int) -> Self {
        self.itemSize = itemSize
        return self
    }

    /// Sets the expected number of vertices in the buffer.
    @discardableResult
    public func setCount(_ count: Int) -> Self {
        self.count = count
        return self
    }
}
