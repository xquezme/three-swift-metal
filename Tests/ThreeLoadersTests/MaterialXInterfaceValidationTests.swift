import Foundation
import Testing
import ThreeLoaders

@MainActor
@Suite("MaterialXInterfaceValidation")
struct MaterialXInterfaceValidationTests {
    private func input(_ name: String, _ type: String?, reference: String? = nil) -> MaterialXXMLNode {
        var attrs = ["name": name]
        if let type { attrs["type"] = type }
        if let reference { attrs["noderef"] = reference }
        return MaterialXXMLNode(element: "input", attributes: attrs)
    }

    @Test("Validates node inputs, types, references, and nested containers")
    func validation() {
        let root = MaterialXXMLNode(element: "materialx")
        let node = MaterialXXMLNode(element: "add", attributes: ["name": "add1", "nodedef": "ND_add_float"])
        node.add(input("in1", "float"))
        node.add(input("in2", "integer"))
        node.add(input("bad", "float"))
        node.add(input("in1", "color3"))
        node.add(input("in2", "color3", reference: "ND_color"))
        node.add(MaterialXXMLNode(element: "output", attributes: ["name": "out"]))
        root.add(node)
        let graph = MaterialXXMLNode(element: "nodegraph", attributes: ["name": "g"])
        let nested = MaterialXXMLNode(
            element: "multiply",
            attributes: ["name": "m", "nodedef": "ND_multiply_vector3FA"],
        )
        nested.add(input("in1", "vector3"))
        nested.add(input("in2", "float"))
        nested.add(input("extra", "float"))
        graph.add(nested)
        root.add(graph)
        let inputElement = MaterialXXMLNode(element: "input", attributes: ["name": "skip"])
        root.add(inputElement)

        let log = MaterialXLog()
        let validate = createStrictInterfaceValidator()
        validate(root, log)
        let codes = log.entries.map(\.code)
        #expect(codes.filter { $0 == "unknown-input" }.count == 2)
        #expect(codes.filter { $0 == "type-mismatch" }.count == 1)
        #expect(log.entries.contains { $0.nodeName == "add1" && $0.message.contains("bad") })
        #expect(log.entries.contains { $0.nodeName == "m" && $0.message.contains("extra") })
        #expect(log.errors.count == 3)
        #expect(log.warnings.isEmpty)
    }
}
