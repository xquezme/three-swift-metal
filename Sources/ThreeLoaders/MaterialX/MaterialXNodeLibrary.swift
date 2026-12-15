import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath
import ThreeNodes

// MARK: - Shared value helpers

private let materialXNodeLibraryBooleanOperators: Set<String> = [
    "&&", "||", "^^", "!", "==", "!=", "<", ">", "<=", ">=",
]

@MainActor
private func mxElementNode(_ node: Node, _ index: Int) -> Node {
    let components = ["x", "y", "z", "w"]
    let safeIndex = max(0, min(index, components.count - 1))
    return SplitNode(node, components: components[safeIndex])
}

@MainActor
private func mxToVec3Channels(_ node: Node) -> Node {
    vec3(
        mxElementNode(node, 0),
        mxElementNode(node, 1),
        mxElementNode(node, 2),
    )
}

@MainActor
private func mxNormalizedTypeHint(_ type: String) -> String? {
    switch type {
    case "float": return "float"
    case "int", "integer": return "int"
    case "uint": return "uint"
    case "bool", "boolean": return "bool"
    case "vec2", "vector2": return "vec2"
    case "vec3", "vector3", "color", "color3": return "vec3"
    case "vec4", "vector4", "color4": return "vec4"
    case "mat3", "matrix33": return "mat3"
    case "mat4", "matrix44": return "mat4"
    case "string": return "string"
    default: return nil
    }
}

@MainActor
private func mxNodeTypeHint(_ node: Node?) -> String? {
    guard let node else { return nil }
    if let type = node.nodeType, let normalized = mxNormalizedTypeHint(type) {
        return normalized
    }
    if let convert = node as? ConvertNode {
        let part = convert.convertTo.split(separator: "|").first.map(String.init) ?? convert.convertTo
        return mxNormalizedTypeHint(part)
    }
    if let constant = node as? ConstNode {
        if constant.value is Bool { return "bool" }
        if constant.value is String { return "string" }
        if constant.value is Vector2 { return "vec2" }
        if constant.value is Vector3 || constant.value is Color { return "vec3" }
        if constant.value is Vector4 { return "vec4" }
    }
    if let split = node as? SplitNode {
        let count = split.components.count
        if count == 1 { return "float" }
        if count == 2 { return "vec2" }
        if count == 3 { return "vec3" }
        if count == 4 { return "vec4" }
    }
    if node is Vector2Node { return "vec2" }
    if node is Vector3Node || node is ColorNode { return "vec3" }
    if node is Vector4Node { return "vec4" }
    if node is UVNode { return "vec2" }
    if node is PositionNode || node is NormalNode { return "vec3" }
    return nil
}

@MainActor
private func mxNodeString(_ node: Node?) -> String? {
    guard let node else { return nil }
    if let constant = node as? ConstNode, let value = constant.value as? String {
        return value
    }
    if let convert = node as? ConvertNode {
        return mxNodeString(convert.node)
    }
    return nil
}

@MainActor
private func mxToBoolean(_ node: Node) -> Node {
    if let operatorNode = node as? OperatorNode,
        materialXNodeLibraryBooleanOperators.contains(operatorNode.op)
    {
        return node
    }
    if let type = node.nodeType, type != "node", type == "bool" { return node }
    if let convert = node as? ConvertNode, convert.convertTo.hasSuffix("bool") {
        return node
    }
    if let constant = node as? ConstNode {
        if let value = constant.value as? Bool { return bool(value) }
        if let value = constant.value as? String {
            let normalized = value.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            return bool(normalized == "true" || normalized == "1")
        }
        if let number = mxConstantNumber(constant.value) { return bool(number != 0) }
    }
    return node.notEqual(float(0))
}

@MainActor
private func mxConstantNumber(_ value: Any?) -> CGFloat? {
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
private func mxConstantInt(_ node: Node?) -> Int? {
    guard let node else { return nil }
    if let constant = node as? ConstNode, let value = mxConstantNumber(constant.value) {
        return Int(value)
    }
    if let convert = node as? ConvertNode {
        return mxConstantInt(convert.node)
    }
    return nil
}

@MainActor
private func mxArg(_ args: [Node], _ index: Int) -> Node {
    index < args.count ? args[index] : float(0)
}

@MainActor
private func mxArg(_ args: [Node], _ index: Int, _ fallback: Node) -> Node {
    index < args.count ? args[index] : fallback
}

@MainActor
private func mxStringArg(_ args: [Node], _ index: Int, fallback: String) -> String {
    guard index < args.count, let value = mxNodeString(args[index]) else {
        return fallback
    }
    return value
}

@MainActor
private func mxTypeLike(_ node: Node?, _ types: Set<String>) -> Bool {
    guard let node, let hint = mxNodeTypeHint(node) else { return false }
    return types.contains(hint)
}

@MainActor
private func mxIsVec4Like(_ node: Node?) -> Bool {
    mxTypeLike(node, ["vec4"])
}

@MainActor
private func mxIsVec3Like(_ node: Node?) -> Bool {
    mxTypeLike(node, ["vec3"])
}

@MainActor
private func mxModulo(_ in1: Node, _ in2: Node) -> Node {
    in1.sub(in2.mul(floor(in1.div(in2))))
}

@MainActor
private func mxIfGreater(_ value1: Node, _ value2: Node, _ in1: Node, _ in2: Node) -> Node {
    value1.greaterThan(value2).select(in1, in2)
}

@MainActor
private func mxIfGreaterEq(_ value1: Node, _ value2: Node, _ in1: Node, _ in2: Node) -> Node {
    value1.greaterThanEqual(value2).select(in1, in2)
}

@MainActor
private func mxIfEqual(_ value1: Node, _ value2: Node, _ in1: Node, _ in2: Node) -> Node {
    value1.equal(value2).select(in1, in2)
}

@MainActor
private func mxWorkingLuminanceCoefficients() -> Node {
    var coefficients = Vector3()
    ColorManagement.getLuminanceCoefficients(&coefficients)
    return vec3(coefficients.x, coefficients.y, coefficients.z)
}

// MARK: - MaterialX operations

@MainActor
private func mxRange(
    _ inNode: Node,
    _ inLow: Node,
    _ inHigh: Node,
    _ outLow: Node,
    _ outHigh: Node,
    _ gamma: Node,
) -> Node {
    let inSpan = max(inHigh.sub(inLow), float(1e-6))
    let normalized = inNode.sub(inLow).div(inSpan)
    let reciprocalGamma = float(1).div(gamma)
    let gammaApplied = pow(abs(normalized), reciprocalGamma).mul(sign(normalized))
    return outLow.add(gammaApplied.mul(outHigh.sub(outLow)))
}

@MainActor
private func mxOpenPBRAnisotropy(_ roughness: Node, _ anisotropy: Node) -> Node {
    let anisoInvert = float(1).sub(anisotropy)
    let anisoInvertSq = anisoInvert.mul(anisoInvert)
    let denom = anisoInvertSq.add(float(1))
    let fraction = float(2).div(denom)
    let sqrtFraction = sqrt(fraction)
    let roughSq = roughness.mul(roughness)
    let alphaX = roughSq.mul(sqrtFraction)
    let alphaY = anisoInvert.mul(alphaX)
    return vec2(alphaX, alphaY)
}

@MainActor
private func mxCheckerboard(
    _ color1: Node,
    _ color2: Node,
    _ uvtiling: Node,
    _ uvoffset: Node,
    _ texcoord: Node,
) -> Node {
    let tiledUv = texcoord.mul(uvtiling).sub(uvoffset)
    let checkerdot = floor(tiledUv).dot(vec2(1, 1))
    let checkerMix = mxModulo(checkerdot, float(2))
    return mix(color2, color1, checkerMix)
}

@MainActor
private func mxCircle(_ texcoord: Node, _ center: Node, _ radius: Node) -> Node {
    let delta = texcoord.sub(center)
    let distanceSquared = delta.dot(delta)
    let radiusSquared = radius.mul(radius)
    return mxIfGreater(distanceSquared, radiusSquared, float(0), float(1))
}

@MainActor
private func mxNormalMap(
    _ value: Node,
    _ scale: Node,
    _ normal: Node,
    _ tangent: Node,
    _ bitangent: Node,
) -> Node {
    let mapValue = mxToVec3Channels(value)
    let decoded = mapValue.mul(2).sub(vec3(1, 1, 1))
    let safeValue = mapValue.dot(mapValue).equal(0).select(vec3(0, 0, 1), decoded)
    let normalScale = vec2(scale)
    let blended =
        tangent
        .mul(mxElementNode(safeValue, 0).mul(mxElementNode(normalScale, 0)))
        .add(bitangent.mul(mxElementNode(safeValue, 1).mul(mxElementNode(normalScale, 1))))
        .add(normal.mul(mxElementNode(safeValue, 2)))
    return normalize(blended)
}

@MainActor
private func mxHeightToNormal(_ input: Node, _ scale: Node, _ texcoord: Node) -> Node {
    let sobelScale = float(1.0 / 16.0)
    let height = float(input)
    let uvNode = vec2(texcoord)
    let dHdS = vec2(height.dFdx(), height.dFdy()).mul(float(scale)).mul(sobelScale)
    let dUdS = vec2(uvNode.x.dFdx(), uvNode.x.dFdy())
    let dVdS = vec2(uvNode.y.dFdx(), uvNode.y.dFdy())
    let tangent = vec3(mxElementNode(dUdS, 0), mxElementNode(dVdS, 0), mxElementNode(dHdS, 0))
    let bitangent = vec3(mxElementNode(dUdS, 1), mxElementNode(dVdS, 1), mxElementNode(dHdS, 1))
    var n = cross(tangent, bitangent)
    let invalid = n.dot(n).lessThan(float(1e-12))
    n = invalid.select(vec3(0, 0, 1), n)
    let mirrored = n.z.lessThan(float(0))
    n = mirrored.select(n.mul(-1), n)
    return normalize(n).mul(0.5).add(0.5)
}

@MainActor
private func mxBump(
    _ height: Node,
    _ scale: Node,
    _ normal: Node,
    _ tangent: Node,
    _ bitangent: Node,
) -> Node {
    mxNormalMap(mxHeightToNormal(height, float(1), uv()), scale, normal, tangent, bitangent)
}

@MainActor
private final class MXMatrix3FromMatrix4Node: Node {
    private let matrix: Node

    init(_ matrix: Node) {
        self.matrix = matrix
        super.init("mat3")
    }

    override func childNodes() -> [Node] { [matrix] }

    override func getNodeType(_ builder: NodeBuilder) -> String { "mat3" }

    override func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let snippet = builder.build(matrix, "mat4")
        return "float3x3((\(snippet))[0].xyz, (\(snippet))[1].xyz, (\(snippet))[2].xyz)"
    }
}

@MainActor
private final class MXMatrix3ColumnsNode: Node {
    private let columns: [Node]

    init(_ columns: [Node]) {
        self.columns = columns
        super.init("mat3")
    }

    override func childNodes() -> [Node] { columns }

    override func getNodeType(_ builder: NodeBuilder) -> String { "mat3" }

    override func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let args = columns.map { builder.build($0, "vec3") }
        return "float3x3(\(args.joined(separator: ", ")))"
    }
}

@MainActor
private func mxTransformNormal(_ inNode: Node, _ fromspace: String, _ tospace: String) -> Node {
    let from = MaterialXUtils.normalizeSpaceName(fromspace, fallback: "world")
    let to = MaterialXUtils.normalizeSpaceName(tospace, fallback: "world")
    let inNormal = vec3(inNode)
    if from == to { return normalize(inNormal) }
    if from == "object" && to == "world" {
        return normalize(inNormal.mul(ConvertNode(modelNormalMatrix(), convertTo: "mat3")))
    }
    return normalize(inNormal.mul(MXMatrix3FromMatrix4Node(modelWorldMatrix())))
}

@MainActor
private func mxTransformVector(_ inNode: Node, _ fromspace: String, _ tospace: String) -> Node {
    let from = MaterialXUtils.normalizeSpaceName(fromspace, fallback: "world")
    let to = MaterialXUtils.normalizeSpaceName(tospace, fallback: "world")
    let inVector = vec3(inNode)
    if from == to { return inVector }
    if from == "object" && to == "world" {
        return inVector.mul(MXMatrix3FromMatrix4Node(modelWorldMatrix()))
    }
    return inVector.mul(MXMatrix3FromMatrix4Node(inverse(modelWorldMatrix())))
}

@MainActor
private func mxTransformPoint(_ inNode: Node, _ fromspace: String, _ tospace: String) -> Node {
    let from = MaterialXUtils.normalizeSpaceName(fromspace, fallback: "world")
    let to = MaterialXUtils.normalizeSpaceName(tospace, fallback: "world")
    let inPoint = vec3(inNode)
    if from == to { return inPoint }
    let point4 = vec4(inPoint, float(1))
    let matrix = from == "object" && to == "world" ? modelWorldMatrix() : inverse(modelWorldMatrix())
    let transformed4 = matrix.mul(point4)
    return vec3(
        mxElementNode(transformed4, 0),
        mxElementNode(transformed4, 1),
        mxElementNode(transformed4, 2),
    )
}

@MainActor
private func mxViewDirection(_ space: String) -> Node {
    let outputSpace = MaterialXUtils.normalizeSpaceName(space, fallback: "world")
    let worldDirection = normalize(positionWorld().sub(cameraPosition()))
    if outputSpace == "world" { return worldDirection }
    return mxTransformNormal(worldDirection, "world", outputSpace)
}

