indirect enum ShaderType: Equatable, Hashable, Sendable, RawRepresentable {
    case void
    case float
    case int
    case uint
    case bool
    case vec2
    case vec3
    case vec4
    case ivec2
    case ivec3
    case ivec4
    case uvec2
    case uvec3
    case uvec4
    case bvec2
    case bvec3
    case bvec4
    case mat2
    case mat2x3
    case mat2x4
    case mat3x2
    case mat3
    case mat3x4
    case mat4x2
    case mat4x3
    case mat4
    case sampler2D
    case samplerCube
    case sampler3D
    case sampler2DArray
    case structType(String)
    case array(ShaderType, Int)

    init?(rawValue: String) {
        switch rawValue {
        case "void": self = .void
        case "float": self = .float
        case "int": self = .int
        case "uint": self = .uint
        case "bool": self = .bool
        case "vec2": self = .vec2
        case "vec3": self = .vec3
        case "vec4": self = .vec4
        case "ivec2": self = .ivec2
        case "ivec3": self = .ivec3
        case "ivec4": self = .ivec4
        case "uvec2": self = .uvec2
        case "uvec3": self = .uvec3
        case "uvec4": self = .uvec4
        case "bvec2": self = .bvec2
        case "bvec3": self = .bvec3
        case "bvec4": self = .bvec4
        case "mat2", "mat2x2": self = .mat2
        case "mat2x3": self = .mat2x3
        case "mat2x4": self = .mat2x4
        case "mat3x2": self = .mat3x2
        case "mat3", "mat3x3": self = .mat3
        case "mat3x4": self = .mat3x4
        case "mat4x2": self = .mat4x2
        case "mat4x3": self = .mat4x3
        case "mat4", "mat4x4": self = .mat4
        case "sampler2D": self = .sampler2D
        case "samplerCube": self = .samplerCube
        case "sampler3D": self = .sampler3D
        case "sampler2DArray": self = .sampler2DArray
        default: return nil
        }
    }

    var rawValue: String {
        switch self {
        case .void: "void"
        case .float: "float"
        case .int: "int"
        case .uint: "uint"
        case .bool: "bool"
        case .vec2: "vec2"
        case .vec3: "vec3"
        case .vec4: "vec4"
        case .ivec2: "ivec2"
        case .ivec3: "ivec3"
        case .ivec4: "ivec4"
        case .uvec2: "uvec2"
        case .uvec3: "uvec3"
        case .uvec4: "uvec4"
        case .bvec2: "bvec2"
        case .bvec3: "bvec3"
        case .bvec4: "bvec4"
        case .mat2: "mat2"
        case .mat2x3: "mat2x3"
        case .mat2x4: "mat2x4"
        case .mat3x2: "mat3x2"
        case .mat3: "mat3"
        case .mat3x4: "mat3x4"
        case .mat4x2: "mat4x2"
        case .mat4x3: "mat4x3"
        case .mat4: "mat4"
        case .sampler2D: "sampler2D"
        case .samplerCube: "samplerCube"
        case .sampler3D: "sampler3D"
        case .sampler2DArray: "sampler2DArray"
        case .structType(let name): name
        case .array(let element, let count): "\(element.rawValue)[\(count)]"
        }
    }

    var componentCount: Int {
        switch self {
        case .void:
            return 0
        case .float, .int, .uint, .bool:
            return 1
        case .vec2, .ivec2, .uvec2, .bvec2:
            return 2
        case .vec3, .ivec3, .uvec3, .bvec3:
            return 3
        case .vec4, .ivec4, .uvec4, .bvec4:
            return 4
        case .array(let element, let count):
            return element.componentCount * count
        default:
            if let dimensions = matrixDimensions {
                return dimensions.columns * dimensions.rows
            }
            return 0
        }
    }

    var isVector: Bool {
        vectorComponentCount != nil
    }

    var vectorComponentCount: Int? {
        switch self {
        case .vec2, .ivec2, .uvec2, .bvec2: return 2
        case .vec3, .ivec3, .uvec3, .bvec3: return 3
        case .vec4, .ivec4, .uvec4, .bvec4: return 4
        default: return nil
        }
    }

    var matrixDimensions: (columns: Int, rows: Int)? {
        switch self {
        case .mat2: return (2, 2)
        case .mat2x3: return (2, 3)
        case .mat2x4: return (2, 4)
        case .mat3x2: return (3, 2)
        case .mat3: return (3, 3)
        case .mat3x4: return (3, 4)
        case .mat4x2: return (4, 2)
        case .mat4x3: return (4, 3)
        case .mat4: return (4, 4)
        default: return nil
        }
    }

    var isMatrix: Bool {
        matrixDimensions != nil
    }

    var isScalarNumeric: Bool {
        self == .float || self == .int || self == .uint
    }

    var isScalar: Bool {
        isScalarNumeric || self == .bool
    }

    var isSampler: Bool {
        switch self {
        case .sampler2D, .samplerCube, .sampler3D, .sampler2DArray:
            return true
        default:
            return false
        }
    }

    var isInteger: Bool {
        switch self {
        case .int, .uint, .ivec2, .ivec3, .ivec4, .uvec2, .uvec3, .uvec4:
            return true
        default:
            return false
        }
    }

    var isFloat: Bool {
        if self == .float { return true }
        switch self {
        case .vec2, .vec3, .vec4:
            return true
        default:
            return false
        }
    }

    var scalarElementType: ShaderType? {
        switch self {
        case .float, .vec2, .vec3, .vec4:
            return .float
        case .int, .ivec2, .ivec3, .ivec4:
            return .int
        case .uint, .uvec2, .uvec3, .uvec4:
            return .uint
        case .bool, .bvec2, .bvec3, .bvec4:
            return .bool
        case .mat2, .mat2x3, .mat2x4, .mat3x2, .mat3, .mat3x4, .mat4x2, .mat4x3, .mat4:
            return .float
        default:
            return nil
        }
    }

    var arrayElement: ShaderType? {
        if case .array(let element, _) = self {
            return element
        }
        return nil
    }

    var arrayCount: Int? {
        if case .array(_, let count) = self {
            return count
        }
        return nil
    }

    var isArray: Bool {
        arrayElement != nil
    }

    var isVoid: Bool {
        self == .void
    }

    static func vectorType(componentCount: Int, scalar: ShaderType) -> ShaderType? {
        switch scalar {
        case .float:
            switch componentCount {
            case 2: return .vec2
            case 3: return .vec3
            case 4: return .vec4
            default: return nil
            }
        case .int:
            switch componentCount {
            case 2: return .ivec2
            case 3: return .ivec3
            case 4: return .ivec4
            default: return nil
            }
        case .uint:
            switch componentCount {
            case 2: return .uvec2
            case 3: return .uvec3
            case 4: return .uvec4
            default: return nil
            }
        case .bool:
            switch componentCount {
            case 2: return .bvec2
            case 3: return .bvec3
            case 4: return .bvec4
            default: return nil
            }
        default:
            return nil
        }
    }

    static func matrixType(columns: Int, rows: Int) -> ShaderType? {
        switch (columns, rows) {
        case (2, 2): return .mat2
        case (2, 3): return .mat2x3
        case (2, 4): return .mat2x4
        case (3, 2): return .mat3x2
        case (3, 3): return .mat3
        case (3, 4): return .mat3x4
        case (4, 2): return .mat4x2
        case (4, 3): return .mat4x3
        case (4, 4): return .mat4
        default: return nil
        }
    }

    var mslName: String {
        switch self {
        case .void: return "void"
        case .float: return "float"
        case .int: return "int"
        case .uint: return "uint"
        case .bool: return "bool"
        case .vec2: return "float2"
        case .vec3: return "float3"
        case .vec4: return "float4"
        case .ivec2: return "int2"
        case .ivec3: return "int3"
        case .ivec4: return "int4"
        case .uvec2: return "uint2"
        case .uvec3: return "uint3"
        case .uvec4: return "uint4"
        case .bvec2: return "bool2"
        case .bvec3: return "bool3"
        case .bvec4: return "bool4"
        case .mat2: return "float2x2"
        case .mat2x3: return "float2x3"
        case .mat2x4: return "float2x4"
        case .mat3x2: return "float3x2"
        case .mat3: return "float3x3"
        case .mat3x4: return "float3x4"
        case .mat4x2: return "float4x2"
        case .mat4x3: return "float4x3"
        case .mat4: return "float4x4"
        case .sampler2D: return "texture2d<float>"
        case .samplerCube: return "texturecube<float>"
        case .sampler3D: return "texture3d<float>"
        case .sampler2DArray: return "texture2d_array<float>"
        case .structType(let name): return name
        case .array(let element, let count): return "array<\(element.mslName), \(count)>"
        }
    }
}

