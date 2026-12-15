import CoreGraphics
import Foundation
import ThreeNodes

/// Objective-C facade for StorageBufferAttribute.
@MainActor @objc(TSWStorageBufferAttribute) public final class TSWStorageBufferAttribute: NSObject {
    public let attribute: StorageBufferAttribute
    public init(_ attribute: StorageBufferAttribute) { self.attribute = attribute }
    @objc public init(count: Int, itemSize: Int) {
        attribute = StorageBufferAttribute(count: count, itemSize: itemSize)
    }
    @objc public var count: Int { attribute.count }
    @objc public var itemSize: Int { attribute.itemSize }
    @objc public var elementType: String { attribute.elementType }
    @objc public var byteStride: Int { attribute.byteStride }
    @objc public var version: Int { attribute.version }
    @objc public func uint32Values() -> [UInt32] { attribute.uint32Values() }
    @objc public func int32Values() -> [Int32] { attribute.int32Values() }
    @objc public func float32Values() -> [CGFloat] { attribute.float32Values() }
}

/// Objective-C facade for StorageBufferNode.
@MainActor @objc(TSWStorageBufferNode) public final class TSWStorageBufferNode: NSObject {
    public let node: StorageBufferNode
    public init(_ node: StorageBufferNode) { self.node = node }
    @objc public init(count: Int, type: String) {
        node = StorageBufferNode(count: count, type: type)
    }
    @objc public var value: TSWStorageBufferAttribute { TSWStorageBufferAttribute(node.value) }
    @objc public var bufferType: String { node.bufferType }
    @objc public var bufferCount: Int { node.bufferCount }
    @objc public var isAtomic: Bool { node.isAtomic }
    @objc public var isStorageBufferNode: Bool { true }
    @objc public func toAtomic() -> TSWStorageBufferNode {
        node.toAtomic()
        return self
    }
    @objc public func toReadOnly() -> TSWStorageBufferNode {
        node.toReadOnly()
        return self
    }
    @objc public func element(index: Int) -> TSWStorageArrayElementNode {
        TSWStorageArrayElementNode(node.element(index))
    }
}

/// Objective-C facade for StorageArrayElementNode.
@MainActor @objc(TSWStorageArrayElementNode) public final class TSWStorageArrayElementNode: NSObject {
    public let node: StorageArrayElementNode
    public init(_ node: StorageArrayElementNode) { self.node = node }
    @objc public var storageBufferNode: TSWStorageBufferNode { TSWStorageBufferNode(node.storageBufferNode) }
    @objc public var isStorageArrayElementNode: Bool { true }
}

/// Objective-C facade for StorageTexture.
@MainActor @objc(TSWStorageTexture) public final class TSWStorageTexture: NSObject {
    public let texture: StorageTexture
    public init(_ texture: StorageTexture) { self.texture = texture }
    @objc public init(width: Int, height: Int) {
        texture = StorageTexture(width: width, height: height)
    }
    @objc public var storageWidth: Int { texture.storageWidth }
    @objc public var storageHeight: Int { texture.storageHeight }
    @objc public var isStorageTexture: Bool { true }
    @objc public var texels: [CGFloat] { texture.texels }
}

/// Objective-C facade for StorageTextureNode.
@MainActor @objc(TSWStorageTextureNode) public final class TSWStorageTextureNode: NSObject {
    public let node: StorageTextureNode
    public init(_ node: StorageTextureNode) { self.node = node }
    @objc public var isStorageTextureNode: Bool { true }
    @objc public var mipLevel: Int { node.mipLevel }
    @objc public func toReadWrite() -> TSWStorageTextureNode {
        node.toReadWrite()
        return self
    }
    @objc public func toReadOnly() -> TSWStorageTextureNode {
        node.toReadOnly()
        return self
    }
    @objc public func toWriteOnly() -> TSWStorageTextureNode {
        node.toWriteOnly()
        return self
    }
    @objc public func setSampler(_ enabled: Bool) -> TSWStorageTextureNode {
        node.setSampler(enabled)
        return self
    }
}