@MainActor
private func mxHSVAdjust(_ inNode: Node, _ amount: Node, _ nodeX: MaterialXNode?) -> Node {
    let hsv = mxRGBToHSV(vec3(inNode))
    let adjusted =
        hsv
        .add(vec3(mxElementNode(amount, 0), float(0), float(0)))
        .mul(vec3(float(1), mxElementNode(amount, 1), mxElementNode(amount, 2)))
    let rgb = mxHSVToRGB(adjusted)
    if nodeX?.type == "color4" {
        return vec4(rgb, mxElementNode(vec4(inNode), 3))
    }
    return rgb
}

@MainActor
private func mxFacingRatio(
    _ viewdirection: Node,
    _ normal: Node,
    _ faceforward: Node,
    _ invert: Node,
) -> Node {
    let cosine = viewdirection.dot(normal)
    let facing = mxToBoolean(faceforward).select(abs(cosine), cosine.mul(-1))
    return mxToBoolean(invert).select(float(1).sub(facing), facing)
}

@MainActor
private func mxBlackbody(_ temperature: Node) -> Node {
    let temperatureKelvin = clamp(temperature, float(800), float(25000))
    let t = float(1000).div(temperatureKelvin)
    let t2 = t.mul(t)
    let t3 = t2.mul(t)
    let lowX = float(-0.2661239).mul(t3)
        .add(float(-0.234358).mul(t2))
        .add(float(0.8776956).mul(t).add(float(0.17991)))
    let highX = float(-3.0258469).mul(t3)
        .add(float(2.1070379).mul(t2))
        .add(float(0.2226347).mul(t).add(float(0.24039)))
    let xc = mxIfGreaterEq(temperatureKelvin, float(4000), highX, lowX)
    let xc2 = xc.mul(xc)
    let xc3 = xc2.mul(xc)
    let ycLow = float(-1.1063814).mul(xc3)
        .add(float(-1.3481102).mul(xc2))
        .add(float(2.18555832).mul(xc).add(float(-0.20219683)))
    let ycMid = float(-0.9549476).mul(xc3)
        .add(float(-1.37418593).mul(xc2))
        .add(float(2.09137015).mul(xc).add(float(-0.16748867)))
    let ycHigh = float(3.081758).mul(xc3)
        .add(float(-5.8733867).mul(xc2))
        .add(float(3.75112997).mul(xc).add(float(-0.37001483)))
    let ycLowMid = mxIfGreaterEq(temperatureKelvin, float(2222), ycMid, ycLow)
    let yc = mxIfGreaterEq(temperatureKelvin, float(4000), ycHigh, ycLowMid)
    let safeYc = max(yc, float(1e-6))
    let xyz = vec3(
        xc.div(safeYc),
        float(1),
        float(1).sub(xc).sub(yc).div(safeYc),
    )
    let rgb = vec3(
        float(3.2406).mul(mxElementNode(xyz, 0))
            .add(float(-1.5372).mul(mxElementNode(xyz, 1)))
            .add(float(-0.4986).mul(mxElementNode(xyz, 2))),
        float(-0.9689).mul(mxElementNode(xyz, 0))
            .add(float(1.8758).mul(mxElementNode(xyz, 1)))
            .add(float(0.0415).mul(mxElementNode(xyz, 2))),
        float(0.0557).mul(mxElementNode(xyz, 0))
            .add(float(-0.204).mul(mxElementNode(xyz, 1)))
            .add(float(1.057).mul(mxElementNode(xyz, 2))),
    )
    let clampedRgb = max(rgb, vec3(0, 0, 0))
    let validYcMask = step(float(1e-6), yc)
    return mix(vec3(1, 1, 1), clampedRgb, validYcMask)
}

@MainActor
private func mxUnpremult(_ input: Node) -> Node {
    let alpha = mxElementNode(input, 3)
    let rgb = mxToVec3Channels(input)
    let unpremultiplied = alpha.equal(0).select(rgb.div(alpha), rgb)
    return vec4(unpremultiplied, alpha)
}

@MainActor
private func mxColorCorrect(
    _ input: Node,
    _ hue: Node,
    _ saturationAmount: Node,
    _ gamma: Node,
    _ lift: Node,
    _ gain: Node,
    _ contrast: Node,
    _ contrastPivot: Node,
    _ exposure: Node,
) -> Node {
    let rgbInput = mxToVec3Channels(input)
    let hsv = mxRGBToHSV(rgbInput)
    let hueAdjusted = mxHSVToRGB(hsv.add(vec3(hue, float(0), float(0))))
    let saturationAdjusted = mxSaturation(hueAdjusted, saturationAmount)
    let gammaAdjusted = mxRange(saturationAdjusted, float(0), float(1), float(0), float(1), gamma)
    let liftApplied = gammaAdjusted.mul(float(1).sub(lift)).add(lift)
    let gainApplied = liftApplied.mul(gain)
    let contrastApplied = mxContrast(gainApplied, contrast, contrastPivot)
    let exposureApplied = contrastApplied.mul(pow(float(2), exposure))
    let preserveAlpha = mxIsVec4Like(input)
    if preserveAlpha {
        return vec4(exposureApplied, mxElementNode(input, 3))
    }
    return exposureApplied
}

@MainActor
private func mxMinus(_ fg: Node, _ bg: Node, _ mixval: Node) -> Node {
    mixval.mul(bg.sub(fg)).add(float(1).sub(mixval).mul(bg))
}

@MainActor
private func mxDifference(_ fg: Node, _ bg: Node, _ mixval: Node) -> Node {
    mixval.mul(abs(bg.sub(fg))).add(float(1).sub(mixval).mul(bg))
}

@MainActor
private func mxScreen(_ fg: Node, _ bg: Node, _ mixval: Node) -> Node {
    let screened = float(1).sub(float(1).sub(fg).mul(float(1).sub(bg)))
    return mix(bg, screened, mixval)
}

@MainActor
private func mxOverlay(_ fg: Node, _ bg: Node, _ mixval: Node) -> Node {
    let lowBranch = float(2).mul(fg).mul(bg)
    let highBranch = float(1).sub(float(2).mul(float(1).sub(fg)).mul(float(1).sub(bg)))
    let overlayed = mix(lowBranch, highBranch, step(float(0.5), bg))
    return mix(bg, overlayed, mixval)
}

@MainActor
private func mxBurnChannel(_ fg: Node, _ bg: Node, _ mixval: Node) -> Node {
    let vanishes = abs(fg).lessThan(float(1e-6))
    let divisor = vanishes.select(float(1), fg)
    let composed = mixval.mul(float(1).sub(float(1).sub(bg).div(divisor)))
        .add(float(1).sub(mixval).mul(bg))
    return vanishes.select(float(0), composed)
}

@MainActor
private func mxDodgeChannel(_ fg: Node, _ bg: Node, _ mixval: Node) -> Node {
    let vanishes = abs(float(1).sub(fg)).lessThan(float(1e-6))
    let divisor = vanishes.select(float(1), float(1).sub(fg))
    let composed = mixval.mul(bg.div(divisor))
        .add(float(1).sub(mixval).mul(bg))
    return vanishes.select(float(0), composed)
}

@MainActor
private func mxApplyBlendByChannel(
    _ channelFunc: @MainActor (Node, Node, Node) -> Node,
    _ fg: Node,
    _ bg: Node,
    _ mixval: Node,
) -> Node {
    if mxIsVec4Like(fg) || mxIsVec4Like(bg) {
        return vec4(
            channelFunc(mxElementNode(fg, 0), mxElementNode(bg, 0), mixval),
            channelFunc(mxElementNode(fg, 1), mxElementNode(bg, 1), mixval),
            channelFunc(mxElementNode(fg, 2), mxElementNode(bg, 2), mixval),
            channelFunc(mxElementNode(fg, 3), mxElementNode(bg, 3), mixval),
        )
    }
    if mxIsVec3Like(fg) || mxIsVec3Like(bg) {
        return vec3(
            channelFunc(mxElementNode(fg, 0), mxElementNode(bg, 0), mixval),
            channelFunc(mxElementNode(fg, 1), mxElementNode(bg, 1), mixval),
            channelFunc(mxElementNode(fg, 2), mxElementNode(bg, 2), mixval),
        )
    }
    return channelFunc(fg, bg, mixval)
}

@MainActor
private func mxBurn(_ fg: Node, _ bg: Node, _ mixval: Node) -> Node {
    mxApplyBlendByChannel(mxBurnChannel, fg, bg, mixval)
}

@MainActor
private func mxDodge(_ fg: Node, _ bg: Node, _ mixval: Node) -> Node {
    mxApplyBlendByChannel(mxDodgeChannel, fg, bg, mixval)
}

@MainActor
private func mxMixColor4(_ bg: Node, _ fg: Node, _ factor: Node) -> Node {
    vec4(
        mix(mxElementNode(bg, 0), mxElementNode(fg, 0), factor),
        mix(mxElementNode(bg, 1), mxElementNode(fg, 1), factor),
        mix(mxElementNode(bg, 2), mxElementNode(fg, 2), factor),
        mix(mxElementNode(bg, 3), mxElementNode(fg, 3), factor),
    )
}

@MainActor
private func mxSmoothStep(_ inNode: Node, _ low: Node, _ high: Node) -> Node {
    let range = high.sub(low)
    let safeRange = max(abs(range), float(1e-6))
    let t = clamp(inNode.sub(low).div(safeRange), float(0), float(1))
    let hermite = t.mul(t).mul(float(3).sub(float(2).mul(t)))
    let fallback = step(high, inNode)
    let useFallback = step(high, low)
    return mix(hermite, fallback, useFallback)
}

@MainActor
private func mxSaturation(
    _ color: Node,
    _ adjustment: Node,
    _ luminanceCoefficients: Node? = nil,
) -> Node {
    let coefficients = luminanceCoefficients ?? mxWorkingLuminanceCoefficients()
    let rgb = vec3(color)
    let luminance = rgb.dot(coefficients)
    return mix(vec3(luminance), rgb, adjustment).max(0.0)
}

@MainActor
private func mxContrast(_ input: Node, _ amount: Node, _ pivot: Node) -> Node {
    float(input).sub(pivot).mul(amount).add(pivot)
}

@MainActor
private func mxSafepower(_ in1: Node, _ in2: Node) -> Node {
    let value = float(in1)
    return abs(value).pow(in2).mul(sign(value))
}

@MainActor
private func mxInvert(_ in1: Node, _ amount: Node) -> Node {
    amount.sub(in1)
}

@MainActor
private func mxRampSegment(
    _ x: Node,
    _ color1: Node,
    _ color2: Node,
    _ interval1: Node,
    _ interval2: Node,
    _ interpolation: Node,
) -> Node {
    let linearClamped = clamp(x, interval1, interval2)
    let rangeSize = interval2.sub(interval1)
    let safeRange = max(rangeSize, float(1e-6))
    let linearRemap = linearClamped.sub(interval1).div(safeRange)
    let smoothVal = mxSmoothStep(x, interval1, interval2)
    let interpolationDistanceToLinear = abs(interpolation.sub(float(0)))
    let useLinear = float(1).sub(step(float(0.5), interpolationDistanceToLinear))
    let interpFactor = mix(smoothVal, linearRemap, useLinear)
    let mixedColor = mxMixColor4(color1, color2, interpFactor)
    let stepColor = mxMixColor4(color1, color2, step(interval2, x))
    let interpolationDistanceToStep = abs(interpolation.sub(float(2)))
    let useStep = float(1).sub(step(float(0.5), interpolationDistanceToStep))
    return mxMixColor4(mixedColor, stepColor, useStep)
}

@MainActor
private func mxRampGradient(
    _ x: Node,
    _ interval1: Node,
    _ interval2: Node,
    _ color1: Node,
    _ color2: Node,
    _ interpolation: Node,
    _ prevColor: Node,
    _ intervalNum: Node,
    _ numIntervals: Node,
) -> Node {
    let xFloat = float(x)
    let interval1Float = float(interval1)
    let interval2Float = float(interval2)
    let interpolationFloat = float(interpolation)
    let intervalNumFloat = float(intervalNum)
    let numIntervalsFloat = float(numIntervals)
    let interpolated = mxRampSegment(
        xFloat,
        color1,
        color2,
        interval1Float,
        interval2Float,
        interpolationFloat,
    )
    let withinInterval = mxMixColor4(
        prevColor,
        interpolated,
        step(interval1Float.add(float(1e-6)), xFloat),
    )
    return mxMixColor4(withinInterval, prevColor, step(numIntervalsFloat, intervalNumFloat))
}

