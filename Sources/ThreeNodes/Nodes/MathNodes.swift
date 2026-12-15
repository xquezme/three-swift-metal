import CoreGraphics
import Foundation
import ThreeMath

/// Applies a binary or unary language operator to nodes.
@MainActor
public final class OperatorNode: Node {
    /// The operator symbol.
    public let op: String
    /// The operand nodes.
    public var operands: [Node]
    /// Whether this object is an operator node.
    public var isOperatorNode: Bool { true }

    /// Creates an operator node.
    public init(_ op: String, _ aNode: Node, _ bNode: Node? = nil, _ extra: [Node] = []) {
        self.op = op
        self.operands = [aNode] + (bNode.map { [$0] } ?? []) + extra
        super.init()
    }

    override public func childNodes() -> [Node] { operands }

    private func isComparison(_ op: String) -> Bool {
        op == "==" || op == "!=" || op == "<" || op == ">" || op == "<=" || op == ">="
    }

    private func isLogical(_ op: String) -> Bool {
        op == "&&" || op == "||" || op == "!"
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        guard let first = operands.first else { return "float" }
        let firstType = first.getNodeType(builder)
        if op == "~" || op == "&" || op == "|" || op == "^" || op == "<<" || op == ">>" {
            let component = getComponentType(firstType)
            if component == "int" || component == "uint" { return firstType }
            return builder.changeComponentType(firstType, "int")
        }
        if op == "&&" || op == "||" || op == "^^" { return "bool" }
        if op == "!" {
            let length = builder.getTypeLength(firstType)
            return length > 1 ? OperatorNode.vectorType(length: length, component: "bool") : "bool"
        }
        if isComparison(op) {
            let length =
                operands.prefix(2).map {
                    builder.getTypeLength($0.getNodeType(builder))
                }.max() ?? 1
            return length > 1 ? OperatorNode.vectorType(length: length, component: "bool") : "bool"
        }
        var type = firstType
        for operand in operands.dropFirst() {
            type = OperatorNode.combine(builder: builder, op: op, a: type, b: operand.getNodeType(builder))
        }
        return type
    }

    private static func combine(builder: NodeBuilder, op: String, a: String, b: String) -> String {
        if op == "<<" || op == ">>" { return a }
        if op == "%" {
            if builder.isMatrix(a) { return a }
            if builder.isScalar(a) && builder.isScalar(b) {
                if a == "float" || b == "float" { return "float" }
                if a == "uint" || b == "uint" { return "uint" }
                return "int"
            }
        }
        if builder.isMatrix(a) {
            if builder.isMatrix(b) { return a }
            if builder.isVector(b) {
                switch a {
                case "mat4": return "vec4"
                case "mat3": return "vec3"
                case "mat2": return "vec2"
                default: return a
                }
            }
            return a
        }
        if builder.isMatrix(b) {
            if builder.isVector(a) {
                switch b {
                case "mat4": return "vec4"
                case "mat3": return "vec3"
                case "mat2": return "vec2"
                default: return b
                }
            }
            return b
        }
        let lengthA = builder.getTypeLength(a)
        let lengthB = builder.getTypeLength(b)
        let length = Swift.max(lengthA, lengthB)
        let aScalar = getComponentType(a)
        let bScalar = getComponentType(b)
        let component: String
        if aScalar == "float" || bScalar == "float" {
            component = "float"
        } else if aScalar == bScalar {
            component = aScalar
        } else if aScalar == "uint" || bScalar == "uint" {
            component = "uint"
        } else {
            component = "int"
        }
        return OperatorNode.vectorType(length: length, component: component)
    }

