import Foundation
import ThreeLoaders

/// Objective-C facade for XML nodes.
@MainActor
@objc(TSWXMLNode) public class TSWXMLNode: NSObject {
    /// The wrapped XML node.
    let node: XMLNode

    /// Creates an empty XML node.
    @objc public override init() {
        node = XMLNode()
        super.init()
    }

    /// Creates a facade around an XML node.
    public init(node: XMLNode) {
        self.node = node
        super.init()
    }

    /// The node name.
    @objc public var name: String? { node.name }

    /// The node string value.
    @objc public var stringValue: String? { node.stringValue }
}