enum UnaryOperator: String, Equatable, Sendable {
    case negate = "-"
    case plus = "+"
    case logicalNot = "!"
    case bitwiseNot = "~"
    case increment = "++"
    case decrement = "--"
}

enum AssignOperator: String, Equatable, Sendable {
    case assign = "="
    case add = "+="
    case subtract = "-="
    case multiply = "*="
    case divide = "/="
    case modulo = "%="
    case shiftLeft = "<<="
    case shiftRight = ">>="
    case bitwiseAnd = "&="
    case bitwiseXor = "^="
    case bitwiseOr = "|="

    var binaryOperator: BinaryOperator? {
        switch self {
        case .assign: return nil
        case .add: return .add
        case .subtract: return .subtract
        case .multiply: return .multiply
        case .divide: return .divide
        case .modulo: return .modulo
        case .shiftLeft: return .shiftLeft
        case .shiftRight: return .shiftRight
        case .bitwiseAnd: return .bitwiseAnd
        case .bitwiseXor: return .bitwiseXor
        case .bitwiseOr: return .bitwiseOr
        }
    }
}

enum BinaryOperator: String, Equatable, Sendable {
    case add = "+"
    case subtract = "-"
    case multiply = "*"
    case divide = "/"
    case modulo = "%"
    case shiftLeft = "<<"
    case shiftRight = ">>"
    case bitwiseAnd = "&"
    case bitwiseXor = "^"
    case bitwiseOr = "|"
    case equal = "=="
    case notEqual = "!="
    case less = "<"
    case greater = ">"
    case lessEqual = "<="
    case greaterEqual = ">="
    case logicalAnd = "&&"
    case logicalOr = "||"

