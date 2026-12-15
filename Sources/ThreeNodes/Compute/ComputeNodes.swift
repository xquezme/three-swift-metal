import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath
import ThreeTextures

// MARK: - Storage buffers

/// Backing data for a storage buffer node.
///
/// The attribute stores tightly packed little-endian 32-bit elements. The byte layout matches
/// the Metal storage buffer element layout for the declared type.
///
/// ```js
/// const buffer = new THREE.StorageBufferAttribute( 8, 1 );
/// ```
///
/// ```swift
/// let buffer = StorageBufferAttribute(8, 1)
/// ```
@MainActor
@ThreeFlag("isStorageBufferAttribute")
public final class StorageBufferAttribute: EventDispatcher {
    /// The number of elements in the buffer.
    public let count: Int
    /// The number of scalar components per element.
    public let itemSize: Int
    /// The declared element type.
    public let elementType: String
    /// Whether the buffer is an instanced storage buffer attribute.
    public var isStorageInstancedBufferAttribute: Bool
    /// The raw little-endian bytes of the buffer.
    public var bytes: [UInt8]
    /// Incremented when the buffer changes.
    public var version: Int = 0

    /// The byte stride between consecutive elements.
    public var byteStride: Int {
        NodeBuilder.mslMetrics(for: elementType).size
    }

    /// Creates a storage buffer with the given element count, item size, and bytes.
    public init(
        count: Int,
        itemSize: Int,
        elementType: String = "float",
        instanced: Bool = true,
        bytes: [UInt8]? = nil,
    ) {
        let stride = NodeBuilder.mslMetrics(for: elementType).size
        self.count = count
        self.itemSize = itemSize
        self.elementType = elementType
        isStorageInstancedBufferAttribute = instanced
        self.bytes = bytes ?? [UInt8](repeating: 0, count: Swift.max(0, count) * stride)
        if self.bytes.count != Swift.max(0, count) * stride {
            self.bytes = [UInt8](repeating: 0, count: Swift.max(0, count) * stride)
        }
        super.init()
    }

    /// Creates a storage buffer from a count and item size.
    public convenience init(_ count: Int, _ itemSize: Int) {
        let type: String
        switch itemSize {
        case 2: type = "vec2"
        case 3: type = "vec3"
        case 4: type = "vec4"
        default: type = "float"
        }
        self.init(count: count, itemSize: itemSize, elementType: type)
    }

    /// Creates a storage buffer for a declared element type.
    public convenience init(count: Int, type: String, instanced: Bool = true) {
        self.init(
            count: count,
            itemSize: getLengthFromType(type),
            elementType: type,
            instanced: instanced,
        )
    }

    /// Replaces the raw bytes and increments the version.
    public func replaceBytes(_ newBytes: [UInt8]) {
        if newBytes.count == bytes.count {
            bytes = newBytes
        } else {
            var resized = [UInt8](repeating: 0, count: bytes.count)
            let limit = min(bytes.count, newBytes.count)
            if limit > 0 {
                resized.replaceSubrange(0..<limit, with: newBytes[0..<limit])
            }
            bytes = resized
        }
        version += 1
    }

    /// Returns the raw bytes as 32-bit unsigned integer words.
    public func uint32Values() -> [UInt32] {
        Self.words(bytes).map { $0 }
    }

    /// Returns the raw bytes as 32-bit signed integer words.
    public func int32Values() -> [Int32] {
        Self.words(bytes).map { Int32(bitPattern: $0) }
    }

    /// Returns the raw bytes as 32-bit float words.
    public func float32Values() -> [CGFloat] {
        Self.words(bytes).map { CGFloat(floatBits: $0) }
    }

    /// Reads one 32-bit word at a scalar element index.
    public func readWord(at index: Int) -> UInt32 {
        Self.readWord(at: index, from: bytes, default: 0)
    }

    /// Writes one 32-bit word at a scalar element index.
    public func writeWord(at index: Int, _ value: UInt32) {
        let offset = index * byteStride
        guard offset >= 0, offset + 4 <= bytes.count else { return }
        let little = value.littleEndian
        withUnsafeBytes(of: little) { source in
            for byteIndex in 0..<4 {
                bytes[offset + byteIndex] = source[byteIndex]
            }
        }
        version += 1
    }

    static func words(_ bytes: [UInt8]) -> [UInt32] {
        var result: [UInt32] = []
        result.reserveCapacity(bytes.count / 4)
        var index = 0
        while index + 4 <= bytes.count {
            result.append(readWord(at: index / 4, from: bytes, default: 0))
            index += 4
        }
        return result
    }

    static func readWord(at index: Int, from bytes: [UInt8], default fallback: UInt32) -> UInt32 {
        let offset = index * 4
        guard offset >= 0, offset + 4 <= bytes.count else { return fallback }
        let b0 = UInt32(bytes[offset])
        let b1 = UInt32(bytes[offset + 1]) << 8
        let b2 = UInt32(bytes[offset + 2]) << 16
        let b3 = UInt32(bytes[offset + 3]) << 24
        return b0 | b1 | b2 | b3
    }
}

/// A storage buffer used by compute nodes.
///
/// ```js
/// const counter = instancedArray( 1, 'uint' ).toAtomic();
/// ```
///
/// ```swift
/// let counter = instancedArray(1, "uint").toAtomic()
/// ```
@MainActor
public final class StorageBufferNode: Node {
    /// The backing buffer attribute.
    public var value: StorageBufferAttribute
    /// The element type.
    public var bufferType: String
    /// The element count.
    public var bufferCount: Int
    /// The buffer access mode.
    public var access: NodeAccess = .readWrite
    /// Whether the buffer elements are accessed as atomics.
    public var isAtomic: Bool = false
    /// Whether this object is a storage buffer node.
    public var isStorageBufferNode: Bool { true }

