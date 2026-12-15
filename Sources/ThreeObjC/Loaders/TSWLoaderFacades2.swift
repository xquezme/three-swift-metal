import CoreGraphics
// Objective-C facades for MaterialX, USD, and format value types.
import Foundation
import ThreeSwift

private func tswLoaderFacadesNSError(_ error: Error) -> NSError {
    NSError(domain: "ThreeSwift", code: 1, userInfo: [NSLocalizedDescriptionKey: String(describing: error)])
}

// MARK: - MaterialX errors, codes, and callback wrappers

@objc(TSWMaterialXArchiveError)
@MainActor
public final class TSWMaterialXArchiveError: NSObject {
    @objc public static let invalidArchiveCode = 0
    @objc public static let missingMtlxCode = 1
    @objc public static let multipleMtlxCode = 2

    @objc public let code: Int
    @objc public let message: String
    @objc public var errorDescription: String? { message }
    @objc public var nsError: NSError {
        NSError(domain: "TSWMaterialXArchiveErrorDomain", code: code, userInfo: [NSLocalizedDescriptionKey: message])
    }

    @objc(initWithCode:message:)
    public init(code: Int, message: String) {
        self.code = code
        self.message = message
        super.init()
    }

    init(error: MaterialXArchiveError) {
        switch error {
        case .invalidArchive:
            code = 0
            message = "MaterialXLoader: Invalid .mtlx.zip archive."
        case .missingMtlx:
            code = 1
            message = "MaterialXLoader: Invalid .mtlx.zip package. Missing .mtlx file."
        case .multipleMtlx:
            code = 2
            message = "MaterialXLoader: Invalid .mtlx.zip package. Exactly one .mtlx file is required."
        }
        super.init()
    }
}

@objc(TSWMaterialXParseError)
@MainActor
public final class TSWMaterialXParseError: NSObject {
    @objc public static let invalidUTF8Code = 0
    @objc public static let invalidXMLCode = 1

    @objc public let code: Int
    @objc public let message: String
    @objc public var detail: String? { code == 1 ? message : nil }
    @objc public var errorDescription: String? { message }
    @objc public var nsError: NSError {
        NSError(domain: "TSWMaterialXParseErrorDomain", code: code, userInfo: [NSLocalizedDescriptionKey: message])
    }

    @objc(initWithCode:message:)
    public init(code: Int, message: String) {
        self.code = code
        self.message = message
        super.init()
    }

    init(error: MaterialXParseError) {
        switch error {
        case .invalidUTF8:
            code = 0
            message = "MaterialXParser: Invalid UTF-8 input."
        case .invalidXML(let detail):
            code = 1
            message = detail
        }
        super.init()
    }
}

@objc(TSWMaterialXLogCode)
@MainActor
public final class TSWMaterialXLogCode: NSObject {
    let value: MaterialXLogCode
    @objc public var name: String { value.name }
    @objc public var label: String { value.label }
    @objc public var severity: String { value.severity }

    @objc(initWithName:label:severity:)
    public init(name: String, label: String, severity: String) {
        value = MaterialXLogCode(name: name, label: label, severity: severity)
        super.init()
    }

    init(value: MaterialXLogCode) {
        self.value = value
        super.init()
    }
}

@objc(TSWMaterialXLogCodes)
@MainActor
public final class TSWMaterialXLogCodes: NSObject {
    @objc public static var unsupportedNode: TSWMaterialXLogCode {
        TSWMaterialXLogCode(value: MaterialXLogCodes.unsupportedNode)
    }
    @objc public static var ignoredSurfaceInput: TSWMaterialXLogCode {
        TSWMaterialXLogCode(value: MaterialXLogCodes.ignoredSurfaceInput)
    }
    @objc public static var missingReference: TSWMaterialXLogCode {
        TSWMaterialXLogCode(value: MaterialXLogCodes.missingReference)
    }
    @objc public static var missingMaterial: TSWMaterialXLogCode {
        TSWMaterialXLogCode(value: MaterialXLogCodes.missingMaterial)
    }
    @objc public static var invalidValue: TSWMaterialXLogCode {
        TSWMaterialXLogCode(value: MaterialXLogCodes.invalidValue)
    }
    @objc public static var textureLoadFailed: TSWMaterialXLogCode {
        TSWMaterialXLogCode(value: MaterialXLogCodes.textureLoadFailed)
    }
    @objc public static var unknownInput: TSWMaterialXLogCode {
        TSWMaterialXLogCode(value: MaterialXLogCodes.unknownInput)
    }
    @objc public static var invalidOutputConnection: TSWMaterialXLogCode {
        TSWMaterialXLogCode(value: MaterialXLogCodes.invalidOutputConnection)
    }
    @objc public static var typeMismatch: TSWMaterialXLogCode {
        TSWMaterialXLogCode(value: MaterialXLogCodes.typeMismatch)
    }
}

@objc(TSWMaterialXArchiveURIResolver)
@MainActor
public final class TSWMaterialXArchiveURIResolver: NSObject {
    let closure: MaterialXArchiveURIResolver

    init(closure: @escaping MaterialXArchiveURIResolver) {
        self.closure = closure
        super.init()
    }

    @objc(initWithHandler:)
    public init(handler: @escaping @MainActor @Sendable (String) -> String?) {
        closure = { uri in handler(uri) }
        super.init()
    }

    @objc(resolveURI:) public func resolve(_ uri: String) -> String? { closure(uri) }
}

@objc(TSWMaterialXNodeResolver)
@MainActor
public final class TSWMaterialXNodeResolver: NSObject {
    let closure: MaterialXNodeResolver

    init(closure: @escaping MaterialXNodeResolver) {
        self.closure = closure
        super.init()
    }

    @objc(initWithHandler:)
    public init(handler: @escaping @MainActor @Sendable (TSWMaterialXNode, String?) -> TSWNode?) {
        closure = { node, out in handler(TSWMaterialXNode(value: node), out)?.wrappedNode }
        super.init()
    }

    @objc(resolveNode:out:) public func resolve(_ node: TSWMaterialXNode, out: String?) -> TSWNode? {
        closure(node.value, out).map(TSWNode.init(node:))
    }
}

@objc(TSWMaterialXInterfaceValidator)
@MainActor
public final class TSWMaterialXInterfaceValidator: NSObject {
    let closure: MaterialXInterfaceValidator

    init(closure: @escaping MaterialXInterfaceValidator) {
        self.closure = closure
        super.init()
    }

    @objc(initWithHandler:)
    public init(handler: @escaping (TSWMaterialXXMLNode, TSWMaterialXLog) -> Void) {
        closure = { node, log in
            MainActor.assumeIsolated {
                handler(TSWMaterialXXMLNode(value: node), TSWMaterialXLogSnapshot.make(log: log))
            }
        }
        super.init()
    }

    @objc(validateWithRoot:log:) public func validate(_ root: TSWMaterialXXMLNode, log: TSWMaterialXLog) {
        closure(root.value, log.value)
    }
}

private enum TSWMaterialXLogSnapshot {
    @MainActor
    static func make(log: MaterialXLog) -> TSWMaterialXLog {
        let wrapper = TSWMaterialXLog()
        for entry in log.entries {
            wrapper.add(codeName: entry.code, message: entry.message, nodeName: entry.nodeName)
        }
        return wrapper
    }
}

@objc(TSWMaterialXUVSpaceFunction)
@MainActor
public final class TSWMaterialXUVSpaceFunction: NSObject {
    let closure: MaterialXUVSpaceFunction

    init(closure: @escaping MaterialXUVSpaceFunction) {
        self.closure = closure
        super.init()
    }

    @objc(initWithHandler:)
    public init(handler: @escaping @MainActor @Sendable (TSWNode) -> TSWNode) {
        closure = { node in handler(TSWNode(node: node)).wrappedNode }
        super.init()
    }

    @objc(callWithNode:) public func call(_ node: TSWNode) -> TSWNode {
        TSWNode(node: closure(node.wrappedNode))
    }
}

@objc(TSWMaterialXTexcoordFunction)
@MainActor
public final class TSWMaterialXTexcoordFunction: NSObject {
    let closure: MaterialXTexcoordFunction

    init(closure: @escaping MaterialXTexcoordFunction) {
        self.closure = closure
        super.init()
    }

    @objc(initWithHandler:)
    public init(handler: @escaping @MainActor @Sendable (Int) -> TSWNode) {
        closure = { index in handler(index).wrappedNode }
        super.init()
    }

    @objc(callWithIndex:) public func call(_ index: Int) -> TSWNode {
        TSWNode(node: closure(index))
    }
}

@objc(TSWMaterialXGeomPropFunction)
@MainActor
public final class TSWMaterialXGeomPropFunction: NSObject {
    let closure: MaterialXGeomPropFunction

    init(closure: @escaping MaterialXGeomPropFunction) {
        self.closure = closure
        super.init()
    }

    @objc(initWithHandler:)
    public init(handler: @escaping @MainActor @Sendable (String) -> TSWNode?) {
        closure = { name in handler(name)?.wrappedNode }
        super.init()
    }

    @objc(callWithName:) public func call(_ name: String) -> TSWNode? {
        closure(name).map(TSWNode.init(node:))
    }
}

@objc(TSWMaterialXTransformUVFunction)
@MainActor
public final class TSWMaterialXTransformUVFunction: NSObject {
    let closure: MaterialXTransformUVFunction

    init(closure: @escaping MaterialXTransformUVFunction) {
        self.closure = closure
        super.init()
    }

    @objc(initWithHandler:)
    public init(handler: @escaping @MainActor @Sendable (TSWNode, TSWNode, TSWNode) -> TSWNode) {
        closure = { scale, offset, uv in
            handler(TSWNode(node: scale), TSWNode(node: offset), TSWNode(node: uv)).wrappedNode
        }
        super.init()
    }

    @objc(callWithScale:offset:uv:)
    public func call(scale: TSWNode, offset: TSWNode, uv: TSWNode) -> TSWNode {
        TSWNode(node: closure(scale.wrappedNode, offset.wrappedNode, uv.wrappedNode))
    }
}

