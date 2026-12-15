import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath
import ThreeNodes
import ThreeTextures

// MARK: - Constants and value helpers

private let materialXCompileScalarTypes: Set<String> = ["boolean", "integer", "float"]
private let materialXCompileThreeComponentTypes: Set<String> = [
    "vector2", "vector3", "vector4", "color3", "color4",
]
private let materialXCompileSwitchMinIndex = 1
private let materialXCompileSwitchMaxIndex = 10
private let materialXCompileBooleanOperators: Set<String> = [
    "&&", "||", "^^", "!", "==", "!=", "<", ">", "<=", ">=",
]

@MainActor
private func elementNode(_ node: Node, _ index: Int) -> Node {
    let components = ["x", "y", "z", "w"]
    let safeIndex = max(0, min(index, components.count - 1))
    return SplitNode(node, components: components[safeIndex])
}

@MainActor
private func toVec3Channels(_ input: Node) -> Node {
    vec3(
        elementNode(input, 0),
        elementNode(input, 1),
        elementNode(input, 2),
    )
}

@MainActor
private func toBooleanNode(_ node: Node) -> Node {
    if node.nodeType == "bool" { return node }
    if let operatorNode = node as? OperatorNode,
        materialXCompileBooleanOperators.contains(operatorNode.op)
    {
        return node
    }
    if let constant = node as? ConstNode {
        if let value = constant.value as? Bool { return bool(value) }
        if let number = constantNumber(constant.value) { return bool(number != 0) }
        if let value = constant.value as? String {
            let normalized = value.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            return bool(normalized == "true" || normalized == "1")
        }
    }
    return node.notEqual(float(0))
}

@MainActor
private func constantNumber(_ value: Any?) -> CGFloat? {
    switch value {
    case let value as CGFloat: return value
    case let value as Double: return CGFloat(value)
    case let value as Int: return CGFloat(value)
    case let value as UInt: return CGFloat(value)
    case let value as Bool: return value ? 1 : 0
    case let value as NSNumber: return value.doubleValue
    default: return nil
    }
}

@MainActor
private func stringValue(_ node: Node?) -> String? {
    guard let node else { return nil }
    if let constant = node as? ConstNode, let value = constant.value as? String {
        return value
    }
    if let convert = node as? ConvertNode {
        return stringValue(convert.node)
    }
    return nil
}

private func parseIntValue(_ value: String?) -> Int {
    guard let value else { return 0 }
    let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
    var sign = 1
    var index = trimmed.startIndex
    if index < trimmed.endIndex, trimmed[index] == "-" {
        sign = -1
        index = trimmed.index(after: index)
    } else if index < trimmed.endIndex, trimmed[index] == "+" {
        index = trimmed.index(after: index)
    }
    var digits = ""
    while index < trimmed.endIndex, trimmed[index].isNumber {
        digits.append(trimmed[index])
        index = trimmed.index(after: index)
    }
    guard !digits.isEmpty, let parsed = Int(digits) else { return 0 }
    return sign * parsed
}

@MainActor
private func toBooleanMaskNode(_ node: Node) -> Node {
    toBooleanNode(node).select(float(1), float(0))
}

@MainActor
private func getZeroNodeForType(_ type: String?) -> Node {
    switch type {
    case "vector2": return vec2(0, 0)
    case "vector3", "color3": return vec3(0, 0, 0)
    case "vector4", "color4": return vec4(0, 0, 0, 0)
    default: return float(0)
    }
}

@MainActor
private func toTextureDefaultNode(_ node: Node, _ type: String?) -> Node {
    switch type {
    case "vector2":
        return vec4(
            elementNode(node, 0),
            elementNode(node, 1),
            float(0),
            float(1),
        )
    case "vector3", "color3":
        return vec4(
            elementNode(node, 0),
            elementNode(node, 1),
            elementNode(node, 2),
            float(1),
        )
    case "vector4", "color4":
        return ConvertNode(node, convertTo: "vec4")
    default:
        return vec4(node, float(0), float(0), float(1))
    }
}

@MainActor
private func inputNode(_ nodeX: MaterialXNode, _ name: String) -> Node {
    nodeX.getNodeByName(name) ?? float(0)
}

// MARK: - Texture helpers

@MainActor
private struct MaterialXCompileRegistryTextureInputs {
    let file: MaterialXNode?
    let uvNode: Node
    let textureFile: TextureNode?
    let defaultNode: Node
    let addressModes: MaterialXTextureAddressModes
}

@MainActor
private func getTextureInputs(
    _ nodeX: MaterialXNode,
    compileContext: MaterialXCompileContext,
) -> MaterialXCompileRegistryTextureInputs {
    let file = nodeX.getChildByName("file")
    let uvNode = nodeX.getNodeByName("texcoord") ?? compileContext.getTexcoordNode(0)
    let textureFile = file?.getTexture()
    let defaultNode = nodeX.getNodeByName("default") ?? float(0)
    let addressModes = nodeX.getTextureAddressModes()
    return MaterialXCompileRegistryTextureInputs(
        file: file,
        uvNode: uvNode,
        textureFile: textureFile,
        defaultNode: defaultNode,
        addressModes: addressModes,
    )
}

@MainActor
private func applyTextureAddressModeDefault(
    _ node: Node,
    uvNode: Node,
    addressModes: MaterialXTextureAddressModes,
    defaultNode: Node,
) -> Node {
    var outsideBounds: Node?
    if addressModes.u == "constant" {
        let u = elementNode(uvNode, 0)
        outsideBounds = u.lessThan(float(0)).or(u.greaterThan(float(1)))
    }
    if addressModes.v == "constant" {
        let v = elementNode(uvNode, 1)
        let vOutsideBounds = v.lessThan(float(0)).or(v.greaterThan(float(1)))
        if let existing = outsideBounds {
            outsideBounds = existing.or(vOutsideBounds)
        } else {
            outsideBounds = vOutsideBounds
        }
    }
    if let outsideBounds {
        return outsideBounds.select(defaultNode, node)
    }
    return node
}

@MainActor
private func sampleTexture(
    _ textureFile: TextureNode?,
    uvNode: Node,
    compileContext: MaterialXCompileContext,
    fallback: Node,
    addressModes: MaterialXTextureAddressModes? = nil,
    defaultNode: Node? = nil,
) -> Node {
    guard let textureFile else { return fallback }
    let textureUvNode = compileContext.mxFromBottomLeftUvSpace(uvNode)
    let sampled: Node = texture(textureFile.texture ?? Texture(), textureUvNode)
    guard let addressModes else { return sampled }
    return applyTextureAddressModeDefault(
        sampled,
        uvNode: textureUvNode,
        addressModes: addressModes,
        defaultNode: defaultNode ?? fallback,
    )
}