    /// Creates a storage buffer node.
    public init(_ value: StorageBufferAttribute, bufferType: String? = nil, bufferCount: Int? = nil) {
        self.value = value
        self.bufferType = bufferType ?? value.elementType
        self.bufferCount = bufferCount ?? value.count
        super.init(self.bufferType)
        global = true
    }

    /// Creates a storage buffer node from a count and type.
    public convenience init(count: Int, type: String = "float", instanced: Bool = true) {
        let attribute = StorageBufferAttribute(count: count, type: type, instanced: instanced)
        self.init(attribute, bufferType: type, bufferCount: count)
    }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        bufferType
    }

    override public func getElementType(_ builder: NodeBuilder) -> String {
        bufferType
    }

    /// Sets the buffer access mode.
    @discardableResult
    public func setAccess(_ value: NodeAccess) -> Self {
        access = value
        return self
    }

    /// Sets the buffer to read-only access.
    @discardableResult
    public func toReadOnly() -> Self {
        setAccess(.readOnly)
    }

    /// Marks the buffer elements as atomic.
    @discardableResult
    public func setAtomic(_ value: Bool) -> Self {
        isAtomic = value
        return self
    }

    /// Marks the buffer elements as atomic.
    @discardableResult
    public func toAtomic() -> Self {
        setAtomic(true)
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        builder.registerStorageBuffer(self).name
    }

    /// Accesses one buffer element by node index.
    public override func element(_ index: Node) -> StorageArrayElementNode {
        StorageArrayElementNode(self, index)
    }

    /// Accesses one buffer element by a constant index.
    public override func element(_ index: Int) -> StorageArrayElementNode {
        StorageArrayElementNode(self, index)
    }
}

/// Accesses one element of a storage buffer node.
///
/// ```js
/// const item = storageBuffer.element( instanceIndex );
/// ```
///
/// ```swift
/// let item = storageBuffer.element(instanceIndex)
/// ```
@MainActor
public final class StorageArrayElementNode: ArrayElementNode {
    /// The storage buffer node.
    public var storageBufferNode: StorageBufferNode { node as! StorageBufferNode }
    /// Whether this object is a storage array element node.
    public var isStorageArrayElementNode: Bool { true }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        storageBufferNode.getNodeType(builder)
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let binding = builder.registerStorageBuffer(storageBufferNode)
        let index = builder.build(indexNode, "uint")
        return "\(binding.name)[\(index)]"
    }
}

/// Creates a storage buffer node with a storage attribute.
@MainActor
public func storage(_ value: StorageBufferAttribute, _ type: String? = nil, _ count: Int = 0) -> StorageBufferNode {
    StorageBufferNode(value, bufferType: type, bufferCount: count == 0 ? nil : count)
}

/// Creates a storage buffer node for an element count and type.
@MainActor
public func attributeArray(_ count: Int, _ type: String = "float") -> StorageBufferNode {
    StorageBufferNode(count: count, type: type, instanced: false)
}

/// Creates an instanced storage buffer node for a compute dispatch.
///
/// ```js
/// const positions = instancedArray( 1024, 'vec3' );
/// ```
///
/// ```swift
/// let positions = instancedArray(1024, "vec3")
/// ```
@MainActor
public func instancedArray(_ count: Int, _ type: String = "float") -> StorageBufferNode {
    StorageBufferNode(count: count, type: type, instanced: true)
}

// MARK: - Storage textures

/// A texture that a compute shader reads or writes.
///
/// ```js
/// const storageTexture = new THREE.StorageTexture( 4, 1 );
/// storageTexture.type = THREE.FloatType;
/// ```
///
/// ```swift
/// let storageTexture = StorageTexture(4, 1)
/// storageTexture.type = FloatType
/// ```
@MainActor
@ThreeFlag("isStorageTexture")
public final class StorageTexture: Texture {
    /// The tightly packed RGBA float texels backing the CPU reference path.
    public var texels: [CGFloat]

    /// Creates a storage texture with the given dimensions.
    public init(width: Int = 1, height: Int = 1) {
        let resolvedWidth = max(1, width)
        let resolvedHeight = max(1, height)
        texels = [CGFloat](repeating: 0, count: resolvedWidth * resolvedHeight * 4)
        super.init(
            .dimensions(ImageDimensions(width: resolvedWidth, height: resolvedHeight)),
            UVMapping,
            ClampToEdgeWrapping,
            ClampToEdgeWrapping,
            LinearFilter,
            LinearFilter,
            RGBAFormat,
            UnsignedByteType,
            Texture.DEFAULT_ANISOTROPY,
            NoColorSpace,
        )
        generateMipmaps = false
    }

    /// Creates a storage texture with the given dimensions.
    public convenience init(_ width: Int, _ height: Int = 1) {
        self.init(width: width, height: height)
    }

    /// Creates a storage texture with default parameters.
    public required convenience init() {
        self.init(width: 1, height: 1)
    }

    /// Sets the texture size and resets the texel storage.
    public func setSize(width: Int, height: Int) {
        let resolvedWidth = Swift.max(1, width)
        let resolvedHeight = Swift.max(1, height)
        if storageWidth == resolvedWidth && storageHeight == resolvedHeight { return }
        image = .dimensions(ImageDimensions(width: resolvedWidth, height: resolvedHeight))
        texels = [CGFloat](repeating: 0, count: resolvedWidth * resolvedHeight * 4)
    }

