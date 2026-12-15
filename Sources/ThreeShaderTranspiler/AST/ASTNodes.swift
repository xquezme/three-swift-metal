import CoreGraphics
import Foundation

/// Linker state attached to an AST node during transpilation.
@MainActor
public final class ASTLinker {
    public var reference: ASTNode?
    public var accesses: [ASTNode]
    public var assignments: [ASTNode]

    public init(reference: ASTNode? = nil, accesses: [ASTNode] = [], assignments: [ASTNode] = []) {
        self.reference = reference
        self.accesses = accesses
        self.assignments = assignments
    }
}

/// Base class for transpiler AST nodes.
@MainActor
public class ASTNode {
    public let isASTNode = true
    public var linker = ASTLinker()
    public weak var parent: ASTNode?
    public var type: String?

    public init() {}

    open var isNumericExpression: Bool { false }
    open var isAssignment: Bool { false }

    public var hasAssignment: Bool {
        if isAssignment { return true }
        return parent?.hasAssignment ?? false
    }

    public func getType() -> String? { type }

    public func getProgram() -> ASTNode? {
        var current: ASTNode = self
        while let up = current.parent { current = up }
        return (current.isProgram == true) ? current : nil
    }

    public func getParent() -> [ASTNode] {
        guard let parent else { return [] }
        return [parent] + parent.getParent()
    }

    public func initialize() {
        let mirror = Mirror(reflecting: self)
        for child in mirror.children {
            if let node = child.value as? ASTNode {
                node.parent = self
            } else if let array = child.value as? [Any] {
                for item in array {
                    if let node = item as? ASTNode { node.parent = self }
                }
            }
        }
    }

    public var isProgram: Bool { false }
    public var isComment: Bool { false }
    public var isVariableDeclaration: Bool { false }
    public var isUniform: Bool { false }
    public var isVarying: Bool { false }
    public var isFunctionParameter: Bool { false }
    public var isFunctionDeclaration: Bool { false }
    public var isExpression: Bool { false }
    public var isTernary: Bool { false }
    public var isOperator: Bool { false }
    public var isUnary: Bool { false }
    public var isNumber: Bool { false }
    public var isString: Bool { false }
    public var isConditional: Bool { false }
    public var isFunctionCall: Bool { false }
    public var isReturn: Bool { false }
    public var isDiscard: Bool { false }
    public var isContinue: Bool { false }
    public var isBreak: Bool { false }
    public var isAccessor: Bool { false }
    public var isStaticElement: Bool { false }
    public var isDynamicElement: Bool { false }
    public var isAccessorElements: Bool { false }
    public var isFor: Bool { false }
    public var isWhile: Bool { false }
    public var isSwitch: Bool { false }
    public var isSwitchCase: Bool { false }
    public var isStructDefinition: Bool { false }
}

@MainActor
public final class Comment: ASTNode {
    public let comment: String
    public override var isComment: Bool { true }
    public init(_ comment: String) {
        self.comment = comment
        super.init()
        initialize()
    }
}

@MainActor
public final class Program: ASTNode {
    public var body: [ASTNode]
    public var structTypes: [String: ASTNode]
    public override var isProgram: Bool { true }
    public init(_ body: [ASTNode] = [], structTypes: [String: ASTNode] = [:]) {
        self.body = body
        self.structTypes = structTypes
        super.init()
        initialize()
    }
}

@MainActor
public final class VariableDeclaration: ASTNode {
    public var name: String
    public var value: ASTNode?
    public var next: ASTNode?
    public var immutable: Bool
    public override var isVariableDeclaration: Bool { true }
    public override var isAssignment: Bool { value != nil }
    public init(
        _ type: String,
        _ name: String,
        _ value: ASTNode? = nil,
        _ next: ASTNode? = nil,
        _ immutable: Bool = false,
    ) {
        self.name = name
        self.value = value
        self.next = next
        self.immutable = immutable
        super.init()
        self.type = type
        initialize()
    }
}

@MainActor
public final class Uniform: ASTNode {
    public var name: String
    public override var isUniform: Bool { true }
    public init(_ type: String, _ name: String) {
        self.name = name
        super.init()
        self.type = type
        initialize()
    }
}

