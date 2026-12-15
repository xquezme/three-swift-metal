import Testing
import ThreeLoaders

@MainActor
@Suite("MaterialXParser")
struct MaterialXParserTests {
    @Test("Parses MaterialX XML into node trees with callbacks")
    func parse() throws {
        let xml = """
            <materialx version="1.39">
              <node name="add" type="float">
                <input name="a" type="float" value="1"/>
                <input name="b" type="float" value="2"/>
              </node>
            </materialx>
            """
        var added: [String] = []
        let root = try parseMaterialXText(xml) { node, path in
            MaterialXXMLNode(
                element: node.element,
                attributes: node.attributes,
                nodePath: node.getAttribute("name").map { path.isEmpty ? $0 : path + "/" + $0 } ?? path,
            )
        } addNode: { node in
            added.append(node.nodePath)
        }
        #expect(root.element == "materialx")
        #expect(root.children.count == 1)
        let add = root.children[0]
        #expect(add.element == "node")
        #expect(add.getAttribute("type") == "float")
        #expect(add.children.count == 2)
        #expect(add.children[1].getAttribute("value") == "2")
        #expect(added == ["add", "add/a", "add/b"])
        let direct = parseMaterialXNodeTree(add) { node, path in
            MaterialXXMLNode(
                element: node.element,
                attributes: node.attributes,
                nodePath: path.isEmpty ? (node.getAttribute("name") ?? "") : path,
            )
        } addNode: { _ in
        }
        #expect(direct.element == "node")
        #expect(direct.children.count == 2)
        #expect(throws: MaterialXParseError.self) {
            try parseMaterialXText("<broken") { node, _ in
                MaterialXXMLNode(element: node.element)
            } addNode: { _ in
            }
        }
    }
}