@MainActor
private func mxRamp(
    _ texcoord: Node,
    _ type: Node,
    _ interpolation: Node,
    _ numIntervals: Node,
    _ rest: [Node],
) -> Node {
    let rampTypeFloat = float(type)
    let interpolationFloat = float(interpolation)
    let numIntervalsFloat = float(numIntervals)
    let clamped = clamp(texcoord, vec2(0, 0), vec2(1, 1))
    let s = mxElementNode(clamped, 0)
    let t = mxElementNode(clamped, 1)
    let centeredS = s.sub(float(0.5))
    let centeredT = t.sub(float(0.5))
    let radialDist = sqrt(centeredS.mul(centeredS).add(centeredT.mul(centeredT)))
    let radialVal = clamp(radialDist.mul(float(2)), float(0), float(1))
    let circularAngle = mxAtan2(centeredT, centeredS)
        .div(float(CGFloat.pi * 2))
        .add(float(0.5))
    let boxVal = clamp(
        max(abs(centeredS), abs(centeredT)).mul(float(2)),
        float(0),
        float(1),
    )
    let typeDistanceToRadial = abs(rampTypeFloat.sub(float(1)))
    let typeDistanceToCircular = abs(rampTypeFloat.sub(float(2)))
    let typeDistanceToBox = abs(rampTypeFloat.sub(float(3)))
    let useRadial = float(1).sub(step(float(0.5), typeDistanceToRadial))
    let useCircular = float(1).sub(step(float(0.5), typeDistanceToCircular))
    let useBox = float(1).sub(step(float(0.5), typeDistanceToBox))
    let afterRadial = mix(s, radialVal, useRadial)
    let afterCircular = mix(afterRadial, circularAngle, useCircular)
    let rampX = mix(afterCircular, boxVal, useBox)

    var intervals: [Node] = []
    var colors: [Node] = []
    intervals.reserveCapacity(10)
    colors.reserveCapacity(10)
    for index in 0..<10 {
        let intervalInput = index * 2 < rest.count ? rest[index * 2] : nil
        let colorInput = index * 2 + 1 < rest.count ? rest[index * 2 + 1] : nil
        if let intervalInput {
            intervals.append(intervalInput)
        } else {
            intervals.append(float(index <= 1 ? CGFloat(index) : 1))
        }
        if let colorInput {
            colors.append(colorInput)
        } else {
            let channel: CGFloat = index == 0 ? 0 : 1
            colors.append(vec4(channel, channel, channel, 1))
        }
    }

    var result = colors[0]
    for index in 0..<9 {
        let iv1 = intervals[index]
        let iv2 = intervals[index + 1]
        let c1 = colors[index]
        let c2 = colors[index + 1]
        let intNum = float(index + 1)
        let interpolated = mxRampSegment(rampX, c1, c2, iv1, iv2, interpolationFloat)
        let withinInterval = mxMixColor4(
            result,
            interpolated,
            step(iv1.add(float(1e-6)), rampX),
        )
        result = mxMixColor4(withinInterval, result, step(numIntervalsFloat, intNum))
    }
    return result
}

@MainActor
private func mxRampLR(_ valuel: Node, _ valuer: Node, _ texcoord: Node) -> Node {
    mix(valuel, valuer, clamp(mxElementNode(texcoord, 0), float(0), float(1)))
}

@MainActor
private func mxRampTB(_ valueb: Node, _ valuet: Node, _ texcoord: Node) -> Node {
    mix(valueb, valuet, clamp(mxElementNode(texcoord, 1), float(0), float(1)))
}

@MainActor
private func mxRamp4(
    _ valuetl: Node,
    _ valuetr: Node,
    _ valuebl: Node,
    _ valuebr: Node,
    _ texcoord: Node,
) -> Node {
    let u = clamp(mxElementNode(texcoord, 0), float(0), float(1))
    let v = clamp(mxElementNode(texcoord, 1), float(0), float(1))
    let top = mix(valuetl, valuetr, u)
    let bottom = mix(valuebl, valuebr, u)
    return mix(bottom, top, v)
}

@MainActor
private func mxAAStep(_ threshold: Node, _ value: Node) -> Node {
    let thresholdFloat = float(threshold)
    let valueFloat = float(value)
    let afwidth = vec2(valueFloat.dFdx(), valueFloat.dFdy())
        .length()
        .mul(0.70710678118654757)
    return smoothstep(
        thresholdFloat.sub(afwidth),
        thresholdFloat.add(afwidth),
        valueFloat,
    )
}

@MainActor
private func mxSplitLR(_ valuel: Node, _ valuer: Node, _ center: Node, _ texcoord: Node) -> Node {
    mix(valuel, valuer, mxAAStep(center, mxElementNode(texcoord, 0)))
}

@MainActor
private func mxSplitTB(_ valueb: Node, _ valuet: Node, _ center: Node, _ texcoord: Node) -> Node {
    mix(valueb, valuet, mxAAStep(center, mxElementNode(texcoord, 1)))
}

@MainActor
private func mxRotate2D(_ input: Node, _ amount: Node) -> Node {
    let vector = vec2(input)
    let amountFloat = float(amount)
    let rotationRadians = amountFloat.mul(CGFloat.pi / 180.0)
    let sa = sin(rotationRadians)
    let ca = cos(rotationRadians)
    let x = mxElementNode(vector, 0)
    let y = mxElementNode(vector, 1)
    return vec2(
        ca.mul(x).add(sa.mul(y)),
        ca.mul(y).sub(sa.mul(x)),
    )
}

@MainActor
private func mxRotate3D(_ input: Node, _ amount: Node, _ axis: Node) -> Node {
    let vector = vec3(input)
    let amountFloat = float(amount)
    let axisVector = vec3(axis)
    let normalizedAxis = normalize(axisVector)
    let rotationRadians = amountFloat.mul(CGFloat.pi / 180.0)
    let s = sin(rotationRadians)
    let c = cos(rotationRadians)
    let oc = float(1).sub(c)
    return vector.mul(c)
        .add(vector.cross(normalizedAxis).mul(s))
        .add(normalizedAxis.mul(normalizedAxis.dot(vector).mul(oc)))
}

@MainActor
private func mxPlace2D(
    _ texcoord: Node,
    _ pivot: Node,
    _ scale: Node,
    _ rotate: Node,
    _ offset: Node,
    _ operationorder: Node,
) -> Node {
    let centered = texcoord.sub(pivot)
    let srt = mxRotate2D(centered.div(scale), rotate).sub(offset).add(pivot)
    let trs = mxRotate2D(centered.sub(offset), rotate).div(scale).add(pivot)
    return mix(srt, trs, step(float(0.5), float(operationorder)))
}

@MainActor
private func mxAtan2(_ iny: Node, _ inx: Node) -> Node {
    atan(iny, inx)
}

@MainActor
private func mxRandomFloat(
    _ inNode: Node,
    _ minNode: Node,
    _ maxNode: Node,
    _ seed: Node,
    _ scale: Node,
) -> Node {
    let noise = mxCellFloat2(vec2(float(inNode).mul(scale), float(seed)))
    return clamp(
        minNode.add(noise.mul(maxNode.sub(minNode))),
        minNode,
        maxNode,
    )
}

@MainActor
private func mxRandomColor(
    _ inNode: Node,
    _ hueLow: Node,
    _ hueHigh: Node,
    _ saturationLow: Node,
    _ saturationHigh: Node,
    _ brightnessLow: Node,
    _ brightnessHigh: Node,
    _ seed: Node,
) -> Node {
    func randomInRange(_ offset: CGFloat, _ low: Node, _ high: Node) -> Node {
        let random = mxRandomFloat(
            inNode,
            float(0),
            float(1),
            ceil(float(seed).add(float(offset))),
            float(4096),
        )
        return low.add(random.mul(high.sub(low)))
    }
    return mxHSVToRGB(
        vec3(
            randomInRange(413.3, hueLow, hueHigh),
            randomInRange(1522.4, saturationLow, saturationHigh),
            randomInRange(1813.8, brightnessLow, brightnessHigh),
        )
    )
}

@MainActor
private func mxHSVToRGBFunction() -> FunctionNode {
    FunctionNode.native(
        "mx_hsvtorgb",
        inputs: [("hsv", "vec3")],
        returnType: "vec3",
        code: """
            float3 {name}(float3 hsv) {
                float s = hsv.y;
                float v = hsv.z;
                float3 result = float3(0.0f);
                if (s < 0.0001f) {
                    result = float3(v, v, v);
                } else {
                    float h = hsv.x;
                    h = fract(h) * 6.0f;
                    int hi = int(trunc(h));
                    float f = h - float(hi);
                    float p = v * (1.0f - s);
                    float q = v * (1.0f - s * f);
                    float t = v * (1.0f - s * (1.0f - f));
                    if (hi == 0) { result = float3(v, t, p); }
                    else if (hi == 1) { result = float3(q, v, p); }
                    else if (hi == 2) { result = float3(p, v, t); }
                    else if (hi == 3) { result = float3(p, q, v); }
                    else if (hi == 4) { result = float3(t, p, v); }
                    else { result = float3(v, p, q); }
                }
                return result;
            }
            """,
    )
}

@MainActor
private func mxRGBToHSVFunction() -> FunctionNode {
    FunctionNode.native(
        "mx_rgbtohsv",
        inputs: [("c", "vec3")],
        returnType: "vec3",
        code: """
            float3 {name}(float3 c) {
                float r = c.x;
                float g = c.y;
                float b = c.z;
                float mincomp = min(r, min(g, b));
                float maxcomp = max(r, max(g, b));
                float delta = maxcomp - mincomp;
                float h = 0.0f;
                float s = 0.0f;
                float v = maxcomp;
                if (maxcomp > 0.0f) { s = delta / maxcomp; } else { s = 0.0f; }
                if (s <= 0.0f) {
                    h = 0.0f;
                } else {
                    if (r >= maxcomp) { h = (g - b) / delta; }
                    else if (g >= maxcomp) { h = 2.0f + (b - r) / delta; }
                    else { h = 4.0f + (r - g) / delta; }
                    h *= (1.0f / 6.0f);
                    if (h < 0.0f) { h += 1.0f; }
                }
                return float3(h, s, v);
            }
            """,
    )
}

@MainActor
private func mxRGBToHSV(_ input: Node) -> Node {
    mxRGBToHSVFunction().call(input)
}

@MainActor
private func mxHSVToRGB(_ input: Node) -> Node {
    mxHSVToRGBFunction().call(input)
}

@MainActor
private func mxPerlinNoiseFloat(_ input: Node, is3D: Bool) -> Node {
    if is3D {
        MaterialXNoiseNative.perlinFloat3D.call(input)
    } else {
        MaterialXNoiseNative.perlinFloat2D.call(input)
    }
}

@MainActor
private func mxPerlinNoiseVec3(_ input: Node, is3D: Bool) -> Node {
    if is3D {
        MaterialXNoiseNative.perlinVec3_3D.call(input)
    } else {
        MaterialXNoiseNative.perlinVec3_2D.call(input)
    }
}

@MainActor
private func mxPerlinNoiseVec4(_ input: Node, is3D: Bool) -> Node {
    if is3D {
        MaterialXNoiseNative.perlinVec4_3D.call(input)
    } else {
        MaterialXNoiseNative.perlinVec4_2D.call(input)
    }
}

@MainActor
private func mxNoiseFloat(_ texcoord: Node, _ amplitude: Node, _ pivot: Node, is3D: Bool) -> Node {
    let noise = mxPerlinNoiseFloat(texcoord, is3D: is3D)
    return noise.mul(amplitude).add(pivot)
}

@MainActor
private func mxNoiseVec3(_ texcoord: Node, _ amplitude: Node, _ pivot: Node, is3D: Bool) -> Node {
    let noise = mxPerlinNoiseVec3(texcoord, is3D: is3D)
    return noise.mul(vec3(amplitude)).add(pivot)
}

@MainActor
private func mxNoiseVec4(_ texcoord: Node, _ amplitude: Node, _ pivot: Node, is3D: Bool) -> Node {
    let noise = mxPerlinNoiseVec4(texcoord, is3D: is3D)
    return noise.mul(vec4(amplitude)).add(pivot)
}

@MainActor
private func mxCellFloat(_ position: Node, is3D: Bool) -> Node {
    if is3D {
        MaterialXNoiseNative.cellFloat3D.call(position)
    } else {
        MaterialXNoiseNative.cellFloat2D.call(position)
    }
}

@MainActor
private func mxCellVec3(_ position: Node, is3D: Bool) -> Node {
    if is3D {
        MaterialXNoiseNative.cellVec3_3D.call(position)
    } else {
        MaterialXNoiseNative.cellVec3_2D.call(position)
    }
}

@MainActor
private func mxCellFloat2(_ position: Node) -> Node {
    MaterialXNoiseNative.cellFloat2D.call(position)
}

@MainActor
private func mxFractalNoiseFloat(
    _ position: Node,
    _ octaves: Node,
    _ lacunarity: Node,
    _ diminish: Node,
    _ amplitude: Node,
    is3D: Bool,
) -> Node {
    if is3D {
        return MaterialXNoiseNative.fractalFloat3D.call(position, octaves, lacunarity, diminish, amplitude)
    }
    return MaterialXNoiseNative.fractalFloat2D.call(position, octaves, lacunarity, diminish, amplitude)
}

@MainActor
private func mxFractalNoiseVec2_3D(
    _ position: Node,
    _ octaves: Node,
    _ lacunarity: Node,
    _ diminish: Node,
    _ amplitude: Node,
) -> Node {
    MaterialXNoiseNative.fractalVec2_3D.call(position, octaves, lacunarity, diminish, amplitude)
}

@MainActor
private func mxFractalNoiseVec3(
    _ position: Node,
    _ octaves: Node,
    _ lacunarity: Node,
    _ diminish: Node,
    _ amplitude: Node,
    is3D: Bool,
) -> Node {
    if is3D {
        return MaterialXNoiseNative.fractalVec3_3D.call(position, octaves, lacunarity, diminish, amplitude)
    }
    return MaterialXNoiseNative.fractalVec3_2D.call(position, octaves, lacunarity, diminish, amplitude)
}

@MainActor
private func mxFractalNoiseVec4_3D(
    _ position: Node,
    _ octaves: Node,
    _ lacunarity: Node,
    _ diminish: Node,
    _ amplitude: Node,
) -> Node {
    MaterialXNoiseNative.fractalVec4_3D.call(position, octaves, lacunarity, diminish, amplitude)
}