@MainActor
private final class MaterialXCompileRegistryTextureGradientNode: Node {
    private let samplerNode: TextureNode
    private let gradX: Node
    private let gradY: Node

    init(texture: Texture, uvNode: Node, gradX: Node, gradY: Node) {
        self.samplerNode = TextureNode(texture, uvNode: uvNode)
        self.gradX = gradX
        self.gradY = gradY
        super.init("vec4")
    }

    override func childNodes() -> [Node] { [samplerNode, gradX, gradY] }

    override func getNodeType(_ builder: NodeBuilder) -> String { "vec4" }

    override func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let sampleSnippet = builder.build(samplerNode, "vec4")
        let gradientX = builder.build(gradX, "vec2")
        let gradientY = builder.build(gradY, "vec2")
        guard sampleSnippet.contains(".sample("), sampleSnippet.hasSuffix(")") else {
            return sampleSnippet
        }
        let prefix = String(sampleSnippet.dropLast())
        return "\(prefix), gradient2d(\(gradientX), \(gradientY)))"
    }
}

@MainActor
private func sampleTextureGradient(
    _ textureFile: TextureNode,
    uvNode: Node,
    ddx: Node,
    ddy: Node,
) -> Node {
    MaterialXCompileRegistryTextureGradientNode(
        texture: textureFile.texture ?? Texture(),
        uvNode: uvNode,
        gradX: ddx,
        gradY: ddy,
    )
}

@MainActor
private func applyTextureColorSpace(_ node: Node, file: MaterialXNode?) -> Node {
    guard let file, let colorSpaceNode = file.getColorSpaceNode() else { return node }
    return colorSpaceNode(node)
}

// MARK: - Basic node handlers

@MainActor
private func makeVectorNode(type: String?, components: [Node]) -> Node {
    switch type {
    case "vector2":
        return vec2(components[0], components[1])
    case "vector3":
        return vec3(components[0], components[1], components[2])
    case "color3":
        return color(vec3(components[0], components[1], components[2]))
    default:
        return vec4(components[0], components[1], components[2], components[3])
    }
}

@MainActor
private func compileConvertNode(_ nodeX: MaterialXNode) -> Node {
    let input = inputNode(nodeX, "in")
    let inputElement = nodeX.getChildByName("in")
    let inputType =
        (inputElement?.type?.isEmpty == false ? inputElement?.type : nil)
        ?? nodeX.getNodeDefInputType("in")
    let targetType = nodeX.type
    let converter: MaterialXNodeConverter =
        nodeX.getClassFromType(targetType) ?? { node in
            float(node)
        }

    if targetType == "boolean" {
        return toBooleanNode(input)
    }

    if inputType == "boolean" {
        let inputMask = toBooleanMaskNode(input)
        if let targetType, materialXCompileThreeComponentTypes.contains(targetType) {
            let componentCount = MaterialXUtils.getComponentCountForType(targetType)
            return makeVectorNode(
                type: targetType,
                components: Array(repeating: inputMask, count: componentCount),
            )
        }
        return converter(inputMask)
    }

    if let inputType, materialXCompileScalarTypes.contains(inputType),
        let targetType, materialXCompileThreeComponentTypes.contains(targetType)
    {
        let componentCount = MaterialXUtils.getComponentCountForType(targetType)
        return makeVectorNode(
            type: targetType,
            components: Array(repeating: input, count: componentCount),
        )
    }

    if let inputType, materialXCompileThreeComponentTypes.contains(inputType),
        let targetType, materialXCompileScalarTypes.contains(targetType)
    {
        return converter(elementNode(input, 0))
    }

    return converter(input)
}

@MainActor
private func compileConstantNode(_ nodeX: MaterialXNode) -> Node? {
    nodeX.getNodeByName("value")
}

@MainActor
private func compileArtisticIorNode(_ nodeX: MaterialXNode, out: String?) -> Node {
    let reflectivity = clamp(
        inputNode(nodeX, "reflectivity"),
        vec3(0, 0, 0),
        vec3(0.99, 0.99, 0.99),
    )
    let edgeColor = inputNode(nodeX, "edge_color")
    let one = vec3(1, 1, 1)
    let sqrtReflectivity = sqrt(reflectivity)
    let nMin = one.sub(reflectivity).div(one.add(reflectivity))
    let nMax = one.add(sqrtReflectivity).div(one.sub(sqrtReflectivity))
    let ior = mix(nMax, nMin, edgeColor)
    let iorPlusOne = ior.add(one)
    let iorMinusOne = ior.sub(one)
    let k2 = max(
        iorPlusOne.mul(iorPlusOne).mul(reflectivity)
            .sub(iorMinusOne.mul(iorMinusOne))
            .div(one.sub(reflectivity)),
        vec3(0, 0, 0),
    )
    let extinction = sqrt(k2)
    return out == "extinction" ? extinction : ior
}

@MainActor
private func compileBooleanConditionalNode(_ nodeX: MaterialXNode) -> Node? {
    guard nodeX.type == "boolean" else { return nil }
    guard
        nodeX.element == "ifgreater"
            || nodeX.element == "ifgreatereq"
            || nodeX.element == "ifequal"
    else {
        return nil
    }

    let value1 = inputNode(nodeX, "value1")
    let value2 = inputNode(nodeX, "value2")

    if nodeX.element == "ifgreater" { return value1.greaterThan(value2) }
    if nodeX.element == "ifgreatereq" { return value1.greaterThanEqual(value2) }
    if nodeX.element == "ifequal" { return value1.equal(value2) }
    return nil
}

@MainActor
private func compileClampNode(_ nodeX: MaterialXNode) -> Node {
    let inNode = inputNode(nodeX, "in")
    let low = inputNode(nodeX, "low")
    let high = inputNode(nodeX, "high")
    return min(max(inNode, low), high)
}

@MainActor
private func compileNormalizeNode(_ nodeX: MaterialXNode) -> Node {
    let inNode = inputNode(nodeX, "in")
    let zeroNode = getZeroNodeForType(nodeX.type)
    let lengthSquared = dot(inNode, inNode)
    let safeLengthSquared = max(lengthSquared, float(1e-8))
    let normalized = inNode.mul(float(1).div(sqrt(safeLengthSquared)))
    return abs(lengthSquared).lessThan(float(1e-8)).select(zeroNode, normalized)
}