    private static func vectorType(length: Int, component: String) -> String {
        if length <= 1 {
            return component
        }
        let base: String
        switch length {
        case 2: base = "vec2"
        case 3: base = "vec3"
        default: base = "vec4"
        }
        switch component {
        case "int": return "i" + base
        case "uint": return "u" + base
        case "bool": return "b" + base
        default: return base
        }
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        guard let first = operands.first else { return "0.0f" }
        let naturalType = getNodeType(builder)
        if isComparison(op) {
            let operandType: String
            if operands.count < 2 {
                operandType = first.getNodeType(builder)
            } else {
                operandType = OperatorNode.promotedType(builder: builder, operands: operands)
            }
            if operands.count == 1 {
                return "(\(op)\(builder.build(first, operandType)))"
            }
            let a = builder.build(operands[0], operandType)
            let b = builder.build(operands[1], operandType)
            return "(\(a) \(op) \(b))"
        }
        if op == "!" {
            let type = first.getNodeType(builder)
            let length = builder.getTypeLength(type)
            let value = builder.build(first, length > 1 ? type : "bool")
            return "(!\(value))"
        }
        if op == "~" {
            let value = builder.build(first)
            return "(~\(value))"
        }
        if op == "^^" {
            let a = builder.build(operands[0], "bool")
            let b = builder.build(operands[1], "bool")
            return "((\(a)) != (\(b)))"
        }
        if op == "&&" || op == "||" {
            let a = builder.build(operands[0], "bool")
            let b = builder.build(operands[1], "bool")
            return "(\(a) \(op) \(b))"
        }
        if operands.count == 1 {
            let a = builder.build(first, naturalType)
            if op == "-" { return "(-\(a))" }
            if op == "+" { return "(+\(a))" }
            return "(\(op)\(a))"
        }
        let aType = operands[0].getNodeType(builder)
        let bType = operands[1].getNodeType(builder)
        var a = builder.build(operands[0], naturalType)
        var b = builder.build(operands[1], naturalType)
        if op == "%" && getComponentType(naturalType) == "float" {
            let left = "(\(a))"
            let right = "(\(b))"
            return "(" + left + " - (" + right + " * floor(" + left + " / " + right + ")))"
        }
        if op == "<<" || op == ">>" {
            a = builder.build(operands[0], aType)
            b = builder.build(operands[1], builder.changeComponentType(bType, "uint"))
            return "(\(a) \(op) \(b))"
        }
        if builder.isMatrix(aType) && builder.isScalar(bType) && op == "*" {
            return "(\(a) * \(b))"
        }
        if builder.isScalar(aType) && builder.isMatrix(bType) && op == "*" {
            return "(\(b) * \(a))"
        }
        if builder.isMatrix(bType) && builder.isScalar(aType) && op == "*" {
            return "(\(b) * \(a))"
        }
        if builder.isMatrix(aType) && builder.isScalar(bType) {
            a = builder.build(operands[0], aType)
            b = builder.build(operands[1], "float")
            return "(\(a) \(op) \(b))"
        }
        if builder.isScalar(aType) && builder.isMatrix(bType) {
            a = builder.build(operands[0], "float")
            b = builder.build(operands[1], bType)
            return "(\(a) \(op) \(b))"
        }
        var snippet = "(\(a) \(op) \(b))"
        for operand in operands.dropFirst(2) {
            let next = builder.build(operand, naturalType)
            snippet = "(\(snippet) \(op) \(next))"
        }
        return snippet
    }

    private static func promotedType(builder: NodeBuilder, operands: [Node]) -> String {
        var length = 1
        var component = "float"
        for operand in operands {
            let type = operand.getNodeType(builder)
            if builder.isMatrix(type) { continue }
            length = Swift.max(length, builder.getTypeLength(type))
            if builder.getComponentType(type) == "float" { component = "float" }
        }
        return vectorType(length: length, component: component)
    }
}

/// Applies a built-in shader math function to nodes.
@MainActor
public final class MathNode: Node {
    /// The math method name.
    public let method: String
    /// The input operand nodes.
    public let operands: [Node]
    /// Whether this object is a math node.
    public var isMathNode: Bool { true }

    /// Method name constants mirroring the Three.js node API.
    public static let all = "all"
    public static let any = "any"
    public static let radians = "radians"
    public static let degrees = "degrees"
    public static let exp = "exp"
    public static let exp2 = "exp2"
    public static let log = "log"
    public static let log2 = "log2"
    public static let sqrt = "sqrt"
    public static let inverseSqrt = "inverseSqrt"
    public static let floor = "floor"
    public static let ceil = "ceil"
    public static let normalize = "normalize"
    public static let fract = "fract"
    public static let sin = "sin"
    public static let sinh = "sinh"
    public static let cos = "cos"
    public static let cosh = "cosh"
    public static let tan = "tan"
    public static let tanh = "tanh"
    public static let asin = "asin"
    public static let asinh = "asinh"
    public static let acos = "acos"
    public static let acosh = "acosh"
    public static let atan = "atan"
    public static let atanh = "atanh"
    public static let abs = "abs"
    public static let sign = "sign"
    public static let length = "length"
    public static let negate = "negate"
    public static let oneMinus = "oneMinus"
    public static let dFdx = "dFdx"
    public static let dFdy = "dFdy"
    public static let round = "round"
    public static let reciprocal = "reciprocal"
    public static let trunc = "trunc"
    public static let fwidth = "fwidth"
    public static let transpose = "transpose"
    public static let determinant = "determinant"
    public static let inverse = "inverse"
    public static let min = "min"
    public static let max = "max"
    public static let step = "step"
    public static let reflect = "reflect"
    public static let distance = "distance"
    public static let difference = "difference"
    public static let dot = "dot"
    public static let cross = "cross"
    public static let pow = "pow"
    public static let transformDirection = "transformDirection"
    public static let mix = "mix"
    public static let clamp = "clamp"
    public static let saturate = "saturate"
    public static let refract = "refract"
    public static let smoothstep = "smoothstep"
    public static let faceForward = "faceForward"