@MainActor
private func mxFractalNoiseFloatMaterialX2D(
    _ texcoord: Node,
    _ octaves: Node,
    _ lacunarity: Node,
    _ diminish: Node,
    _ amplitude: Node,
) -> Node {
    MaterialXNoiseNative.fractalFloat2D.call(
        texcoord,
        octaves,
        lacunarity,
        diminish,
        float(amplitude),
    )
}

@MainActor
private func mxFractalNoiseVec3MaterialX2D(
    _ texcoord: Node,
    _ octaves: Node,
    _ lacunarity: Node,
    _ diminish: Node,
    _ amplitude: Node,
) -> Node {
    MaterialXNoiseNative.fractalVec3_2D.call(
        texcoord,
        octaves,
        lacunarity,
        diminish,
        vec3(amplitude),
    )
}

@MainActor
private func mxUsesVec2Noise(_ nodeX: MaterialXNode?) -> Bool {
    nodeX?.type == "vector2"
}

@MainActor
private func mxUsesVec3Noise(_ nodeX: MaterialXNode?) -> Bool {
    nodeX?.type == "vector3" || nodeX?.type == "color3"
}

@MainActor
private func mxUsesVec4Noise(_ nodeX: MaterialXNode?) -> Bool {
    nodeX?.type == "vector4" || nodeX?.type == "color4"
}

@MainActor
private func mxFractalOffset2D() -> Node {
    vec2(19, 193)
}

@MainActor
private func mxNoiseDimensionIs3D(_ node: Node, nodeX: MaterialXNode?) -> Bool {
    if let hint = mxNodeTypeHint(node) {
        return hint == "vec3"
    }
    return nodeX?.element == "noise3d"
}

@MainActor
private func mxNoiseMaterialX(
    _ texcoord: Node,
    _ amplitude: Node,
    _ pivot: Node,
    _ nodeX: MaterialXNode?,
) -> Node {
    let is3D = mxNoiseDimensionIs3D(texcoord, nodeX: nodeX)
    if mxUsesVec4Noise(nodeX) {
        return mxNoiseVec4(texcoord, vec4(amplitude), pivot, is3D: is3D)
    }
    if mxUsesVec3Noise(nodeX) {
        return mxNoiseVec3(texcoord, amplitude, pivot, is3D: is3D)
    }
    if mxUsesVec2Noise(nodeX) {
        let noise = mxNoiseVec3(texcoord, float(1), float(0), is3D: is3D)
        return vec2(mxElementNode(noise, 0), mxElementNode(noise, 1))
            .mul(vec2(amplitude))
            .add(pivot)
    }
    return mxNoiseFloat(texcoord, amplitude, pivot, is3D: is3D)
}

@MainActor
private func mxFractalNoiseMaterialX2D(
    _ texcoord: Node,
    _ octaves: Node,
    _ lacunarity: Node,
    _ diminish: Node,
    _ amplitude: Node,
    _ nodeX: MaterialXNode?,
) -> Node {
    if mxUsesVec4Noise(nodeX) {
        let noise = vec4(
            mxFractalNoiseVec3MaterialX2D(
                texcoord,
                octaves,
                lacunarity,
                diminish,
                vec3(1, 1, 1),
            ),
            mxFractalNoiseFloatMaterialX2D(
                texcoord.add(mxFractalOffset2D()),
                octaves,
                lacunarity,
                diminish,
                float(1),
            ),
        )
        return noise.mul(vec4(amplitude))
    }
    if mxUsesVec3Noise(nodeX) {
        return mxFractalNoiseVec3MaterialX2D(
            texcoord,
            octaves,
            lacunarity,
            diminish,
            amplitude,
        )
    }
    if mxUsesVec2Noise(nodeX) {
        let noise = vec2(
            mxFractalNoiseFloatMaterialX2D(
                texcoord,
                octaves,
                lacunarity,
                diminish,
                float(1),
            ),
            mxFractalNoiseFloatMaterialX2D(
                texcoord.add(mxFractalOffset2D()),
                octaves,
                lacunarity,
                diminish,
                float(1),
            ),
        )
        return noise.mul(vec2(amplitude))
    }
    return mxFractalNoiseFloatMaterialX2D(
        texcoord,
        octaves,
        lacunarity,
        diminish,
        amplitude,
    )
}

@MainActor
private func mxFractalNoiseMaterialX3D(
    _ position: Node,
    _ octaves: Node,
    _ lacunarity: Node,
    _ diminish: Node,
    _ amplitude: Node,
    _ nodeX: MaterialXNode?,
) -> Node {
    if mxUsesVec4Noise(nodeX) {
        return mxFractalNoiseVec4_3D(
            position,
            octaves,
            lacunarity,
            diminish,
            vec4(amplitude),
        )
    }
    if mxUsesVec3Noise(nodeX) {
        return mxFractalNoiseVec3(
            position,
            octaves,
            lacunarity,
            diminish,
            vec3(amplitude),
            is3D: true,
        )
    }
    if mxUsesVec2Noise(nodeX) {
        return mxFractalNoiseVec2_3D(
            position,
            octaves,
            lacunarity,
            diminish,
            vec2(amplitude),
        )
    }
    return mxFractalNoiseFloat(
        position,
        octaves,
        lacunarity,
        diminish,
        amplitude,
        is3D: true,
    )
}

@MainActor
private func mxRandomFloatMaterialX(
    _ inNode: Node,
    _ minNode: Node,
    _ maxNode: Node,
    _ seed: Node,
    _ nodeX: MaterialXNode?,
) -> Node {
    let input = nodeX?.getChildByName("in")
    let scale: Node = input?.type == "integer" ? float(1) : float(4096)
    return mxRandomFloat(inNode, minNode, maxNode, seed, scale)
}

@MainActor
private func mxCellNoiseMaterialX(_ position: Node, _ nodeX: MaterialXNode?) -> Node {
    let use3D: Bool
    if let hint = mxNodeTypeHint(position) {
        use3D = hint == "vec3"
    } else {
        use3D = nodeX?.element == "cellnoise3d"
    }
    if mxUsesVec3Noise(nodeX) {
        return mxCellVec3(position, is3D: use3D)
    }
    return mxCellFloat(position, is3D: use3D)
}

@MainActor
private func mxWorleyNoiseVec2Style(
    _ position: Node,
    _ jitter: Node,
    _ style: Node,
    is3D: Bool,
) -> Node {
    let result: Node
    if is3D {
        result = MaterialXNoiseNative.worleyVec3Style3D.call(
            position,
            jitter,
            style,
            float(0),
        )
    } else {
        result = MaterialXNoiseNative.worleyVec3Style2D.call(
            position,
            jitter,
            style,
            float(0),
        )
    }
    return vec2(mxElementNode(result, 0), mxElementNode(result, 1))
}

@MainActor
private func mxWorleyNoiseMaterialX(
    _ position: Node,
    _ jitter: Node,
    _ style: Node,
    _ nodeX: MaterialXNode?,
    is3D: Bool,
) -> Node {
    if mxUsesVec3Noise(nodeX) {
        if is3D {
            return MaterialXNoiseNative.worleyVec3Style3D.call(
                position,
                jitter,
                style,
                float(0),
            )
        }
        return MaterialXNoiseNative.worleyVec3Style2D.call(
            position,
            jitter,
            style,
            float(0),
        )
    }
    if mxUsesVec2Noise(nodeX) {
        return mxWorleyNoiseVec2Style(position, jitter, style, is3D: is3D)
    }
    if is3D {
        return MaterialXNoiseNative.worleyFloat3D.call(position, jitter, style)
    }
    return MaterialXNoiseNative.worleyFloat2D.call(position, jitter, style)
}

@MainActor
private func mxUnifiedNoise2D(
    _ noiseType: Node,
    _ texcoord: Node,
    _ freq: Node,
    _ offset: Node,
    _ jitter: Node,
    _ outmin: Node,
    _ outmax: Node,
    _ clampoutput: Node,
    _ octaves: Node,
    _ lacunarity: Node,
    _ diminish: Node,
    _ style: Node,
) -> Node {
    let applyFreq = texcoord.mul(freq)
    let applyOffset = applyFreq.add(offset)
    let cellJitterMult = jitter.sub(float(1)).mul(float(90000))
    let applyCellJitter = mxRotate2D(applyOffset, cellJitterMult)
    let fractalInput = vec3(
        mxElementNode(applyOffset, 0),
        mxElementNode(applyOffset, 1),
        cellJitterMult,
    )
    let perlin = mxNoiseFloat(applyCellJitter, float(0.5), float(0.5), is3D: false)
    let cell = mxCellFloat2(applyCellJitter)
    let worley = MaterialXNoiseNative.worleyFloat2D.call(applyOffset, jitter, style)
    let fractal = MaterialXNoiseNative.fractalFloat3D.call(
        fractalInput,
        octaves,
        lacunarity,
        diminish,
        float(1),
    )
    var result: Node = float(0)
    result = noiseType.equal(0).select(perlin, result)
    result = noiseType.equal(1).select(cell, result)
    result = noiseType.equal(2).select(worley, result)
    result = noiseType.equal(3).select(fractal, result)
    let ranged = outmin.add(result.mul(outmax.sub(outmin)))
    let clamped = clamp(ranged, outmin, outmax)
    return float(clampoutput).equal(1).select(clamped, ranged)
}

@MainActor
private func mxUnifiedNoise3D(
    _ noiseType: Node,
    _ position: Node,
    _ freq: Node,
    _ offset: Node,
    _ jitter: Node,
    _ outmin: Node,
    _ outmax: Node,
    _ clampoutput: Node,
    _ octaves: Node,
    _ lacunarity: Node,
    _ diminish: Node,
    _ style: Node,
) -> Node {
    let applyFreq = position.mul(freq)
    let applyOffset = applyFreq.add(offset)
    let cellJitterMult = jitter.sub(float(1)).mul(float(90000))
    let applyCellJitter = mxRotate3D(applyOffset, cellJitterMult, vec3(0.1, 1, 0))
    let perlin = mxNoiseFloat(applyCellJitter, float(0.5), float(0.5), is3D: true)
    let cell = MaterialXNoiseNative.cellFloat3D.call(applyCellJitter)
    let worley = MaterialXNoiseNative.worleyFloat3D.call(applyOffset, jitter, style)
    let fractal = MaterialXNoiseNative.fractalFloat3D.call(
        applyCellJitter,
        octaves,
        lacunarity,
        diminish,
        float(1),
    )
    var result: Node = perlin
    result = noiseType.equal(1).select(cell, result)
    result = noiseType.equal(2).select(worley, result)
    result = noiseType.equal(3).select(fractal, result)
    let ranged = outmin.add(result.mul(outmax.sub(outmin)))
    let clamped = clamp(ranged, outmin, outmax)
    return float(clampoutput).equal(1).select(clamped, ranged)
}

// MARK: - Native noise functions

@MainActor
private enum MXTimers {
    static let time: Node = {
        let node = UniformNode(CGFloat(0), nodeType: "float", group: renderGroup())
        node.onRenderUpdate { [weak node] frame in node?.value = frame.time }
        return node
    }()

    static let frame: Node = {
        let node = UniformNode(CGFloat(0), nodeType: "float", group: renderGroup())
        node.onRenderUpdate { [weak node] frame in node?.value = CGFloat(frame.frameId) }
        return node
    }()
}

@MainActor
private enum MaterialXNoiseNative {
    private static let hashCode: String = """
        uint {name}_rotl32(uint x, int k) {
            return (x << uint(k)) | (x >> uint(32 - k));
        }
        uint {name}_bjmix(uint a, uint b, uint c) {
            a -= c; a ^= {name}_rotl32(c, 4);
            c += b; b -= a; b ^= {name}_rotl32(a, 6);
            a += c; c -= b; c ^= {name}_rotl32(b, 8);
            b += a; a -= c; a ^= {name}_rotl32(c, 16);
            c += b; b -= a; b ^= {name}_rotl32(a, 19);
            a += c; c -= b; c ^= {name}_rotl32(b, 4);
            b += a;
            return uint3(a, b, c);
        }
        uint {name}_bjfinal(uint a, uint b, uint c) {
            c ^= b; c -= {name}_rotl32(b, 14);
            a ^= c; a -= {name}_rotl32(c, 11);
            b ^= a; b -= {name}_rotl32(a, 25);
            c ^= b; c -= {name}_rotl32(b, 16);
            a ^= c; a -= {name}_rotl32(c, 4);
            b ^= a; b -= {name}_rotl32(a, 14);
            c ^= b; c -= {name}_rotl32(b, 24);
            return c;
        }
        uint {name}_hash1(int x) {
            uint seed = 0xdeadbeefu + 4u + 13u;
            return {name}_bjfinal(seed + uint(x), seed, seed);
        }
        uint {name}_hash2(int x, int y) {
            uint seed = 0xdeadbeefu + 8u + 13u;
            return {name}_bjfinal(seed + uint(x), seed + uint(y), seed);
        }
        uint {name}_hash3(int x, int y, int z) {
            uint seed = 0xdeadbeefu + 12u + 13u;
            return {name}_bjfinal(seed + uint(x), seed + uint(y), seed + uint(z));
        }
        uint {name}_hash4(int x, int y, int z, int w) {
            uint seed = 0xdeadbeefu + 16u + 13u;
            uint3 mixed = {name}_bjmix(seed + uint(x), seed + uint(y), seed + uint(z));
            return {name}_bjfinal(mixed.x + uint(w), mixed.y, mixed.z);
        }
        float {name}_bits01(uint bits) {
            return float(bits) / float(0xffffffffu);
        }
        """

