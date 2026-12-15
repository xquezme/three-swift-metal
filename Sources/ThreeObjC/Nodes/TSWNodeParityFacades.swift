import Foundation
import ThreeNodes

/// Objective-C facade for ArrayNode.
@MainActor @objc(TSWArrayNode) public final class TSWArrayNode: NSObject {
    public let node: ArrayNode
    public init(_ node: ArrayNode) { self.node = node }
    @objc public var count: Int { node.count }
    @objc public var isArrayNode: Bool { true }
}

/// Objective-C facade for ArrayElementNode.
@MainActor @objc(TSWArrayElementNode) public final class TSWArrayElementNode: NSObject {
    public let node: ArrayElementNode
    public init(_ node: ArrayElementNode) { self.node = node }
    @objc public var isArrayElementNode: Bool { true }
}

/// Objective-C facade for BitcastNode.
@MainActor @objc(TSWBitcastNode) public final class TSWBitcastNode: NSObject {
    public let node: BitcastNode
    public init(_ node: BitcastNode) { self.node = node }
    @objc public var conversionType: String { node.conversionType }
    @objc public var isBitcastNode: Bool { true }
}

/// Objective-C facade for BitcountNode.
@MainActor @objc(TSWBitcountNode) public final class TSWBitcountNode: NSObject {
    public let node: BitcountNode
    public init(_ node: BitcountNode) { self.node = node }
    @objc public var method: String { node.method }
    @objc public var isBitcountNode: Bool { true }
}

/// Objective-C facade for MaterialReferenceNode.
@MainActor @objc(TSWMaterialReferenceNode) public final class TSWMaterialReferenceNode: NSObject {
    public let node: MaterialReferenceNode
    public init(_ node: MaterialReferenceNode) { self.node = node }
    @objc public var property: String { node.property }
    @objc public var uniformType: String { node.uniformType }
    @objc public var isMaterialReferenceNode: Bool { true }
}

/// Objective-C facade for NodeMaterialInstance.
@MainActor @objc(TSWNodeMaterialInstance) public final class TSWNodeMaterialInstance: NSObject {
    public let material: NodeMaterialInstance
    public init(_ material: NodeMaterialInstance) { self.material = material }
    @objc public var isNodeMaterialInstance: Bool { true }
    public var nodeMaterial: NodeMaterial { material.nodeMaterial }
    @objc public func clone() -> TSWNodeMaterialInstance { TSWNodeMaterialInstance(material.clone()) }
}

/// Objective-C facade for NodeMaterialInstanceError.
@MainActor @objc(TSWNodeMaterialInstanceError) public final class TSWNodeMaterialInstanceError: NSObject {
    public let message: String
    public init(message: String) { self.message = message }
    @objc public var errorDescription: String { message }
}

/// Objective-C facade for PackFloatNode.
@MainActor @objc(TSWPackFloatNode) public final class TSWPackFloatNode: NSObject {
    public let node: PackFloatNode
    public init(_ node: PackFloatNode) { self.node = node }
    @objc public var isPackFloatNode: Bool { true }
}

/// Objective-C facade for RotateNode.
@MainActor @objc(TSWRotateNode) public final class TSWRotateNode: NSObject {
    public let node: RotateNode
    public init(_ node: RotateNode) { self.node = node }
    @objc public var isRotateNode: Bool { true }
}

/// Objective-C facade for UnpackFloatNode.
@MainActor @objc(TSWUnpackFloatNode) public final class TSWUnpackFloatNode: NSObject {
    public let node: UnpackFloatNode
    public init(_ node: UnpackFloatNode) { self.node = node }
    @objc public var isUnpackFloatNode: Bool { true }
}

/// Objective-C facade for ViewportTextureNode.
@MainActor @objc(TSWViewportTextureNode) public class TSWViewportTextureNode: NSObject {
    public let node: ViewportTextureNode
    public init(_ node: ViewportTextureNode) { self.node = node }
    @objc public var generateMipmaps: Bool { node.generateMipmaps }
    @objc public var isOutputTextureNode: Bool { true }
}

/// Objective-C facade for ViewportDepthTextureNode.
@MainActor @objc(TSWViewportDepthTextureNode) public final class TSWViewportDepthTextureNode: TSWViewportTextureNode {
    public init(_ node: ViewportDepthTextureNode) { super.init(node) }
}