    /// The storage width in texels.
    public var storageWidth: Int { Swift.max(1, width) }
    /// The storage height in texels.
    public var storageHeight: Int { Swift.max(1, height) }
}

/// A texture node that loads from or stores to a storage texture.
///
/// ```js
/// const texel = storageTexture( storageTex, uvec2( 0, 0 ) ).toReadWrite().r;
/// ```
///
/// ```swift
/// let texel = storageTexture(storageTex, uvec2(0, 0)).toReadWrite().r
/// ```
@MainActor
public final class StorageTextureNode: TextureNode {
    /// The value node stored by this node, or `nil` for a load.
    public var storeNode: Node?
    /// The mip level used by the storage access.
    public var mipLevel: Int = 0
    /// The storage access mode.
    public var access: NodeAccess = .writeOnly
    /// Whether a sampler is requested for the access. Storage textures ignore samplers.
    public var samplerEnabled: Bool = false
    /// Whether this object is a storage texture node.
    public var isStorageTextureNode: Bool { true }

    /// Creates a storage texture node.
    public init(_ texture: StorageTexture, uvNode: Node? = nil, storeNode: Node? = nil) {
        self.storeNode = storeNode
        super.init(texture, uvNode: uvNode)
        if storeNode != nil {
            access = .writeOnly
        }
    }

    /// The backing storage texture.
    public var storageTexture: StorageTexture? {
        texture as? StorageTexture
    }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    override public func childNodes() -> [Node] {
        var children = super.childNodes()
        if let storeNode { children.append(storeNode) }
        return children
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String { "vec4" }

    /// Sets the storage access mode.
    @discardableResult
    public func setAccess(_ value: NodeAccess) -> Self {
        access = value
        return self
    }

    /// Sets the storage texture to read-write access.
    @discardableResult
    public func toReadWrite() -> Self {
        setAccess(.readWrite)
    }

    /// Sets the storage texture to read-only access.
    @discardableResult
    public func toReadOnly() -> Self {
        setAccess(.readOnly)
    }

    /// Sets the storage texture to write-only access.
    @discardableResult
    public func toWriteOnly() -> Self {
        setAccess(.writeOnly)
    }

    /// Sets the mip level for the storage access.
    @discardableResult
    public func setMipLevel(_ level: Int) -> Self {
        mipLevel = level
        return self
    }

    /// Controls sampler use. Storage textures ignore samplers; the call mirrors the TSL API.
    @discardableResult
    public func setSampler(_ enabled: Bool) -> Self {
        samplerEnabled = enabled
        return self
    }

    /// Returns a new storage texture node that stores a value at the given coordinates.
    public func store(_ uvNode: Node, _ storeNode: Node?) -> StorageTextureNode {
        guard let texture = storageTexture else {
            return StorageTextureNode(StorageTexture(), uvNode: uvNode, storeNode: storeNode)
        }
        let node = StorageTextureNode(texture, uvNode: uvNode, storeNode: storeNode)
        node.access = access
        node.mipLevel = mipLevel
        return node
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let binding = builder.registerStorageTexture(self)
        let uv = builder.build(uvNode, "uvec2")
        if let storeNode {
            let value = builder.build(storeNode, "vec4")
            builder.addLine("\(binding.name).write(\(value), \(uv));")
            return ""
        }
        return "\(binding.name).read(\(uv))"
    }
}

/// Creates a storage texture node.
///
/// ```js
/// const texel = storageTexture( storageTex, uvec2( 0, 0 ) );
/// ```
///
/// ```swift
/// let texel = storageTexture(storageTex, uvec2(0, 0))
/// ```
@MainActor
public func storageTexture(_ texture: StorageTexture, _ uvNode: Node, _ storeNode: Node? = nil) -> StorageTextureNode {
    StorageTextureNode(texture, uvNode: uvNode, storeNode: storeNode)
}

/// Creates a storage texture node from an existing storage texture node.
@MainActor
public func storageTexture(_ node: StorageTextureNode, _ uvNode: Node, _ storeNode: Node? = nil) -> StorageTextureNode {
    let result = node.store(uvNode, storeNode)
    return result
}

/// Stores a value into a storage texture.
///
/// ```js
/// textureStore( storageTex, coord, vec4( 1, 0, 0, 1 ) ).toReadWrite();
/// ```
///
/// ```swift
/// _ = builder.build(textureStore(storageTex, coord, vec4(1, 0, 0, 1)).toReadWrite(), "void")
/// ```
@MainActor
public func textureStore(_ texture: StorageTexture, _ uvNode: Node, _ storeNode: Node? = nil) -> StorageTextureNode {
    let node = StorageTextureNode(texture, uvNode: uvNode, storeNode: storeNode)
    if storeNode != nil {
        node.access = .writeOnly
    }
    return node
}

/// Stores a value into a storage texture node.
@MainActor
public func textureStore(_ node: StorageTextureNode, _ uvNode: Node, _ storeNode: Node? = nil) -> StorageTextureNode {
    node.store(uvNode, storeNode)
}

// MARK: - Workgroup arrays

/// A workgroup-scoped shared array used by compute nodes.
///
/// ```js
/// const shared = workgroupArray( 'uint', 8 );
/// ```
///
/// ```swift
/// let shared = workgroupArray("uint", 8)
/// ```
@MainActor
public final class WorkgroupInfoNode: Node {
    /// The address space scope. Metal uses the `workgroup` scope.
    public var scope: String
    /// The element type.
    public var bufferType: String
    /// The number of elements in the array.
    public var bufferCount: Int
    /// Whether the array elements are atomic.
    public var isAtomic: Bool = false
    /// Whether this object is a workgroup info node.
    public var isWorkgroupInfoNode: Bool { true }
    /// The element type.
    public var elementType: String