    /// Creates a math node.
    public init(_ method: String, _ aNode: Node, _ bNode: Node? = nil, _ cNode: Node? = nil, extra: [Node] = []) {
        self.method = method
        self.operands = [aNode] + (bNode.map { [$0] } ?? []) + (cNode.map { [$0] } ?? []) + extra
        super.init()
    }

    override public func childNodes() -> [Node] { operands }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        guard let first = operands.first else { return "float" }
        let aType = first.getNodeType(builder)
        switch method {
        case MathNode.all, MathNode.any:
            return "bool"
        case MathNode.dot, MathNode.length, MathNode.distance, MathNode.determinant:
            return "float"
        case MathNode.cross:
            return "vec3"
        case MathNode.transformDirection:
            return "vec3"
        case MathNode.transpose, MathNode.inverse:
            return aType
        case MathNode.negate, MathNode.oneMinus, MathNode.reciprocal:
            return aType
        case MathNode.sin, MathNode.cos, MathNode.tan, MathNode.asin, MathNode.acos, MathNode.atan,
            MathNode.sinh, MathNode.cosh, MathNode.tanh, MathNode.asinh, MathNode.acosh, MathNode.atanh,
            MathNode.exp, MathNode.exp2, MathNode.log, MathNode.log2, MathNode.sqrt, MathNode.inverseSqrt,
            MathNode.pow, MathNode.radians, MathNode.degrees, MathNode.sign, MathNode.round,
            MathNode.fract, MathNode.trunc:
            if builder.isMatrix(aType) { return aType }
            if builder.isVector(aType) {
                return builder.changeComponentType(aType, "float")
            }
            return "float"
        default:
            if builder.isMatrix(aType) {
                if method == MathNode.mix || method == MathNode.clamp || method == MathNode.step
                    || method == MathNode.smoothstep || method == MathNode.min || method == MathNode.max
                    || method == MathNode.difference
                {
                    if let second = operands.dropFirst().first {
                        let bType = second.getNodeType(builder)
                        if builder.isMatrix(bType) { return aType }
                    }
                    return aType
                }
                return aType
            }
            var length = builder.getTypeLength(aType)
            var component = builder.getComponentType(aType)
            for operand in operands.dropFirst() {
                let type = operand.getNodeType(builder)
                length = Swift.max(length, builder.getTypeLength(type))
                if builder.getComponentType(type) == "float" { component = "float" }
            }
            if method == MathNode.abs || method == MathNode.floor || method == MathNode.ceil
                || method == MathNode.fract || method == MathNode.sign || method == MathNode.round
                || method == MathNode.trunc || method == MathNode.dFdx || method == MathNode.dFdy
                || method == MathNode.fwidth || method == MathNode.normalize || method == MathNode.reflect
                || method == MathNode.refract || method == MathNode.faceForward
            {
                if method == MathNode.fract || method == MathNode.dFdx || method == MathNode.dFdy
                    || method == MathNode.fwidth || method == MathNode.reflect || method == MathNode.refract
                    || method == MathNode.faceForward
                {
                    component = "float"
                }
            }
            if component == "float" {
                return OperatorNodeVectorType(length: length, component: "float")
            }
            return OperatorNodeVectorType(length: length, component: component)
        }
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        guard let first = operands.first else { return "0.0f" }
        let naturalType = getNodeType(builder)
        let inputType = inputType(builder)
        if method == MathNode.transformDirection {
            let directionType = first.getNodeType(builder)
            let direction = builder.build(first, directionType)
            let matrixType = operands.dropFirst().first?.getNodeType(builder) ?? "mat4"
            let matrix = operands.dropFirst().first.map { builder.build($0, matrixType) } ?? "float4x4(1.0f)"
            return "normalize((\(matrix) * float4(\(direction), 0.0f)).xyz)"
        }
        let a = builder.build(first, inputType)
        let args: [String] = operands.dropFirst().enumerated().map { index, node in
            if method == MathNode.refract && index == 1 {
                return builder.build(node, "float")
            }
            if method == MathNode.mix && index == 1 {
                let nodeType = node.getNodeType(builder)
                return builder.build(node, builder.getTypeLength(nodeType) == 1 ? "float" : inputType)
            }
            return builder.build(node, inputType)
        }
        let type = naturalType

