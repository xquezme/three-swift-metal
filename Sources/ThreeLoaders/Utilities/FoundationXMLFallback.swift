#if os(iOS) || os(tvOS) || os(visionOS)
    import Foundation

    /// Node kind values for the native XML node fallback.
    public enum XMLNodeKind: Sendable, Equatable {
        /// An element node.
        case element
        /// A text node.
        case text
        /// A CDATA node.
        case cdata
        /// A comment node.
        case comment
        /// Any other XML node.
        case other
    }

    /// Minimal XML node used when FoundationXML is unavailable.
    public class XMLNode {
        /// The element name, or nil for non-element nodes.
        public var name: String?
        private var storedStringValue: String?
        /// The textual content of the node.
        public var stringValue: String? {
            get {
                guard kind == .element else { return storedStringValue }
                let text = (children ?? []).compactMap { $0.stringValue }.joined()
                return text.isEmpty ? storedStringValue : text
            }
            set { storedStringValue = newValue }
        }
        /// The child nodes.
        public var children: [XMLNode]?
        /// The node kind.
        public var kind: XMLNodeKind = .element
        /// The attribute nodes when this node is an element.
        public var attributes: [XMLNode] = []
        /// The parent node, if any.
        public weak var parent: XMLNode?

        /// Creates an empty node.
        public init() {}

        /// Returns the attribute node with the given name.
        public func attribute(forName name: String) -> XMLNode? {
            attributes.first { $0.name == name }
        }

        /// Returns direct element children with the given name.
        public func elements(forName name: String) -> [XMLNode] {
            (children ?? []).filter { $0.kind == .element && $0.name == name }
        }

        /// Creates an attribute node.
        public static func attribute(withName name: String, stringValue value: String) -> Any {
            let node = XMLNode()
            node.kind = .other
            node.name = name
            node.stringValue = value
            return node
        }

        /// Appends an attribute node to this element.
        public func addAttribute(_ attribute: XMLNode) {
            attributes.append(attribute)
        }
    }

    /// Minimal XML element used when FoundationXML is unavailable.
    public final class XMLElement: XMLNode {
        /// Creates an element with a name.
        public init(name: String) {
            super.init()
            self.name = name
            self.kind = .element
        }
    }

    private final class XMLFallbackBuilder: NSObject, XMLParserDelegate {
        let root = XMLNode()
        var stack: [XMLNode] = []

        func parser(
            _ parser: XMLParser,
            didStartElement elementName: String,
            namespaceURI: String?,
            qualifiedName qName: String?,
            attributes attributeDict: [String: String] = [:],
        ) {
            let node = XMLElement(name: elementName)
            for (key, value) in attributeDict {
                if let attribute = XMLNode.attribute(withName: key, stringValue: value) as? XMLNode {
                    node.addAttribute(attribute)
                }
            }
            if let parent = stack.last {
                node.parent = parent
                parent.children = (parent.children ?? []) + [node]
            } else {
                root.children = (root.children ?? []) + [node]
            }
            stack.append(node)
        }

        func parser(
            _ parser: XMLParser,
            didEndElement elementName: String,
            namespaceURI: String?,
            qualifiedName qName: String?,
        ) {
            _ = stack.popLast()
        }

        func parser(_ parser: XMLParser, foundCharacters string: String) {
            guard let current = stack.last else { return }
            let text = XMLNode()
            text.kind = .text
            text.stringValue = string
            current.children = (current.children ?? []) + [text]
        }
    }

    /// Minimal XML document used when FoundationXML is unavailable.
    public final class XMLDocument: XMLNode {
        /// Returns the first element child of the document.
        public func rootElement() -> XMLElement? {
            (children ?? []).first { $0 is XMLElement } as? XMLElement
        }
        /// Parses an XML string.
        public init(xmlString: String, options: [Any] = []) throws {
            super.init()
            guard let data = xmlString.data(using: .utf8) else {
                throw NSError(
                    domain: "FoundationXMLFallback",
                    code: 1,
                    userInfo: [NSLocalizedDescriptionKey: "Invalid XML encoding."],
                )
            }
            let parser = XMLParser(data: data)
            let builder = XMLFallbackBuilder()
            parser.delegate = builder
            guard parser.parse() else {
                throw parser.parserError
                    ?? NSError(
                        domain: "FoundationXMLFallback",
                        code: 2,
                        userInfo: [NSLocalizedDescriptionKey: "XML parse failed."],
                    )
            }
            children = builder.root.children
            kind = .element
        }
    }
#endif