    /// Creates a workgroup array node.
    public init(scope: String = "workgroup", bufferType: String, bufferCount: Int) {
        self.scope = scope
        self.bufferType = bufferType
        self.bufferCount = bufferCount
        elementType = bufferType
        super.init(bufferType)
        global = true
    }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    override public func getNodeType(_ builder: NodeBuilder) -> String { bufferType }

    override public func getElementType(_ builder: NodeBuilder) -> String { elementType }

    /// Sets the node name.
    @discardableResult
    public func setName(_ name: String) -> Self {
        self.name = name
        return self
    }

    /// Sets the address space scope.
    @discardableResult
    public func setScope(_ scope: String) -> Self {
        self.scope = scope
        return self
    }

    /// Marks the array elements as atomic.
    @discardableResult
    public func setAtomic(_ value: Bool) -> Self {
        isAtomic = value
        return self
    }

    /// Marks the array elements as atomic.
    @discardableResult
    public func toAtomic() -> Self {
        setAtomic(true)
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let name = self.name.isEmpty ? "\(scope)Array_\(id)" : self.name
        return builder.getScopedArray(
            name: name,
            scope: scope.lowercased(),
            bufferType: bufferType,
            bufferCount: bufferCount,
            isAtomic: isAtomic,
        )
    }

    /// Accesses one array element by node index.
    public override func element(_ index: Node) -> WorkgroupInfoElementNode {
        WorkgroupInfoElementNode(self, index)
    }

    /// Accesses one array element by a constant index.
    public override func element(_ index: Int) -> WorkgroupInfoElementNode {
        WorkgroupInfoElementNode(self, index)
    }
}

/// Accesses one element of a workgroup array node.
///
/// ```js
/// const value = shared.element( invocationLocalIndex );
/// ```
///
/// ```swift
/// let value = shared.element(invocationLocalIndex)
/// ```
@MainActor
public final class WorkgroupInfoElementNode: ArrayElementNode {
    /// The workgroup array node.
    public var workgroupInfoNode: WorkgroupInfoNode { node as! WorkgroupInfoNode }
    /// Whether this object is a workgroup info element node.
    public var isWorkgroupInfoElementNode: Bool { true }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        workgroupInfoNode.bufferType
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let source = builder.build(workgroupInfoNode)
        let index = builder.build(indexNode, "uint")
        return "\(source)[\(index)]"
    }
}

/// Creates a workgroup-scoped shared array.
///
/// ```js
/// const shared = workgroupArray( 'uint', 8 );
/// ```
///
/// ```swift
/// let shared = workgroupArray("uint", 8)
/// ```
@MainActor
public func workgroupArray(_ type: String, _ count: Int) -> WorkgroupInfoNode {
    WorkgroupInfoNode(scope: "workgroup", bufferType: type, bufferCount: count)
}

// MARK: - Atomics

/// Represents an atomic operation on a storage or workgroup buffer element.
///
/// ```js
/// atomicAdd( counter.element( uint( 0 ) ), uint( 1 ) );
/// ```
///
/// ```swift
/// _ = builder.build(atomicAdd(counter.element(uint(0)), uint(1)), "void")
/// ```
@MainActor
public final class AtomicFunctionNode: Node {
    /// The atomic method name, such as `atomicAdd`.
    public let method: String
    /// The pointer node that references the atomic element.
    public let pointerNode: Node
    /// The value node, or `nil` for a load.
    public let valueNode: Node?

    /// Creates an atomic function node.
    public init(method: String, pointerNode: Node, valueNode: Node? = nil) {
        self.method = method
        self.pointerNode = pointerNode
        self.valueNode = valueNode
        super.init("uint")
        parents = true
    }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    override public func childNodes() -> [Node] {
        [pointerNode] + (valueNode.map { [$0] } ?? [])
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        getInputType(builder)
    }

    /// Returns the pointer element type.
    public func getInputType(_ builder: NodeBuilder) -> String {
        pointerNode.getNodeType(builder)
    }

    /// The atomic load method name.
    public static let atomicLoad = "atomicLoad"
    /// The atomic store method name.
    public static let atomicStore = "atomicStore"
    /// The atomic add method name.
    public static let atomicAdd = "atomicAdd"
    /// The atomic subtract method name.
    public static let atomicSub = "atomicSub"
    /// The atomic maximum method name.
    public static let atomicMax = "atomicMax"
    /// The atomic minimum method name.
    public static let atomicMin = "atomicMin"
    /// The atomic bitwise and method name.
    public static let atomicAnd = "atomicAnd"
    /// The atomic bitwise or method name.
    public static let atomicOr = "atomicOr"
    /// The atomic bitwise xor method name.
    public static let atomicXor = "atomicXor"

