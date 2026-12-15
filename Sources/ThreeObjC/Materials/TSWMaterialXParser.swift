import Foundation
import ThreeSwift

@objc(TSWMaterialXXMLNode)
@MainActor
public final class TSWMaterialXXMLNode: NSObject {
    let value: MaterialXXMLNode
    public init(value: MaterialXXMLNode) {
        self.value = value
        super.init()
    }
    @objc(initWithElement:attributes:nodePath:) public init(
        element: String,
        attributes: [String: String],
        nodePath: String,
    ) {
        value = MaterialXXMLNode(element: element, attributes: attributes, nodePath: nodePath)
        super.init()
    }
    @objc public var element: String { value.element }
    @objc public var nodePath: String { value.nodePath }
    @objc public var attributes: [String: String] { value.attributes }
    @objc public var children: [TSWMaterialXXMLNode] { value.children.map(TSWMaterialXXMLNode.init(value:)) }
    @objc(getAttributeWithName:) public func getAttribute(_ name: String) -> String? { value.getAttribute(name) }
    @objc(addChild:) public func add(_ child: TSWMaterialXXMLNode) { value.add(child.value) }
}

@objc(TSWMaterialXParser)
@MainActor
public final class TSWMaterialXParser: NSObject {
    @objc(parseMaterialXText:error:) public static func parseText(_ text: String) throws -> TSWMaterialXXMLNode {
        let root = try parseMaterialXText(text) { node, path in
            MaterialXXMLNode(element: node.element, attributes: node.attributes, nodePath: path)
        } addNode: { _ in
        }
        return TSWMaterialXXMLNode(value: root)
    }
    @objc(validateInterfacesWithRoot:log:) public static func validateInterfaces(
        _ root: TSWMaterialXXMLNode,
        log: TSWMaterialXLog,
    ) {
        let validate = createStrictInterfaceValidator()
        validate(root.value, log.value)
    }
    @objc(parseMaterialXNodeTreeWithRoot:createNode:addNode:) public static func parseNodeTree(
        _ root: TSWMaterialXXMLNode,
        createNode: @escaping (TSWMaterialXXMLNode, String) -> TSWMaterialXXMLNode,
        addNode: @escaping (TSWMaterialXXMLNode) -> Void,
    ) -> TSWMaterialXXMLNode {
        let result = parseMaterialXNodeTree(
            root.value,
            createNode: { node, path in
                createNode(TSWMaterialXXMLNode(value: node), path).value
            },
            addNode: { node in
                addNode(TSWMaterialXXMLNode(value: node))
            },
        )
        return TSWMaterialXXMLNode(value: result)
    }
}