        switch method {
        case MathNode.all:
            return "all(\(builder.build(first)))"
        case MathNode.any:
            return "any(\(builder.build(first)))"
        case MathNode.radians:
            return "(\(a) * 0.017453292519943295f)"
        case MathNode.degrees:
            return "(\(a) * 57.29577951308232f)"
        case MathNode.exp:
            return "exp(\(a))"
        case MathNode.exp2:
            return "exp2(\(a))"
        case MathNode.log:
            return "log(\(a))"
        case MathNode.log2:
            return "log2(\(a))"
        case MathNode.sqrt:
            return "sqrt(\(a))"
        case MathNode.inverseSqrt:
            return "rsqrt(\(a))"
        case MathNode.floor:
            return "floor(\(a))"
        case MathNode.ceil:
            return "ceil(\(a))"
        case MathNode.normalize:
            return "normalize(\(a))"
        case MathNode.fract:
            return "fract(\(a))"
        case MathNode.sin:
            return "sin(\(a))"
        case MathNode.sinh:
            return "sinh(\(a))"
        case MathNode.cos:
            return "cos(\(a))"
        case MathNode.cosh:
            return "cosh(\(a))"
        case MathNode.tan:
            return "tan(\(a))"
        case MathNode.tanh:
            return "tanh(\(a))"
        case MathNode.asin:
            return "asin(\(a))"
        case MathNode.asinh:
            return "asinh(\(a))"
        case MathNode.acos:
            return "acos(\(a))"
        case MathNode.acosh:
            return "acosh(\(a))"
        case MathNode.atan:
            if args.isEmpty {
                return "atan(\(a))"
            }
            return "atan2(\(a), \(args[0]))"
        case MathNode.atanh:
            return "atanh(\(a))"
        case MathNode.abs:
            return "abs(\(a))"
        case MathNode.sign:
            return "sign(\(a))"
        case MathNode.length:
            return "length(\(a))"
        case MathNode.negate:
            return "(-\(a))"
        case MathNode.oneMinus:
            return "(\(builder.generateConst(type, CGFloat(1))) - \(a))"
        case MathNode.dFdx:
            return "dfdx(\(a))"
        case MathNode.dFdy:
            return "dfdy(\(a))"
        case MathNode.round:
            return "round(\(a))"
        case MathNode.reciprocal:
            return "(\(builder.generateConst(type, CGFloat(1))) / \(a))"
        case MathNode.trunc:
            return "trunc(\(a))"
        case MathNode.fwidth:
            return "fwidth(\(a))"
        case MathNode.transpose:
            return "transpose(\(a))"
        case MathNode.determinant:
            return "determinant(\(a))"
        case MathNode.inverse:
            let argumentType = first.getNodeType(builder)
            if builder.isMatrix(argumentType), let helper = builder.inverseFunction(for: argumentType) {
                return "\(helper)(\(a))"
            }
            return "inverse(\(a))"
        case MathNode.min, MathNode.max:
            guard let second = args.first else { return a }
            var snippet = "\(method)(\(a), \(second))"
            for extra in args.dropFirst() {
                snippet = "\(method)(\(snippet), \(extra))"
            }
            return snippet
        case MathNode.step:
            return "step(\(a), \(args.first ?? "0.0f"))"
        case MathNode.reflect:
            return "reflect(\(a), \(args.first ?? a))"
        case MathNode.distance:
            return "distance(\(a), \(args.first ?? a))"
        case MathNode.difference:
            return "abs(\(a) - \(args.first ?? a))"
        case MathNode.dot:
            return "dot(\(a), \(args.first ?? a))"
        case MathNode.cross:
            return "cross(\(a), \(args.first ?? a))"
        case MathNode.pow:
            return "pow(\(a), \(args.first ?? "1.0f"))"
        case MathNode.transformDirection:
            return "normalize((\(args.first ?? "float4x4(1.0f)") * float4(\(a), 0.0f)).xyz)"
        case MathNode.mix:
            return "mix(\(a), \(args.first ?? a), \(args.dropFirst().first ?? "0.0f"))"
        case MathNode.clamp:
            return
                "clamp(\(a), \(args.first ?? builder.generateConst(type, CGFloat(0))), \(args.dropFirst().first ?? builder.generateConst(type, CGFloat(1))))"
        case MathNode.saturate:
            return "clamp(\(a), \(builder.generateConst(type, CGFloat(0))), \(builder.generateConst(type, CGFloat(1))))"
        case MathNode.refract:
            return "refract(\(a), \(args.first ?? a), \(args.dropFirst().first ?? "1.0f"))"
        case MathNode.smoothstep:
            let high = args.first ?? "1.0f"
            let value = args.dropFirst().first ?? a
            return "smoothstep(\(a), \(high), \(value))"
        case MathNode.faceForward:
            return "faceforward(\(a), \(args.first ?? a), \(args.dropFirst().first ?? a))"
        default:
            return "\(method)(\(([a] + args).joined(separator: ", ")))"
        }
    }

    private func inputType(_ builder: NodeBuilder) -> String {
        guard let first = operands.first else { return "float" }
        let aType = first.getNodeType(builder)
        switch method {
        case MathNode.dot, MathNode.cross, MathNode.reflect, MathNode.refract, MathNode.faceForward,
            MathNode.transformDirection, MathNode.length, MathNode.determinant:
            return aType
        case MathNode.distance, MathNode.difference, MathNode.step, MathNode.smoothstep:
            var type = aType
            for operand in operands.dropFirst() {
                let other = operand.getNodeType(builder)
                if builder.getTypeLength(other) > builder.getTypeLength(type) { type = other }
            }
            return type
        case MathNode.mix, MathNode.clamp, MathNode.min, MathNode.max:
            var type = aType
            for operand in operands.dropFirst() {
                let other = operand.getNodeType(builder)
                if builder.getTypeLength(other) > builder.getTypeLength(type) { type = other }
            }
            return type
        default:
            return getNodeType(builder)
        }
    }
}