@objc(TSWMaterialXHextileCoordFunction)
@MainActor
public final class TSWMaterialXHextileCoordFunction: NSObject {
    let closure: MaterialXHextileCoordFunction

    init(closure: @escaping MaterialXHextileCoordFunction) {
        self.closure = closure
        super.init()
    }

    @objc(initWithHandler:)
    public init(
        handler:
            @escaping @MainActor @Sendable (TSWNode, TSWNode, TSWNode, TSWNode, TSWNode, TSWNode, TSWNode) ->
            TSWMaterialXHextileCoordResult
    ) {
        closure = { coord, rotation, rotationRange, scale, scaleRange, offset, offsetRange in
            let result = handler(
                TSWNode(node: coord),
                TSWNode(node: rotation),
                TSWNode(node: rotationRange),
                TSWNode(node: scale),
                TSWNode(node: scaleRange),
                TSWNode(node: offset),
                TSWNode(node: offsetRange),
            )
            return (
                result.coords.map(\.wrappedNode), result.ddx.map(\.wrappedNode), result.ddy.map(\.wrappedNode),
                result.weights.wrappedNode,
            )
        }
        super.init()
    }

    @objc(callWithCoord:rotation:rotationRange:scale:scaleRange:offset:offsetRange:)
    public func call(
        coord: TSWNode,
        rotation: TSWNode,
        rotationRange: TSWNode,
        scale: TSWNode,
        scaleRange: TSWNode,
        offset: TSWNode,
        offsetRange: TSWNode,
    ) -> TSWMaterialXHextileCoordResult {
        let value = closure(
            coord.wrappedNode,
            rotation.wrappedNode,
            rotationRange.wrappedNode,
            scale.wrappedNode,
            scaleRange.wrappedNode,
            offset.wrappedNode,
            offsetRange.wrappedNode,
        )
        return TSWMaterialXHextileCoordResult(
            coords: value.coords.map(TSWNode.init(node:)),
            ddx: value.ddx.map(TSWNode.init(node:)),
            ddy: value.ddy.map(TSWNode.init(node:)),
            weights: TSWNode(node: value.weights),
        )
    }
}

@objc(TSWMaterialXHextileCoordResult)
@MainActor
public final class TSWMaterialXHextileCoordResult: NSObject {
    @objc public let coords: [TSWNode]
    @objc public let ddx: [TSWNode]
    @objc public let ddy: [TSWNode]
    @objc public let weights: TSWNode

    @objc(initWithCoords:ddx:ddy:weights:)
    public init(coords: [TSWNode], ddx: [TSWNode], ddy: [TSWNode], weights: TSWNode) {
        self.coords = coords
        self.ddx = ddx
        self.ddy = ddy
        self.weights = weights
        super.init()
    }
}

@objc(TSWMaterialXHextileBlendFunction)
@MainActor
public final class TSWMaterialXHextileBlendFunction: NSObject {
    let closure: MaterialXHextileBlendFunction

    init(closure: @escaping MaterialXHextileBlendFunction) {
        self.closure = closure
        super.init()
    }

    @objc(initWithHandler:)
    public init(handler: @escaping @MainActor @Sendable (TSWNode, TSWNode, TSWNode) -> TSWNode) {
        closure = { a, b, c in handler(TSWNode(node: a), TSWNode(node: b), TSWNode(node: c)).wrappedNode }
        super.init()
    }

    @objc(callWithLuminanceWeights:tileWeights:falloff:)
    public func call(luminanceWeights: TSWNode, tileWeights: TSWNode, falloff: TSWNode) -> TSWNode {
        TSWNode(node: closure(luminanceWeights.wrappedNode, tileWeights.wrappedNode, falloff.wrappedNode))
    }
}

@objc(TSWMaterialXMatrixInvertFunction)
@MainActor
public final class TSWMaterialXMatrixInvertFunction: NSObject {
    let closure: MaterialXMatrixInvertFunction

    init(closure: @escaping MaterialXMatrixInvertFunction) {
        self.closure = closure
        super.init()
    }

    @objc(initWithHandler:)
    public init(handler: @escaping @MainActor @Sendable ([CGFloat], Int) -> [CGFloat]?) {
        closure = { values, size in handler(values, size) }
        super.init()
    }

    @objc(callWithValues:size:) public func call(_ values: [CGFloat], size: Int) -> [CGFloat]? {
        closure(values, size)
    }
}

@objc(TSWMaterialXCompileHandler)
@MainActor
public final class TSWMaterialXCompileHandler: NSObject {
    let closure: MaterialXCompileHandler

    init(closure: @escaping MaterialXCompileHandler) {
        self.closure = closure
        super.init()
    }

    @objc(initWithHandler:)
    public init(
        handler: @escaping @MainActor @Sendable (TSWMaterialXNode, String?, TSWMaterialXCompileContext) -> TSWNode?
    ) {
        closure = { node, out, context in
            handler(TSWMaterialXNode(value: node), out, TSWMaterialXCompileContext(value: context))?.wrappedNode
        }
        super.init()
    }

    @objc(callWithNode:out:context:)
    public func call(node: TSWMaterialXNode, out: String?, context: TSWMaterialXCompileContext) -> TSWNode? {
        closure(node.value, out, context.value).map(TSWNode.init(node:))
    }
}

@objc(TSWMaterialXNodeConverter)
@MainActor
public final class TSWMaterialXNodeConverter: NSObject {
    let closure: MaterialXNodeConverter

    init(closure: @escaping MaterialXNodeConverter) {
        self.closure = closure
        super.init()
    }

    @objc(initWithHandler:)
    public init(handler: @escaping @MainActor @Sendable (TSWNode) -> TSWNode) {
        closure = { node in handler(TSWNode(node: node)).wrappedNode }
        super.init()
    }

    @objc(callWithNode:) public func call(_ node: TSWNode) -> TSWNode {
        TSWNode(node: closure(node.wrappedNode))
    }
}

@objc(TSWMaterialXSurfaceApply)
@MainActor
public final class TSWMaterialXSurfaceApply: NSObject {
    let closure: MaterialXSurfaceApply

    init(closure: @escaping MaterialXSurfaceApply) {
        self.closure = closure
        super.init()
    }

    @objc(initWithHandler:)
    public init(
        handler:
            @escaping @MainActor (TSWNodeMaterial, [String: TSWNode], TSWMaterialXLog, String?, [String: TSWNode]) ->
            Void
    ) {
        closure = { material, inputs, log, nodeName, authored in
            let inputNodes = inputs.mapValues { TSWNode(node: $0) }
            let authoredNodes = authored.mapValues { TSWNode(node: $0) }
            handler(
                TSWNodeMaterial(nodeMaterial: material),
                inputNodes,
                TSWMaterialXLogSnapshot.make(log: log),
                nodeName,
                authoredNodes,
            )
        }
        super.init()
    }

    @objc(applyToMaterial:inputs:log:nodeName:authored:)
    public func apply(
        _ material: TSWNodeMaterial,
        inputs: [String: TSWNode],
        log: TSWMaterialXLog,
        nodeName: String?,
        authored: [String: TSWNode],
    ) {
        guard let materialValue = material.material as? NodeMaterial else { return }
        closure(
            materialValue,
            inputs.mapValues(\.wrappedNode),
            log.value,
            nodeName,
            authored.mapValues(\.wrappedNode),
        )
    }
}

// MARK: - MaterialX value types and options

@objc(TSWMaterialXTextureAddressModes)
@MainActor
public final class TSWMaterialXTextureAddressModes: NSObject {
    var value: MaterialXTextureAddressModes
    @objc public override init() {
        value = MaterialXTextureAddressModes()
        super.init()
    }
    @objc(initWithU:v:)
    public init(u: String, v: String) {
        value = MaterialXTextureAddressModes(u: u, v: v)
        super.init()
    }
    init(value: MaterialXTextureAddressModes) {
        self.value = value
        super.init()
    }
    @objc public var u: String {
        get { value.u }
        set { value.u = newValue }
    }
    @objc public var v: String {
        get { value.v }
        set { value.v = newValue }
    }
}

@objc(TSWMaterialXLibraryNode)
@MainActor
public final class TSWMaterialXLibraryNode: NSObject {
    let value: MaterialXLibraryNode

    init(value: MaterialXLibraryNode) {
        self.value = value
        super.init()
    }

    @objc(initWithName:params:usesNode:handler:)
    public init(
        name: String,
        params: [String],
        usesNode: Bool,
        handler: @escaping @MainActor @Sendable ([TSWNode], TSWMaterialXNode?) -> TSWNode,
    ) {
        value = MaterialXLibraryNode(name: name, params: params, usesNode: usesNode) { nodes, node in
            handler(nodes.map(TSWNode.init(node:)), node.map(TSWMaterialXNode.init(value:))).wrappedNode
        }
        super.init()
    }

    @objc public var name: String { value.name }
    @objc public var params: [String] { value.params }
    @objc public var usesNode: Bool { value.usesNode }

    @objc(callWithNodes:node:)
    public func call(nodes: [TSWNode], node: TSWMaterialXNode?) -> TSWNode {
        TSWNode(node: value.nodeFunc(nodes.map(\.wrappedNode), node?.value))
    }
}

@objc(TSWMaterialXParseOptions)
@MainActor
public final class TSWMaterialXParseOptions: NSObject {
    @objc public var interfaceValidator: TSWMaterialXInterfaceValidator?
    @objc public var nodeResolver: TSWMaterialXNodeResolver?

    public override init() {
        interfaceValidator = nil
        nodeResolver = nil
        super.init()
    }

    @objc(initWithInterfaceValidator:nodeResolver:)
    public init(interfaceValidator: TSWMaterialXInterfaceValidator?, nodeResolver: TSWMaterialXNodeResolver?) {
        self.interfaceValidator = interfaceValidator
        self.nodeResolver = nodeResolver
        super.init()
    }

    var value: MaterialXParseOptions {
        MaterialXParseOptions(
            interfaceValidator: interfaceValidator?.closure,
            nodeResolver: nodeResolver?.closure,
        )
    }
}