    private func metalCall(pointer: String, value: String?) -> String {
        switch method {
        case Self.atomicLoad:
            return "atomic_load_explicit(&\(pointer), memory_order_relaxed)"
        case Self.atomicStore:
            return "atomic_store_explicit(&\(pointer), \(value ?? "0"), memory_order_relaxed)"
        case Self.atomicAdd:
            return "atomic_fetch_add_explicit(&\(pointer), \(value ?? "0"), memory_order_relaxed)"
        case Self.atomicSub:
            return "atomic_fetch_sub_explicit(&\(pointer), \(value ?? "0"), memory_order_relaxed)"
        case Self.atomicMax:
            return "atomic_fetch_max_explicit(&\(pointer), \(value ?? "0"), memory_order_relaxed)"
        case Self.atomicMin:
            return "atomic_fetch_min_explicit(&\(pointer), \(value ?? "0"), memory_order_relaxed)"
        case Self.atomicAnd:
            return "atomic_fetch_and_explicit(&\(pointer), \(value ?? "0"), memory_order_relaxed)"
        case Self.atomicOr:
            return "atomic_fetch_or_explicit(&\(pointer), \(value ?? "0"), memory_order_relaxed)"
        case Self.atomicXor:
            return "atomic_fetch_xor_explicit(&\(pointer), \(value ?? "0"), memory_order_relaxed)"
        default:
            return "atomic_load_explicit(&\(pointer), memory_order_relaxed)"
        }
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let type = getInputType(builder)
        let pointer = builder.build(pointerNode, type)
        let valueSnippet = valueNode.map { builder.build($0, type) }
        let call = metalCall(pointer: pointer, value: valueSnippet)
        if outputType == "void" {
            builder.addLine("\(call);")
            return ""
        }
        if method == Self.atomicStore {
            builder.addLine("\(call);")
            return ""
        }
        return call
    }
}

/// Creates an atomic operation node.
@MainActor
public func atomicFunc(_ method: String, _ pointerNode: Node, _ valueNode: Node? = nil) -> AtomicFunctionNode {
    AtomicFunctionNode(method: method, pointerNode: pointerNode, valueNode: valueNode)
}

/// Loads an atomic value from a buffer element.
@MainActor
public func atomicLoad(_ pointerNode: Node) -> AtomicFunctionNode {
    AtomicFunctionNode(method: AtomicFunctionNode.atomicLoad, pointerNode: pointerNode)
}

/// Stores an atomic value in a buffer element.
@MainActor
public func atomicStore(_ pointerNode: Node, _ valueNode: Node) -> AtomicFunctionNode {
    AtomicFunctionNode(method: AtomicFunctionNode.atomicStore, pointerNode: pointerNode, valueNode: valueNode)
}

/// Adds to an atomic buffer element.
@MainActor
public func atomicAdd(_ pointerNode: Node, _ valueNode: Node) -> AtomicFunctionNode {
    AtomicFunctionNode(method: AtomicFunctionNode.atomicAdd, pointerNode: pointerNode, valueNode: valueNode)
}

/// Subtracts from an atomic buffer element.
@MainActor
public func atomicSub(_ pointerNode: Node, _ valueNode: Node) -> AtomicFunctionNode {
    AtomicFunctionNode(method: AtomicFunctionNode.atomicSub, pointerNode: pointerNode, valueNode: valueNode)
}

/// Stores the maximum of an atomic element and a value.
@MainActor
public func atomicMax(_ pointerNode: Node, _ valueNode: Node) -> AtomicFunctionNode {
    AtomicFunctionNode(method: AtomicFunctionNode.atomicMax, pointerNode: pointerNode, valueNode: valueNode)
}

/// Stores the minimum of an atomic element and a value.
@MainActor
public func atomicMin(_ pointerNode: Node, _ valueNode: Node) -> AtomicFunctionNode {
    AtomicFunctionNode(method: AtomicFunctionNode.atomicMin, pointerNode: pointerNode, valueNode: valueNode)
}

/// Stores the bitwise and of an atomic element and a value.
@MainActor
public func atomicAnd(_ pointerNode: Node, _ valueNode: Node) -> AtomicFunctionNode {
    AtomicFunctionNode(method: AtomicFunctionNode.atomicAnd, pointerNode: pointerNode, valueNode: valueNode)
}

/// Stores the bitwise or of an atomic element and a value.
@MainActor
public func atomicOr(_ pointerNode: Node, _ valueNode: Node) -> AtomicFunctionNode {
    AtomicFunctionNode(method: AtomicFunctionNode.atomicOr, pointerNode: pointerNode, valueNode: valueNode)
}

/// Stores the bitwise xor of an atomic element and a value.
@MainActor
public func atomicXor(_ pointerNode: Node, _ valueNode: Node) -> AtomicFunctionNode {
    AtomicFunctionNode(method: AtomicFunctionNode.atomicXor, pointerNode: pointerNode, valueNode: valueNode)
}

// MARK: - Barriers

/// Represents a compute control barrier.
///
/// ```js
/// workgroupBarrier();
/// ```
///
/// ```swift
/// _ = builder.build(workgroupBarrier(), "void")
/// ```
@MainActor
public final class BarrierNode: Node {
    /// The barrier scope: `workgroup`, `storage`, or `texture`.
    public let scope: String
    /// Whether this object is a barrier node.
    public var isBarrierNode: Bool { true }

    /// Creates a barrier node for a scope.
    public init(_ scope: String) {
        self.scope = scope
        super.init("void")
    }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let flags: String
        switch scope {
        case "storage":
            flags = "mem_flags::mem_device"
        case "texture":
            flags = "mem_flags::mem_texture"
        default:
            flags = "mem_flags::mem_threadgroup"
        }
        let line = "threadgroup_barrier(\(flags));"
        if outputType == "void" || outputType == nil {
            builder.addLine(line)
            return ""
        }
        return line
    }
}

/// Synchronizes all invocations in a workgroup.
///
/// ```js
/// workgroupBarrier();
/// ```
///
/// ```swift
/// _ = builder.build(workgroupBarrier(), "void")
/// ```
@MainActor
public func workgroupBarrier() -> BarrierNode {
    BarrierNode("workgroup")
}

/// Synchronizes storage buffer accesses across a workgroup.
///
/// ```js
/// storageBarrier();
/// ```
///
/// ```swift
/// _ = builder.build(storageBarrier(), "void")
/// ```
@MainActor
public func storageBarrier() -> BarrierNode {
    BarrierNode("storage")
}