@MainActor
private func compileRemapNode(_ nodeX: MaterialXNode) -> Node {
    let inNode = inputNode(nodeX, "in")
    let inLow = inputNode(nodeX, "inlow")
    let inHigh = inputNode(nodeX, "inhigh")
    let outLow = inputNode(nodeX, "outlow")
    let outHigh = inputNode(nodeX, "outhigh")
    let denominator = inHigh.sub(inLow)
    let isDegenerate = abs(denominator).lessThan(float(1e-8))
    let safeDenominator = isDegenerate.select(float(1), denominator)
    let remapped = inNode.sub(inLow).div(safeDenominator)
        .mul(outHigh.sub(outLow))
        .add(outLow)
    return isDegenerate.select(outLow, remapped)
}

@MainActor
private func compileRangeNode(_ nodeX: MaterialXNode) -> Node {
    let inNode = inputNode(nodeX, "in")
    let inLow = inputNode(nodeX, "inlow")
    let inHigh = inputNode(nodeX, "inhigh")
    let outLow = inputNode(nodeX, "outlow")
    let outHigh = inputNode(nodeX, "outhigh")
    let gamma = inputNode(nodeX, "gamma")
    let doClamp = inputNode(nodeX, "doclamp")

    let denominator = inHigh.sub(inLow)
    let isDegenerate = abs(denominator).lessThan(float(1e-8))
    let safeDenominator = isDegenerate.select(float(1), denominator)
    let normalized = inNode.sub(inLow).div(safeDenominator)
    let reciprocalGamma = float(1).div(gamma)
    let gammaApplied = pow(abs(normalized), reciprocalGamma).mul(sign(normalized))
    let remapped = gammaApplied.mul(outHigh.sub(outLow)).add(outLow)
    let result = isDegenerate.select(outLow, remapped)
    let clamped = min(max(result, outLow), outHigh)
    return toBooleanNode(doClamp).select(clamped, result)
}

@MainActor
private func getSwitchBranchNode(_ nodeX: MaterialXNode, _ index: Int) -> Node {
    nodeX.getNodeByName("in\(index)") ?? float(0)
}

@MainActor
private func compileSwitchNode(_ nodeX: MaterialXNode) -> Node {
    let fallbackNode = getSwitchBranchNode(nodeX, materialXCompileSwitchMinIndex)
    let whichNodeValue = inputNode(nodeX, "which")
    let switchIndex = floor(float(whichNodeValue)).add(float(1))
    let whichNode = clamp(
        float(switchIndex),
        float(materialXCompileSwitchMinIndex),
        float(materialXCompileSwitchMaxIndex),
    )

    var result = fallbackNode
    if materialXCompileSwitchMinIndex + 1 <= materialXCompileSwitchMaxIndex {
        for branchIndex in (materialXCompileSwitchMinIndex + 1)...materialXCompileSwitchMaxIndex {
            let branchNode = getSwitchBranchNode(nodeX, branchIndex)
            result = whichNode.equal(float(branchIndex)).select(branchNode, result)
        }
    }
    return result
}

@MainActor
private func compileSpaceInputNode(
    _ nodeX: MaterialXNode,
    objectNode: Node,
    worldNode: Node,
) -> Node {
    let spaceValue =
        stringValue(nodeX.getNodeByName("space"))
        ?? nodeX.getChildByName("space")?.getValue()
    let space = MaterialXUtils.normalizeSpaceName(spaceValue, fallback: "object")
    return space == "world" ? worldNode : objectNode
}

@MainActor
private func compileNormalizedSpaceInputNode(
    _ nodeX: MaterialXNode,
    objectNode: Node,
    worldNode: Node,
) -> Node {
    normalize(compileSpaceInputNode(nodeX, objectNode: objectNode, worldNode: worldNode))
}

@MainActor
private func compileTexcoordNode(
    _ nodeX: MaterialXNode,
    compileContext: MaterialXCompileContext,
) -> Node {
    let indexNode = nodeX.getChildByName("index")
    let index = parseIntValue(indexNode?.getValue())
    return compileContext.getTexcoordNode(index)
}

@MainActor
private func compileGeomColorNode(_ nodeX: MaterialXNode) -> Node {
    let indexNode = nodeX.getChildByName("index")
    let index = parseIntValue(indexNode?.getValue())
    return VertexColorNode(index)
}

// MARK: - Texture node handlers

@MainActor
private func compileImageLikeNode(
    _ nodeX: MaterialXNode,
    compileContext: MaterialXCompileContext,
) -> Node {
    let inputs = getTextureInputs(nodeX, compileContext: compileContext)
    let textureDefault = toTextureDefaultNode(inputs.defaultNode, nodeX.type)
    let node = sampleTexture(
        inputs.textureFile,
        uvNode: inputs.uvNode,
        compileContext: compileContext,
        fallback: textureDefault,
        addressModes: inputs.addressModes,
        defaultNode: textureDefault,
    )
    return applyTextureColorSpace(node, file: inputs.file)
}

@MainActor
private func compileTiledImageNode(
    _ nodeX: MaterialXNode,
    compileContext: MaterialXCompileContext,
) -> Node {
    let inputs = getTextureInputs(nodeX, compileContext: compileContext)
    let textureDefault = toTextureDefaultNode(inputs.defaultNode, nodeX.type)
    guard inputs.textureFile != nil else { return textureDefault }
    let uvTiling = inputNode(nodeX, "uvtiling")
    let uvOffset = inputNode(nodeX, "uvoffset")
    let transformedUv = compileContext.mxTransformUv(uvTiling, uvOffset, inputs.uvNode)
    let node = sampleTexture(
        inputs.textureFile,
        uvNode: transformedUv,
        compileContext: compileContext,
        fallback: textureDefault,
        addressModes: inputs.addressModes,
        defaultNode: textureDefault,
    )
    return applyTextureColorSpace(node, file: inputs.file)
}