@MainActor
public final class Varying: ASTNode {
    public var name: String
    public override var isVarying: Bool { true }
    public init(_ type: String, _ name: String) {
        self.name = name
        super.init()
        self.type = type
        initialize()
    }
}

@MainActor
public final class FunctionParameter: ASTNode {
    public var name: String
    public var qualifier: String?
    public var immutable: Bool
    public override var isFunctionParameter: Bool { true }
    public init(_ type: String, _ name: String, _ qualifier: String? = nil, _ immutable: Bool = true) {
        self.name = name
        self.qualifier = qualifier
        self.immutable = immutable
        super.init()
        self.type = type
        initialize()
    }
}

@MainActor
public final class FunctionDeclaration: ASTNode {
    public var name: String
    public var params: [ASTNode]
    public var body: [ASTNode]
    public override var isFunctionDeclaration: Bool { true }
    public init(_ type: String, _ name: String, _ params: [ASTNode] = [], _ body: [ASTNode] = []) {
        self.name = name
        self.params = params
        self.body = body
        super.init()
        self.type = type
        initialize()
    }
}

@MainActor
public final class Expression: ASTNode {
    public var expression: ASTNode
    public override var isExpression: Bool { true }
    public init(_ expression: ASTNode) {
        self.expression = expression
        super.init()
        initialize()
    }
}

@MainActor
public final class Ternary: ASTNode {
    public var cond: ASTNode
    public var left: ASTNode
    public var right: ASTNode
    public override var isTernary: Bool { true }
    public init(_ cond: ASTNode, _ left: ASTNode, _ right: ASTNode) {
        self.cond = cond
        self.left = left
        self.right = right
        super.init()
        initialize()
    }
}

@MainActor
public final class Operator: ASTNode {
    public var left: ASTNode
    public var right: ASTNode
    private static let assignmentOperators: Set<String> = [
        "=", "+=", "-=", "*=", "/=", "%=", "<<=", ">>=", ">>>=", "&=", "^=", "|=",
    ]
    public override var isOperator: Bool { true }
    public override var isAssignment: Bool { Self.assignmentOperators.contains(type ?? "") }
    public override var isNumericExpression: Bool { left.isNumericExpression && right.isNumericExpression }
    public init(_ type: String, _ left: ASTNode, _ right: ASTNode) {
        self.left = left
        self.right = right
        super.init()
        self.type = type
        initialize()
    }
    public override func getType() -> String? {
        let leftType = left.getType()
        let rightType = right.getType()
        if leftType == rightType { return leftType }
        guard let leftType, let rightType else { return nil }
        if TranspilerUtils.toFloatType(leftType) == TranspilerUtils.toFloatType(rightType) {
            return TranspilerUtils.toFloatType(leftType)
        }
        return nil
    }
}

@MainActor
public final class Unary: ASTNode {
    public var expression: ASTNode
    public var after: Bool
    public override var isUnary: Bool { true }
    public override var isAssignment: Bool { type == "++" || type == "--" }
    public override var isNumericExpression: Bool { expression.isNumber }
    public init(_ type: String, _ expression: ASTNode, _ after: Bool = false) {
        self.expression = expression
        self.after = after
        super.init()
        self.type = type
        initialize()
    }
}

@MainActor
public final class Number: ASTNode {
    public var value: CGFloat
    public override var isNumber: Bool { true }
    public override var isNumericExpression: Bool { true }
    public init(_ value: CGFloat, _ type: String = "float") {
        self.value = value
        super.init()
        self.type = type
        initialize()
    }
}

@MainActor
public final class StringLiteral: ASTNode {
    public var value: String
    public override var isString: Bool { true }
    public init(_ value: String) {
        self.value = value
        super.init()
        initialize()
    }
}

@MainActor
public final class Conditional: ASTNode {
    public var cond: ASTNode?
    public var body: [ASTNode]
    public var elseConditional: ASTNode?
    public override var isConditional: Bool { true }
    public init(_ cond: ASTNode? = nil, _ body: [ASTNode] = []) {
        self.cond = cond
        self.body = body
        super.init()
        initialize()
    }
}