    private static let perlinCode: String = """
        float {name}_fade(float t) {
            return t * t * t * (t * (t * 6.0f - 15.0f) + 10.0f);
        }
        float {name}_grad2(uint h, float x, float y) {
            uint masked = h & 7u;
            float u = (masked < 4u) ? x : y;
            float v = 2.0f * ((masked < 4u) ? y : x);
            return ((masked & 1u) != 0u ? -u : u) + ((masked & 2u) != 0u ? -v : v);
        }
        float {name}_grad3(uint h, float x, float y, float z) {
            uint masked = h & 15u;
            float u = (masked < 8u) ? x : y;
            float v = (masked < 4u) ? y : (((masked == 12u) || (masked == 14u)) ? x : z);
            return ((masked & 1u) != 0u ? -u : u) + ((masked & 2u) != 0u ? -v : v);
        }
        uint3 {name}_hashvec2(int x, int y) {
            uint h = {name}_hash2(x, y);
            return uint3(h & 0xFFu, (h >> 8) & 0xFFu, (h >> 16) & 0xFFu);
        }
        uint3 {name}_hashvec3(int x, int y, int z) {
            uint h = {name}_hash3(x, y, z);
            return uint3(h & 0xFFu, (h >> 8) & 0xFFu, (h >> 16) & 0xFFu);
        }
        float3 {name}_gradvec2(uint3 h, float x, float y) {
            return float3(
                {name}_grad2(h.x, x, y),
                {name}_grad2(h.y, x, y),
                {name}_grad2(h.z, x, y)
            );
        }
        float3 {name}_gradvec3(uint3 h, float x, float y, float z) {
            return float3(
                {name}_grad3(h.x, x, y, z),
                {name}_grad3(h.y, x, y, z),
                {name}_grad3(h.z, x, y, z)
            );
        }
        float {name}_p1_2(float2 p) {
            int X = int(floor(p.x));
            int Y = int(floor(p.y));
            float fx = p.x - float(X);
            float fy = p.y - float(Y);
            float u = {name}_fade(fx);
            float v = {name}_fade(fy);
            float a = {name}_grad2({name}_hash2(X, Y), fx, fy);
            float b = {name}_grad2({name}_hash2(X + 1, Y), fx - 1.0f, fy);
            float c = {name}_grad2({name}_hash2(X, Y + 1), fx, fy - 1.0f);
            float d = {name}_grad2({name}_hash2(X + 1, Y + 1), fx - 1.0f, fy - 1.0f);
            float result = mix(mix(a, b, u), mix(c, d, u), v);
            return 0.6616f * result;
        }
        float {name}_p1_3(float3 p) {
            int X = int(floor(p.x));
            int Y = int(floor(p.y));
            int Z = int(floor(p.z));
            float fx = p.x - float(X);
            float fy = p.y - float(Y);
            float fz = p.z - float(Z);
            float u = {name}_fade(fx);
            float v = {name}_fade(fy);
            float w = {name}_fade(fz);
            float v000 = {name}_grad3({name}_hash3(X, Y, Z), fx, fy, fz);
            float v100 = {name}_grad3({name}_hash3(X + 1, Y, Z), fx - 1.0f, fy, fz);
            float v010 = {name}_grad3({name}_hash3(X, Y + 1, Z), fx, fy - 1.0f, fz);
            float v110 = {name}_grad3({name}_hash3(X + 1, Y + 1, Z), fx - 1.0f, fy - 1.0f, fz);
            float v001 = {name}_grad3({name}_hash3(X, Y, Z + 1), fx, fy, fz - 1.0f);
            float v101 = {name}_grad3({name}_hash3(X + 1, Y, Z + 1), fx - 1.0f, fy, fz - 1.0f);
            float v011 = {name}_grad3({name}_hash3(X, Y + 1, Z + 1), fx, fy - 1.0f, fz - 1.0f);
            float v111 = {name}_grad3({name}_hash3(X + 1, Y + 1, Z + 1), fx - 1.0f, fy - 1.0f, fz - 1.0f);
            float result = mix(
                mix(mix(v000, v100, u), mix(v010, v110, u), v),
                mix(mix(v001, v101, u), mix(v011, v111, u), v),
                w
            );
            return 0.9820f * result;
        }
        float3 {name}_p3_2(float2 p) {
            int X = int(floor(p.x));
            int Y = int(floor(p.y));
            float fx = p.x - float(X);
            float fy = p.y - float(Y);
            float u = {name}_fade(fx);
            float v = {name}_fade(fy);
            float3 a = {name}_gradvec2({name}_hashvec2(X, Y), fx, fy);
            float3 b = {name}_gradvec2({name}_hashvec2(X + 1, Y), fx - 1.0f, fy);
            float3 c = {name}_gradvec2({name}_hashvec2(X, Y + 1), fx, fy - 1.0f);
            float3 d = {name}_gradvec2({name}_hashvec2(X + 1, Y + 1), fx - 1.0f, fy - 1.0f);
            float3 result = mix(mix(a, b, float3(u)), mix(c, d, float3(u)), float3(v));
            return 0.6616f * result;
        }
        float3 {name}_p3_3(float3 p) {
            int X = int(floor(p.x));
            int Y = int(floor(p.y));
            int Z = int(floor(p.z));
            float fx = p.x - float(X);
            float fy = p.y - float(Y);
            float fz = p.z - float(Z);
            float u = {name}_fade(fx);
            float v = {name}_fade(fy);
            float w = {name}_fade(fz);
            float3 v000 = {name}_gradvec3({name}_hashvec3(X, Y, Z), fx, fy, fz);
            float3 v100 = {name}_gradvec3({name}_hashvec3(X + 1, Y, Z), fx - 1.0f, fy, fz);
            float3 v010 = {name}_gradvec3({name}_hashvec3(X, Y + 1, Z), fx, fy - 1.0f, fz);
            float3 v110 = {name}_gradvec3({name}_hashvec3(X + 1, Y + 1, Z), fx - 1.0f, fy - 1.0f, fz);
            float3 v001 = {name}_gradvec3({name}_hashvec3(X, Y, Z + 1), fx, fy, fz - 1.0f);
            float3 v101 = {name}_gradvec3({name}_hashvec3(X + 1, Y, Z + 1), fx - 1.0f, fy, fz - 1.0f);
            float3 v011 = {name}_gradvec3({name}_hashvec3(X, Y + 1, Z + 1), fx, fy - 1.0f, fz - 1.0f);
            float3 v111 = {name}_gradvec3({name}_hashvec3(X + 1, Y + 1, Z + 1), fx - 1.0f, fy - 1.0f, fz - 1.0f);
            float3 result = mix(
                mix(mix(v000, v100, float3(u)), mix(v010, v110, float3(u)), float3(v)),
                mix(mix(v001, v101, float3(u)), mix(v011, v111, float3(u)), float3(v)),
                float3(w)
            );
            return 0.9820f * result;
        }
        """

    private static let perlinHelpers: String = hashCode + "\n" + perlinCode

    static let perlinFloat2D: FunctionNode = FunctionNode.native(
        "mx_perlin_noise_float",
        inputs: [("p", "vec2")],
        returnType: "float",
        code: perlinHelpers + "\nfloat {name}(float2 p) { return {name}_p1_2(p); }",
    )

    static let perlinFloat3D: FunctionNode = FunctionNode.native(
        "mx_perlin_noise_float",
        inputs: [("p", "vec3")],
        returnType: "float",
        code: perlinHelpers + "\nfloat {name}(float3 p) { return {name}_p1_3(p); }",
    )

    static let perlinVec3_2D: FunctionNode = FunctionNode.native(
        "mx_perlin_noise_vec3",
        inputs: [("p", "vec2")],
        returnType: "vec3",
        code: perlinHelpers + "\nfloat3 {name}(float2 p) { return {name}_p3_2(p); }",
    )

    static let perlinVec3_3D: FunctionNode = FunctionNode.native(
        "mx_perlin_noise_vec3",
        inputs: [("p", "vec3")],
        returnType: "vec3",
        code: perlinHelpers + "\nfloat3 {name}(float3 p) { return {name}_p3_3(p); }",
    )

    static let perlinVec4_2D: FunctionNode = FunctionNode.native(
        "mx_perlin_noise_vec4",
        inputs: [("p", "vec2")],
        returnType: "vec4",
        code: perlinHelpers + """
            float4 {name}(float2 p) {
                return float4({name}_p3_2(p), {name}_p1_2(p + float2(19.0f, 73.0f)));
            }
            """,
    )

    static let perlinVec4_3D: FunctionNode = FunctionNode.native(
        "mx_perlin_noise_vec4",
        inputs: [("p", "vec3")],
        returnType: "vec4",
        code: perlinHelpers + """
            float4 {name}(float3 p) {
                return float4({name}_p3_3(p), {name}_p1_3(p + float3(19.0f, 73.0f, 29.0f)));
            }
            """,
    )

    static let fractalFloat2D: FunctionNode = FunctionNode.native(
        "mx_fractal_noise_float_2d",
        inputs: [
            ("p", "vec2"), ("octaves", "int"), ("lacunarity", "float"),
            ("diminish", "float"), ("amplitude", "float"),
        ],
        returnType: "float",
        code: perlinHelpers + """
            float {name}(float2 p, int octaves, float lacunarity, float diminish, float amplitude) {
                float result = 0.0f;
                float amp = 1.0f;
                for (int i = 0; i < octaves; i++) {
                    result += amp * {name}_p1_2(p);
                    amp *= diminish;
                    p *= lacunarity;
                }
                return result * amplitude;
            }
            """,
    )

    static let fractalFloat3D: FunctionNode = FunctionNode.native(
        "mx_fractal_noise_float",
        inputs: [
            ("p", "vec3"), ("octaves", "int"), ("lacunarity", "float"),
            ("diminish", "float"), ("amplitude", "float"),
        ],
        returnType: "float",
        code: perlinHelpers + """
            float {name}(float3 p, int octaves, float lacunarity, float diminish, float amplitude) {
                float result = 0.0f;
                float amp = 1.0f;
                for (int i = 0; i < octaves; i++) {
                    result += amp * {name}_p1_3(p);
                    amp *= diminish;
                    p *= lacunarity;
                }
                return result * amplitude;
            }
            """,
    )

    static let fractalVec3_2D: FunctionNode = FunctionNode.native(
        "mx_fractal_noise_vec3_2d",
        inputs: [
            ("p", "vec2"), ("octaves", "int"), ("lacunarity", "float"),
            ("diminish", "float"), ("amplitude", "vec3"),
        ],
        returnType: "vec3",
        code: perlinHelpers + """
            float3 {name}(float2 p, int octaves, float lacunarity, float diminish, float3 amplitude) {
                float3 result = float3(0.0f);
                float amp = 1.0f;
                for (int i = 0; i < octaves; i++) {
                    result += amp * {name}_p3_2(p);
                    amp *= diminish;
                    p *= lacunarity;
                }
                return result * amplitude;
            }
            """,
    )

    static let fractalVec3_3D: FunctionNode = FunctionNode.native(
        "mx_fractal_noise_vec3",
        inputs: [
            ("p", "vec3"), ("octaves", "int"), ("lacunarity", "float"),
            ("diminish", "float"), ("amplitude", "vec3"),
        ],
        returnType: "vec3",
        code: perlinHelpers + """
            float3 {name}(float3 p, int octaves, float lacunarity, float diminish, float3 amplitude) {
                float3 result = float3(0.0f);
                float amp = 1.0f;
                for (int i = 0; i < octaves; i++) {
                    result += amp * {name}_p3_3(p);
                    amp *= diminish;
                    p *= lacunarity;
                }
                return result * amplitude;
            }
            """,
    )

    static let fractalVec2_3D: FunctionNode = FunctionNode.native(
        "mx_fractal_noise_vec2",
        inputs: [
            ("p", "vec3"), ("octaves", "int"), ("lacunarity", "float"),
            ("diminish", "float"), ("amplitude", "vec2"),
        ],
        returnType: "vec2",
        code: perlinHelpers + """
            float {name}_f3(float3 p, int octaves, float lacunarity, float diminish) {
                float result = 0.0f;
                float amp = 1.0f;
                for (int i = 0; i < octaves; i++) {
                    result += amp * {name}_p1_3(p);
                    amp *= diminish;
                    p *= lacunarity;
                }
                return result;
            }
            float2 {name}(float3 p, int octaves, float lacunarity, float diminish, float2 amplitude) {
                float a = {name}_f3(p, octaves, lacunarity, diminish);
                float b = {name}_f3(p + float3(19.0f, 193.0f, 17.0f), octaves, lacunarity, diminish);
                return float2(a, b) * amplitude;
            }
            """,
    )

    static let fractalVec4_3D: FunctionNode = FunctionNode.native(
        "mx_fractal_noise_vec4",
        inputs: [
            ("p", "vec3"), ("octaves", "int"), ("lacunarity", "float"),
            ("diminish", "float"), ("amplitude", "vec4"),
        ],
        returnType: "vec4",
        code: perlinHelpers + """
            float3 {name}_f3v(float3 p, int octaves, float lacunarity, float diminish) {
                float3 result = float3(0.0f);
                float amp = 1.0f;
                for (int i = 0; i < octaves; i++) {
                    result += amp * {name}_p3_3(p);
                    amp *= diminish;
                    p *= lacunarity;
                }
                return result;
            }
            float {name}_f3s(float3 p, int octaves, float lacunarity, float diminish) {
                float result = 0.0f;
                float amp = 1.0f;
                for (int i = 0; i < octaves; i++) {
                    result += amp * {name}_p1_3(p);
                    amp *= diminish;
                    p *= lacunarity;
                }
                return result;
            }
            float4 {name}(float3 p, int octaves, float lacunarity, float diminish, float4 amplitude) {
                float3 c = {name}_f3v(p, octaves, lacunarity, diminish);
                float f = {name}_f3s(p + float3(19.0f, 193.0f, 17.0f), octaves, lacunarity, diminish);
                return float4(c, f) * amplitude;
            }
            """,
    )