@MainActor
private func compileTriplanarProjectionNode(
    _ nodeX: MaterialXNode,
    compileContext: MaterialXCompileContext,
) -> Node {
    let position = inputNode(nodeX, "position")
    let normal = inputNode(nodeX, "normal")
    let upAxis = inputNode(nodeX, "upaxis")
    let blend = inputNode(nodeX, "blend")
    let defaultNode = inputNode(nodeX, "default")
    let textureDefault = toTextureDefaultNode(defaultNode, nodeX.type)

    let x = elementNode(position, 0)
    let y = elementNode(position, 1)
    let z = elementNode(position, 2)
    let xUp = upAxis.equal(int(0))
    let zUp = upAxis.equal(int(2))
    let texcoords: [(String, Node)] = [
        ("filex", zUp.select(vec2(y, z), vec2(z, y))),
        ("filey", xUp.select(vec2(z, x), vec2(x, z))),
        ("filez", xUp.select(vec2(y.mul(-1), x), vec2(x, y))),
    ]

    let fourChannels = nodeX.type == "color4" || nodeX.type == "vector4"
    var samples: [Node] = []
    for (fileInput, texcoord) in texcoords {
        let file = nodeX.getChildByName(fileInput)
        let textureFile: TextureNode?
        if let file, !file.getValue().isEmpty {
            textureFile = file.getTexture()
        } else {
            textureFile = nil
        }
        let sample = sampleTexture(
            textureFile,
            uvNode: texcoord,
            compileContext: compileContext,
            fallback: textureDefault,
            addressModes: nil,
            defaultNode: textureDefault,
        )
        let colorSpaceAdjusted = applyTextureColorSpace(sample, file: file)
        samples.append(fourChannels ? colorSpaceAdjusted : toVec3Channels(colorSpaceAdjusted))
    }

    let absNormal = abs(normalize(normal))
    let weights = pow(
        absNormal.div(dot(absNormal, vec3(1, 1, 1))),
        float(1).div(clamp(blend, float(0.03), float(1))),
    )
    let normalizedWeights = weights.div(dot(weights, vec3(1, 1, 1)))
    return samples[0].mul(elementNode(normalizedWeights, 0))
        .add(samples[1].mul(elementNode(normalizedWeights, 1)))
        .add(samples[2].mul(elementNode(normalizedWeights, 2)))
}

@MainActor
private func normalMapNode(_ input: Node, scale: Node) -> Node {
    let mapValue = toVec3Channels(input)
    let decoded = mapValue.mul(2).sub(vec3(1, 1, 1))
    let safeValue = dot(mapValue, mapValue).equal(float(0)).select(decoded, vec3(0, 0, 1))
    let normalScale = vec2(scale)
    let blended = attribute("tangent", "vec3")
        .mul(elementNode(safeValue, 0).mul(elementNode(normalScale, 0)))
        .add(
            attribute("bitangent", "vec3")
                .mul(elementNode(safeValue, 1).mul(elementNode(normalScale, 1)))
        )
        .add(normalLocal().mul(elementNode(safeValue, 2)))
    return normalize(blended)
}

@MainActor
private func compileHexTiledNormalMapNode(
    _ nodeX: MaterialXNode,
    compileContext: MaterialXCompileContext,
    sampleNode: Node,
) -> Node {
    let normalMapNodeElement = compileContext.nodeLibrary["normalmap"]
    let strengthNode = inputNode(nodeX, "strength")

    guard let normalMapNodeElement else {
        return normalMapNode(vec4(sampleNode, float(1)), scale: strengthNode)
    }

    var args: [Node?] = normalMapNodeElement.params.map { paramName in
        if paramName == "in" { return sampleNode }
        if paramName == "scale" { return strengthNode }
        return nodeX.getNodeByName(paramName)
    }
    for index in args.indices where args[index] == nil {
        args[index] = float(0)
    }
    let nodes = args.map { $0 ?? float(0) }
    return normalMapNodeElement.nodeFunc(nodes, nil)
}

@MainActor
private func getHextileLuminanceWeights(
    _ nodeX: MaterialXNode,
    c0: Node,
    c1: Node,
    c2: Node,
) -> Node {
    let falloffContrast = inputNode(nodeX, "falloffcontrast")
    var lumaCoeffs = inputNode(nodeX, "lumacoeffs")
    let lumaCoeffsInput = nodeX.getChildByName("lumacoeffs")
    if let lumaCoeffsInput, lumaCoeffsInput.isConst {
        let lumaCoeffValues = lumaCoeffsInput.getVector()
        if lumaCoeffValues.count == 3 {
            lumaCoeffs = vec3(lumaCoeffValues[0], lumaCoeffValues[1], lumaCoeffValues[2])
        }
    }

    let falloffContrastWeight = falloffContrast.mul(0.5)
    return mix(
        vec3(1, 1, 1),
        vec3(dot(c0, lumaCoeffs), dot(c1, lumaCoeffs), dot(c2, lumaCoeffs)),
        vec3(falloffContrastWeight, falloffContrastWeight, falloffContrastWeight),
    )
}