@objc(TSWMaterialXLoaderOptions)
@MainActor
public final class TSWMaterialXLoaderOptions: NSObject {
    @objc public var path: String?
    @objc public var materialName: String?
    @objc public var uvSpace: String?
    @objc public var interfaceValidator: TSWMaterialXInterfaceValidator?
    @objc public var nodeResolver: TSWMaterialXNodeResolver?
    @objc public var throwOnErrors: Bool
    @objc public var archiveResolver: TSWMaterialXArchiveURIResolver?

    public override init() {
        path = nil
        materialName = nil
        uvSpace = nil
        interfaceValidator = nil
        nodeResolver = nil
        throwOnErrors = true
        archiveResolver = nil
        super.init()
    }

    @objc(initWithPath:materialName:uvSpace:interfaceValidator:nodeResolver:throwOnErrors:archiveResolver:)
    public init(
        path: String?,
        materialName: String?,
        uvSpace: String?,
        interfaceValidator: TSWMaterialXInterfaceValidator?,
        nodeResolver: TSWMaterialXNodeResolver?,
        throwOnErrors: Bool,
        archiveResolver: TSWMaterialXArchiveURIResolver?,
    ) {
        self.path = path
        self.materialName = materialName
        self.uvSpace = uvSpace
        self.interfaceValidator = interfaceValidator
        self.nodeResolver = nodeResolver
        self.throwOnErrors = throwOnErrors
        self.archiveResolver = archiveResolver
        super.init()
    }

    var value: MaterialXLoaderOptions {
        MaterialXLoaderOptions(
            path: path,
            materialName: materialName,
            uvSpace: uvSpace,
            interfaceValidator: interfaceValidator?.closure,
            nodeResolver: nodeResolver?.closure,
            throwOnErrors: throwOnErrors,
            archiveResolver: archiveResolver?.closure,
        )
    }
}

@objc(TSWMaterialXParseResult)
@MainActor
public final class TSWMaterialXParseResult: NSObject {
    var value: MaterialXParseResult

    public override init() {
        value = MaterialXParseResult()
        super.init()
    }

    @objc(initWithMaterials:log:errors:warnings:)
    public init(
        materials: [String: TSWNodeMaterial],
        log: [TSWMaterialXLogEntry],
        errors: [TSWMaterialXLogEntry],
        warnings: [TSWMaterialXLogEntry],
    ) {
        value = MaterialXParseResult(
            materials: materials.compactMapValues { $0.material as? NodeMaterial },
            log: log.map(\.value),
            errors: errors.map(\.value),
            warnings: warnings.map(\.value),
        )
        super.init()
    }

    init(value: MaterialXParseResult) {
        self.value = value
        super.init()
    }

    @objc public var materials: [String: TSWNodeMaterial] {
        get { value.materials.mapValues { TSWNodeMaterial(nodeMaterial: $0) } }
        set { value.materials = newValue.compactMapValues { $0.material as? NodeMaterial } }
    }
    @objc public var log: [TSWMaterialXLogEntry] {
        get { value.log.map(TSWMaterialXLogEntry.init(value:)) }
        set { value.log = newValue.map(\.value) }
    }
    @objc public var errors: [TSWMaterialXLogEntry] {
        get { value.errors.map(TSWMaterialXLogEntry.init(value:)) }
        set { value.errors = newValue.map(\.value) }
    }
    @objc public var warnings: [TSWMaterialXLogEntry] {
        get { value.warnings.map(TSWMaterialXLogEntry.init(value:)) }
        set { value.warnings = newValue.map(\.value) }
    }
}

// MARK: - MaterialX compile context and nodes

@objc(TSWMaterialXCompileContext)
@MainActor
public final class TSWMaterialXCompileContext: NSObject {
    let value: MaterialXCompileContext

    public override init() {
        value = MaterialXCompileContext()
        super.init()
    }

    @objc(initWithUVSpace:)
    public init(uvSpace: String) {
        value = MaterialXCompileContext(uvSpace: uvSpace)
        super.init()
    }

    init(value: MaterialXCompileContext) {
        self.value = value
        super.init()
    }

    @objc public var identityMat3Values: [CGFloat] {
        get { value.identityMat3Values }
        set { value.identityMat3Values = newValue }
    }
    @objc public var identityMat4Values: [CGFloat] {
        get { value.identityMat4Values }
        set { value.identityMat4Values = newValue }
    }

    @objc public var compileRegistryKeys: [String] { value.compileRegistry.keys.sorted() }
    @objc public var nodeLibraryNames: [String] { value.nodeLibrary.keys.sorted() }

    @objc(registerCompileHandler:forCategory:)
    public func registerCompileHandler(_ handler: TSWMaterialXCompileHandler, forCategory category: String) {
        value.compileRegistry[category] = handler.closure
    }

    @objc(compileHandlerForCategory:)
    public func compileHandler(forCategory category: String) -> TSWMaterialXCompileHandler? {
        value.compileRegistry[category].map(TSWMaterialXCompileHandler.init(closure:))
    }

    @objc(setNodeLibraryEntry:forCategory:)
    public func setNodeLibraryEntry(_ entry: TSWMaterialXLibraryNode, forCategory category: String) {
        value.nodeLibrary[category] = entry.value
    }

    @objc(nodeLibraryEntryForCategory:)
    public func nodeLibraryEntry(forCategory category: String) -> TSWMaterialXLibraryNode? {
        value.nodeLibrary[category].map(TSWMaterialXLibraryNode.init(value:))
    }

    @objc public var mxToBottomLeftUvSpace: TSWMaterialXUVSpaceFunction {
        get { TSWMaterialXUVSpaceFunction(closure: value.mxToBottomLeftUvSpace) }
        set { value.mxToBottomLeftUvSpace = newValue.closure }
    }
    @objc public var mxFromBottomLeftUvSpace: TSWMaterialXUVSpaceFunction {
        get { TSWMaterialXUVSpaceFunction(closure: value.mxFromBottomLeftUvSpace) }
        set { value.mxFromBottomLeftUvSpace = newValue.closure }
    }
    @objc public var getTexcoordNode: TSWMaterialXTexcoordFunction {
        get { TSWMaterialXTexcoordFunction(closure: value.getTexcoordNode) }
        set { value.getTexcoordNode = newValue.closure }
    }
    @objc public var getGeomPropNode: TSWMaterialXGeomPropFunction {
        get { TSWMaterialXGeomPropFunction(closure: value.getGeomPropNode) }
        set { value.getGeomPropNode = newValue.closure }
    }
    @objc public var mxTransformUv: TSWMaterialXTransformUVFunction {
        get { TSWMaterialXTransformUVFunction(closure: value.mxTransformUv) }
        set { value.mxTransformUv = newValue.closure }
    }
    @objc public var mxHextileCoord: TSWMaterialXHextileCoordFunction {
        get { TSWMaterialXHextileCoordFunction(closure: value.mxHextileCoord) }
        set { value.mxHextileCoord = newValue.closure }
    }
    @objc public var mxHextileComputeBlendWeights: TSWMaterialXHextileBlendFunction {
        get { TSWMaterialXHextileBlendFunction(closure: value.mxHextileComputeBlendWeights) }
        set { value.mxHextileComputeBlendWeights = newValue.closure }
    }
    @objc public var invertConstantMatrixValues: TSWMaterialXMatrixInvertFunction {
        get { TSWMaterialXMatrixInvertFunction(closure: value.invertConstantMatrixValues) }
        set { value.invertConstantMatrixValues = newValue.closure }
    }

    @objc(colorSpaceFunctionWithSource:target:)
    public func colorSpaceFunction(source: String?, target: String?) -> TSWMaterialXUVSpaceFunction? {
        value.colorSpaceFunction(source: source, target: target).map(TSWMaterialXUVSpaceFunction.init(closure:))
    }
}

@objc(TSWMaterialXScope)
@MainActor
public final class TSWMaterialXScope: NSObject {
    let value: MaterialXScope

    init(value: MaterialXScope) {
        self.value = value
        super.init()
    }

    @objc(initWithInstance:nodeDef:graph:parent:)
    public init(
        instance: TSWMaterialXNode,
        nodeDef: TSWMaterialXNodeDef,
        graph: TSWMaterialXNode,
        parent: TSWMaterialXScope?,
    ) {
        value = MaterialXScope(
            instance: instance.value,
            nodeDef: nodeDef.value,
            graph: graph.value,
            parent: parent?.value,
        )
        super.init()
    }

    @objc public var instance: TSWMaterialXNode { TSWMaterialXNode(value: value.instance) }
    @objc public var nodeDef: TSWMaterialXNodeDef { TSWMaterialXNodeDef(value: value.nodeDef) }
    @objc public var graph: TSWMaterialXNode { TSWMaterialXNode(value: value.graph) }
    @objc public var parent: TSWMaterialXScope? { value.parent.map(TSWMaterialXScope.init(value:)) }
    @objc public var nodeCount: Int { value.nodes.count }
    @objc public var childScopeCount: Int { value.childScopes.count }

    @objc(childScopeForNode:)
    public func childScope(for node: TSWMaterialXNode) -> TSWMaterialXScope? {
        value.childScopes[node.value].map(TSWMaterialXScope.init(value:))
    }
}

@objc(TSWMaterialXNode)
@MainActor
public final class TSWMaterialXNode: NSObject {
    let value: MaterialXNode

    init(value: MaterialXNode) {
        self.value = value
        super.init()
    }

    @objc(initWithMaterialX:nodeXML:nodePath:)
    public init(materialX: TSWMaterialXDocument, nodeXML: TSWMaterialXXMLNode, nodePath: String) {
        value = MaterialXNode(materialX: materialX.documentValue, nodeXML: nodeXML.value, nodePath: nodePath)
        super.init()
    }

    @objc public var materialX: TSWMaterialXDocument { TSWMaterialXDocument(document: value.materialX) }
    @objc public var nodeXML: TSWMaterialXXMLNode { TSWMaterialXXMLNode(value: value.nodeXML) }
    @objc public var nodePath: String { value.nodePath }
    @objc public var parent: TSWMaterialXNode? {
        get { value.parent.map(TSWMaterialXNode.init(value:)) }
        set { value.parent = newValue?.value }
    }
    @objc public var node: TSWNode? {
        get { value.node.map(TSWNode.init(node:)) }
        set { value.node = newValue?.wrappedNode }
    }
    @objc public var children: [TSWMaterialXNode] {
        get { value.children.map(TSWMaterialXNode.init(value:)) }
        set { value.children = newValue.map(\.value) }
    }