func OperatorNodeVectorType(length: Int, component: String) -> String {
    if length <= 1 { return component }
    let base: String
    switch length {
    case 2: base = "vec2"
    case 3: base = "vec3"
    default: base = "vec4"
    }
    switch component {
    case "int": return "i" + base
    case "uint": return "u" + base
    case "bool": return "b" + base
    default: return base
    }
}

/// Increments or decrements a variable node and returns the pre- or post-mutation value.
@MainActor
final class IncrementNode: Node {
    /// The variable node to mutate.
    let target: Node
    /// Whether the node increments instead of decrements.
    let isIncrement: Bool
    /// Whether the node returns the value after mutation.
    let isPrefix: Bool

    /// Creates an increment or decrement node.
    init(_ target: Node, isIncrement: Bool, isPrefix: Bool) {
        self.target = target
        self.isIncrement = isIncrement
        self.isPrefix = isPrefix
        super.init()
    }

    override func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    override func childNodes() -> [Node] { [target] }

    override func getNodeType(_ builder: NodeBuilder) -> String {
        target.getNodeType(builder)
    }

    override func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let type = target.getNodeType(builder)
        let targetSnippet = builder.build(target, type)
        var snapshot: String?
        if !isPrefix {
            snapshot = builder.declareTransientVariable(
                suggestedName: "temp",
                type: type,
                readOnly: true,
                initial: targetSnippet,
            )
        }
        let one: Any
        switch type {
        case "int": one = Int(1)
        case "uint": one = UInt(1)
        default: one = CGFloat(1)
        }
        let operatorSymbol = isIncrement ? "+" : "-"
        let assignment = AssignNode(target, OperatorNode(operatorSymbol, target, ConstNode(one, nodeType: type)))
        _ = builder.build(assignment, "void")
        if isPrefix {
            return builder.build(target, type)
        }
        return snapshot ?? targetSnippet
    }
}

/// Selects one of two values based on a condition.
@MainActor
public final class ConditionalNode: Node {
    /// The condition node.
    public let condNode: Node
    /// The value used when the condition is true.
    public let ifNode: Node
    /// The optional value used when the condition is false.
    public let elseNode: Node?