@MainActor
private func compileHexTiledTextureNode(
    _ nodeX: MaterialXNode,
    compileContext: MaterialXCompileContext,
    category: String,
) -> Node {
    guard let file = nodeX.getChildByName("file") else {
        nodeX.materialX.log.add(
            MaterialXLogCodes.invalidValue,
            message: "Texture node \"\(nodeX.name ?? nodeX.element)\" is missing required input \"file\".",
            nodeName: nodeX.name,
        )
        if category == "hextilednormalmap" {
            return normalize(nodeX.getNodeByName("normal") ?? normalWorld())
        }
        return vec4(0, 0, 0, 1)
    }

    guard let textureFile = file.getTexture() else {
        if category == "hextilednormalmap" {
            return normalize(nodeX.getNodeByName("normal") ?? normalWorld())
        }
        return vec4(0, 0, 0, 1)
    }

    let uvNode = inputNode(nodeX, "texcoord")
    let tiling = inputNode(nodeX, "tiling")
    let rotation = inputNode(nodeX, "rotation")
    let rotationRange = inputNode(nodeX, "rotationrange")
    let scale = inputNode(nodeX, "scale")
    let scaleRange = inputNode(nodeX, "scalerange")
    let offset = inputNode(nodeX, "offset")
    let offsetRange = inputNode(nodeX, "offsetrange")
    let falloff = inputNode(nodeX, "falloff")

    let transformedUv = compileContext.mxFromBottomLeftUvSpace(uvNode.mul(tiling))
    let tileData = compileContext.mxHextileCoord(
        transformedUv,
        rotation,
        rotationRange,
        scale,
        scaleRange,
        offset,
        offsetRange,
    )

    var sample0 = sampleTextureGradient(
        textureFile,
        uvNode: tileData.coords[0],
        ddx: tileData.ddx[0],
        ddy: tileData.ddy[0],
    )
    var sample1 = sampleTextureGradient(
        textureFile,
        uvNode: tileData.coords[1],
        ddx: tileData.ddx[1],
        ddy: tileData.ddy[1],
    )
    var sample2 = sampleTextureGradient(
        textureFile,
        uvNode: tileData.coords[2],
        ddx: tileData.ddx[2],
        ddy: tileData.ddy[2],
    )
    let sample0Raw = sample0
    let sample1Raw = sample1
    let sample2Raw = sample2

    if let colorSpaceNode = file.getColorSpaceNode() {
        sample0 = colorSpaceNode(sample0)
        sample1 = colorSpaceNode(sample1)
        sample2 = colorSpaceNode(sample2)
    }

    let c0 = toVec3Channels(sample0)
    let c1 = toVec3Channels(sample1)
    let c2 = toVec3Channels(sample2)
    let cw: Node
    if category == "hextilednormalmap" {
        cw = vec3(1, 1, 1)
    } else {
        cw = getHextileLuminanceWeights(nodeX, c0: c0, c1: c1, c2: c2)
    }
    let blendWeights = compileContext.mxHextileComputeBlendWeights(cw, tileData.weights, falloff)
    let alphaWeights = compileContext.mxHextileComputeBlendWeights(
        vec3(1, 1, 1),
        tileData.weights,
        falloff,
    )
    let blendedRgb = elementNode(blendWeights, 0).mul(c0)
        .add(elementNode(blendWeights, 1).mul(c1))
        .add(elementNode(blendWeights, 2).mul(c2))
    let blendedAlpha = elementNode(alphaWeights, 0).mul(elementNode(sample0Raw, 3))
        .add(elementNode(alphaWeights, 1).mul(elementNode(sample1Raw, 3)))
        .add(elementNode(alphaWeights, 2).mul(elementNode(sample2Raw, 3)))
    let blended = vec4(blendedRgb, blendedAlpha)

    if category == "hextilednormalmap" {
        let flipGNode = nodeX.getNodeByName("flip_g")
        var normalSample: Node = blended
        if let flipGNode {
            let flippedSample = vec4(
                elementNode(blended, 0),
                float(1).sub(elementNode(blended, 1)),
                elementNode(blended, 2),
                elementNode(blended, 3),
            )
            normalSample = toBooleanNode(flipGNode).select(flippedSample, blended)
        }
        return compileHexTiledNormalMapNode(
            nodeX,
            compileContext: compileContext,
            sampleNode: toVec3Channels(normalSample),
        )
    }

    return blended
}

@MainActor
private func compileGltfTextureNode(
    _ nodeX: MaterialXNode,
    compileContext: MaterialXCompileContext,
    category: String,
) -> Node {
    let inputs = getTextureInputs(nodeX, compileContext: compileContext)
    let file = inputs.file
    let uvNode = inputs.uvNode
    let textureFile = inputs.textureFile
    let addressModes = inputs.addressModes
    var transformedUv = uvNode
    let place2d = compileContext.nodeLibrary["place2d"]

    if let place2d {
        let pivot = inputNode(nodeX, "pivot")
        let scale = inputNode(nodeX, "scale")
        let rotate = inputNode(nodeX, "rotate")
        let offset = inputNode(nodeX, "offset")
        let operationorder = inputNode(nodeX, "operationorder")
        transformedUv = place2d.nodeFunc(
            [
                uvNode,
                pivot,
                vec2(1, 1).div(scale),
                rotate.mul(-1),
                offset.mul(vec2(-1, 1)),
                operationorder,
            ],
            nil,
        )
    }

    let defaultInput = nodeX.getNodeByName("default")
    let fallback: Node
    if nodeX.type == "color3" || nodeX.type == "vector3" {
        let defaultColor: Node = defaultInput ?? (vec3(0, 0, 0) as Node)
        fallback = vec4(
            elementNode(defaultColor, 0),
            elementNode(defaultColor, 1),
            elementNode(defaultColor, 2),
            float(1),
        )
    } else if nodeX.type == "color4" || nodeX.type == "vector4" {
        fallback = defaultInput ?? (vec4(0, 0, 0, 1) as Node)
    } else {
        let defaultValue: Node = defaultInput ?? (float(0) as Node)
        fallback = vec4(defaultValue, float(0), float(0), float(1))
    }

    let node = applyTextureColorSpace(
        sampleTexture(
            textureFile,
            uvNode: transformedUv,
            compileContext: compileContext,
            fallback: fallback,
            addressModes: addressModes,
            defaultNode: fallback,
        ),
        file: file,
    )

    if category == "gltf_normalmap" {
        let normalScale = inputNode(nodeX, "scale")
        return normalMapNode(node, scale: normalScale)
    }

    let factor = nodeX.declaresInput("factor") ? nodeX.getNodeByName("factor") : nil
    if let factor {
        if nodeX.type == "color3" || nodeX.type == "vector3" {
            return factor.mul(toVec3Channels(node))
        }
        return factor.mul(node)
    }
    return node
}

@MainActor
private func compileGltfColorImageNode(
    _ nodeX: MaterialXNode,
    out: String?,
    compileContext: MaterialXCompileContext,
) -> Node {
    let inputs = getTextureInputs(nodeX, compileContext: compileContext)
    let file = inputs.file
    let uvNode = inputs.uvNode
    let textureFile = inputs.textureFile
    let addressModes = inputs.addressModes
    var transformedUv = uvNode
    let place2d = compileContext.nodeLibrary["place2d"]

    if let place2d {
        let pivot = inputNode(nodeX, "pivot")
        let scale = inputNode(nodeX, "scale")
        let rotate = inputNode(nodeX, "rotate")
        let offset = inputNode(nodeX, "offset")
        let operationorder = int(0)
        transformedUv = place2d.nodeFunc(
            [
                uvNode,
                pivot,
                vec2(1, 1).div(scale),
                rotate.mul(-1),
                offset.mul(vec2(-1, 1)),
                operationorder,
            ],
            nil,
        )
    }

    let defaultInput = inputNode(nodeX, "default")
    let fallback: Node = vec4(defaultInput)
    let sampled = sampleTexture(
        textureFile,
        uvNode: transformedUv,
        compileContext: compileContext,
        fallback: fallback,
        addressModes: addressModes,
        defaultNode: fallback,
    )
    let converted = applyTextureColorSpace(sampled, file: file)
    let color = inputNode(nodeX, "color")
    let geomcolor = inputNode(nodeX, "geomcolor")
    let modulated = converted.mul(color).mul(geomcolor)

    if out == "outa" {
        return elementNode(modulated, 3)
    }
    return toVec3Channels(modulated)
}