/// Synchronizes storage texture accesses across a workgroup.
///
/// ```js
/// textureBarrier();
/// ```
///
/// ```swift
/// _ = builder.build(textureBarrier(), "void")
/// ```
@MainActor
public func textureBarrier() -> BarrierNode {
    BarrierNode("texture")
}

// MARK: - Compute builtins and indices

/// A compute-scope builtin value exposed by the current dispatch.
///
/// ```js
/// const id = localId.x;
/// ```
///
/// ```swift
/// let id = localId.x
/// ```
@MainActor
public final class ComputeBuiltinNode: Node {
    /// The builtin name.
    public var builtinName: String

    /// Creates a compute builtin node.
    public init(_ builtinName: String, _ nodeType: String) {
        self.builtinName = builtinName
        super.init(nodeType)
    }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    override public func getHash(_ builder: NodeBuilder) -> String { builtinName }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        nodeType ?? "uint"
    }

    /// Sets the builtin name.
    @discardableResult
    public func setBuiltinName(_ name: String) -> Self {
        builtinName = name
        return self
    }

    /// Returns the builtin name.
    public func getBuiltinName() -> String { builtinName }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let snippet: String
        switch builtinName {
        case "localId": snippet = "nodeLocalId"
        case "workgroupId": snippet = "nodeWorkgroupId"
        case "globalId": snippet = "nodeGlobalId"
        case "numWorkgroups": snippet = "nodeNumWorkgroups"
        case "subgroupSize": snippet = "nodeSubgroupSize"
        default: snippet = builtinName
        }
        return builder.format(snippet, from: getNodeType(builder), to: outputType)
    }
}

/// The builtin number of workgroups in the dispatch.
@MainActor
public let numWorkgroups: ComputeBuiltinNode = ComputeBuiltinNode("numWorkgroups", "uvec3")

/// The builtin three-dimensional workgroup index.
@MainActor
public let workgroupId: ComputeBuiltinNode = ComputeBuiltinNode("workgroupId", "uvec3")

/// The builtin three-dimensional global invocation index.
@MainActor
public let globalId: ComputeBuiltinNode = ComputeBuiltinNode("globalId", "uvec3")

/// The builtin three-dimensional local invocation index.
@MainActor
public let localId: ComputeBuiltinNode = ComputeBuiltinNode("localId", "uvec3")

/// The builtin subgroup size.
@MainActor
public let subgroupSize: ComputeBuiltinNode = ComputeBuiltinNode("subgroupSize", "uint")

/// Index values exposed by the shader stage.
@MainActor
public final class IndexNode: Node {
    /// The index scope.
    public enum Scope: String, Sendable, CaseIterable {
        /// The vertex index.
        case vertex
        /// The instance or compute invocation index.
        case instance
        /// The subgroup index.
        case subgroup
        /// The invocation index within a workgroup.
        case invocationLocal
        /// The invocation index within a subgroup.
        case invocationSubgroup
        /// The draw call index.
        case draw
    }

    /// The index scope.
    public let scope: Scope

    /// Creates an index node.
    public init(_ scope: Scope) {
        self.scope = scope
        super.init("uint")
    }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    override public func getNodeType(_ builder: NodeBuilder) -> String { "uint" }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let name: String
        switch scope {
        case .vertex:
            name = "uint(in.vertex_id)"
        case .instance:
            name = builder.shaderStage == .compute ? "nodeInstanceIndex" : "uint(nodeInstanceIndex)"
        case .subgroup:
            name = "nodeSubgroupIndex"
        case .invocationLocal:
            name = "nodeInvocationLocalIndex"
        case .invocationSubgroup:
            name = "nodeInvocationSubgroupIndex"
        case .draw:
            name = "uint(0)"
        }
        return builder.format(name, from: "uint", to: outputType)
    }
}

/// The vertex index builtin.
@MainActor
public let vertexIndex: IndexNode = IndexNode(.vertex)
/// The instance or compute invocation index builtin.
@MainActor
public let instanceIndex: IndexNode = IndexNode(.instance)
/// The subgroup index builtin.
@MainActor
public let subgroupIndex: IndexNode = IndexNode(.subgroup)
/// The workgroup-local invocation index builtin.
@MainActor
public let invocationLocalIndex: IndexNode = IndexNode(.invocationLocal)
/// The subgroup-local invocation index builtin.
@MainActor
public let invocationSubgroupIndex: IndexNode = IndexNode(.invocationSubgroup)
/// The draw call index builtin.
@MainActor
public let drawIndex: IndexNode = IndexNode(.draw)

/// Returns the bitwise complement of a node.
@MainActor
public func bitNot(_ node: Node) -> Node {
    node.bitNot()
}

/// Shifts a node left by a shift amount.
@MainActor
public func shiftLeft(_ node: Node, _ shift: Node) -> Node {
    node.shiftLeft(shift)
}

/// Shifts a node right by a shift amount.
@MainActor
public func shiftRight(_ node: Node, _ shift: Node) -> Node {
    node.shiftRight(shift)
}

// MARK: - Subgroup functions

/// Represents a subgroup or warp intrinsic.
///
/// ```js
/// const sum = subgroupAdd( value );
/// ```
///
/// ```swift
/// let sum = subgroupAdd(value)
/// ```
@MainActor
public final class SubgroupFunctionNode: Node {
    /// The subgroup method name.
    public let method: String
    /// The first argument, when present.
    public let aNode: Node?
    /// The second argument, when present.
    public let bNode: Node?