    @objc public var element: String { value.element }
    @objc public var nodeGraph: String? { value.nodeGraph }
    @objc public var nodeName: String? { value.nodeName }
    @objc public var interfaceName: String? { value.interfaceName }
    @objc public var output: String? { value.output }
    @objc public var name: String? { value.name }
    @objc public var type: String? { value.type }
    @objc public var valueText: String? { value.value }
    @objc public var referencePath: String? { value.referencePath }
    @objc public var hasReference: Bool { value.hasReference }
    @objc public var isConst: Bool { value.isConst }
    @objc public var nodeDef: TSWMaterialXNodeDef? { value.nodeDef.map(TSWMaterialXNodeDef.init(value:)) }

    @objc public func getNodeGraph() -> TSWMaterialXNode? { value.getNodeGraph().map(TSWMaterialXNode.init(value:)) }
    @objc public func getRoot() -> TSWMaterialXNode { TSWMaterialXNode(value: value.getRoot()) }
    @objc public func getReferencedNode() -> TSWMaterialXNode? {
        value.getReferencedNode().map(TSWMaterialXNode.init(value:))
    }
    @objc(hasDeclaredOutput:) public func hasDeclaredOutput(_ name: String?) -> Bool { value.hasDeclaredOutput(name) }
    @objc(getNodeDefInputType:) public func getNodeDefInputType(_ name: String) -> String? {
        value.getNodeDefInputType(name)
    }
    @objc(getDefaultInputNode:) public func getDefaultInputNode(_ name: String) -> TSWNode? {
        value.getDefaultInputNode(name).map(TSWNode.init(node:))
    }
    @objc public func getDefaultInputNodes() -> [String: TSWNode] {
        value.getDefaultInputNodes().mapValues(TSWNode.init(node:))
    }
    @objc public func getColorSpaceNode() -> TSWMaterialXUVSpaceFunction? {
        value.getColorSpaceNode().map(TSWMaterialXUVSpaceFunction.init(closure:))
    }
    @objc public func logUnsupportedNode() { value.logUnsupportedNode() }
    @objc(getTextureAddressMode:) public func getTextureAddressMode(_ inputName: String) -> String {
        value.getTextureAddressMode(inputName)
    }
    @objc public func getTextureAddressModes() -> TSWMaterialXTextureAddressModes {
        let modes = TSWMaterialXTextureAddressModes()
        let modesValue = value.getTextureAddressModes()
        modes.u = modesValue.u
        modes.v = modesValue.v
        return modes
    }
    @objc public func getValueInput() -> TSWMaterialXNode { TSWMaterialXNode(value: value.getValueInput()) }
    @objc public func getTexture() -> TSWNode? { value.getTexture().map(TSWNode.init(node:)) }
    @objc(getClassFromType:) public func getClassFromType(_ type: String?) -> TSWMaterialXNodeConverter? {
        value.getClassFromType(type).map(TSWMaterialXNodeConverter.init(closure:))
    }
    @objc(toBooleanNode:) public func toBooleanNode(_ node: TSWNode) -> TSWNode {
        TSWNode(node: value.toBooleanNode(node.wrappedNode))
    }
    @objc(getNodeWithOut:) public func getNode(out: String?) -> TSWNode {
        TSWNode(node: value.getNode(out: out))
    }
    @objc(getChildByName:) public func getChildByName(_ name: String) -> TSWMaterialXNode? {
        value.getChildByName(name).map(TSWMaterialXNode.init(value:))
    }
    @objc public func getNodes() -> [String: Any] {
        value.getNodes().mapValues { node in node.map { TSWNode(node: $0) } ?? NSNull() }
    }
    @objc public func getInputTypes() -> [String: Any] {
        value.getInputTypes().mapValues { type -> Any in
            if let type { return type }
            return NSNull()
        }
    }
    @objc(declaresInput:) public func declaresInput(_ name: String) -> Bool { value.declaresInput(name) }
    @objc(getNodeByName:) public func getNodeByName(_ name: String) -> TSWNode? {
        value.getNodeByName(name).map(TSWNode.init(node:))
    }
    @objc(getNodesByNames:) public func getNodesByNames(_ names: [String]) -> [Any] {
        value.getNodesByNames(names).map { node in node.map { TSWNode(node: $0) } ?? NSNull() }
    }
    @objc public func getValue() -> String { value.getValue() }
    @objc public func getVector() -> [CGFloat] { value.getVector() }
    @objc(getAttribute:) public func getAttribute(_ name: String) -> String? { value.getAttribute(name) }
    @objc(getRecursiveAttribute:) public func getRecursiveAttribute(_ name: String) -> String? {
        value.getRecursiveAttribute(name)
    }
    @objc(setMaterial:out:) public func setMaterial(_ material: TSWNodeMaterial, out: String?) {
        guard let nodeMaterial = material.material as? NodeMaterial else { return }
        value.setMaterial(nodeMaterial, out: out)
    }
    @objc public func toNodeGraphMaterial() -> TSWNodeMaterial? {
        TSWNodeMaterial(nodeMaterial: value.toNodeGraphMaterial())
    }
    @objc(resolveSurfaceShaderNode:) public func resolveSurfaceShaderNode(
        _ nodeX: TSWMaterialXNode?
    ) -> TSWMaterialXNode? {
        value.resolveSurfaceShaderNode(nodeX?.value).map(TSWMaterialXNode.init(value:))
    }
    @objc public func toSurfaceMaterial() -> TSWNodeMaterial? {
        TSWNodeMaterial(nodeMaterial: value.toSurfaceMaterial())
    }
    @objc(toMaterialsWithMaterialName:) public func toMaterials(materialName: String?) -> [String: TSWNodeMaterial] {
        value.toMaterials(materialName: materialName).mapValues(TSWNodeMaterial.init(nodeMaterial:))
    }
    @objc(add:) public func add(_ materialXNode: TSWMaterialXNode) {
        value.add(materialXNode.value)
    }
}

// MARK: - MaterialX document and loader

@objc(TSWMaterialXDocument)
@MainActor
public final class TSWMaterialXDocument: NSObject {
    let documentValue: MaterialXDocument
    private var logHolder: TSWMaterialXLog?

    public override init() {
        documentValue = MaterialXDocument()
        logHolder = nil
        super.init()
    }

    init(document: MaterialXDocument) {
        documentValue = document
        logHolder = nil
        super.init()
    }

    @objc(initWithManager:path:log:archiveResolver:uvSpace:)
    public init(
        manager: TSWLoadingManager?,
        path: String,
        log: TSWMaterialXLog,
        archiveResolver: TSWMaterialXArchiveURIResolver?,
        uvSpace: String,
    ) {
        logHolder = log
        documentValue = MaterialXDocument(
            manager: manager?.value,
            path: path,
            log: log.value,
            archiveResolver: archiveResolver?.closure,
            uvSpace: uvSpace,
        )
        super.init()
    }

    @objc public var manager: TSWLoadingManager { TSWLoadingManager(value: documentValue.manager) }
    @objc public var path: String { documentValue.path }
    @objc public var log: TSWMaterialXLog {
        logHolder ?? TSWMaterialXLogSnapshot.make(log: documentValue.log)
    }
    @objc public var archiveResolver: TSWMaterialXArchiveURIResolver? {
        get { documentValue.archiveResolver.map(TSWMaterialXArchiveURIResolver.init(closure:)) }
        set { documentValue.archiveResolver = newValue?.closure }
    }
    @objc public var uvSpace: String { documentValue.uvSpace }
    @objc public var nodesXLib: [String: TSWMaterialXNode] {
        get { documentValue.nodesXLib.mapValues(TSWMaterialXNode.init(value:)) }
        set { documentValue.nodesXLib = newValue.mapValues(\.value) }
    }
    @objc public var imageLoader: TSWImageLoader { TSWImageLoader(loader: documentValue.imageLoader) }
    @objc public var textureLoader: TSWImageBitmapLoader {
        TSWImageBitmapLoader(loader: documentValue.textureLoader)
    }
    @objc public var textureCacheCount: Int { documentValue.textureCache.count }
    @objc public var pendingResourcesCount: Int { documentValue.pendingResources.count }
    @objc public var nodeResolver: TSWMaterialXNodeResolver? {
        get { documentValue.nodeResolver.map(TSWMaterialXNodeResolver.init(closure:)) }
        set { documentValue.nodeResolver = newValue?.closure }
    }
    @objc public var documentNodeDefs: [String: TSWMaterialXNodeDef]? {
        get { documentValue.documentNodeDefs.map { $0.mapValues(TSWMaterialXNodeDef.init(value:)) } }
        set { documentValue.documentNodeDefs = newValue.map { $0.mapValues(\.value) } }
    }
    @objc public var implementationGraphs: [String: TSWMaterialXNode] {
        get { documentValue.implementationGraphs.mapValues(TSWMaterialXNode.init(value:)) }
        set { documentValue.implementationGraphs = newValue.mapValues(\.value) }
    }
    @objc public var implementationGraphNodeCount: Int { documentValue.implementationGraphNodes.count }
    @objc public var scope: TSWMaterialXScope? {
        get { documentValue.scope.map(TSWMaterialXScope.init(value:)) }
        set { documentValue.scope = newValue?.value }
    }
    @objc public var rootScopeCount: Int { documentValue.rootScopes.count }
    @objc public var compileContext: TSWMaterialXCompileContext {
        TSWMaterialXCompileContext(value: documentValue.compileContext)
    }

