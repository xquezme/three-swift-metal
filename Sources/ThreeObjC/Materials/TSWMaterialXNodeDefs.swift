import Foundation
import ThreeSwift

@objc(TSWMaterialXNodeDefInput)
@MainActor
public final class TSWMaterialXNodeDefInput: NSObject {
    let value: MaterialXNodeDefInput
    init(value: MaterialXNodeDefInput) {
        self.value = value
        super.init()
    }
    @objc public var type: String { value.type }
    @objc public var valueText: String? { value.value }
    @objc public var defaultGeomProp: String? { value.defaultgeomprop }
}

@objc(TSWMaterialXNodeDef)
@MainActor
public final class TSWMaterialXNodeDef: NSObject {
    let value: MaterialXNodeDef
    init(value: MaterialXNodeDef) {
        self.value = value
        super.init()
    }
    @objc(initWithName:node:version:isDefaultVersion:) public init(
        name: String,
        node: String,
        version: String?,
        isDefaultVersion: Bool,
    ) {
        self.value = MaterialXNodeDef(name: name, node: node, version: version, isdefaultversion: isDefaultVersion)
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var node: String { value.node }
    @objc public var version: String? { value.version }
    @objc public var isDefaultVersion: Bool { value.isdefaultversion }
    @objc public var inputNames: [String] { value.inputs.keys.sorted() }
    @objc public var outputNames: [String] { value.outputs.keys.sorted() }
    @objc(inputTypeForName:) public func inputType(_ name: String) -> String? { value.inputs[name]?.type }
    @objc(outputTypeForName:) public func outputType(_ name: String) -> String? { value.outputs[name] }
}

@objc(TSWMaterialXNodeDefs)
@MainActor
public final class TSWMaterialXNodeDefs: NSObject {
    @objc(nodeDefNamesForCategory:) public static func nodeDefNames(for category: String) -> [String] {
        MaterialXNodeDefs.getNodeDefNames(category)
    }
    @objc(resolveNodeDefForNode:type:documentNodeDefs:) public static func resolveNodeDef(
        _ node: TSWMaterialXXMLNode,
        type: String?,
        documentNodeDefs: [TSWMaterialXNodeDef],
    ) -> TSWMaterialXNodeDef? {
        var defs: [String: MaterialXNodeDef] = [:]
        for def in documentNodeDefs { defs[def.value.name] = def.value }
        guard let def = MaterialXNodeDefs.resolveNodeDef(node.value, documentNodeDefs: defs, type: type) else {
            return nil
        }
        return TSWMaterialXNodeDef(value: def)
    }
}