    var precedence: Int {
        switch self {
        case .logicalOr: return 1
        case .logicalAnd: return 2
        case .bitwiseOr: return 3
        case .bitwiseXor: return 4
        case .bitwiseAnd: return 5
        case .equal, .notEqual: return 6
        case .less, .greater, .lessEqual, .greaterEqual: return 7
        case .shiftLeft, .shiftRight: return 8
        case .add, .subtract: return 9
        case .multiply, .divide, .modulo: return 10
        }
    }
}

struct Expr: Sendable {
    indirect enum Kind: Sendable {
        case floatLiteral(String)
        case intLiteral(String)
        case uintLiteral(String)
        case boolLiteral(Bool)
        case identifier(String)
        case call(String, [Expr])
        case unary(UnaryOperator, Expr)
        case postfix(UnaryOperator, Expr)
        case binary(BinaryOperator, Expr, Expr)
        case assign(AssignOperator, Expr, Expr)
        case ternary(Expr, Expr, Expr)
        case comma(Expr, Expr)
        case member(Expr, String)
        case index(Expr, Expr)
        case arrayConstructor(type: ShaderType, size: Int?, arguments: [Expr])
        case initializerList([Expr])
    }

    let kind: Kind
    let position: SourcePosition
}

enum ParameterQualifier: String, Equatable, Sendable {
    case input = "in"
    case output = "out"
    case inputOutput = "inout"
}

struct ShaderFunctionParameter: Sendable {
    let qualifier: ParameterQualifier
    let isConst: Bool
    let type: ShaderType
    let name: String?
    let position: SourcePosition
    let namePosition: SourcePosition?
}

struct FunctionDefinition: Sendable {
    let name: String
    let returnType: ShaderType?
    let parameters: [ShaderFunctionParameter]
    let body: [Statement]?
    let position: SourcePosition
    let namePosition: SourcePosition
}

struct StructField: Sendable {
    let name: String
    let type: ShaderType
    let position: SourcePosition
}

struct ShaderStructDefinition: Sendable {
    let name: String
    let fields: [StructField]
    let position: SourcePosition
}

struct ShaderSwitchCase: Sendable {
    let label: Expr?
    let statements: [Statement]
    let position: SourcePosition
}

indirect enum Statement: Sendable {
    case declaration(
        type: ShaderType,
        name: String,
        initializer: Expr?,
        isConst: Bool,
        typePosition: SourcePosition,
        namePosition: SourcePosition,
    )
    case expression(Expr, position: SourcePosition)
    case returnStatement(value: Expr?, position: SourcePosition)
    case block([Statement], position: SourcePosition)
    case conditional(
        condition: Expr,
        thenBranch: Statement,
        elseBranch: Statement?,
        position: SourcePosition,
    )
    case discard(position: SourcePosition)
    case breakStatement(position: SourcePosition)
    case continueStatement(position: SourcePosition)
    case forLoop(
        initializer: Statement?,
        condition: Expr?,
        increment: Expr?,
        body: Statement,
        position: SourcePosition,
    )
    case whileLoop(condition: Expr, body: Statement, position: SourcePosition)
    case doWhileLoop(body: Statement, condition: Expr, position: SourcePosition)
    case switchStatement(condition: Expr, cases: [ShaderSwitchCase], position: SourcePosition)
    case empty(position: SourcePosition)
}

enum ShaderGlobalStorage: Equatable, Sendable {
    case uniform
    case attribute
    case varying
    case input
    case output
    case constant
}

struct GlobalDeclaration: Sendable {
    let storage: ShaderGlobalStorage
    let type: ShaderType
    let name: String
    let initializer: Expr?
    let keywordPosition: SourcePosition
    let typePosition: SourcePosition
    let namePosition: SourcePosition
}

struct ShaderProgram: Sendable {
    let structs: [ShaderStructDefinition]
    let globals: [GlobalDeclaration]
    let functions: [FunctionDefinition]
    let endPosition: SourcePosition
}