    @objc(resolveTextureURI:) public func resolveTextureURI(_ uri: String) -> String {
        documentValue.resolveTextureURI(uri)
    }
    @objc(indexImplementations:) public func indexImplementations(_ rootNode: TSWMaterialXNode) {
        documentValue.indexImplementations(rootNode.value)
    }
    @objc(getScope:) public func getScope(_ materialXNode: TSWMaterialXNode) -> TSWMaterialXScope? {
        documentValue.getScope(materialXNode.value).map(TSWMaterialXScope.init(value:))
    }
    @objc(isInScope:) public func isInScope(_ materialXNode: TSWMaterialXNode) -> Bool {
        documentValue.isInScope(materialXNode.value)
    }
    @objc(getCachedNode:) public func getCachedNode(_ materialXNode: TSWMaterialXNode) -> TSWNode? {
        documentValue.getCachedNode(materialXNode.value).map(TSWNode.init(node:))
    }
    @objc(setCachedNode:node:) public func setCachedNode(_ materialXNode: TSWMaterialXNode, node: TSWNode) {
        documentValue.setCachedNode(materialXNode.value, node: node.wrappedNode)
    }
    @objc(compileImplementation:out:) public func compileImplementation(
        _ materialXNode: TSWMaterialXNode,
        out: String?,
    ) -> TSWNode? {
        documentValue.compileImplementation(materialXNode.value, out: out).map(TSWNode.init(node:))
    }
    @objc(setImplementationMaterial:material:out:) public func setImplementationMaterial(
        _ materialXNode: TSWMaterialXNode,
        material: TSWNodeMaterial,
        out: String?,
    ) -> Bool {
        guard let materialValue = material.material as? NodeMaterial else { return false }
        return documentValue.setImplementationMaterial(materialXNode.value, material: materialValue, out: out)
    }
    @objc(resolveImplementationShader:out:) public func resolveImplementationShader(
        _ materialXNode: TSWMaterialXNode,
        out: String?,
    ) -> TSWMaterialXNode? {
        documentValue.resolveImplementationShader(materialXNode.value, out: out).map(TSWMaterialXNode.init(value:))
    }
    @objc(getInterfaceInput:) public func getInterfaceInput(_ materialXNode: TSWMaterialXNode) -> TSWMaterialXNode? {
        documentValue.getInterfaceInput(materialXNode.value).map(TSWMaterialXNode.init(value:))
    }
    @objc(getInterfaceNode:) public func getInterfaceNode(_ materialXNode: TSWMaterialXNode) -> TSWNode? {
        documentValue.getInterfaceNode(materialXNode.value).map(TSWNode.init(node:))
    }
    @objc(waitForResourcesWithCompletion:)
    public func waitForResources(completion: @escaping () -> Void) {
        Task { @MainActor in
            await documentValue.waitForResources()
            completion()
        }
    }
    @objc(addMaterialXNode:) public func addMaterialXNode(_ materialXNode: TSWMaterialXNode) {
        documentValue.addMaterialXNode(materialXNode.value)
    }
    @objc(getMaterialXNodeWithNames:) public func getMaterialXNode(_ names: [String]) -> TSWMaterialXNode? {
        documentValue.getMaterialXNode(names).map(TSWMaterialXNode.init(value:))
    }
    @objc public func getDocumentNodeDefs() -> [String: TSWMaterialXNodeDef] {
        documentValue.getDocumentNodeDefs().mapValues(TSWMaterialXNodeDef.init(value:))
    }
    @objc(parseNode:nodePath:) public func parseNode(
        _ nodeXML: TSWMaterialXXMLNode,
        nodePath: String,
    ) -> TSWMaterialXNode {
        TSWMaterialXNode(value: documentValue.parseNode(nodeXML.value, nodePath: nodePath))
    }
    @objc(parseText:materialName:options:error:)
    public func parseText(
        _ text: String,
        materialName: String?,
        options: TSWMaterialXParseOptions,
    ) throws -> TSWMaterialXParseResult {
        TSWMaterialXParseResult(
            value: try documentValue.parse(text, materialName: materialName, options: options.value)
        )
    }
}

@objc(TSWMaterialXNodeLibrary)
@MainActor
public final class TSWMaterialXNodeLibrary: NSObject {
    @objc public static var elements: [TSWMaterialXLibraryNode] {
        MaterialXNodeLibrary.elements.map(TSWMaterialXLibraryNode.init(value:))
    }
    @objc public static var mtlXLibrary: [String: TSWMaterialXLibraryNode] {
        MaterialXNodeLibrary.mtlXLibrary.mapValues(TSWMaterialXLibraryNode.init(value:))
    }
    @objc(installInContext:) public static func install(in context: TSWMaterialXCompileContext) {
        MaterialXNodeLibrary.install(in: context.value)
    }
    @objc(installInDocument:) public static func install(in document: TSWMaterialXDocument) {
        MaterialXNodeLibrary.install(in: document.documentValue)
    }
    @objc(makeCompileContextWithUVSpace:) public static func makeCompileContext(
        uvSpace: String
    ) -> TSWMaterialXCompileContext {
        TSWMaterialXCompileContext(value: MaterialXNodeLibrary.makeCompileContext(uvSpace: uvSpace))
    }
}

@objc(TSWMaterialXSurfaceMapper)
@MainActor
public final class TSWMaterialXSurfaceMapper: NSObject {
    private let value: MaterialXSurfaceMapper?

    init(value: MaterialXSurfaceMapper) {
        self.value = value
        super.init()
    }

    @objc public var category: String { value?.category ?? "" }

    @objc(applyToMaterial:inputs:log:nodeName:authored:inputTypes:)
    public func apply(
        _ material: TSWNodeMaterial,
        inputs: [String: TSWNode],
        log: TSWMaterialXLog,
        nodeName: String?,
        authored: [String: TSWNode],
        inputTypes: [String: String],
    ) {
        guard let value, let materialValue = material.material as? NodeMaterial else { return }
        value.apply(
            materialValue,
            inputs.mapValues(\.wrappedNode),
            log.value,
            nodeName,
            authored.mapValues(\.wrappedNode),
            inputTypes,
        )
    }
}

@objc(TSWMaterialXLoader)
@MainActor
public final class TSWMaterialXLoader: NSObject {
    private let loader = MaterialXLoader()

    @objc public override init() { super.init() }

    @objc public func dispose() -> TSWMaterialXLoader {
        _ = loader.dispose()
        return self
    }

    @objc(loadURL:onLoad:onError:)
    public func loadURL(
        _ url: String,
        onLoad: @escaping (TSWMaterialXParseResult) -> Void,
        onError: @escaping (NSError) -> Void,
    ) {
        loadURL(url, options: TSWMaterialXLoaderOptions(), onLoad: onLoad, onError: onError)
    }

    @objc(loadURL:options:onLoad:onError:)
    public func loadURL(
        _ url: String,
        options: TSWMaterialXLoaderOptions,
        onLoad: @escaping (TSWMaterialXParseResult) -> Void,
        onError: @escaping (NSError) -> Void,
    ) {
        Task { @MainActor in
            do {
                let result = try await loader.loadAsync(url, options: options.value)
                onLoad(TSWMaterialXParseResult(value: result))
            } catch {
                onError(tswLoaderFacadesNSError(error))
            }
        }
    }

    @objc(parseText:options:error:)
    public func parseText(_ text: String, options: TSWMaterialXLoaderOptions) throws -> TSWMaterialXParseResult {
        TSWMaterialXParseResult(value: try loader.parse(text, options: options.value))
    }

    @objc(parseBuffer:url:options:error:)
    public func parseBuffer(
        _ data: Data,
        url: String,
        options: TSWMaterialXLoaderOptions,
    ) throws -> TSWMaterialXParseResult {
        TSWMaterialXParseResult(value: try loader.parseBuffer(data, url, options: options.value))
    }
}

// MARK: - USD types

@objc(TSWSpecType)
@MainActor
public final class TSWSpecType: NSObject {
    let value: SpecType
    let valid: Bool

    @objc(initWithRawValue:)
    public init(rawValue: Int) {
        if let resolved = SpecType(rawValue: rawValue) {
            value = resolved
            valid = true
        } else {
            value = .unknown
            valid = false
        }
        super.init()
    }

    init(value: SpecType) {
        self.value = value
        valid = true
        super.init()
    }

    @objc public var rawValue: Int { value.rawValue }
    @objc public var isValid: Bool { valid }
    @objc public var name: String { String(describing: value) }

    @objc(equals:) public func equals(_ other: TSWSpecType) -> Bool { value == other.value }

    @objc public static var unknown: TSWSpecType { TSWSpecType(value: .unknown) }
    @objc public static var attribute: TSWSpecType { TSWSpecType(value: .attribute) }
    @objc public static var connection: TSWSpecType { TSWSpecType(value: .connection) }
    @objc public static var expression: TSWSpecType { TSWSpecType(value: .expression) }
    @objc public static var mapper: TSWSpecType { TSWSpecType(value: .mapper) }
    @objc public static var mapperArg: TSWSpecType { TSWSpecType(value: .mapperArg) }
    @objc public static var prim: TSWSpecType { TSWSpecType(value: .prim) }
    @objc public static var pseudoRoot: TSWSpecType { TSWSpecType(value: .pseudoRoot) }
    @objc public static var relationship: TSWSpecType { TSWSpecType(value: .relationship) }
    @objc public static var relationshipTarget: TSWSpecType { TSWSpecType(value: .relationshipTarget) }
    @objc public static var variant: TSWSpecType { TSWSpecType(value: .variant) }
    @objc public static var variantSet: TSWSpecType { TSWSpecType(value: .variantSet) }
}

@objc(TSWUSDAFieldValue)
@MainActor
public final class TSWUSDAFieldValue: NSObject {
    let value: USDAFieldValue

    init(value: USDAFieldValue) {
        self.value = value
        super.init()
    }

    @objc public var kind: Int {
        switch value {
        case .undefined: return 0
        case .null: return 1
        case .string: return 2
        case .number: return 3
        case .bool: return 4
        case .array: return 5
        case .object: return 6
        }
    }
    @objc public var isDefined: Bool {
        switch value {
        case .undefined, .null: return false
        default: return true
        }
    }
    @objc public var stringValue: String? { value.stringValue }
    @objc public var numberValue: NSNumber? { value.numberValue.map { NSNumber(value: $0) } }
    @objc public var boolValue: NSNumber? {
        if case .bool(let flag) = value { return NSNumber(value: flag) }
        return nil
    }
    @objc public var arrayValue: [TSWUSDAFieldValue]? {
        if case .array(let items) = value {
            return items.map(TSWUSDAFieldValue.init(value:))
        }
        return nil
    }
    @objc public var objectValue: [String: TSWUSDAFieldValue]? {
        if case .object(let entries) = value {
            return entries.mapValues(TSWUSDAFieldValue.init(value:))
        }
        return nil
    }