    private static let cellCode: String =
        hashCode + """
            float {name}_cellfloat1(float p) {
                int ix = int(floor(p));
                return {name}_bits01({name}_hash1(ix));
            }
            float {name}_cellfloat2(float2 p) {
                int ix = int(floor(p.x));
                int iy = int(floor(p.y));
                return {name}_bits01({name}_hash2(ix, iy));
            }
            float {name}_cellfloat3(float3 p) {
                int ix = int(floor(p.x));
                int iy = int(floor(p.y));
                int iz = int(floor(p.z));
                return {name}_bits01({name}_hash3(ix, iy, iz));
            }
            float3 {name}_cellvec1(float p) {
                int ix = int(floor(p));
                return float3(
                    {name}_bits01({name}_hash2(ix, 0)),
                    {name}_bits01({name}_hash2(ix, 1)),
                    {name}_bits01({name}_hash2(ix, 2))
                );
            }
            float3 {name}_cellvec2(float2 p) {
                int ix = int(floor(p.x));
                int iy = int(floor(p.y));
                return float3(
                    {name}_bits01({name}_hash3(ix, iy, 0)),
                    {name}_bits01({name}_hash3(ix, iy, 1)),
                    {name}_bits01({name}_hash3(ix, iy, 2))
                );
            }
            float3 {name}_cellvec3(float3 p) {
                int ix = int(floor(p.x));
                int iy = int(floor(p.y));
                int iz = int(floor(p.z));
                uint seed = 0xdeadbeefu + (4u << 2) + 13u;
                uint a = seed + uint(ix);
                uint b = seed + uint(iy);
                uint c = seed + uint(iz);
                uint3 mixed = {name}_bjmix(a, b, c);
                uint h0 = {name}_bjfinal(mixed.x, mixed.y, mixed.z);
                uint h1 = {name}_bjfinal(mixed.x + 1u, mixed.y, mixed.z);
                uint h2 = {name}_bjfinal(mixed.x + 2u, mixed.y, mixed.z);
                return float3(
                    {name}_bits01(h0),
                    {name}_bits01(h1),
                    {name}_bits01(h2)
                );
            }
            """

    static let cellFloat2D: FunctionNode = FunctionNode.native(
        "mx_cell_noise_float",
        inputs: [("p", "vec2")],
        returnType: "float",
        code: cellCode + "\nfloat {name}(float2 p) { return {name}_cellfloat2(p); }",
    )

    static let cellFloat3D: FunctionNode = FunctionNode.native(
        "mx_cell_noise_float",
        inputs: [("p", "vec3")],
        returnType: "float",
        code: cellCode + "\nfloat {name}(float3 p) { return {name}_cellfloat3(p); }",
    )

    static let cellVec3_2D: FunctionNode = FunctionNode.native(
        "mx_cell_noise_vec3",
        inputs: [("p", "vec2")],
        returnType: "vec3",
        code: cellCode + "\nfloat3 {name}(float2 p) { return {name}_cellvec2(p); }",
    )

    static let cellVec3_3D: FunctionNode = FunctionNode.native(
        "mx_cell_noise_vec3",
        inputs: [("p", "vec3")],
        returnType: "vec3",
        code: cellCode + "\nfloat3 {name}(float3 p) { return {name}_cellvec3(p); }",
    )

    private static let worleyCode: String =
        hashCode + """
            float {name}_cellfloat2(float2 p) {
                int ix = int(floor(p.x));
                int iy = int(floor(p.y));
                return {name}_bits01({name}_hash2(ix, iy));
            }
            float {name}_cellfloat3(float3 p) {
                int ix = int(floor(p.x));
                int iy = int(floor(p.y));
                int iz = int(floor(p.z));
                return {name}_bits01({name}_hash3(ix, iy, iz));
            }
            float3 {name}_cellvec2(float2 p) {
                int ix = int(floor(p.x));
                int iy = int(floor(p.y));
                return float3(
                    {name}_bits01({name}_hash3(ix, iy, 0)),
                    {name}_bits01({name}_hash3(ix, iy, 1)),
                    {name}_bits01({name}_hash3(ix, iy, 2))
                );
            }
            float3 {name}_cellvec3(float3 p) {
                int ix = int(floor(p.x));
                int iy = int(floor(p.y));
                int iz = int(floor(p.z));
                uint seed = 0xdeadbeefu + (4u << 2) + 13u;
                uint a = seed + uint(ix);
                uint b = seed + uint(iy);
                uint c = seed + uint(iz);
                uint3 mixed = {name}_bjmix(a, b, c);
                uint h0 = {name}_bjfinal(mixed.x, mixed.y, mixed.z);
                uint h1 = {name}_bjfinal(mixed.x + 1u, mixed.y, mixed.z);
                uint h2 = {name}_bjfinal(mixed.x + 2u, mixed.y, mixed.z);
                return float3({name}_bits01(h0), {name}_bits01(h1), {name}_bits01(h2));
            }
            float {name}_metric2(float2 diff, int metric) {
                if (metric == 2) { return abs(diff.x) + abs(diff.y); }
                if (metric == 3) { return max(abs(diff.x), abs(diff.y)); }
                return dot(diff, diff);
            }
            float {name}_metric3(float3 diff, int metric) {
                if (metric == 2) { return abs(diff.x) + abs(diff.y) + abs(diff.z); }
                if (metric == 3) { return max(abs(diff.x), max(abs(diff.y), abs(diff.z))); }
                return dot(diff, diff);
            }
            """

    static let worleyFloat2D: FunctionNode = FunctionNode.native(
        "mx_worley_noise_float_2d",
        inputs: [("texcoord", "vec2"), ("jitter", "float"), ("style", "int")],
        returnType: "float",
        code: worleyCode + """
            float {name}(float2 texcoord, float jitter, int style) {
                float2 floorPos = floor(texcoord);
                float2 localpos = texcoord - floorPos;
                float sqdist = 1e6f;
                float2 minpos = float2(0.0f);
                for (int x = -1; x <= 1; x++) {
                    for (int y = -1; y <= 1; y++) {
                        float2 cell = float2(float(x), float(y));
                        float2 seed = cell + floorPos;
                        float2 off = float2(
                            {name}_cellfloat3(float3(seed.x, seed.y, 0.0f)),
                            {name}_cellfloat3(float3(seed.x, seed.y, 1.0f))
                        );
                        off = (off - 0.5f) * jitter + 0.5f;
                        float2 cellpos = cell + off - localpos;
                        float dist = dot(cellpos, cellpos);
                        if (dist < sqdist) {
                            sqdist = dist;
                            minpos = cellpos;
                        }
                    }
                }
                if (style == 1) {
                    sqdist = {name}_cellfloat2(minpos + texcoord);
                } else {
                    sqdist = sqrt(sqdist);
                }
                return sqdist;
            }
            """,
    )

    static let worleyFloat3D: FunctionNode = FunctionNode.native(
        "mx_worley_noise_float_3d",
        inputs: [("position", "vec3"), ("jitter", "float"), ("style", "int")],
        returnType: "float",
        code: worleyCode + """
            float {name}(float3 position, float jitter, int style) {
                int X = int(floor(position.x));
                int Y = int(floor(position.y));
                int Z = int(floor(position.z));
                float3 localpos = float3(
                    position.x - float(X),
                    position.y - float(Y),
                    position.z - float(Z)
                );
                float sqdist = 1e6f;
                float3 minpos = float3(0.0f);
                for (int x = -1; x <= 1; x++) {
                    for (int y = -1; y <= 1; y++) {
                        for (int z = -1; z <= 1; z++) {
                            float3 off = {name}_cellvec3(float3(float(X + x), float(Y + y), float(Z + z)));
                            off = (off - 0.5f) * jitter + 0.5f;
                            float3 cellpos = float3(float(x), float(y), float(z)) + off - localpos;
                            float dist = dot(cellpos, cellpos);
                            if (dist < sqdist) {
                                sqdist = dist;
                                minpos = cellpos;
                            }
                        }
                    }
                }
                if (style == 1) {
                    sqdist = {name}_cellfloat3(minpos + position);
                } else {
                    sqdist = sqrt(sqdist);
                }
                return sqdist;
            }
            """,
    )

    static let worleyVec3Style2D: FunctionNode = FunctionNode.native(
        "mx_worley_noise_vec3_style_2d",
        inputs: [
            ("p", "vec2"), ("jitter", "float"), ("style", "int"), ("metric", "int"),
        ],
        returnType: "vec3",
        code: worleyCode + """
            float3 {name}(float2 p, float jitter, int style, int metric) {
                int X = int(floor(p.x));
                int Y = int(floor(p.y));
                float2 localpos = float2(p.x - float(X), p.y - float(Y));
                float sqdist = 1e6f;
                float2 minpos = float2(0.0f);
                float3 distances = float3(1e6f);
                for (int x = -1; x <= 1; x++) {
                    for (int y = -1; y <= 1; y++) {
                        float2 cell = float2(float(x), float(y));
                        float3 tmp = {name}_cellvec2(float2(cell.x + float(X), cell.y + float(Y)));
                        float2 off = float2(tmp.x, tmp.y);
                        off = (off - 0.5f) * jitter + 0.5f;
                        float2 cellpos = cell + off - localpos;
                        float dist = {name}_metric2(cellpos, metric);
                        if (dist < sqdist) {
                            sqdist = dist;
                            minpos = cellpos;
                        }
                        if (dist < distances.x) {
                            distances.z = distances.y;
                            distances.y = distances.x;
                            distances.x = dist;
                        } else if (dist < distances.y) {
                            distances.z = distances.y;
                            distances.y = dist;
                        } else if (dist < distances.z) {
                            distances.z = dist;
                        }
                    }
                }
                float3 result = distances;
                if (metric == 0) { result = sqrt(result); }
                if (style == 1) { result = {name}_cellvec2(minpos + p); }
                return result;
            }
            """,
    )

    static let worleyVec3Style3D: FunctionNode = FunctionNode.native(
        "mx_worley_noise_vec3_style_3d",
        inputs: [
            ("p", "vec3"), ("jitter", "float"), ("style", "int"), ("metric", "int"),
        ],
        returnType: "vec3",
        code: worleyCode + """
            float3 {name}(float3 p, float jitter, int style, int metric) {
                int X = int(floor(p.x));
                int Y = int(floor(p.y));
                int Z = int(floor(p.z));
                float3 localpos = float3(
                    p.x - float(X),
                    p.y - float(Y),
                    p.z - float(Z)
                );
                float sqdist = 1e6f;
                float3 minpos = float3(0.0f);
                float3 distances = float3(1e6f);
                for (int x = -1; x <= 1; x++) {
                    for (int y = -1; y <= 1; y++) {
                        for (int z = -1; z <= 1; z++) {
                            float3 cell = float3(float(x), float(y), float(z));
                            float3 off = {name}_cellvec3(float3(cell.x + float(X), cell.y + float(Y), cell.z + float(Z)));
                            off = (off - 0.5f) * jitter + 0.5f;
                            float3 cellpos = cell + off - localpos;
                            float dist = {name}_metric3(cellpos, metric);
                            if (dist < sqdist) {
                                sqdist = dist;
                                minpos = cellpos;
                            }
                            if (dist < distances.x) {
                                distances.z = distances.y;
                                distances.y = distances.x;
                                distances.x = dist;
                            } else if (dist < distances.y) {
                                distances.z = distances.y;
                                distances.y = dist;
                            } else if (dist < distances.z) {
                                distances.z = dist;
                            }
                        }
                    }
                }
                float3 result = distances;
                if (metric == 0) { result = sqrt(result); }
                if (style == 1) { result = {name}_cellvec3(minpos + p); }
                return result;
            }
            """,
    )
}

// MARK: - Library definition