/// Objective-C facade for WorkgroupInfoNode.
@MainActor @objc(TSWWorkgroupInfoNode) public final class TSWWorkgroupInfoNode: NSObject {
    public let node: WorkgroupInfoNode
    public init(_ node: WorkgroupInfoNode) { self.node = node }
    @objc public init(type: String, count: Int) {
        node = WorkgroupInfoNode(scope: "workgroup", bufferType: type, bufferCount: count)
    }
    @objc public var bufferType: String { node.bufferType }
    @objc public var bufferCount: Int { node.bufferCount }
    @objc public var isAtomic: Bool { node.isAtomic }
    @objc public var isWorkgroupInfoNode: Bool { true }
    @objc public func toAtomic() -> TSWWorkgroupInfoNode {
        node.toAtomic()
        return self
    }
    @objc public func setName(_ name: String) -> TSWWorkgroupInfoNode {
        node.setName(name)
        return self
    }
    @objc public func element(index: Int) -> TSWWorkgroupInfoElementNode {
        TSWWorkgroupInfoElementNode(node.element(index))
    }
}

/// Objective-C facade for WorkgroupInfoElementNode.
@MainActor @objc(TSWWorkgroupInfoElementNode) public final class TSWWorkgroupInfoElementNode: NSObject {
    public let node: WorkgroupInfoElementNode
    public init(_ node: WorkgroupInfoElementNode) { self.node = node }
    @objc public var workgroupInfoNode: TSWWorkgroupInfoNode { TSWWorkgroupInfoNode(node.workgroupInfoNode) }
    @objc public var isWorkgroupInfoElementNode: Bool { true }
}

/// Objective-C facade for AtomicFunctionNode.
@MainActor @objc(TSWAtomicFunctionNode) public final class TSWAtomicFunctionNode: NSObject {
    public let node: AtomicFunctionNode
    public init(_ node: AtomicFunctionNode) { self.node = node }
    @objc public var method: String { node.method }
    @objc public var isAtomicFunctionNode: Bool { true }
}

/// Objective-C facade for BarrierNode.
@MainActor @objc(TSWBarrierNode) public final class TSWBarrierNode: NSObject {
    public let node: BarrierNode
    public init(_ node: BarrierNode) { self.node = node }
    @objc public init(scope: String) { node = BarrierNode(scope) }
    @objc public var scope: String { node.scope }
    @objc public var isBarrierNode: Bool { true }
}

/// Objective-C facade for ComputeBuiltinNode.
@MainActor @objc(TSWComputeBuiltinNode) public final class TSWComputeBuiltinNode: NSObject {
    public let node: ComputeBuiltinNode
    public init(_ node: ComputeBuiltinNode) { self.node = node }
    @objc public init(builtinName: String, nodeType: String) {
        node = ComputeBuiltinNode(builtinName, nodeType)
    }
    @objc public var builtinName: String { node.builtinName }
    @objc public func getBuiltinName() -> String { node.getBuiltinName() }
}

/// Objective-C facade for IndexNode.
@MainActor @objc(TSWIndexNode) public final class TSWIndexNode: NSObject {
    public let node: IndexNode
    public init(_ node: IndexNode) { self.node = node }
    @objc public init(scope: String) {
        node = IndexNode(IndexNode.Scope(rawValue: scope) ?? .instance)
    }
    @objc public var scope: String { node.scope.rawValue }
}

/// Objective-C facade for SubgroupFunctionNode.
@MainActor @objc(TSWSubgroupFunctionNode) public final class TSWSubgroupFunctionNode: NSObject {
    public let node: SubgroupFunctionNode
    public init(_ node: SubgroupFunctionNode) { self.node = node }
    @objc public var method: String { node.method }
}

/// Objective-C facade for ComputeNodeError.
@MainActor @objc(TSWComputeNodeError) public final class TSWComputeNodeError: NSObject {
    public let message: String
    public init(message: String) { self.message = message }
    @objc public var errorDescription: String { message }
}