    @objc public static func undefinedValue() -> TSWUSDAFieldValue { TSWUSDAFieldValue(value: .undefined) }
    @objc public static func nullValue() -> TSWUSDAFieldValue { TSWUSDAFieldValue(value: .null) }
    @objc(stringWithValue:) public static func string(_ value: String) -> TSWUSDAFieldValue {
        TSWUSDAFieldValue(value: .string(value))
    }
    @objc(numberWithValue:) public static func number(_ value: Double) -> TSWUSDAFieldValue {
        TSWUSDAFieldValue(value: .number(value))
    }
    @objc(boolWithValue:) public static func bool(_ value: Bool) -> TSWUSDAFieldValue {
        TSWUSDAFieldValue(value: .bool(value))
    }
}

@objc(TSWUSDAObject)
@MainActor
public final class TSWUSDAObject: NSObject {
    var value: USDAObject

    public override init() {
        value = USDAObject()
        super.init()
    }

    init(value: USDAObject) {
        self.value = value
        super.init()
    }

    @objc public var keys: [String] { value.keys }
    @objc public var metadataKeys: [String] { value.valueMetadata.keys.sorted() }

    @objc(stringForKey:) public func string(forKey key: String) -> String? { value.string(forKey: key) }
    @objc(objectForKey:) public func object(forKey key: String) -> TSWUSDAObject? {
        value.object(forKey: key).map(TSWUSDAObject.init(value:))
    }
    @objc(metadataForKey:) public func metadata(forKey key: String) -> TSWUSDAObject? {
        value.metadata(forKey: key).map(TSWUSDAObject.init(value:))
    }
    @objc(setString:forKey:) public func setString(_ string: String, forKey key: String) {
        value.setString(string, forKey: key)
    }
    @objc(setObject:forKey:) public func setObject(_ object: TSWUSDAObject, forKey key: String) {
        value.setObject(object.value, forKey: key)
    }
    @objc(setMetadata:forKey:) public func setMetadata(_ metadata: TSWUSDAObject, forKey key: String) {
        value.setMetadata(metadata.value, forKey: key)
    }
}

@objc(TSWUSDATimeSamples)
@MainActor
public final class TSWUSDATimeSamples: NSObject {
    var value: USDATimeSamples

    public override init() {
        value = USDATimeSamples()
        super.init()
    }

    @objc(initWithTimes:values:)
    public init(times: [Double], values: [TSWUSDAFieldValue]) {
        value = USDATimeSamples(times: times, values: values.map(\.value))
        super.init()
    }

    init(value: USDATimeSamples) {
        self.value = value
        super.init()
    }

    @objc public var times: [Double] {
        get { value.times }
        set { value.times = newValue }
    }
    @objc public var values: [TSWUSDAFieldValue] {
        get { value.values.map(TSWUSDAFieldValue.init(value:)) }
        set { value.values = newValue.map(\.value) }
    }
}

@objc(TSWUSDASpecFields)
@MainActor
public final class TSWUSDASpecFields: NSObject {
    var value: USDASpecFields

    public override init() {
        value = USDASpecFields()
        super.init()
    }

    init(value: USDASpecFields) {
        self.value = value
        super.init()
    }

    @objc public var typeName: String? {
        get { value.typeName }
        set { value.typeName = newValue }
    }
    @objc public var upAxis: String? {
        get { value.upAxis }
        set { value.upAxis = newValue }
    }
    @objc public var defaultPrim: String? {
        get { value.defaultPrim }
        set { value.defaultPrim = newValue }
    }
    @objc public var metersPerUnit: NSNumber? {
        get { value.metersPerUnit.map { NSNumber(value: $0) } }
        set { value.metersPerUnit = newValue.map { CGFloat($0.doubleValue) } }
    }
    @objc public var framesPerSecond: NSNumber? {
        get { value.framesPerSecond.map { NSNumber(value: $0) } }
        set { value.framesPerSecond = newValue.map { CGFloat($0.doubleValue) } }
    }
    @objc public var timeCodesPerSecond: NSNumber? {
        get { value.timeCodesPerSecond.map { NSNumber(value: $0) } }
        set { value.timeCodesPerSecond = newValue.map { CGFloat($0.doubleValue) } }
    }
    @objc public var primChildren: [String]? {
        get { value.primChildren }
        set { value.primChildren = newValue }
    }
    @objc public var references: [String]? {
        get { value.references }
        set { value.references = newValue }
    }
    @objc public var payload: String? {
        get { value.payload }
        set { value.payload = newValue }
    }
    @objc public var variantSelection: [String: String]? {
        get { value.variantSelection }
        set { value.variantSelection = newValue }
    }
    @objc public var xformOpOrder: [String]? {
        get { value.xformOpOrder }
        set { value.xformOpOrder = newValue }
    }
    @objc public var targetPaths: [String]? {
        get { value.targetPaths }
        set { value.targetPaths = newValue }
    }
    @objc public var bindMaterialAs: String? {
        get { value.bindMaterialAs }
        set { value.bindMaterialAs = newValue }
    }
    @objc public var connectionPaths: [String]? {
        get { value.connectionPaths }
        set { value.connectionPaths = newValue }
    }
    @objc public var timeSamples: TSWUSDATimeSamples? {
        get { value.timeSamples.map(TSWUSDATimeSamples.init(value:)) }
        set { value.timeSamples = newValue?.value }
    }
    @objc public var defaultValue: TSWUSDAFieldValue? {
        get { value.default.map(TSWUSDAFieldValue.init(value:)) }
        set { value.default = newValue?.value }
    }
    @objc public var elementSize: NSNumber? {
        get { value.elementSize.map { NSNumber(value: $0) } }
        set { value.elementSize = newValue?.intValue }
    }
}

@objc(TSWUSDASpec)
@MainActor
public final class TSWUSDASpec: NSObject {
    var value: USDASpec

    public override init() {
        value = USDASpec(specType: .unknown)
        super.init()
    }

    @objc(initWithSpecType:)
    public init(specType: TSWSpecType) {
        value = USDASpec(specType: specType.value)
        super.init()
    }

    @objc(initWithSpecType:fields:)
    public init(specType: TSWSpecType, fields: TSWUSDASpecFields) {
        value = USDASpec(specType: specType.value, fields: fields.value)
        super.init()
    }

    init(value: USDASpec) {
        self.value = value
        super.init()
    }

    @objc public var specType: TSWSpecType {
        get { TSWSpecType(value: value.specType) }
        set { value.specType = newValue.value }
    }
    @objc public var fields: TSWUSDASpecFields {
        get {
            let wrapper = TSWUSDASpecFields()
            wrapper.value = value.fields
            return wrapper
        }
        set { value.fields = newValue.value }
    }
}

@objc(TSWUSDAParsedData)
@MainActor
public final class TSWUSDAParsedData: NSObject {
    var value: USDAParsedData

    public override init() {
        value = USDAParsedData()
        super.init()
    }

    @objc(initWithSpecsByPath:)
    public init(specsByPath: [String: TSWUSDASpec]) {
        value = USDAParsedData(specsByPath: specsByPath.mapValues(\.value))
        super.init()
    }

    init(value: USDAParsedData) {
        self.value = value
        super.init()
    }

    @objc public var specsByPath: [String: TSWUSDASpec] {
        get { value.specsByPath.mapValues(TSWUSDASpec.init(value:)) }
        set { value.specsByPath = newValue.mapValues(\.value) }
    }
}

@objc(TSWUSDAParser)
@MainActor
public final class TSWUSDAParser: NSObject {
    private let parser = USDAParser()

    @objc public override init() { super.init() }

    @objc(parseText:) public func parseText(_ text: String) -> TSWUSDAObject {
        TSWUSDAObject(value: parser.parseText(text))
    }

    @objc(parseData:) public func parseData(_ text: String) -> TSWUSDAParsedData {
        TSWUSDAParsedData(value: parser.parseData(text))
    }
}

@objc(TSWUSDCParser)
@MainActor
public final class TSWUSDCParser: NSObject {
    private let parser = USDCParser()

    @objc public override init() { super.init() }

    @objc(parseData:) public func parseData(_ buffer: Data) -> TSWUSDAParsedData {
        TSWUSDAParsedData(value: parser.parseData(buffer))
    }
}

@objc(TSWUSDComposer)
@MainActor
public final class TSWUSDComposer: NSObject {
    private let composer: USDComposer

    public override init() {
        composer = USDComposer()
        super.init()
    }

    @objc(initWithManager:)
    public init(manager: TSWLoadingManager?) {
        composer = USDComposer(manager?.value)
        super.init()
    }

    @objc public var manager: TSWLoadingManager? { composer.manager.map { TSWLoadingManager(value: $0) } }
    @objc public var imageLoader: TSWImageLoader { TSWImageLoader(loader: composer.imageLoader) }
    @objc public var textureCache: [String: TSWTexture] {
        get { composer.textureCache.mapValues(TSWTexture.init(texture:)) }
        set { composer.textureCache = newValue.mapValues(\.texture) }
    }
    @objc public var texturePromiseCount: Int { composer.texturePromises.count }
    @objc public var specsByPath: [String: TSWUSDASpec] {
        get { composer.specsByPath.mapValues(TSWUSDASpec.init(value:)) }
        set { composer.specsByPath = newValue.mapValues(\.value) }
    }
    @objc public var assets: [String: Any] {
        get { composer.assets }
        set { composer.assets = newValue }
    }
    @objc public var externalVariantSelections: [String: String] {
        get { composer.externalVariantSelections }
        set { composer.externalVariantSelections = newValue }
    }
    @objc public var basePath: String {
        get { composer.basePath }
        set { composer.basePath = newValue }
    }