/// The MaterialX standard node library.
///
/// The library maps MaterialX node categories to conversion closures and their
/// ordered input parameter names.
///
/// ```js
/// const entry = MtlXLibrary.hsvadjust;
/// const node = entry.nodeFunc( inNode, amount, nodeX );
/// ```
///
/// ```swift
/// let entry = MaterialXNodeLibrary.MtlXLibrary["hsvadjust"]
/// let node = entry?.nodeFunc([inNode, amount], nodeX)
/// ```
@MainActor
public enum MaterialXNodeLibrary {
    /// All node library entries in declaration order.
    ///
    /// ```js
    /// for ( const entry of MXElements ) { }
    /// ```
    ///
    /// ```swift
    /// for entry in MaterialXNodeLibrary.elements { }
    /// ```
    public static let elements: [MaterialXLibraryNode] = [
        mxLibraryNode("add", ["in1", "in2"]) { args, _ in mxArg(args, 0).add(mxArg(args, 1)) },
        mxLibraryNode("subtract", ["in1", "in2"]) { args, _ in mxArg(args, 0).sub(mxArg(args, 1)) },
        mxLibraryNode("multiply", ["in1", "in2"]) { args, _ in mxArg(args, 0).mul(mxArg(args, 1)) },
        mxLibraryNode("divide", ["in1", "in2"]) { args, _ in mxArg(args, 0).div(mxArg(args, 1)) },
        mxLibraryNode("modulo", ["in1", "in2"]) { args, _ in
            mxModulo(mxArg(args, 0), mxArg(args, 1, float(1)))
        },
        mxLibraryNode("absval", ["in"]) { args, _ in abs(mxArg(args, 0)) },
        mxLibraryNode("sign", ["in"]) { args, _ in sign(mxArg(args, 0)) },
        mxLibraryNode("floor", ["in"]) { args, _ in floor(mxArg(args, 0)) },
        mxLibraryNode("ceil", ["in"]) { args, _ in ceil(mxArg(args, 0)) },
        mxLibraryNode("round", ["in"]) { args, _ in round(mxArg(args, 0)) },
        mxLibraryNode("power", ["in1", "in2"]) { args, _ in
            pow(mxArg(args, 0), mxArg(args, 1, float(1)))
        },
        mxLibraryNode("sin", ["in"]) { args, _ in sin(mxArg(args, 0)) },
        mxLibraryNode("cos", ["in"]) { args, _ in cos(mxArg(args, 0)) },
        mxLibraryNode("tan", ["in"]) { args, _ in tan(mxArg(args, 0)) },
        mxLibraryNode("asin", ["in"]) { args, _ in asin(mxArg(args, 0)) },
        mxLibraryNode("acos", ["in"]) { args, _ in acos(mxArg(args, 0)) },
        mxLibraryNode("atan2", ["iny", "inx"]) { args, _ in
            mxAtan2(mxArg(args, 0, float(0)), mxArg(args, 1, float(1)))
        },
        mxLibraryNode("sqrt", ["in"]) { args, _ in sqrt(mxArg(args, 0)) },
        mxLibraryNode("ln", ["in"]) { args, _ in log(mxArg(args, 0)) },
        mxLibraryNode("exp", ["in"]) { args, _ in exp(mxArg(args, 0)) },
        mxLibraryNode("fract", ["in"]) { args, _ in fract(mxArg(args, 0)) },
        mxLibraryNode("clamp", ["in", "low", "high"]) { args, _ in
            clamp(mxArg(args, 0), mxArg(args, 1), mxArg(args, 2))
        },
        mxLibraryNode("min", ["in1", "in2"]) { args, _ in min(mxArg(args, 0), mxArg(args, 1)) },
        mxLibraryNode("max", ["in1", "in2"]) { args, _ in max(mxArg(args, 0), mxArg(args, 1)) },
        mxLibraryNode("normalize", ["in"]) { args, _ in normalize(mxArg(args, 0)) },
        mxLibraryNode("magnitude", ["in"]) { args, _ in length(mxArg(args, 0)) },
        mxLibraryNode("dot", ["in"]) { args, _ in mxArg(args, 0) },
        mxLibraryNode("dotproduct", ["in1", "in2"]) { args, _ in
            mxArg(args, 0).dot(mxArg(args, 1))
        },
        mxLibraryNode("viewdirection", ["space"]) { args, _ in
            mxViewDirection(mxStringArg(args, 0, fallback: "world"))
        },
        mxLibraryNode("crossproduct", ["in1", "in2"]) { args, _ in
            cross(mxArg(args, 0), mxArg(args, 1))
        },
        mxLibraryNode("distance", ["in1", "in2"]) { args, _ in
            distance(mxArg(args, 0), mxArg(args, 1))
        },
        mxLibraryNode("invert", ["in", "amount"]) { args, _ in
            mxInvert(mxArg(args, 0), mxArg(args, 1, float(1)))
        },
        mxLibraryNode("transformmatrix", ["in", "mat"]) { args, _ in
            mxArg(args, 0).mul(mxArg(args, 1))
        },
        mxLibraryNode("transformnormal", ["in", "fromspace", "tospace"]) { args, _ in
            mxTransformNormal(
                mxArg(args, 0, vec3(0, 0, 1)),
                mxStringArg(args, 1, fallback: "world"),
                mxStringArg(args, 2, fallback: "world"),
            )
        },
        mxLibraryNode("transformpoint", ["in", "fromspace", "tospace"]) { args, _ in
            mxTransformPoint(
                mxArg(args, 0, vec3(0, 0, 0)),
                mxStringArg(args, 1, fallback: "world"),
                mxStringArg(args, 2, fallback: "world"),
            )
        },
        mxLibraryNode("transformvector", ["in", "fromspace", "tospace"]) { args, _ in
            mxTransformVector(
                mxArg(args, 0, vec3(0, 0, 0)),
                mxStringArg(args, 1, fallback: "world"),
                mxStringArg(args, 2, fallback: "world"),
            )
        },
        mxLibraryNode("normalmap", ["in", "scale", "normal", "tangent", "bitangent"]) { args, _ in
            mxNormalMap(
                mxArg(args, 0, vec3(0.5, 0.5, 1.0)),
                mxArg(args, 1, float(1.0)),
                mxArg(args, 2, vec3(0, 0, 1)),
                mxArg(args, 3, vec3(1, 0, 0)),
                mxArg(args, 4, vec3(0, 1, 0)),
            )
        },
        mxLibraryNode("transpose", ["in"]) { args, _ in transpose(mxArg(args, 0)) },
        mxLibraryNode("determinant", ["in"]) { args, _ in determinant(mxArg(args, 0)) },
        mxLibraryNode("invertmatrix", ["in"]) { args, _ in inverse(mxArg(args, 0)) },
        mxLibraryNode("creatematrix", ["in1", "in2", "in3"]) { args, _ in
            MXMatrix3ColumnsNode([mxArg(args, 0), mxArg(args, 1), mxArg(args, 2)])
        },
        mxLibraryNode("remap", ["in", "inlow", "inhigh", "outlow", "outhigh"]) { args, _ in
            let input = mxArg(args, 0)
            let inLow = mxArg(args, 1)
            let inHigh = mxArg(args, 2, float(1))
            let outLow = mxArg(args, 3, float(0))
            let outHigh = mxArg(args, 4, float(1))
            let t = input.sub(inLow).div(inHigh.sub(inLow))
            return t.mul(outHigh.sub(outLow)).add(outLow)
        },
        mxLibraryNode("range", ["in", "inlow", "inhigh", "outlow", "outhigh", "gamma"]) { args, _ in
            mxRange(
                mxArg(args, 0),
                mxArg(args, 1),
                mxArg(args, 2, float(1)),
                mxArg(args, 3, float(0)),
                mxArg(args, 4, float(1)),
                mxArg(args, 5, float(1)),
            )
        },
        mxLibraryNode("open_pbr_anisotropy", ["roughness", "anisotropy"]) { args, _ in
            mxOpenPBRAnisotropy(
                mxArg(args, 0, float(0)),
                mxArg(args, 1, float(0)),
            )
        },
        mxLibraryNode("smoothstep", ["in", "low", "high"]) { args, _ in
            mxSmoothStep(
                mxArg(args, 0),
                mxArg(args, 1, float(0)),
                mxArg(args, 2, float(1)),
            )
        },
        mxLibraryNode("luminance", ["in", "lumacoeffs"]) { args, _ in
            let input = mxArg(args, 0)
            let coefficients = mxArg(args, 1, mxWorkingLuminanceCoefficients())
            return input.dot(coefficients)
        },
        mxLibraryNode("rgbtohsv", ["in"]) { args, _ in mxRGBToHSV(mxArg(args, 0)) },
        mxLibraryNode("hsvadjust", ["in", "amount"], usesNode: true) { args, nodeX in
            mxHSVAdjust(mxArg(args, 0), mxArg(args, 1, vec3(0, 1, 1)), nodeX)
        },
        mxLibraryNode("facingratio", ["viewdirection", "normal", "faceforward", "invert"]) { args, _ in
            mxFacingRatio(
                mxArg(args, 0, positionWorld()),
                mxArg(args, 1, normalWorld()),
                mxArg(args, 2, bool(true)),
                mxArg(args, 3, bool(false)),
            )
        },
        mxLibraryNode("hsvtorgb", ["in"]) { args, _ in mxHSVToRGB(mxArg(args, 0)) },
        mxLibraryNode("mix", ["bg", "fg", "mix"]) { args, _ in
            mix(mxArg(args, 0), mxArg(args, 1), mxArg(args, 2))
        },
        mxLibraryNode("minus", ["fg", "bg", "mix"]) { args, _ in
            mxMinus(mxArg(args, 0), mxArg(args, 1), mxArg(args, 2, float(1)))
        },
        mxLibraryNode("difference", ["fg", "bg", "mix"]) { args, _ in
            mxDifference(mxArg(args, 0), mxArg(args, 1), mxArg(args, 2, float(1)))
        },
        mxLibraryNode("screen", ["fg", "bg", "mix"]) { args, _ in
            mxScreen(mxArg(args, 0), mxArg(args, 1), mxArg(args, 2, float(1)))
        },
        mxLibraryNode("overlay", ["fg", "bg", "mix"]) { args, _ in
            mxOverlay(mxArg(args, 0), mxArg(args, 1), mxArg(args, 2, float(1)))
        },
        mxLibraryNode("burn", ["fg", "bg", "mix"]) { args, _ in
            mxBurn(mxArg(args, 0), mxArg(args, 1), mxArg(args, 2, float(1)))
        },
        mxLibraryNode("dodge", ["fg", "bg", "mix"]) { args, _ in
            mxDodge(mxArg(args, 0), mxArg(args, 1), mxArg(args, 2, float(1)))
        },
        mxLibraryNode(
            "colorcorrect",
            ["in", "hue", "saturation", "gamma", "lift", "gain", "contrast", "contrastpivot", "exposure"],
        ) { args, _ in
            mxColorCorrect(
                mxArg(args, 0),
                mxArg(args, 1, float(0)),
                mxArg(args, 2, float(1)),
                mxArg(args, 3, float(1)),
                mxArg(args, 4, float(0)),
                mxArg(args, 5, float(1)),
                mxArg(args, 6, float(1)),
                mxArg(args, 7, float(0.5)),
                mxArg(args, 8, float(0)),
            )
        },
        mxLibraryNode("unpremult", ["in"]) { args, _ in mxUnpremult(mxArg(args, 0)) },
        mxLibraryNode("combine2", ["in1", "in2"]) { args, _ in
            vec2(mxArg(args, 0), mxArg(args, 1))
        },
        mxLibraryNode("combine3", ["in1", "in2", "in3"]) { args, _ in
            vec3(mxArg(args, 0), mxArg(args, 1), mxArg(args, 2))
        },
        mxLibraryNode("combine4", ["in1", "in2", "in3", "in4"]) { args, _ in
            vec4(mxArg(args, 0), mxArg(args, 1), mxArg(args, 2), mxArg(args, 3))
        },
        mxLibraryNode("ramplr", ["valuel", "valuer", "texcoord"]) { args, _ in
            mxRampLR(mxArg(args, 0), mxArg(args, 1), mxArg(args, 2, uv()))
        },
        mxLibraryNode("ramptb", ["valueb", "valuet", "texcoord"]) { args, _ in
            mxRampTB(mxArg(args, 0), mxArg(args, 1), mxArg(args, 2, uv()))
        },
        mxLibraryNode("ramp4", ["valuetl", "valuetr", "valuebl", "valuebr", "texcoord"]) { args, _ in
            mxRamp4(
                mxArg(args, 0),
                mxArg(args, 1),
                mxArg(args, 2),
                mxArg(args, 3),
                mxArg(args, 4, uv()),
            )
        },
        mxLibraryNode(
            "ramp_gradient",
            [
                "x", "interval1", "interval2", "color1", "color2", "interpolation", "prev_color", "interval_num",
                "num_intervals",
            ],
        ) { args, _ in
            mxRampGradient(
                mxArg(args, 0, float(0)),
                mxArg(args, 1, float(0)),
                mxArg(args, 2, float(1)),
                mxArg(args, 3, vec4(0, 0, 0, 1)),
                mxArg(args, 4, vec4(1, 1, 1, 1)),
                mxArg(args, 5, float(1)),
                mxArg(args, 6, vec4(0, 0, 0, 1)),
                mxArg(args, 7, float(1)),
                mxArg(args, 8, float(2)),
            )
        },
        mxLibraryNode(
            "ramp",
            [
                "texcoord", "type", "interpolation", "num_intervals",
                "interval1", "color1", "interval2", "color2",
                "interval3", "color3", "interval4", "color4",
                "interval5", "color5", "interval6", "color6",
                "interval7", "color7", "interval8", "color8",
                "interval9", "color9", "interval10", "color10",
            ],
        ) { args, _ in
            let rest = args.count > 4 ? Array(args.dropFirst(4)) : []
            return mxRamp(
                mxArg(args, 0, vec2(0, 0)),
                mxArg(args, 1, float(0)),
                mxArg(args, 2, float(1)),
                mxArg(args, 3, float(2)),
                rest,
            )
        },
        mxLibraryNode("splitlr", ["valuel", "valuer", "center", "texcoord"]) { args, _ in
            mxSplitLR(
                mxArg(args, 0),
                mxArg(args, 1),
                mxArg(args, 2, float(0.5)),
                mxArg(args, 3, uv()),
            )
        },
        mxLibraryNode("splittb", ["valueb", "valuet", "center", "texcoord"]) { args, _ in
            mxSplitTB(
                mxArg(args, 0),
                mxArg(args, 1),
                mxArg(args, 2, float(0.5)),
                mxArg(args, 3, uv()),
            )
        },
        mxLibraryNode("noise2d", ["texcoord", "amplitude", "pivot"], usesNode: true) { args, nodeX in
            mxNoiseMaterialX(
                mxArg(args, 0, uv()),
                mxArg(args, 1, float(1)),
                mxArg(args, 2, float(0)),
                nodeX,
            )
        },
        mxLibraryNode("noise3d", ["position", "amplitude", "pivot"], usesNode: true) { args, nodeX in
            mxNoiseMaterialX(
                mxArg(args, 0, positionLocal()),
                mxArg(args, 1, float(1)),
                mxArg(args, 2, float(0)),
                nodeX,
            )
        },
        mxLibraryNode("fractal2d", ["texcoord", "octaves", "lacunarity", "diminish", "amplitude"], usesNode: true) {
            args,
            nodeX in
            mxFractalNoiseMaterialX2D(
                mxArg(args, 0, uv()),
                mxArg(args, 1, float(3)),
                mxArg(args, 2, float(2)),
                mxArg(args, 3, float(0.5)),
                mxArg(args, 4, float(1)),
                nodeX,
            )
        },
        mxLibraryNode("fractal3d", ["position", "octaves", "lacunarity", "diminish", "amplitude"], usesNode: true) {
            args,
            nodeX in
            mxFractalNoiseMaterialX3D(
                mxArg(args, 0, positionLocal()),
                mxArg(args, 1, float(3)),
                mxArg(args, 2, float(2)),
                mxArg(args, 3, float(0.5)),
                mxArg(args, 4, float(1)),
                nodeX,
            )
        },
        mxLibraryNode("cellnoise2d", ["texcoord"], usesNode: true) { args, nodeX in
            mxCellNoiseMaterialX(mxArg(args, 0, uv()), nodeX)
        },
        mxLibraryNode("cellnoise3d", ["position"], usesNode: true) { args, nodeX in
            mxCellNoiseMaterialX(mxArg(args, 0, positionLocal()), nodeX)
        },
        mxLibraryNode("randomfloat", ["in", "min", "max", "seed"], usesNode: true) { args, nodeX in
            mxRandomFloatMaterialX(
                mxArg(args, 0),
                mxArg(args, 1, float(0)),
                mxArg(args, 2, float(1)),
                mxArg(args, 3),
                nodeX,
            )
        },
        mxLibraryNode(
            "randomcolor",
            ["in", "huelow", "huehigh", "saturationlow", "saturationhigh", "brightnesslow", "brightnesshigh", "seed"],
        ) { args, _ in
            mxRandomColor(
                mxArg(args, 0),
                mxArg(args, 1, float(0)),
                mxArg(args, 2, float(1)),
                mxArg(args, 3, float(0.825)),
                mxArg(args, 4, float(1)),
                mxArg(args, 5, float(1)),
                mxArg(args, 6, float(1)),
                mxArg(args, 7),
            )
        },
        mxLibraryNode("worleynoise2d", ["texcoord", "jitter", "style"], usesNode: true) { args, nodeX in
            mxWorleyNoiseMaterialX(
                mxArg(args, 0, uv()),
                mxArg(args, 1, float(1)),
                mxArg(args, 2, float(0)),
                nodeX,
                is3D: false,
            )
        },
        mxLibraryNode("worleynoise3d", ["position", "jitter", "style"], usesNode: true) { args, nodeX in
            mxWorleyNoiseMaterialX(
                mxArg(args, 0, positionLocal()),
                mxArg(args, 1, float(1)),
                mxArg(args, 2, float(0)),
                nodeX,
                is3D: true,
            )
        },
        mxLibraryNode(
            "unifiednoise2d",
            [
                "type", "texcoord", "freq", "offset", "jitter", "outmin", "outmax",
                "clampoutput", "octaves", "lacunarity", "diminish", "style",
            ],
        ) { args, _ in
            mxUnifiedNoise2D(
                mxArg(args, 0, float(0)),
                mxArg(args, 1, uv()),
                mxArg(args, 2, vec2(1, 1)),
                mxArg(args, 3, vec2(0, 0)),
                mxArg(args, 4, float(1)),
                mxArg(args, 5, float(0)),
                mxArg(args, 6, float(1)),
                mxArg(args, 7, bool(false)),
                mxArg(args, 8, float(1)),
                mxArg(args, 9, float(2)),
                mxArg(args, 10, float(0.5)),
                mxArg(args, 11, float(0)),
            )
        },
        mxLibraryNode(
            "unifiednoise3d",
            [
                "type", "position", "freq", "offset", "jitter", "outmin", "outmax",
                "clampoutput", "octaves", "lacunarity", "diminish", "style",
            ],
        ) { args, _ in
            mxUnifiedNoise3D(
                mxArg(args, 0, float(0)),
                mxArg(args, 1, positionLocal()),
                mxArg(args, 2, vec3(1, 1, 1)),
                mxArg(args, 3, vec3(0, 0, 0)),
                mxArg(args, 4, float(1)),
                mxArg(args, 5, float(0)),
                mxArg(args, 6, float(1)),
                mxArg(args, 7, bool(false)),
                mxArg(args, 8, float(1)),
                mxArg(args, 9, float(2)),
                mxArg(args, 10, float(0.5)),
                mxArg(args, 11, float(0)),
            )
        },
        mxLibraryNode("place2d", ["texcoord", "pivot", "scale", "rotate", "offset", "operationorder"]) { args, _ in
            mxPlace2D(
                mxArg(args, 0, vec2(0, 0)),
                mxArg(args, 1, vec2(0, 0)),
                mxArg(args, 2, vec2(1, 1)),
                mxArg(args, 3, float(0)),
                mxArg(args, 4, vec2(0, 0)),
                mxArg(args, 5, int(0)),
            )
        },
        mxLibraryNode("safepower", ["in1", "in2"]) { args, _ in
            mxSafepower(mxArg(args, 0), mxArg(args, 1, float(1)))
        },
        mxLibraryNode("contrast", ["in", "amount", "pivot"]) { args, _ in
            mxContrast(
                mxArg(args, 0),
                mxArg(args, 1, float(1)),
                mxArg(args, 2, float(0.5)),
            )
        },
        mxLibraryNode("saturate", ["in", "amount"]) { args, _ in
            mxSaturation(mxArg(args, 0), mxArg(args, 1, float(1)))
        },
        mxLibraryNode("extract", ["in", "index"]) { args, _ in
            let input = mxArg(args, 0)
            let index = mxConstantInt(args.count > 1 ? args[1] : nil) ?? 0
            return mxElementNode(input, index)
        },
        mxLibraryNode("separate2", ["in"]) { args, _ in mxElementNode(mxArg(args, 0), 0) },
        mxLibraryNode("separate3", ["in"]) { args, _ in mxElementNode(mxArg(args, 0), 0) },
        mxLibraryNode("separate4", ["in"]) { args, _ in mxElementNode(mxArg(args, 0), 0) },
        mxLibraryNode("reflect", ["in", "normal"]) { args, _ in
            reflect(mxArg(args, 0), mxArg(args, 1))
        },
        mxLibraryNode("refract", ["in", "normal", "ior"]) { args, _ in
            refract(mxArg(args, 0), mxArg(args, 1), mxArg(args, 2, float(1)))
        },
        mxLibraryNode("time", []) { _, _ in MXTimers.time },
        mxLibraryNode("frame", []) { _, _ in MXTimers.frame },
        mxLibraryNode("ifgreater", ["value1", "value2", "in1", "in2"]) { args, _ in
            mxIfGreater(mxArg(args, 0), mxArg(args, 1), mxArg(args, 2), mxArg(args, 3))
        },
        mxLibraryNode("ifgreatereq", ["value1", "value2", "in1", "in2"]) { args, _ in
            mxIfGreaterEq(mxArg(args, 0), mxArg(args, 1), mxArg(args, 2), mxArg(args, 3))
        },
        mxLibraryNode("ifequal", ["value1", "value2", "in1", "in2"]) { args, _ in
            mxIfEqual(mxArg(args, 0), mxArg(args, 1), mxArg(args, 2), mxArg(args, 3))
        },
        mxLibraryNode("rotate2d", ["in", "amount"]) { args, _ in
            mxRotate2D(mxArg(args, 0, vec2(0, 0)), mxArg(args, 1, float(0)))
        },
        mxLibraryNode("rotate3d", ["in", "amount", "axis"]) { args, _ in
            mxRotate3D(
                mxArg(args, 0, vec3(0, 0, 0)),
                mxArg(args, 1, float(0)),
                mxArg(args, 2, vec3(0, 1, 0)),
            )
        },
        mxLibraryNode("heighttonormal", ["in", "scale", "texcoord"]) { args, _ in
            mxHeightToNormal(
                mxArg(args, 0),
                mxArg(args, 1, float(1)),
                mxArg(args, 2, uv()),
            )
        },
        mxLibraryNode("and", ["in1", "in2"]) { args, _ in
            mxToBoolean(mxArg(args, 0)).and(mxToBoolean(mxArg(args, 1)))
        },
        mxLibraryNode("or", ["in1", "in2"]) { args, _ in
            mxToBoolean(mxArg(args, 0)).or(mxToBoolean(mxArg(args, 1)))
        },
        mxLibraryNode("xor", ["in1", "in2"]) { args, _ in
            mxToBoolean(mxArg(args, 0)).xor(mxToBoolean(mxArg(args, 1)))
        },
        mxLibraryNode("not", ["in"]) { args, _ in
            mxToBoolean(mxArg(args, 0)).not()
        },
        mxLibraryNode("checkerboard", ["color1", "color2", "uvtiling", "uvoffset", "texcoord"]) { args, _ in
            mxCheckerboard(
                mxArg(args, 0, vec3(1, 1, 1)),
                mxArg(args, 1, vec3(0, 0, 0)),
                mxArg(args, 2, vec2(8, 8)),
                mxArg(args, 3, vec2(0, 0)),
                mxArg(args, 4, uv()),
            )
        },
        mxLibraryNode("circle", ["texcoord", "center", "radius"]) { args, _ in
            mxCircle(
                mxArg(args, 0, uv()),
                mxArg(args, 1, vec2(0, 0)),
                mxArg(args, 2, float(0.5)),
            )
        },
        mxLibraryNode("bump", ["height", "scale", "normal", "tangent", "bitangent"]) { args, _ in
            mxBump(
                mxArg(args, 0, float(0)),
                mxArg(args, 1, float(1)),
                mxArg(args, 2, normalWorld()),
                mxArg(args, 3, vec3(1, 0, 0)),
                mxArg(args, 4, vec3(0, 1, 0)),
            )
        },
        mxLibraryNode("blackbody", ["temperature"]) { args, _ in
            mxBlackbody(mxArg(args, 0, float(5000)))
        },
    ]