@MainActor
public final class FunctionCall: ASTNode {
    public var name: String
    public var params: [ASTNode]
    public override var isFunctionCall: Bool { true }
    public init(_ name: String, _ params: [ASTNode] = []) {
        self.name = name
        self.params = params
        super.init()
        initialize()
    }
    public override func getType() -> String? {
        if TranspilerUtils.isBuiltinType(name) { return name }
        if let reference = linker.reference { return reference.getType() }
        return super.getType()
    }
}

@MainActor
public final class Return: ASTNode {
    public var value: ASTNode?
    public override var isReturn: Bool { true }
    public init(_ value: ASTNode? = nil) {
        self.value = value
        super.init()
        initialize()
    }
}

@MainActor
public final class Discard: ASTNode {
    public override var isDiscard: Bool { true }
}

@MainActor
public final class Continue: ASTNode {
    public override var isContinue: Bool { true }
}

@MainActor
public final class Break: ASTNode {
    public override var isBreak: Bool { true }
}

@MainActor
public final class Accessor: ASTNode {
    public var property: String
    public override var isAccessor: Bool { true }
    public init(_ property: String) {
        self.property = property
        super.init()
        initialize()
    }
    public override func getType() -> String? {
        if let reference = linker.reference { return reference.getType() }
        return super.getType()
    }
}

@MainActor
public final class StaticElement: ASTNode {
    public var value: String
    public override var isStaticElement: Bool { true }
    public init(_ value: String) {
        self.value = value
        super.init()
        initialize()
    }
}

@MainActor
public final class DynamicElement: ASTNode {
    public var value: ASTNode
    public override var isDynamicElement: Bool { true }
    public init(_ value: ASTNode) {
        self.value = value
        super.init()
        initialize()
    }
}

@MainActor
public final class AccessorElements: ASTNode {
    public var object: ASTNode
    public var elements: [ASTNode]
    public override var isAccessorElements: Bool { true }
    public init(_ object: ASTNode, _ elements: [ASTNode] = []) {
        self.object = object
        self.elements = elements
        super.init()
        initialize()
    }
}

@MainActor
public final class For: ASTNode {
    public var initialization: ASTNode?
    public var condition: ASTNode?
    public var afterthought: ASTNode?
    public var body: [ASTNode]
    public override var isFor: Bool { true }
    public init(_ initialization: ASTNode?, _ condition: ASTNode?, _ afterthought: ASTNode?, _ body: [ASTNode] = []) {
        self.initialization = initialization
        self.condition = condition
        self.afterthought = afterthought
        self.body = body
        super.init()
        initialize()
    }
}

@MainActor
public final class While: ASTNode {
    public var condition: ASTNode?
    public var body: [ASTNode]
    public var doWhile: Bool
    public override var isWhile: Bool { true }
    public init(_ condition: ASTNode?, _ body: [ASTNode] = [], _ doWhile: Bool = false) {
        self.condition = condition
        self.body = body
        self.doWhile = doWhile
        super.init()
        initialize()
    }
}

@MainActor
public final class Switch: ASTNode {
    public var discriminant: ASTNode
    public var cases: [ASTNode]
    public override var isSwitch: Bool { true }
    public init(_ discriminant: ASTNode, _ cases: [ASTNode]) {
        self.discriminant = discriminant
        self.cases = cases
        super.init()
        initialize()
    }
}

@MainActor
public final class SwitchCase: ASTNode {
    public var body: [ASTNode]
    public var conditions: [ASTNode]?
    public let isDefault: Bool
    public override var isSwitchCase: Bool { true }
    public init(_ body: [ASTNode], _ conditions: [ASTNode]? = nil) {
        self.body = body
        self.conditions = conditions
        self.isDefault = conditions == nil
        super.init()
        initialize()
    }
}

/// Member of a struct definition.
@MainActor
public final class StructMember {
    public var type: String
    public var name: String
    public let isStructMember = true
    public init(_ type: String, _ name: String) {
        self.type = type
        self.name = name
    }
}

@MainActor
public final class StructDefinition: ASTNode {
    public var name: String
    public var members: [StructMember]
    public override var isStructDefinition: Bool { true }
    public init(_ name: String, _ members: [StructMember] = []) {
        self.name = name
        self.members = members
        super.init()
        initialize()
    }
}