    @objc(composeParsedData:assets:variantSelections:basePath:)
    public func compose(
        _ parsedData: TSWUSDAParsedData,
        assets: [String: Any],
        variantSelections: [String: String],
        basePath: String,
    ) -> TSWGroup {
        TSWGroup(group: composer.compose(parsedData.value, assets, variantSelections, basePath))
    }

    @objc(applyTransformToObject:fields:attrs:)
    public func applyTransform(
        _ object: TSWObject3D,
        fields: TSWUSDASpecFields,
        attrs: [String: TSWUSDAFieldValue],
    ) {
        composer.applyTransform(object.object, fields: fields.value, attrs: attrs.mapValues(\.value))
    }

    @objc(resolveAttributeValueAtPath:)
    public func resolveAttributeValue(atPath path: String) -> TSWUSDAFieldValue? {
        composer._resolveAttributeValue(path).map(TSWUSDAFieldValue.init(value:))
    }

    @objc(getAttributesAtPath:)
    public func getAttributes(_ path: String) -> [String: TSWUSDAFieldValue] {
        composer._getAttributes(path).mapValues(TSWUSDAFieldValue.init(value:))
    }

    @objc(getMaterialBindingSpecForPrimPath:)
    public func getMaterialBindingSpec(_ primPath: String) -> TSWUSDASpec? {
        composer._getMaterialBindingSpec(primPath).map(TSWUSDASpec.init(value:))
    }

    @objc(getMaterialBindingTargetForPrimPath:)
    public func getMaterialBindingTarget(_ primPath: String) -> String? {
        composer._getMaterialBindingTarget(primPath)
    }
}

// MARK: - Format value types

@objc(TSWEXRHeaderChannel)
@MainActor
public final class TSWEXRHeaderChannel: NSObject {
    var value: EXRHeader.Channel
    public override init() {
        value = EXRHeader.Channel(name: "", pixelType: 0)
        super.init()
    }
    @objc(initWithName:pixelType:pLinear:xSampling:ySampling:)
    public init(name: String, pixelType: Int, pLinear: Bool, xSampling: Int, ySampling: Int) {
        value = EXRHeader.Channel(
            name: name,
            pixelType: pixelType,
            pLinear: pLinear,
            xSampling: xSampling,
            ySampling: ySampling,
        )
        super.init()
    }
    init(value: EXRHeader.Channel) {
        self.value = value
        super.init()
    }
    @objc public var name: String {
        get { value.name }
        set { value.name = newValue }
    }
    @objc public var pixelType: Int {
        get { value.pixelType }
        set { value.pixelType = newValue }
    }
    @objc public var pLinear: Bool {
        get { value.pLinear }
        set { value.pLinear = newValue }
    }
    @objc public var xSampling: Int {
        get { value.xSampling }
        set { value.xSampling = newValue }
    }
    @objc public var ySampling: Int {
        get { value.ySampling }
        set { value.ySampling = newValue }
    }
}

@objc(TSWEXRHeaderBox)
@MainActor
public final class TSWEXRHeaderBox: NSObject {
    var value: EXRHeader.Box
    public override init() {
        value = EXRHeader.Box()
        super.init()
    }
    @objc(initWithXMin:yMin:xMax:yMax:)
    public init(xMin: Int, yMin: Int, xMax: Int, yMax: Int) {
        value = EXRHeader.Box(xMin: xMin, yMin: yMin, xMax: xMax, yMax: yMax)
        super.init()
    }
    init(value: EXRHeader.Box) {
        self.value = value
        super.init()
    }
    @objc public var xMin: Int {
        get { value.xMin }
        set { value.xMin = newValue }
    }
    @objc public var yMin: Int {
        get { value.yMin }
        set { value.yMin = newValue }
    }
    @objc public var xMax: Int {
        get { value.xMax }
        set { value.xMax = newValue }
    }
    @objc public var yMax: Int {
        get { value.yMax }
        set { value.yMax = newValue }
    }
}

@objc(TSWEXRHeader)
@MainActor
public final class TSWEXRHeader: NSObject {
    var value: EXRHeader

    public override init() {
        value = EXRHeader()
        super.init()
    }

    @objc(initWithCompression:dataWindow:displayWindow:channels:lineOrder:pixelAspectRatio:version:spec:)
    public init(
        compression: String,
        dataWindow: TSWEXRHeaderBox,
        displayWindow: TSWEXRHeaderBox,
        channels: [TSWEXRHeaderChannel],
        lineOrder: String,
        pixelAspectRatio: CGFloat,
        version: Int,
        spec: Int,
    ) {
        value = EXRHeader(
            compression: compression,
            dataWindow: dataWindow.value,
            displayWindow: displayWindow.value,
            channels: channels.map(\.value),
            lineOrder: lineOrder,
            pixelAspectRatio: pixelAspectRatio,
            version: version,
            spec: spec,
        )
        super.init()
    }

    init(value: EXRHeader) {
        self.value = value
        super.init()
    }

    @objc public var compression: String {
        get { value.compression }
        set { value.compression = newValue }
    }
    @objc public var dataWindow: TSWEXRHeaderBox {
        get { TSWEXRHeaderBox(value: value.dataWindow) }
        set { value.dataWindow = newValue.value }
    }
    @objc public var displayWindow: TSWEXRHeaderBox {
        get { TSWEXRHeaderBox(value: value.displayWindow) }
        set { value.displayWindow = newValue.value }
    }
    @objc public var channels: [TSWEXRHeaderChannel] {
        get { value.channels.map(TSWEXRHeaderChannel.init(value:)) }
        set { value.channels = newValue.map(\.value) }
    }
    @objc public var lineOrder: String {
        get { value.lineOrder }
        set { value.lineOrder = newValue }
    }
    @objc public var pixelAspectRatio: CGFloat {
        get { value.pixelAspectRatio }
        set { value.pixelAspectRatio = newValue }
    }
    @objc public var version: Int {
        get { value.version }
        set { value.version = newValue }
    }
    @objc public var spec: Int {
        get { value.spec }
        set { value.spec = newValue }
    }
}

@objc(TSWImageBitmapOptions)
@MainActor
public final class TSWImageBitmapOptions: NSObject {
    var value: ImageBitmapOptions

    public override init() {
        value = ImageBitmapOptions()
        super.init()
    }

    @objc(initWithImageOrientation:premultiplyAlpha:colorSpaceConversion:resizeWidth:resizeHeight:resizeQuality:)
    public init(
        imageOrientation: String?,
        premultiplyAlpha: String?,
        colorSpaceConversion: String?,
        resizeWidth: NSNumber?,
        resizeHeight: NSNumber?,
        resizeQuality: String?,
    ) {
        value = ImageBitmapOptions(
            imageOrientation: imageOrientation,
            premultiplyAlpha: premultiplyAlpha,
            colorSpaceConversion: colorSpaceConversion,
            resizeWidth: resizeWidth?.intValue,
            resizeHeight: resizeHeight?.intValue,
            resizeQuality: resizeQuality,
        )
        super.init()
    }

    init(value: ImageBitmapOptions) {
        self.value = value
        super.init()
    }

    @objc public var imageOrientation: String? {
        get { value.imageOrientation }
        set { value.imageOrientation = newValue }
    }
    @objc public var premultiplyAlpha: String? {
        get { value.premultiplyAlpha }
        set { value.premultiplyAlpha = newValue }
    }
    @objc public var colorSpaceConversion: String? {
        get { value.colorSpaceConversion }
        set { value.colorSpaceConversion = newValue }
    }
    @objc public var resizeWidth: NSNumber? {
        get { value.resizeWidth.map { NSNumber(value: $0) } }
        set { value.resizeWidth = newValue?.intValue }
    }
    @objc public var resizeHeight: NSNumber? {
        get { value.resizeHeight.map { NSNumber(value: $0) } }
        set { value.resizeHeight = newValue?.intValue }
    }
    @objc public var resizeQuality: String? {
        get { value.resizeQuality }
        set { value.resizeQuality = newValue }
    }
}

@objc(TSWPackedSphericalHarmonicsBand)
@MainActor
public final class TSWPackedSphericalHarmonicsBand: NSObject {
    var value: PackedSphericalHarmonicsBand

    public override init() {
        value = PackedSphericalHarmonicsBand(packed: [], bytes: [])
        super.init()
    }

    @objc(initWithPacked:bytes:)
    public init(packed: [UInt32], bytes: [UInt8]) {
        value = PackedSphericalHarmonicsBand(packed: packed, bytes: bytes)
        super.init()
    }

    init(value: PackedSphericalHarmonicsBand) {
        self.value = value
        super.init()
    }

    @objc public var packed: [UInt32] {
        get { value.packed }
        set { value.packed = newValue }
    }
    @objc public var bytes: [UInt8] {
        get { value.bytes }
        set { value.bytes = newValue }
    }
}

@objc(TSWKMZResult)
@MainActor
public final class TSWKMZResult: NSObject {
    let result: KMZResult

    init(value: KMZResult) {
        result = value
        super.init()
    }

    @objc(initWithScene:)
    public init(scene: TSWGroup) {
        result = KMZResult(scene: scene.object as! Group)
        super.init()
    }

    @objc public var scene: TSWGroup { TSWGroup(group: result.scene) }
}

@objc(TSWLUT3dlResult)
@MainActor
public final class TSWLUT3dlResult: NSObject {
    var value: LUT3dlResult

    public override init() {
        value = LUT3dlResult(size: 0, texture3D: Data3DTexture())
        super.init()
    }

    @objc(initWithSize:texture3D:)
    public init(size: Int, texture3D: TSWTexture) {
        value = LUT3dlResult(size: size, texture3D: texture3D.texture as? Data3DTexture ?? Data3DTexture())
        super.init()
    }

    init(value: LUT3dlResult) {
        self.value = value
        super.init()
    }

    @objc public var size: Int {
        get { value.size }
        set { value.size = newValue }
    }
    @objc public var texture3D: TSWTexture {
        get { TSWTexture(texture: value.texture3D) }
        set { value.texture3D = newValue.texture as? Data3DTexture ?? Data3DTexture() }
    }
}