    /// Creates a conditional node.
    public init(_ condNode: Node, _ ifNode: Node, _ elseNode: Node? = nil) {
        self.condNode = condNode
        self.ifNode = ifNode
        self.elseNode = elseNode
        super.init()
    }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    override public func childNodes() -> [Node] {
        [condNode, ifNode] + (elseNode.map { [$0] } ?? [])
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        var type = ifNode.getNodeType(builder)
        if let elseNode {
            let other = elseNode.getNodeType(builder)
            if builder.getTypeLength(other) > builder.getTypeLength(type) {
                type = other
            }
        }
        let condLength = builder.getTypeLength(condNode.getNodeType(builder))
        if condLength > 1 && !builder.isMatrix(type) {
            let targetLength = Swift.max(condLength, builder.getTypeLength(type))
            if targetLength > 1 {
                type = OperatorNodeVectorType(length: targetLength, component: builder.getComponentType(type))
            }
        }
        return type
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let type = getNodeType(builder)
        let condType = condNode.getNodeType(builder)
        let condLength = builder.getTypeLength(condType)
        if condLength > 1 {
            guard builder.isVector(type) else {
                builder.recordError("TSL: select() with a vector condition requires scalar or vector values.")
                return builder.generateConst(type)
            }
            let boolType = builder.changeComponentType(type, "bool")
            let condition = builder.build(condNode, boolType)
            let ifSnippet = builder.build(ifNode, type)
            let elseSnippet = elseNode.map { builder.build($0, type) } ?? builder.generateConst(type)
            return "select(\(elseSnippet), \(ifSnippet), \(condition))"
        }
        let condition = builder.build(condNode, "bool")
        let ifSnippet = builder.build(ifNode, type)
        let elseSnippet = elseNode.map { builder.build($0, type) } ?? builder.generateConst(type)
        return "(\(condition) ? \(ifSnippet) : \(elseSnippet))"
    }
}

/// Extracts one or more components from a vector node.
@MainActor
public final class SplitNode: Node {
    /// The source node.
    public let node: Node
    /// The normalized component swizzle.
    public let components: String

    /// Creates a split node.
    public init(_ node: Node, components: String = "x") {
        self.node = node
        var normalized = ""
        for character in components {
            switch character {
            case "r", "s": normalized.append("x")
            case "g", "t": normalized.append("y")
            case "b", "p": normalized.append("z")
            case "a", "q": normalized.append("w")
            default: normalized.append(character)
            }
        }
        self.components = normalized
        super.init()
    }

    override public func childNodes() -> [Node] { [node] }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        let sourceType = node.getNodeType(builder)
        if !builder.isVector(sourceType) && !builder.isScalar(sourceType) {
            let memberType = node.getMemberType(builder, components)
            return memberType == "void" ? sourceType : memberType
        }
        let component = builder.getComponentType(sourceType)
        let count = components.count
        if count <= 1 { return component }
        return OperatorNodeVectorType(length: count, component: component)
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let sourceType = node.getNodeType(builder)
        let snippet = builder.build(node, sourceType)
        if !builder.isVector(sourceType) && !builder.isScalar(sourceType) {
            return "(\(snippet)).\(components)"
        }
        if !builder.isVector(sourceType) {
            return snippet
        }
        if components.count == 1 && components == "x" && builder.getTypeLength(sourceType) == 1 {
            return snippet
        }
        return "(\(snippet)).\(components)"
    }
}

/// Accesses a named member of a structure node.
@MainActor
public final class MemberNode: Node {
    /// The structure node.
    public let node: Node
    /// The member name.
    public let memberName: String

    /// Creates a member node.
    public init(_ node: Node, _ memberName: String) {
        self.node = node
        self.memberName = memberName
        super.init()
    }

    override public func childNodes() -> [Node] { [node] }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        let type = node.getMemberType(builder, memberName)
        return type == "void" ? node.getNodeType(builder) : type
    }

    override public func getMemberType(_ builder: NodeBuilder, _ name: String) -> String {
        node.getMemberType(builder, name)
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let snippet = builder.build(node)
        return "(\(snippet)).\(memberName)"
    }
}

/// Generates a `for` loop statement.
@MainActor
public final class LoopNode: Node {
    /// The loop index name.
    public let indexName: String
    /// The start value node, or `nil` for zero.
    public var startNode: Node?
    /// The end value node, or `nil` for a count-only loop.
    public var endNode: Node?
    /// The loop comparison operator.
    public var condition: String
    /// An optional while condition.
    public var whileCondition: Node?
    /// The loop body closure.
    public let body: (Node, NodeBuilder) -> Void