@MainActor
private func compileGltfAnisotropyImageNode(
    _ nodeX: MaterialXNode,
    out: String?,
    compileContext: MaterialXCompileContext,
) -> Node {
    let inputs = getTextureInputs(nodeX, compileContext: compileContext)
    let uvNode = inputs.uvNode
    let textureFile = inputs.textureFile
    let addressModes = inputs.addressModes
    let defaultInput = inputNode(nodeX, "default")
    let fallback = vec4(
        elementNode(defaultInput, 0),
        elementNode(defaultInput, 1),
        elementNode(defaultInput, 2),
        float(1),
    )
    let sampled = sampleTexture(
        textureFile,
        uvNode: uvNode,
        compileContext: compileContext,
        fallback: fallback,
        addressModes: addressModes,
        defaultNode: fallback,
    )
    let anisotropyStrengthFactor = inputNode(nodeX, "anisotropy_strength")
    let anisotropyRotationFactor = inputNode(nodeX, "anisotropy_rotation")
    let encodedDirection = vec2(
        elementNode(sampled, 0).mul(2).sub(float(1)),
        elementNode(sampled, 1).mul(2).sub(float(1)),
    )
    let textureRotation = atan(
        elementNode(encodedDirection, 1),
        elementNode(encodedDirection, 0),
    )
    let anisotropyStrengthOut = clamp(
        anisotropyStrengthFactor.mul(elementNode(sampled, 2)),
        float(0),
        float(1),
    )
    let anisotropyRotationOut = anisotropyRotationFactor.add(textureRotation)

    if out == "anisotropy_rotation_out" {
        return anisotropyRotationOut
    }
    return anisotropyStrengthOut
}

@MainActor
private func compileGltfIridescenceThicknessNode(
    _ nodeX: MaterialXNode,
    compileContext: MaterialXCompileContext,
) -> Node {
    let inputs = getTextureInputs(nodeX, compileContext: compileContext)
    let uvNode = inputs.uvNode
    let textureFile = inputs.textureFile
    let addressModes = inputs.addressModes
    let fallback = vec4(0, 0, 0, 1)
    let sampled = sampleTexture(
        textureFile,
        uvNode: uvNode,
        compileContext: compileContext,
        fallback: fallback,
        addressModes: addressModes,
        defaultNode: fallback,
    )
    let sampledThickness = elementNode(sampled, 0)
    let thicknessMin = inputNode(nodeX, "thicknessMin")
    let thicknessMax = inputNode(nodeX, "thicknessMax")
    return thicknessMin.add(sampledThickness.mul(thicknessMax.sub(thicknessMin)))
}

// MARK: - Matrix node handlers

@MainActor
private func compileTransformMatrixNode(_ nodeX: MaterialXNode) -> Node {
    let inputType = nodeX.getNodeDefInputType("in")
    let matrixType = nodeX.getNodeDefInputType("mat")
    let inNode = inputNode(nodeX, "in")
    let matrixNode = inputNode(nodeX, "mat")

    if inputType == "vector2" {
        let transformed = matrixNode.mul(
            vec3(elementNode(inNode, 0), elementNode(inNode, 1), float(1))
        )
        return vec2(elementNode(transformed, 0), elementNode(transformed, 1))
    }

    if inputType == "vector3" && matrixType == "matrix33" {
        return matrixNode.mul(
            vec3(elementNode(inNode, 0), elementNode(inNode, 1), elementNode(inNode, 2))
        )
    }

    if inputType == "vector3" {
        let transformed = matrixNode.mul(
            vec4(
                elementNode(inNode, 0),
                elementNode(inNode, 1),
                elementNode(inNode, 2),
                float(1),
            )
        )
        return vec3(
            elementNode(transformed, 0),
            elementNode(transformed, 1),
            elementNode(transformed, 2),
        )
    }

    return matrixNode.mul(
        vec4(
            elementNode(inNode, 0),
            elementNode(inNode, 1),
            elementNode(inNode, 2),
            elementNode(inNode, 3),
        )
    )
}

@MainActor
private final class MaterialXCompileRegistryMatrixConstructorNode: Node {
    private let columns: [Node]
    private let size: Int

    init(columns: [Node], size: Int) {
        self.columns = columns
        self.size = size
        super.init(size == 3 ? "mat3" : "mat4")
    }

    override func childNodes() -> [Node] { columns }

    override func getNodeType(_ builder: NodeBuilder) -> String {
        size == 3 ? "mat3" : "mat4"
    }

    override func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let columnType = size == 3 ? "vec3" : "vec4"
        let matrixType = size == 3 ? "float3x3" : "float4x4"
        let args = columns.map { builder.build($0, columnType) }
        return "\(matrixType)(\(args.joined(separator: ", ")))"
    }
}

@MainActor
private func compileCreateMatrixNode(_ nodeX: MaterialXNode) -> Node {
    if nodeX.type == "matrix44" {
        let vector3Input = nodeX.getNodeDefInputType("in1") == "vector3"
        func toVec4Input(_ name: String, _ w: CGFloat) -> Node {
            let input = inputNode(nodeX, name)
            if vector3Input {
                return vec4(
                    elementNode(input, 0),
                    elementNode(input, 1),
                    elementNode(input, 2),
                    float(w),
                )
            }
            return input
        }
        let in1 = toVec4Input("in1", 0)
        let in2 = toVec4Input("in2", 0)
        let in3 = toVec4Input("in3", 0)
        let in4 = toVec4Input("in4", 1)
        return MaterialXCompileRegistryMatrixConstructorNode(
            columns: [in1, in2, in3, in4],
            size: 4,
        )
    }

    let in1 = inputNode(nodeX, "in1")
    let in2 = inputNode(nodeX, "in2")
    let in3 = inputNode(nodeX, "in3")
    return MaterialXCompileRegistryMatrixConstructorNode(
        columns: [in1, in2, in3],
        size: 3,
    )
}

@MainActor
private func getMatrixElement(_ matrixNode: Node, _ row: Int, _ column: Int) -> Node {
    elementNode(elementNode(matrixNode, column), row)
}

@MainActor
private func determinant2(_ a: Node, _ b: Node, _ c: Node, _ d: Node) -> Node {
    a.mul(d).sub(b.mul(c))
}