@objc(TSWLUTCubeResult)
@MainActor
public final class TSWLUTCubeResult: NSObject {
    var value: LUTCubeResult

    public override init() {
        value = LUTCubeResult(
            title: nil,
            size: 0,
            domainMin: Vector3(),
            domainMax: Vector3(),
            texture3D: Data3DTexture(),
        )
        super.init()
    }

    @objc(initWithTitle:size:domainMin:domainMax:texture3D:)
    public init(title: String?, size: Int, domainMin: TSWVector3, domainMax: TSWVector3, texture3D: TSWTexture) {
        value = LUTCubeResult(
            title: title,
            size: size,
            domainMin: domainMin.value,
            domainMax: domainMax.value,
            texture3D: texture3D.texture as? Data3DTexture ?? Data3DTexture(),
        )
        super.init()
    }

    init(value: LUTCubeResult) {
        self.value = value
        super.init()
    }

    @objc public var title: String? {
        get { value.title }
        set { value.title = newValue }
    }
    @objc public var size: Int {
        get { value.size }
        set { value.size = newValue }
    }
    @objc public var domainMin: TSWVector3 {
        get { TSWVector3(value: value.domainMin) }
        set { value.domainMin = newValue.value }
    }
    @objc public var domainMax: TSWVector3 {
        get { TSWVector3(value: value.domainMax) }
        set { value.domainMax = newValue.value }
    }
    @objc public var texture3D: TSWTexture {
        get { TSWTexture(texture: value.texture3D) }
        set { value.texture3D = newValue.texture as? Data3DTexture ?? Data3DTexture() }
    }
}

@objc(TSWLUTImageResult)
@MainActor
public final class TSWLUTImageResult: NSObject {
    @objc public var size: Int
    @objc public var texture3D: TSWTexture

    public override init() {
        size = 0
        texture3D = TSWTexture()
        super.init()
    }

    init(value: LUTImageResult) {
        size = value.size
        texture3D = TSWTexture(texture: value.texture3D)
        super.init()
    }
}

@objc(TSWMDDLoaderResult)
@MainActor
public final class TSWMDDLoaderResult: NSObject {
    var value: MDDLoaderResult

    public override init() {
        value = MDDLoaderResult(morphTargets: [], clip: AnimationClip())
        super.init()
    }

    @objc(initWithMorphTargets:clip:)
    public init(morphTargets: [TSWBufferAttribute], clip: TSWAnimationClip) {
        value = MDDLoaderResult(morphTargets: morphTargets.map(\.attribute), clip: clip.clip)
        super.init()
    }

    init(value: MDDLoaderResult) {
        self.value = value
        super.init()
    }

    @objc public var morphTargets: [TSWBufferAttribute] {
        get { value.morphTargets.map(TSWBufferAttribute.init(attribute:)) }
        set { value.morphTargets = newValue.map(\.attribute) }
    }
    @objc public var clip: TSWAnimationClip {
        get { TSWAnimationClip(clip: value.clip) }
        set { value.clip = newValue.clip }
    }
}

@objc(TSWPDBLoaderResult)
@MainActor
public final class TSWPDBLoaderResult: NSObject {
    @objc public var geometryAtoms: TSWBufferGeometry
    @objc public var geometryBonds: TSWBufferGeometry
    @objc public var atoms: [Any]

    public override init() {
        geometryAtoms = TSWBufferGeometry()
        geometryBonds = TSWBufferGeometry()
        atoms = []
        super.init()
    }

    @objc(initWithGeometryAtoms:geometryBonds:atoms:)
    public init(geometryAtoms: TSWBufferGeometry, geometryBonds: TSWBufferGeometry, atoms: [Any]) {
        self.geometryAtoms = geometryAtoms
        self.geometryBonds = geometryBonds
        self.atoms = atoms
        super.init()
    }

    init(value: PDBLoaderResult) {
        geometryAtoms = TSWBufferGeometry(bufferGeometry: value.geometryAtoms)
        geometryBonds = TSWBufferGeometry(bufferGeometry: value.geometryBonds)
        atoms = value.atoms.map { $0 as Any }
        super.init()
    }
}

@objc(TSWSVGResult)
@MainActor
public final class TSWSVGResult: NSObject {
    @objc public var paths: [TSWShapePath]
    @objc public var xml: String

    public override init() {
        paths = []
        xml = ""
        super.init()
    }

    @objc(initWithPaths:xml:)
    public init(paths: [TSWShapePath], xml: String) {
        self.paths = paths
        self.xml = xml
        super.init()
    }

    init(value: SVGResult) {
        paths = value.paths.map(TSWShapePath.init(shapePath:))
        xml = value.xml
        super.init()
    }
}

extension TSWShapePath {
    convenience init(shapePath: ShapePath) {
        self.init()
        value.type = shapePath.type
        value.color = shapePath.color
        value.subPaths = shapePath.subPaths
        value.currentPath = shapePath.currentPath
        value.userData = shapePath.userData
    }
}

@objc(TSWTTFFontGlyph)
@MainActor
public final class TSWTTFFontGlyph: NSObject {
    var value: TTFFontData.Glyph
    public override init() {
        value = TTFFontData.Glyph()
        super.init()
    }
    @objc(initWithHa:xMin:xMax:o:)
    public init(ha: Int, xMin: Int, xMax: Int, o: String) {
        value = TTFFontData.Glyph(ha: ha, xMin: xMin, xMax: xMax, o: o)
        super.init()
    }
    init(value: TTFFontData.Glyph) {
        self.value = value
        super.init()
    }
    @objc public var ha: Int {
        get { value.ha }
        set { value.ha = newValue }
    }
    @objc public var xMin: Int {
        get { value.xMin }
        set { value.xMin = newValue }
    }
    @objc public var xMax: Int {
        get { value.xMax }
        set { value.xMax = newValue }
    }
    @objc public var o: String {
        get { value.o }
        set { value.o = newValue }
    }
}

@objc(TSWTTFFontBoundingBox)
@MainActor
public final class TSWTTFFontBoundingBox: NSObject {
    var value: TTFFontData.BoundingBox
    public override init() {
        value = TTFFontData.BoundingBox()
        super.init()
    }
    @objc(initWithXMin:xMax:yMin:yMax:)
    public init(xMin: Int, xMax: Int, yMin: Int, yMax: Int) {
        value = TTFFontData.BoundingBox(xMin: xMin, xMax: xMax, yMin: yMin, yMax: yMax)
        super.init()
    }
    init(value: TTFFontData.BoundingBox) {
        self.value = value
        super.init()
    }
    @objc public var xMin: Int {
        get { value.xMin }
        set { value.xMin = newValue }
    }
    @objc public var xMax: Int {
        get { value.xMax }
        set { value.xMax = newValue }
    }
    @objc public var yMin: Int {
        get { value.yMin }
        set { value.yMin = newValue }
    }
    @objc public var yMax: Int {
        get { value.yMax }
        set { value.yMax = newValue }
    }
}

@objc(TSWTTFFontData)
@MainActor
public final class TSWTTFFontData: NSObject {
    var value: TTFFontData

    public override init() {
        value = TTFFontData()
        super.init()
    }

    @objc(
        initWithGlyphs:
        familyName:
        ascender:
        descender:
        underlinePosition:
        underlineThickness:
        boundingBox:
        resolution:
        originalFontInformation:
    )
    public init(
        glyphs: [String: TSWTTFFontGlyph],
        familyName: String,
        ascender: Int,
        descender: Int,
        underlinePosition: Int,
        underlineThickness: Int,
        boundingBox: TSWTTFFontBoundingBox,
        resolution: Int,
        originalFontInformation: [String: String],
    ) {
        value = TTFFontData(
            glyphs: glyphs.mapValues(\.value),
            familyName: familyName,
            ascender: ascender,
            descender: descender,
            underlinePosition: underlinePosition,
            underlineThickness: underlineThickness,
            boundingBox: boundingBox.value,
            resolution: resolution,
            originalFontInformation: originalFontInformation,
        )
        super.init()
    }

    init(value: TTFFontData) {
        self.value = value
        super.init()
    }

    @objc public var glyphs: [String: TSWTTFFontGlyph] {
        get { value.glyphs.mapValues(TSWTTFFontGlyph.init(value:)) }
        set { value.glyphs = newValue.mapValues(\.value) }
    }
    @objc public var familyName: String {
        get { value.familyName }
        set { value.familyName = newValue }
    }
    @objc public var ascender: Int {
        get { value.ascender }
        set { value.ascender = newValue }
    }
    @objc public var descender: Int {
        get { value.descender }
        set { value.descender = newValue }
    }
    @objc public var underlinePosition: Int {
        get { value.underlinePosition }
        set { value.underlinePosition = newValue }
    }
    @objc public var underlineThickness: Int {
        get { value.underlineThickness }
        set { value.underlineThickness = newValue }
    }
    @objc public var boundingBox: TSWTTFFontBoundingBox {
        get { TSWTTFFontBoundingBox(value: value.boundingBox) }
        set { value.boundingBox = newValue.value }
    }
    @objc public var resolution: Int {
        get { value.resolution }
        set { value.resolution = newValue }
    }
    @objc public var originalFontInformation: [String: String] {
        get { value.originalFontInformation }
        set { value.originalFontInformation = newValue }
    }
}

@objc(TSWVOXResult)
@MainActor
public final class TSWVOXResult: NSObject {
    var value: VOXResult

    @objc(initWithChunks:scene:)
    public init(chunks: [TSWVOXChunk], scene: TSWObject3D?) {
        value = VOXResult(chunks: chunks.map(\.value), scene: scene?.object)
        super.init()
    }

    init(value: VOXResult) {
        self.value = value
        super.init()
    }

    @objc public var chunks: [TSWVOXChunk] {
        value.chunks.map(TSWVOXChunk.init(value:))
    }
    @objc public var scene: TSWObject3D? {
        get { value.scene.map(TSWObject3D.init(object:)) }
        set { value.scene = newValue?.object }
    }
}

extension TSWVOXChunk {
    convenience init(value: VOXChunk) {
        self.init()
        self.value = value
    }
}