    /// Creates a count-based loop.
    public init(_ count: Int, name: String = "i", body: @escaping @MainActor (Node, NodeBuilder) -> Void) {
        self.indexName = name
        self.startNode = nil
        self.endNode = IntNode(count)
        self.condition = "<"
        self.body = body
        super.init("void")
    }

    /// Creates a range-based loop.
    public init(
        start: Int,
        end: Int,
        name: String = "i",
        condition: String = "<",
        body: @escaping @MainActor (Node, NodeBuilder) -> Void,
    ) {
        self.indexName = name
        self.startNode = IntNode(start)
        self.endNode = IntNode(end)
        self.condition = condition
        self.body = body
        super.init("void")
    }

    /// Creates a loop with node bounds.
    public init(
        startNode: Node?,
        endNode: Node?,
        name: String = "i",
        condition: String = "<",
        body: @escaping @MainActor (Node, NodeBuilder) -> Void,
    ) {
        self.indexName = name
        self.startNode = startNode
        self.endNode = endNode
        self.condition = condition
        self.body = body
        super.init("void")
    }

    /// Creates a while-style loop.
    public init(
        while conditionNode: Node,
        body: @escaping @MainActor (NodeBuilder) -> Void,
    ) {
        self.indexName = "i"
        self.whileCondition = conditionNode
        self.condition = "<"
        self.body = { _, builder in body(builder) }
        super.init("void")
    }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    override public func childNodes() -> [Node] {
        var children: [Node] = []
        if let startNode { children.append(startNode) }
        if let endNode { children.append(endNode) }
        if let whileCondition { children.append(whileCondition) }
        return children
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String { "void" }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let indexNode = ParameterNode(type: "int", name: indexName)
        let sanitizedIndex = builder.sanitizeIdentifier(indexName)
        if let whileCondition {
            let cond = builder.build(whileCondition, "bool")
            builder.addLine("while (\(cond)) {")
            body(indexNode, builder)
            builder.addLine("}")
            return ""
        }
        let start = startNode.map { builder.build($0, "int") } ?? "0"
        let end = endNode.map { builder.build($0, "int") } ?? "0"
        let operatorSymbol = condition.isEmpty ? "<" : condition
        let delta = operatorSymbol.contains("<") ? "++" : "--"
        builder.addLine(
            "for (int \(sanitizedIndex) = \(start); \(sanitizedIndex) \(operatorSymbol) \(end); \(sanitizedIndex)\(delta)) {"
        )
        body(indexNode, builder)
        builder.addLine("}")
        return ""
    }
}

/// Generates an `if`/`else` statement block.
@MainActor
public final class IfNode: Node {
    /// The condition node.
    public let conditionNode: Node
    let bodyBlock: (NodeBuilder) -> Void
    var elseBlock: ((NodeBuilder) -> Void)?

    /// Creates an if node.
    public init(
        _ conditionNode: Node,
        _ body: @escaping @MainActor (NodeBuilder) -> Void,
        else elseBody: (@MainActor (NodeBuilder) -> Void)? = nil,
    ) {
        self.conditionNode = conditionNode
        self.bodyBlock = body
        self.elseBlock = elseBody
        super.init("void")
    }

    /// Configures the else block.
    @discardableResult
    public func elseDo(_ body: @escaping @MainActor (NodeBuilder) -> Void) -> Self {
        elseBlock = body
        return self
    }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    override public func childNodes() -> [Node] { [conditionNode] }

    override public func getNodeType(_ builder: NodeBuilder) -> String { "void" }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let condition = builder.build(conditionNode, "bool")
        builder.addLine("if (\(condition)) {")
        bodyBlock(builder)
        builder.addLine("}")
        if let elseBlock {
            builder.addLine("else {")
            elseBlock(builder)
            builder.addLine("}")
        }
        return ""
    }
}

/// Emits a raw shader expression from generated code.
@MainActor
public final class ExpressionNode: Node {
    /// The expression snippet.
    public var expression: String
    /// Whether the expression wraps a constant.
    public var isConst: Bool

    /// Creates an expression node.
    public init(_ expression: String, type: String = "float", isConst: Bool = false) {
        self.expression = expression
        self.isConst = isConst
        super.init(type)
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        nodeType ?? "float"
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        expression
    }
}

