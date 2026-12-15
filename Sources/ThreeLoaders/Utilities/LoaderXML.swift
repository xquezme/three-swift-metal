import Foundation

final class LoaderXMLNode {
    let name: String
    var attributes: [String: String]
    var children: [LoaderXMLNode] = []
    var text: String = ""

    init(name: String, attributes: [String: String] = [:]) {
        self.name = name
        self.attributes = attributes
    }

    func attribute(_ name: String) -> String? {
        if let value = attributes[name] { return value }
        if let match = attributes.first(where: { $0.key.lowercased() == name.lowercased() }) {
            return match.value
        }
        return nil
    }

    var textContent: String {
        var result = text
        for child in children {
            result += child.textContent
        }
        return result
    }

    var trimmedText: String {
        textContent.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func child(_ name: String) -> LoaderXMLNode? {
        children.first { $0.name == name }
    }

    func childIgnoringCase(_ name: String) -> LoaderXMLNode? {
        let lowered = name.lowercased()
        return children.first { $0.name.lowercased() == lowered }
    }

    func children(named name: String) -> [LoaderXMLNode] {
        children.filter { $0.name == name }
    }

    func childrenIgnoringCase(_ name: String) -> [LoaderXMLNode] {
        let lowered = name.lowercased()
        return children.filter { $0.name.lowercased() == lowered }
    }

    func descendants(named name: String) -> [LoaderXMLNode] {
        var result: [LoaderXMLNode] = []
        for child in children {
            if child.name == name { result.append(child) }
            result.append(contentsOf: child.descendants(named: name))
        }
        return result
    }

    func descendantsIgnoringCase(_ name: String) -> [LoaderXMLNode] {
        let lowered = name.lowercased()
        var result: [LoaderXMLNode] = []
        for child in children {
            if child.name.lowercased() == lowered { result.append(child) }
            result.append(contentsOf: child.descendantsIgnoringCase(name))
        }
        return result
    }

    func descendants(matching predicate: (LoaderXMLNode) -> Bool) -> [LoaderXMLNode] {
        var result: [LoaderXMLNode] = []
        for child in children {
            if predicate(child) { result.append(child) }
            result.append(contentsOf: child.descendants(matching: predicate))
        }
        return result
    }
}

private final class LoaderXMLBuilder: NSObject, XMLParserDelegate {
    let root = LoaderXMLNode(name: "#document")
    var stack: [LoaderXMLNode]
    var failure: String?

    override init() {
        stack = []
        super.init()
        stack = [root]
    }

    func parser(
        _ parser: XMLParser,
        didStartElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?,
        attributes attributeDict: [String: String] = [:],
    ) {
        let node = LoaderXMLNode(name: elementName, attributes: attributeDict)
        stack[stack.count - 1].children.append(node)
        stack.append(node)
    }

    func parser(
        _ parser: XMLParser,
        didEndElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?,
    ) {
        if stack.count > 1 {
            stack.removeLast()
        }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        stack[stack.count - 1].text += string
    }

    func parser(_ parser: XMLParser, foundCDATA CDATABlock: Data) {
        stack[stack.count - 1].text += String(decoding: CDATABlock, as: UTF8.self)
    }

    func parser(_ parser: XMLParser, parseErrorOccurred parseError: Error) {
        failure = parseError.localizedDescription
    }
}

func parseLoaderXML(_ data: Data, loader: String) throws -> LoaderXMLNode {
    let parser = XMLParser(data: data)
    let builder = LoaderXMLBuilder()
    parser.delegate = builder
    parser.shouldProcessNamespaces = false
    guard parser.parse(), builder.failure == nil else {
        throw LoaderError(
            "\(loader): Unable to parse XML: \(builder.failure ?? parser.parserError?.localizedDescription ?? "unknown error")."
        )
    }
    guard let root = builder.root.children.first else {
        throw LoaderError("\(loader): XML document has no root element.")
    }
    return root
}