/// Objective-C facade for ComputeBindingDescription.
@MainActor @objc(TSWComputeBindingDescription) public final class TSWComputeBindingDescription: NSObject {
    public let descriptionValue: ComputeBindingDescription
    public init(_ description: ComputeBindingDescription) { self.descriptionValue = description }
    @objc public var name: String { descriptionValue.name }
    @objc public var index: Int { descriptionValue.index }
    @objc public var kind: String { descriptionValue.kind }
}

/// Objective-C facade for NodeComputeStorageBufferBinding.
@MainActor @objc(TSWNodeComputeStorageBufferBinding) public final class TSWNodeComputeStorageBufferBinding: NSObject {
    public let binding: NodeComputeStorageBufferBinding
    public init(_ binding: NodeComputeStorageBufferBinding) { self.binding = binding }
    @objc public var name: String { binding.name }
    @objc public var index: Int { binding.index }
    @objc public var elementType: String { binding.elementType }
    @objc public var isAtomic: Bool { binding.isAtomic }
    @objc public var node: TSWStorageBufferNode { TSWStorageBufferNode(binding.node) }
}

/// Objective-C facade for NodeComputeStorageTextureBinding.
@MainActor @objc(TSWNodeComputeStorageTextureBinding) public final class TSWNodeComputeStorageTextureBinding: NSObject {
    public let binding: NodeComputeStorageTextureBinding
    public init(_ binding: NodeComputeStorageTextureBinding) { self.binding = binding }
    @objc public var name: String { binding.name }
    @objc public var index: Int { binding.index }
    @objc public var access: String { binding.access }
    @objc public var node: TSWStorageTextureNode { TSWStorageTextureNode(binding.node) }
}

/// Objective-C facade for NodeComputeProgram.
@MainActor @objc(TSWNodeComputeProgram) public final class TSWNodeComputeProgram: NSObject {
    public let program: NodeComputeProgram
    public init(_ program: NodeComputeProgram) { self.program = program }
    @objc public var source: String { program.source }
    @objc public var functionName: String { program.functionName }
    @objc public var workgroupSize: [Int] { program.workgroupSize }
    @objc public var dispatchSize: [Int] { program.dispatchSize }
    @objc public var gridSize: [Int] { program.gridSize }
    @objc public var usesSubgroups: Bool { program.usesSubgroups }
    @objc public var storageBuffers: [TSWNodeComputeStorageBufferBinding] {
        program.storageBuffers.map { TSWNodeComputeStorageBufferBinding($0) }
    }
    @objc public var storageTextures: [TSWNodeComputeStorageTextureBinding] {
        program.storageTextures.map { TSWNodeComputeStorageTextureBinding($0) }
    }
}

/// Objective-C facade for ComputeNode.
@MainActor @objc(TSWComputeNode) public final class TSWComputeNode: NSObject {
    public let node: ComputeNode
    public init(_ node: ComputeNode) { self.node = node }
    @objc public var isComputeNode: Bool { true }
    @objc public var workgroupSize: [Int] { node.workgroupSize }
    @objc public var dispatchSize: [Int] { node.dispatchWorkgroups }
    @objc public var gridSize: [Int] { node.gridSize }
    @objc public var name: String { node.name }
    @objc public func setName(_ name: String) -> TSWComputeNode {
        node.setName(name)
        return self
    }
    @objc public func buildProgram() -> TSWNodeComputeProgram? {
        (try? node.buildComputeProgram()).map { TSWNodeComputeProgram($0) }
    }
    @objc public func executeOnCPU() -> Bool {
        do {
            try node.executeCPU()
            return true
        } catch {
            return false
        }
    }
}

/// Objective-C facade for ComputeCPUExecutor.
@MainActor @objc(TSWComputeCPUExecutor) public final class TSWComputeCPUExecutor: NSObject {
    @objc public static func execute(_ node: TSWComputeNode) -> Bool {
        do {
            try node.node.executeCPU()
            return true
        } catch {
            return false
        }
    }
}

@MainActor
extension TSWRenderer {
    @objc(computeNode:) public func compute(_ node: TSWComputeNode) -> Bool {
        do {
            try renderer.compute(node.node)
            return true
        } catch {
            return false
        }
    }
}