/// Discards the current fragment.
@MainActor
public final class DiscardNode: Node {
    /// Creates a discard node.
    public init() {
        super.init("void")
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String { "void" }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        builder.addLine("discard_fragment();")
        return ""
    }
}

/// A node holding native code registered with the shader.
@MainActor
open class CodeNode: Node {
    /// The native code snippet.
    public var code: String
    /// Included code nodes.
    public var includes: [Node]
    /// The native language name.
    public var language: String

    /// Creates a code node.
    public init(_ code: String = "", includes: [Node] = [], language: String = "") {
        self.code = code
        self.includes = includes
        self.language = language
        super.init()
    }

    override public func childNodes() -> [Node] { includes }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        nodeType ?? "float"
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        code
    }
}

/// A user-defined shader function built from nodes.
@MainActor
public final class FunctionNode: CodeNode {
    /// The return type of the function.
    public var returnType: String
    /// The function inputs.
    public var inputs: [NodeFunctionInput]
    /// The node-graph body builder invoked during generation.
    public var bodyBuilder: (([Node], NodeBuilder) -> Node)?
    /// Optional native MSL code. The `{name}` placeholder is replaced by the function name.
    public var nativeCode: String?

    /// Creates a function node.
    public init(
        name: String,
        inputs: [NodeFunctionInput] = [],
        returnType: String = "float",
        nativeCode: String? = nil,
        bodyBuilder: (([Node], NodeBuilder) -> Node)? = nil,
    ) {
        self.returnType = returnType
        self.inputs = inputs
        self.nativeCode = nativeCode
        self.bodyBuilder = bodyBuilder
        super.init("", language: "msl")
        self.name = name
        self.nodeType = returnType
    }

    /// Creates a function node from named inputs.
    public convenience init(
        _ name: String,
        inputs: [(String, String)],
        returnType: String = "float",
        body: @escaping @MainActor ([Node], NodeBuilder) -> Node,
    ) {
        let functionInputs = inputs.map { NodeFunctionInput(type: $1, name: $0) }
        self.init(name: name, inputs: functionInputs, returnType: returnType, bodyBuilder: body)
    }

    /// Creates a native MSL function from a code template.
    public static func native(
        _ name: String,
        inputs: [(String, String)],
        returnType: String = "float",
        code: String,
    ) -> FunctionNode {
        FunctionNode(
            name: name,
            inputs: inputs.map { NodeFunctionInput(type: $1, name: $0) },
            returnType: returnType,
            nativeCode: code,
        )
    }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    override public func getNodeType(_ builder: NodeBuilder) -> String { returnType }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        builder.recordError("TSL: Fn \\(name) was declared but not invoked. Call it with .call(...).")
        return builder.generateConst(returnType)
    }

    /// Calls the function with positional arguments.
    public func call(_ arguments: [Node]) -> FunctionCallNode {
        FunctionCallNode(self, arguments: arguments)
    }

    /// Calls the function with variadic arguments.
    public func call(_ arguments: Node...) -> FunctionCallNode {
        FunctionCallNode(self, arguments: arguments)
    }

    /// Calls the function with named arguments ordered by input names.
    public func call(_ arguments: [String: Node]) -> FunctionCallNode {
        let ordered = inputs.compactMap { arguments[$0.name] }
        return FunctionCallNode(self, arguments: ordered)
    }
}

/// Invokes a `FunctionNode`.
@MainActor
public final class FunctionCallNode: Node {
    /// The called function.
    public let functionNode: FunctionNode
    /// The call arguments in input order.
    public let arguments: [Node]
    /// Named parameters provided to the call.
    public var parameters: [String: Node]

    /// Creates a function call node.
    public init(_ functionNode: FunctionNode, arguments: [Node] = [], parameters: [String: Node] = [:]) {
        self.functionNode = functionNode
        self.arguments = arguments
        self.parameters = parameters
        super.init()
    }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    override public func childNodes() -> [Node] { arguments + [functionNode] }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        functionNode.returnType
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        builder.buildFunctionCall(functionNode, arguments: arguments)
    }

    /// Replaces the call parameters.
    @discardableResult
    public func setParameters(_ parameters: [String: Node]) -> Self {
        self.parameters = parameters
        return self
    }

    /// Returns the call parameters.
    public func getParameters() -> [String: Node] {
        parameters
    }
}
