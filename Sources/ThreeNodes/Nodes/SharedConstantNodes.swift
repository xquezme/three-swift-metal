import CoreGraphics
import Foundation

private enum SharedConstantKey: Hashable {
    case bool(Bool)
    case uint(UInt)
    case float(CGFloat)
}

@MainActor
private enum SharedConstantCache {
    static var nodes: [SharedConstantKey: ConstNode] = [:]

    static func node(for key: SharedConstantKey, type: String, value: Any) -> ConstNode {
        if let existing = nodes[key] {
            return existing
        }
        let node = ConstNode(value, nodeType: type)
        node.assignable = false
        node.isWeak = false
        nodes[key] = node
        return node
    }

    static func isShared(_ node: ConstNode) -> Bool {
        nodes.values.contains { $0 === node }
    }
}

/// Returns a shared constant node for a primitive value.
@MainActor
public func nodeObject(_ value: Bool) -> ConstNode {
    SharedConstantCache.node(for: .bool(value), type: "bool", value: value)
}

/// Returns a shared constant node for a numeric value.
@MainActor
public func nodeObject(_ value: Int) -> ConstNode {
    SharedConstantCache.node(for: .float(CGFloat(value)), type: "float", value: CGFloat(value))
}

/// Returns a shared constant node for a float value.
@MainActor
public func nodeObject(_ value: CGFloat) -> ConstNode {
    SharedConstantCache.node(for: .float(value), type: "float", value: value)
}

/// Returns a shared constant node for an unsigned integer value.
@MainActor
public func nodeObject(_ value: UInt) -> ConstNode {
    SharedConstantCache.node(for: .uint(value), type: "uint", value: value)
}

/// Returns an existing node unchanged.
@MainActor
public func nodeObject(_ value: Node) -> Node {
    value
}

/// Returns an assignable constant node with an independent instance.
@MainActor
public func nodeObjectAssignable(_ value: Bool) -> ConstNode {
    ConstNode(value, nodeType: "bool").toAssignable()
}

/// Returns an assignable constant node with an independent instance.
@MainActor
public func nodeObjectAssignable(_ value: Int) -> ConstNode {
    ConstNode(CGFloat(value), nodeType: "float").toAssignable()
}

/// Returns an assignable constant node with an independent instance.
@MainActor
public func nodeObjectAssignable(_ value: CGFloat) -> ConstNode {
    ConstNode(value, nodeType: "float").toAssignable()
}

/// Returns an assignable constant node with an independent instance.
@MainActor
public func nodeObjectAssignable(_ value: UInt) -> ConstNode {
    ConstNode(value, nodeType: "uint").toAssignable()
}

/// Returns an assignable node, copying shared constants when needed.
@MainActor
public func nodeObjectAssignable(_ value: ConstNode) -> ConstNode {
    if SharedConstantCache.isShared(value) {
        let copy = ConstNode(value.value, nodeType: value.nodeType)
        copy.isWeak = value.isWeak
        copy.assignable = true
        return copy
    }
    value.assignable = true
    return value
}

/// Returns an assignable node, copying shared constants when needed.
@MainActor
public func nodeObjectAssignable(_ value: Node) -> Node {
    if let constant = value as? ConstNode {
        return nodeObjectAssignable(constant)
    }
    value.assignable = true
    return value
}
