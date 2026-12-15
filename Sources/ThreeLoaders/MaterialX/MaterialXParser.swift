import Foundation

/// XML element node consumed by the MaterialX parser helpers.
@MainActor
public final class MaterialXXMLNode {
    /// The XML element name.
    public let element: String
    /// The XML attributes.
    public let attributes: [String: String]
    /// Child nodes in document order.
    public var children: [MaterialXXMLNode] = []
    /// Mesh/document path assigned by the document parser.
    public var nodePath: String

    public init(element: String, attributes: [String: String] = [:], nodePath: String = "") {
        self.element = element
        self.attributes = attributes
        self.nodePath = nodePath
    }

    /// Returns an attribute value by name.
    public func getAttribute(_ name: String) -> String? {
        attributes[name]
    }

    /// Appends a child node.
    public func add(_ child: MaterialXXMLNode) {
        children.append(child)
    }
}

@MainActor
private final class MaterialXXMLTreeBuilder: NSObject, XMLParserDelegate {
    var root: MaterialXXMLNode?
    private var stack: [MaterialXXMLNode] = []

    nonisolated func parser(
        _ parser: XMLParser,
        didStartElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?,
        attributes attributeDict: [String: String] = [:],
    ) {
        MainActor.assumeIsolated {
            let node = MaterialXXMLNode(element: elementName, attributes: attributeDict)
            if let parent = stack.last {
                parent.add(node)
            } else {
                root = node
            }
            stack.append(node)
        }
    }

    nonisolated func parser(
        _ parser: XMLParser,
        didEndElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?,
    ) {
        MainActor.assumeIsolated {
            _ = stack.popLast()
        }
    }
}

/// Parses an XML node and its descendants using MaterialX node callbacks.
///
/// ```js
/// const node = parseMaterialXNodeTree( rootXML, createNode, addNode );
/// ```
///
/// ```swift
/// let node = parseMaterialXNodeTree(root) { xml, path in MaterialXXMLNode(element: xml.element, nodePath: path) } addNode: { _ in }
/// ```
@MainActor
public func parseMaterialXNodeTree(
    _ nodeXML: MaterialXXMLNode,
    createNode: (MaterialXXMLNode, String) -> MaterialXXMLNode,
    addNode: (MaterialXXMLNode) -> Void,
    nodePath: String = "",
) -> MaterialXXMLNode {
    let materialXNode = createNode(nodeXML, nodePath)
    if !materialXNode.nodePath.isEmpty {
        addNode(materialXNode)
    }
    for childNodeXML in nodeXML.children {
        let childMXNode = parseMaterialXNodeTree(
            childNodeXML,
            createNode: createNode,
            addNode: addNode,
            nodePath: materialXNode.nodePath,
        )
        materialXNode.add(childMXNode)
    }
    return materialXNode
}

/// Parses XML text into a MaterialX node tree.
///
/// ```js
/// const root = parseMaterialXText( text, createNode, addNode );
/// ```
///
/// ```swift
/// let root = try parseMaterialXText(text) { xml, path in MaterialXXMLNode(element: xml.element, nodePath: path) } addNode: { _ in }
/// ```
@MainActor
public func parseMaterialXText(
    _ text: String,
    createNode: (MaterialXXMLNode, String) -> MaterialXXMLNode,
    addNode: (MaterialXXMLNode) -> Void,
) throws -> MaterialXXMLNode {
    guard let data = text.data(using: .utf8) else {
        throw MaterialXParseError.invalidUTF8
    }
    let parser = XMLParser(data: data)
    let builder = MaterialXXMLTreeBuilder()
    parser.delegate = builder
    guard parser.parse(), let root = builder.root else {
        throw MaterialXParseError.invalidXML(parser.parserError?.localizedDescription ?? "Invalid MaterialX XML")
    }
    return parseMaterialXNodeTree(root, createNode: createNode, addNode: addNode)
}

/// Errors reported by the MaterialX XML parser helpers.
public enum MaterialXParseError: Error, Sendable, Equatable {
    case invalidUTF8
    case invalidXML(String)
}