@MainActor
private func determinant3(
    _ m00: Node,
    _ m01: Node,
    _ m02: Node,
    _ m10: Node,
    _ m11: Node,
    _ m12: Node,
    _ m20: Node,
    _ m21: Node,
    _ m22: Node,
) -> Node {
    m00.mul(determinant2(m11, m12, m21, m22))
        .sub(m01.mul(determinant2(m10, m12, m20, m22)))
        .add(m02.mul(determinant2(m10, m11, m20, m21)))
}

@MainActor
private func compileInvertMatrix3Node(_ matrixNode: Node) -> Node {
    let m00 = getMatrixElement(matrixNode, 0, 0)
    let m01 = getMatrixElement(matrixNode, 0, 1)
    let m02 = getMatrixElement(matrixNode, 0, 2)
    let m10 = getMatrixElement(matrixNode, 1, 0)
    let m11 = getMatrixElement(matrixNode, 1, 1)
    let m12 = getMatrixElement(matrixNode, 1, 2)
    let m20 = getMatrixElement(matrixNode, 2, 0)
    let m21 = getMatrixElement(matrixNode, 2, 1)
    let m22 = getMatrixElement(matrixNode, 2, 2)

    let inv00 = determinant2(m11, m12, m21, m22)
    let inv01 = determinant2(m02, m01, m22, m21)
    let inv02 = determinant2(m01, m02, m11, m12)
    let inv10 = determinant2(m12, m10, m22, m20)
    let inv11 = determinant2(m00, m02, m20, m22)
    let inv12 = determinant2(m02, m00, m12, m10)
    let inv20 = determinant2(m10, m11, m20, m21)
    let inv21 = determinant2(m01, m00, m21, m20)
    let inv22 = determinant2(m00, m01, m10, m11)
    let determinant = m00.mul(inv00).add(m01.mul(inv10)).add(m02.mul(inv20))

    return MaterialXCompileRegistryMatrixConstructorNode(
        columns: [
            vec3(
                inv00.div(determinant),
                inv10.div(determinant),
                inv20.div(determinant),
            ),
            vec3(
                inv01.div(determinant),
                inv11.div(determinant),
                inv21.div(determinant),
            ),
            vec3(
                inv02.div(determinant),
                inv12.div(determinant),
                inv22.div(determinant),
            ),
        ],
        size: 3,
    )
}

@MainActor
private func compileInvertMatrix4Node(_ matrixNode: Node) -> Node {
    var m: [[Node]] = []
    for row in 0..<4 {
        var matrixRow: [Node] = []
        for column in 0..<4 {
            matrixRow.append(getMatrixElement(matrixNode, row, column))
        }
        m.append(matrixRow)
    }

    func getMinor3(_ skipRow: Int, _ skipColumn: Int) -> Node {
        let rows = [0, 1, 2, 3].filter { $0 != skipRow }
        let columns = [0, 1, 2, 3].filter { $0 != skipColumn }
        return determinant3(
            m[rows[0]][columns[0]],
            m[rows[0]][columns[1]],
            m[rows[0]][columns[2]],
            m[rows[1]][columns[0]],
            m[rows[1]][columns[1]],
            m[rows[1]][columns[2]],
            m[rows[2]][columns[0]],
            m[rows[2]][columns[1]],
            m[rows[2]][columns[2]],
        )
    }

    var cofactors: [[Node]] = []
    for row in 0..<4 {
        var cofactorRow: [Node] = []
        for column in 0..<4 {
            let minor = getMinor3(row, column)
            cofactorRow.append((row + column) % 2 == 0 ? minor : minor.mul(-1))
        }
        cofactors.append(cofactorRow)
    }

    let determinant = m[0][0].mul(cofactors[0][0])
        .add(m[0][1].mul(cofactors[0][1]))
        .add(m[0][2].mul(cofactors[0][2]))
        .add(m[0][3].mul(cofactors[0][3]))
    var values: [Node] = []
    for column in 0..<4 {
        for row in 0..<4 {
            values.append(cofactors[column][row].div(determinant))
        }
    }
    let columns = [
        vec4(values[0], values[1], values[2], values[3]),
        vec4(values[4], values[5], values[6], values[7]),
        vec4(values[8], values[9], values[10], values[11]),
        vec4(values[12], values[13], values[14], values[15]),
    ]
    return MaterialXCompileRegistryMatrixConstructorNode(columns: columns, size: 4)
}

@MainActor
private func createMatrixNodeFromRowMajor(size: Int, values: [CGFloat]) -> Node {
    if size == 3 {
        guard values.count == 9 else { return mat3() }
        return mat3(
            Matrix3(
                values[0],
                values[1],
                values[2],
                values[3],
                values[4],
                values[5],
                values[6],
                values[7],
                values[8],
            )
        )
    }
    guard values.count == 16 else { return mat4() }
    return mat4(
        Matrix4(
            values[0],
            values[1],
            values[2],
            values[3],
            values[4],
            values[5],
            values[6],
            values[7],
            values[8],
            values[9],
            values[10],
            values[11],
            values[12],
            values[13],
            values[14],
            values[15],
        )
    )
}

@MainActor
private func compileInvertMatrixNode(
    _ nodeX: MaterialXNode,
    compileContext: MaterialXCompileContext,
) -> Node {
    let inInput = nodeX.getChildByName("in")
    let matrixType = inInput?.type
    let isMatrixType = matrixType == "matrix33" || matrixType == "matrix44"

    if let inInput, inInput.isConst, isMatrixType, let matrixType {
        let size = matrixType == "matrix33" ? 3 : 4
        let identityValues =
            size == 3
            ? compileContext.identityMat3Values
            : compileContext.identityMat4Values
        let matrixValues = inInput.getVector()
        if let invertedValues = compileContext.invertConstantMatrixValues(matrixValues, size) {
            return createMatrixNodeFromRowMajor(size: size, values: invertedValues)
        }
        nodeX.materialX.log.add(
            MaterialXLogCodes.invalidValue,
            message: "Matrix input for \"\(nodeX.name ?? nodeX.element)\" is singular; using identity fallback.",
            nodeName: nodeX.name,
        )
        return createMatrixNodeFromRowMajor(size: size, values: identityValues)
    }

    let inNode = inputNode(nodeX, "in")
    if isMatrixType {
        return matrixType == "matrix33"
            ? compileInvertMatrix3Node(inNode)
            : compileInvertMatrix4Node(inNode)
    }
    return inNode
}

// MARK: - Registry

@MainActor
private func registerCompileHandler(
    _ registry: inout [String: MaterialXCompileHandler],
    _ categories: [String],
    _ handler: @escaping MaterialXCompileHandler,
) {
    for category in categories {
        registry[category] = handler
    }
}

