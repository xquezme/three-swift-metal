import Foundation

/// Creates a validator that checks MaterialX node inputs against resolved node definitions.
///
/// The returned closure walks the XML node tree, reports unknown inputs and input type
/// mismatches to the supplied ``MaterialXLog``, and recurses through `materialx`,
/// `nodegraph`, and nested node elements.
///
/// ```js
/// const validate = createStrictInterfaceValidator();
/// validate( rootNode, log );
/// ```
///
/// ```swift
/// let validate = createStrictInterfaceValidator()
/// validate(rootNode, log)
/// ```
@MainActor
public func createStrictInterfaceValidator() -> (MaterialXXMLNode, MaterialXLog) -> Void {
    { rootNode, log in
        validateMaterialXNodeInputs(rootNode, log: log)
    }
}

@MainActor
private func validateMaterialXNodeInputs(_ nodeX: MaterialXXMLNode, log: MaterialXLog) {
    if nodeX.element == "materialx" {
        for child in nodeX.children { validateMaterialXNodeInputs(child, log: log) }
        return
    }
    if nodeX.element == "input" || nodeX.element == "output" { return }
    if nodeX.element == "nodegraph" {
        for child in nodeX.children { validateMaterialXNodeInputs(child, log: log) }
        return
    }

    let nodeName = nodeX.getAttribute("name")
    let nodeDef = MaterialXNodeDefs.resolveNodeDef(nodeX)

    if let nodeDef {
        for child in nodeX.children where child.element == "input" {
            guard let inputName = child.getAttribute("name") else { continue }
            guard let declared = nodeDef.inputs[inputName] else {
                log.add(
                    MaterialXLogCodes.unknownInput,
                    message:
                        "Node interface error: Input '\(inputName)' doesn't match declaration: \(materialXFormatNode(nodeX))",
                    nodeName: nodeName,
                )
                continue
            }
            let hasReference =
                child.getAttribute("noderef") != nil
                || child.getAttribute("nodegraph") != nil
                || child.getAttribute("interfacename") != nil
            if let childType = child.getAttribute("type"),
                !childType.isEmpty,
                !hasReference,
                !materialXTypesCompatible(declared.type, childType)
            {
                log.add(
                    MaterialXLogCodes.typeMismatch,
                    message:
                        "Input '\(inputName)' type '\(childType)' doesn't match nodedef type '\(declared.type)' on \(materialXFormatNode(nodeX))",
                    nodeName: nodeName,
                )
            }
        }
    }

    for child in nodeX.children where child.element != "input" && child.element != "output" {
        validateMaterialXNodeInputs(child, log: log)
    }
}

@MainActor
private func materialXTypesCompatible(_ expected: String?, _ actual: String?) -> Bool {
    guard let expected, let actual else { return true }
    if expected == actual { return true }
    if (expected == "float" && actual == "integer") || (expected == "integer" && actual == "float") {
        return true
    }
    return false
}

@MainActor
private func materialXFormatElement(_ nodeX: MaterialXXMLNode, _ attrNames: [String], _ tagName: String) -> String {
    var attrs: [String] = []
    for name in attrNames {
        if let value = nodeX.getAttribute(name), !value.isEmpty {
            attrs.append("\(name)=\"\(value)\"")
        }
    }
    return "<\(tagName) \(attrs.joined(separator: " "))>"
}

@MainActor
private func materialXFormatNode(_ nodeX: MaterialXXMLNode) -> String {
    materialXFormatElement(nodeX, ["name", "type", "nodedef"], nodeX.element)
}