    /// Creates a subgroup function node.
    public init(_ method: String, _ aNode: Node? = nil, _ bNode: Node? = nil) {
        self.method = method
        self.aNode = aNode
        self.bNode = bNode
        super.init()
    }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    override public func childNodes() -> [Node] {
        (aNode.map { [$0] } ?? []) + (bNode.map { [$0] } ?? [])
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        switch method {
        case Self.subgroupElect, Self.subgroupAll, Self.subgroupAny:
            return "bool"
        case Self.subgroupBallot:
            return "uvec4"
        default:
            return aNode?.getNodeType(builder) ?? "float"
        }
    }

    /// The subgroup elect method name.
    public static let subgroupElect = "subgroupElect"
    /// The subgroup ballot method name.
    public static let subgroupBallot = "subgroupBallot"
    /// The subgroup add method name.
    public static let subgroupAdd = "subgroupAdd"
    /// The subgroup inclusive add method name.
    public static let subgroupInclusiveAdd = "subgroupInclusiveAdd"
    /// The subgroup exclusive add method name.
    public static let subgroupExclusiveAdd = "subgroupExclusiveAdd"
    /// The subgroup multiply method name.
    public static let subgroupMul = "subgroupMul"
    /// The subgroup inclusive multiply method name.
    public static let subgroupInclusiveMul = "subgroupInclusiveMul"
    /// The subgroup exclusive multiply method name.
    public static let subgroupExclusiveMul = "subgroupExclusiveMul"
    /// The subgroup bitwise and method name.
    public static let subgroupAnd = "subgroupAnd"
    /// The subgroup bitwise or method name.
    public static let subgroupOr = "subgroupOr"
    /// The subgroup bitwise xor method name.
    public static let subgroupXor = "subgroupXor"
    /// The subgroup minimum method name.
    public static let subgroupMin = "subgroupMin"
    /// The subgroup maximum method name.
    public static let subgroupMax = "subgroupMax"
    /// The subgroup all method name.
    public static let subgroupAll = "subgroupAll"
    /// The subgroup any method name.
    public static let subgroupAny = "subgroupAny"
    /// The subgroup broadcast first method name.
    public static let subgroupBroadcastFirst = "subgroupBroadcastFirst"
    /// The subgroup broadcast method name.
    public static let subgroupBroadcast = "subgroupBroadcast"
    /// The subgroup shuffle method name.
    public static let subgroupShuffle = "subgroupShuffle"
    /// The subgroup shuffle xor method name.
    public static let subgroupShuffleXor = "subgroupShuffleXor"
    /// The subgroup shuffle up method name.
    public static let subgroupShuffleUp = "subgroupShuffleUp"
    /// The subgroup shuffle down method name.
    public static let subgroupShuffleDown = "subgroupShuffleDown"

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let type = getNodeType(builder)
        let a = aNode.map { builder.build($0, type) }
        let b = bNode
        let snippet: String
        switch method {
        case Self.subgroupElect:
            snippet = "(nodeInvocationSubgroupIndex == 0u)"
        case Self.subgroupBallot:
            snippet =
                "uint4(uint(simd_ballot(\(builder.build(aNode!, "bool"))).operator simd_vote::vote_t()), 0u, 0u, 0u)"
        case Self.subgroupAdd:
            snippet = "simd_sum(\(a ?? "0"))"
        case Self.subgroupInclusiveAdd:
            snippet = "simd_prefix_inclusive_sum(\(a ?? "0"))"
        case Self.subgroupExclusiveAdd:
            snippet = "simd_prefix_exclusive_sum(\(a ?? "0"))"
        case Self.subgroupMul:
            snippet = "simd_product(\(a ?? "1"))"
        case Self.subgroupInclusiveMul:
            snippet = "simd_prefix_inclusive_product(\(a ?? "1"))"
        case Self.subgroupExclusiveMul:
            snippet = "simd_prefix_exclusive_product(\(a ?? "1"))"
        case Self.subgroupMin:
            snippet = "simd_min(\(a ?? "0"))"
        case Self.subgroupMax:
            snippet = "simd_max(\(a ?? "0"))"
        case Self.subgroupAnd:
            snippet = "simd_and(\(a ?? "0"))"
        case Self.subgroupOr:
            snippet = "simd_or(\(a ?? "0"))"
        case Self.subgroupXor:
            snippet = "simd_xor(\(a ?? "0"))"
        case Self.subgroupAll:
            let pred = builder.build(aNode!, "bool")
            return builder.format("simd_all(\(pred))", from: "bool", to: outputType)
        case Self.subgroupAny:
            let pred = builder.build(aNode!, "bool")
            return builder.format("simd_any(\(pred))", from: "bool", to: outputType)
        case Self.subgroupBroadcastFirst:
            snippet = "simd_broadcast_first(\(a ?? "0"))"
        case Self.subgroupBroadcast, Self.subgroupShuffle:
            let lane = b.map { builder.build($0, "uint") } ?? "0u"
            let function = method == Self.subgroupBroadcast ? "simd_broadcast" : "simd_shuffle"
            snippet = "\(function)(\(a ?? "0"), ushort(\(lane)))"
        case Self.subgroupShuffleXor, Self.subgroupShuffleUp, Self.subgroupShuffleDown:
            let amount = b.map { builder.build($0, "uint") } ?? "0u"
            let function: String
            switch method {
            case Self.subgroupShuffleXor: function = "simd_shuffle_xor"
            case Self.subgroupShuffleUp: function = "simd_shuffle_up"
            default: function = "simd_shuffle_down"
            }
            snippet = "\(function)(\(a ?? "0"), ushort(\(amount)))"
        default:
            snippet = "\(method)(\(a ?? "0"))"
        }
        return builder.format(snippet, from: type, to: outputType)
    }
}