/// Creates the default MaterialX compile handler registry.
///
/// ```js
/// const registry = createMaterialXCompileRegistry();
/// ```
///
/// ```swift
/// let registry = createMaterialXCompileRegistry()
/// ```
@MainActor
public func createMaterialXCompileRegistry() -> [String: MaterialXCompileHandler] {
    var registry: [String: MaterialXCompileHandler] = [:]
    registerCompileHandler(&registry, ["convert"]) { nodeX, _, _ in
        compileConvertNode(nodeX)
    }
    registerCompileHandler(&registry, ["constant"]) { nodeX, _, _ in
        compileConstantNode(nodeX)
    }
    registerCompileHandler(&registry, ["artistic_ior"]) { nodeX, out, _ in
        compileArtisticIorNode(nodeX, out: out)
    }
    registerCompileHandler(&registry, ["clamp"]) { nodeX, _, _ in
        compileClampNode(nodeX)
    }
    registerCompileHandler(&registry, ["normalize"]) { nodeX, _, _ in
        compileNormalizeNode(nodeX)
    }
    registerCompileHandler(&registry, ["range"]) { nodeX, _, _ in
        compileRangeNode(nodeX)
    }
    registerCompileHandler(&registry, ["remap"]) { nodeX, _, _ in
        compileRemapNode(nodeX)
    }
    registerCompileHandler(&registry, ["position"]) { nodeX, _, _ in
        compileSpaceInputNode(nodeX, objectNode: positionLocal(), worldNode: positionWorld())
    }
    registerCompileHandler(&registry, ["normal"]) { nodeX, _, _ in
        compileNormalizedSpaceInputNode(
            nodeX,
            objectNode: normalLocal(),
            worldNode: normalWorld(),
        )
    }
    registerCompileHandler(&registry, ["tangent"]) { nodeX, _, _ in
        compileNormalizedSpaceInputNode(
            nodeX,
            objectNode: attribute("tangent", "vec3"),
            worldNode: attribute("tangent", "vec3"),
        )
    }
    registerCompileHandler(&registry, ["bitangent"]) { nodeX, _, _ in
        compileNormalizedSpaceInputNode(
            nodeX,
            objectNode: attribute("bitangent", "vec3"),
            worldNode: attribute("bitangent", "vec3"),
        )
    }
    registerCompileHandler(&registry, ["texcoord"]) { nodeX, _, compileContext in
        compileTexcoordNode(nodeX, compileContext: compileContext)
    }
    registerCompileHandler(&registry, ["geomcolor"]) { nodeX, _, _ in
        compileGeomColorNode(nodeX)
    }
    registerCompileHandler(&registry, ["tiledimage"]) { nodeX, _, compileContext in
        compileTiledImageNode(nodeX, compileContext: compileContext)
    }
    registerCompileHandler(&registry, ["image"]) { nodeX, _, compileContext in
        compileImageLikeNode(nodeX, compileContext: compileContext)
    }
    registerCompileHandler(&registry, ["triplanarprojection"]) { nodeX, _, compileContext in
        compileTriplanarProjectionNode(nodeX, compileContext: compileContext)
    }
    registerCompileHandler(&registry, ["hextiledimage", "hextilednormalmap"]) { nodeX, _, compileContext in
        compileHexTiledTextureNode(nodeX, compileContext: compileContext, category: nodeX.element)
    }
    registerCompileHandler(&registry, ["gltf_image", "gltf_normalmap"]) { nodeX, _, compileContext in
        compileGltfTextureNode(nodeX, compileContext: compileContext, category: nodeX.element)
    }
    registerCompileHandler(&registry, ["gltf_colorimage"]) { nodeX, out, compileContext in
        compileGltfColorImageNode(nodeX, out: out, compileContext: compileContext)
    }
    registerCompileHandler(&registry, ["gltf_anisotropy_image"]) { nodeX, out, compileContext in
        compileGltfAnisotropyImageNode(nodeX, out: out, compileContext: compileContext)
    }
    registerCompileHandler(&registry, ["gltf_iridescence_thickness"]) { nodeX, _, compileContext in
        compileGltfIridescenceThicknessNode(nodeX, compileContext: compileContext)
    }
    registerCompileHandler(&registry, ["switch"]) { nodeX, _, _ in
        compileSwitchNode(nodeX)
    }
    registerCompileHandler(&registry, ["transformmatrix"]) { nodeX, _, _ in
        compileTransformMatrixNode(nodeX)
    }
    registerCompileHandler(&registry, ["creatematrix"]) { nodeX, _, _ in
        compileCreateMatrixNode(nodeX)
    }
    registerCompileHandler(&registry, ["invertmatrix"]) { nodeX, _, compileContext in
        compileInvertMatrixNode(nodeX, compileContext: compileContext)
    }
    return registry
}

/// Compiles a MaterialX node through the registry, boolean conditionals, and node library.
///
/// ```js
/// const node = compileNodeFromRegistry( nodeX, out, compileContext );
/// ```
///
/// ```swift
/// let node = compileNodeFromRegistry(nodeX, out: out, compileContext: compileContext)
/// ```
@MainActor
public func compileNodeFromRegistry(
    _ nodeX: MaterialXNode,
    out: String? = nil,
    compileContext: MaterialXCompileContext,
) -> Node? {
    if let handler = compileContext.compileRegistry[nodeX.element] {
        return handler(nodeX, out, compileContext)
    }

    if let booleanConditional = compileBooleanConditionalNode(nodeX) {
        return booleanConditional
    }

    guard let nodeElement = compileContext.nodeLibrary[nodeX.element] else {
        return nil
    }

    let args = nodeX.getNodesByNames(nodeElement.params)
    var nodes: [Node] = []
    nodes.reserveCapacity(args.count)
    for index in 0..<nodeElement.params.count {
        if index < args.count, let value = args[index] {
            nodes.append(value)
            continue
        }
        let paramName = nodeElement.params[index]
        nodeX.materialX.log.add(
            MaterialXLogCodes.invalidValue,
            message:
                "Missing input \"\(paramName)\" for node \"\(nodeX.name ?? nodeX.element)\" (\(nodeX.element)) and no nodedef default. Using fallback 0.",
            nodeName: nodeX.name,
        )
        nodes.append(float(0))
    }

    return nodeElement.nodeFunc(nodes, nodeElement.usesNode ? nodeX : nil)
}
