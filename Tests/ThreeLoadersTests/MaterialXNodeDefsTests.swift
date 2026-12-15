import Foundation
import Testing
import ThreeLoaders

@MainActor
@Suite("MaterialXNodeDefs")
struct MaterialXNodeDefsTests {
    @Test("Indexes nodedef names by category and resolves explicit definitions")
    func explicit() {
        let addNames = getNodeDefNames("add")
        #expect(addNames.contains("ND_add_float"))
        #expect(getNodeDefNames("missing").isEmpty)
        let node = MaterialXXMLNode(element: "add", attributes: ["nodedef": "ND_add_vector3"])
        let def = resolveNodeDef(node)
        #expect(def?.name == "ND_add_vector3")
        #expect(def?.node == "add")
        #expect(def?.outputs["out"] == "vector3")
        #expect(def?.inputs["in1"]?.type == "vector3")
    }

    @Test("Resolves implicit, versioned, and exact input matches")
    func implicit() {
        let node = MaterialXXMLNode(element: "multiply", attributes: ["type": "vector3"])
        let input1 = MaterialXXMLNode(element: "input", attributes: ["name": "in1", "type": "vector3"])
        let input2 = MaterialXXMLNode(element: "input", attributes: ["name": "in2", "type": "vector3"])
        node.add(input1)
        node.add(input2)
        let def = resolveNodeDef(node)
        #expect(def?.node == "multiply")
        #expect(def?.outputs["out"] == "vector3")
        let versioned = MaterialXXMLNode(element: "add", attributes: ["type": "float", "version": "9.9"])
        #expect(resolveNodeDef(versioned) == nil || resolveNodeDef(versioned)?.node == "add")
        let custom = MaterialXNodeDef(
            name: "ND_custom",
            node: "custom",
            inputs: ["value": MaterialXNodeDefInput(type: "float")],
            outputs: ["out": "float"],
        )
        let explicit = MaterialXXMLNode(element: "custom", attributes: ["nodedef": "ND_custom"])
        #expect(resolveNodeDef(explicit, documentNodeDefs: ["ND_custom": custom])?.name == "ND_custom")
        let inferred = MaterialXXMLNode(element: "custom", attributes: ["type": "float"])
        #expect(resolveNodeDef(inferred, documentNodeDefs: ["ND_custom": custom])?.name == "ND_custom")
    }
}