/// Returns true when the current invocation is the first active lane in its subgroup.
@MainActor
public func subgroupElect() -> SubgroupFunctionNode {
    SubgroupFunctionNode(SubgroupFunctionNode.subgroupElect)
}

/// Returns a four-word ballot mask of a subgroup predicate.
@MainActor
public func subgroupBallot(_ predicate: Node) -> SubgroupFunctionNode {
    SubgroupFunctionNode(SubgroupFunctionNode.subgroupBallot, predicate)
}

/// Reduces a value by addition across a subgroup.
@MainActor
public func subgroupAdd(_ value: Node) -> SubgroupFunctionNode {
    SubgroupFunctionNode(SubgroupFunctionNode.subgroupAdd, value)
}

/// Computes an inclusive prefix sum across a subgroup.
@MainActor
public func subgroupInclusiveAdd(_ value: Node) -> SubgroupFunctionNode {
    SubgroupFunctionNode(SubgroupFunctionNode.subgroupInclusiveAdd, value)
}

/// Computes an exclusive prefix sum across a subgroup.
@MainActor
public func subgroupExclusiveAdd(_ value: Node) -> SubgroupFunctionNode {
    SubgroupFunctionNode(SubgroupFunctionNode.subgroupExclusiveAdd, value)
}

/// Reduces a value by multiplication across a subgroup.
@MainActor
public func subgroupMul(_ value: Node) -> SubgroupFunctionNode {
    SubgroupFunctionNode(SubgroupFunctionNode.subgroupMul, value)
}

/// Computes an inclusive prefix product across a subgroup.
@MainActor
public func subgroupInclusiveMul(_ value: Node) -> SubgroupFunctionNode {
    SubgroupFunctionNode(SubgroupFunctionNode.subgroupInclusiveMul, value)
}

/// Computes an exclusive prefix product across a subgroup.
@MainActor
public func subgroupExclusiveMul(_ value: Node) -> SubgroupFunctionNode {
    SubgroupFunctionNode(SubgroupFunctionNode.subgroupExclusiveMul, value)
}

/// Reduces values by bitwise and across a subgroup.
@MainActor
public func subgroupAnd(_ value: Node) -> SubgroupFunctionNode {
    SubgroupFunctionNode(SubgroupFunctionNode.subgroupAnd, value)
}

/// Reduces values by bitwise or across a subgroup.
@MainActor
public func subgroupOr(_ value: Node) -> SubgroupFunctionNode {
    SubgroupFunctionNode(SubgroupFunctionNode.subgroupOr, value)
}

/// Reduces values by bitwise xor across a subgroup.
@MainActor
public func subgroupXor(_ value: Node) -> SubgroupFunctionNode {
    SubgroupFunctionNode(SubgroupFunctionNode.subgroupXor, value)
}

/// Returns the minimum value across a subgroup.
@MainActor
public func subgroupMin(_ value: Node) -> SubgroupFunctionNode {
    SubgroupFunctionNode(SubgroupFunctionNode.subgroupMin, value)
}

/// Returns the maximum value across a subgroup.
@MainActor
public func subgroupMax(_ value: Node) -> SubgroupFunctionNode {
    SubgroupFunctionNode(SubgroupFunctionNode.subgroupMax, value)
}

/// Returns true when a predicate is true for every active lane in a subgroup.
@MainActor
public func subgroupAll(_ predicate: Node) -> SubgroupFunctionNode {
    SubgroupFunctionNode(SubgroupFunctionNode.subgroupAll, predicate)
}

/// Returns true when a predicate is true for any active lane in a subgroup.
@MainActor
public func subgroupAny(_ predicate: Node) -> SubgroupFunctionNode {
    SubgroupFunctionNode(SubgroupFunctionNode.subgroupAny, predicate)
}

/// Broadcasts a value from the first active lane in a subgroup.
@MainActor
public func subgroupBroadcastFirst(_ value: Node) -> SubgroupFunctionNode {
    SubgroupFunctionNode(SubgroupFunctionNode.subgroupBroadcastFirst, value)
}

/// Broadcasts a value from a specific lane in a subgroup.
@MainActor
public func subgroupBroadcast(_ value: Node, _ lane: Node) -> SubgroupFunctionNode {
    SubgroupFunctionNode(SubgroupFunctionNode.subgroupBroadcast, value, lane)
}

/// Reads a value from a specific lane in a subgroup.
@MainActor
public func subgroupShuffle(_ value: Node, _ lane: Node) -> SubgroupFunctionNode {
    SubgroupFunctionNode(SubgroupFunctionNode.subgroupShuffle, value, lane)
}

/// Reads a value from a lane selected by xoring the current lane with a mask.
@MainActor
public func subgroupShuffleXor(_ value: Node, _ mask: Node) -> SubgroupFunctionNode {
    SubgroupFunctionNode(SubgroupFunctionNode.subgroupShuffleXor, value, mask)
}

/// Reads a value from a lower lane selected by subtracting a delta.
@MainActor
public func subgroupShuffleUp(_ value: Node, _ delta: Node) -> SubgroupFunctionNode {
    SubgroupFunctionNode(SubgroupFunctionNode.subgroupShuffleUp, value, delta)
}

/// Reads a value from a higher lane selected by adding a delta.
@MainActor
public func subgroupShuffleDown(_ value: Node, _ delta: Node) -> SubgroupFunctionNode {
    SubgroupFunctionNode(SubgroupFunctionNode.subgroupShuffleDown, value, delta)
}