    /// The node library keyed by MaterialX node category.
    ///
    /// ```js
    /// const entry = MtlXLibrary.checkerboard;
    /// ```
    ///
    /// ```swift
    /// let entry = MaterialXNodeLibrary.MtlXLibrary["checkerboard"]
    /// ```
    public static let MtlXLibrary: [String: MaterialXLibraryNode] = {
        var library: [String: MaterialXLibraryNode] = [:]
        for entry in elements {
            library[entry.name] = entry
        }
        return library
    }()

    /// The node library keyed by MaterialX node category.
    ///
    /// ```js
    /// MtlXLibrary.circle;
    /// ```
    ///
    /// ```swift
    /// MaterialXNodeLibrary.mtlXLibrary["circle"]
    /// ```
    public static var mtlXLibrary: [String: MaterialXLibraryNode] { MtlXLibrary }

    /// Installs the standard library into a compile context.
    ///
    /// ```js
    /// compileContext.nodeLibrary = MtlXLibrary;
    /// ```
    ///
    /// ```swift
    /// MaterialXNodeLibrary.install(in: context)
    /// ```
    public static func install(in context: MaterialXCompileContext) {
        context.nodeLibrary = MtlXLibrary
    }

    /// Installs the standard library into a MaterialX document.
    ///
    /// ```js
    /// document.compileContext.nodeLibrary = MtlXLibrary;
    /// ```
    ///
    /// ```swift
    /// MaterialXNodeLibrary.install(in: document)
    /// ```
    public static func install(in document: MaterialXDocument) {
        install(in: document.compileContext)
    }

    /// Creates a compile context that uses the standard library.
    ///
    /// ```js
    /// const context = { nodeLibrary: MtlXLibrary };
    /// ```
    ///
    /// ```swift
    /// let context = MaterialXNodeLibrary.makeCompileContext(uvSpace: "top-left")
    /// ```
    public static func makeCompileContext(uvSpace: String = "bottom-left") -> MaterialXCompileContext {
        let context = MaterialXCompileContext(uvSpace: uvSpace)
        install(in: context)
        return context
    }
}

@MainActor
private func mxLibraryNode(
    _ name: String,
    _ params: [String],
    usesNode: Bool = false,
    _ nodeFunc: @escaping @MainActor @Sendable ([Node], MaterialXNode?) -> Node,
) -> MaterialXLibraryNode {
    MaterialXLibraryNode(name: name, params: params, usesNode: usesNode, nodeFunc: nodeFunc)
}

/// The MaterialX standard node library keyed by MaterialX node category.
///
/// ```js
/// const checkerboard = MtlXLibrary.checkerboard;
/// ```
///
/// ```swift
/// let checkerboard = MtlXLibrary["checkerboard"]
/// ```
@MainActor
public var MtlXLibrary: [String: MaterialXLibraryNode] {
    MaterialXNodeLibrary.MtlXLibrary
}
