struct TypedParameter: Sendable {
    let name: String
    let qualifier: ParameterQualifier
    let isConst: Bool
    let type: ShaderType
}

struct TypedStructField: Sendable {
    let name: String
    let type: ShaderType
}

struct TypedStruct: Sendable {
    let name: String
    let fields: [TypedStructField]
}

struct TypedGlobalConstant: Sendable {
    let name: String
    let type: ShaderType
    let initializer: TypedExpr
}

indirect enum TypedTarget: Sendable {
    case variable(String)
    case varyingOutput(String)
    case fragmentOutput(String)
    case position
    case member(TypedTarget, String)
    case index(TypedTarget, TypedExpr)
}

struct TypedExpr: Sendable {
    indirect enum Kind: Sendable {
        case floatLiteral(String)
        case intLiteral(String)
        case uintLiteral(String)
        case boolLiteral(Bool)
        case variable(String)
        case uniform(String)
        case attribute(String)
        case varying(String)
        case conversion(TypedExpr, to: ShaderType)
        case broadcast(TypedExpr, to: ShaderType)
        case call(String, [TypedExpr])
        case userCall(String, [TypedExpr])
        case textureSample(sampler: String, uv: TypedExpr)
        case textureSampleLod(sampler: String, uv: TypedExpr, lod: TypedExpr)
        case textureSampleGradient(sampler: String, uv: TypedExpr, dx: TypedExpr, dy: TypedExpr)
        case textureTexelFetch(sampler: String, coordinate: TypedExpr, lod: TypedExpr)
        case textureSize(sampler: String, lod: TypedExpr?, dimensions: Int)
        case unary(UnaryOperator, TypedExpr)
        case binary(BinaryOperator, TypedExpr, TypedExpr)
        case ternary(TypedExpr, TypedExpr, TypedExpr)
        case comma(TypedExpr, TypedExpr)
        case assign(AssignOperator, TypedTarget, TypedExpr)
        case update(UnaryOperator, TypedTarget, prefix: Bool)
        case member(TypedExpr, String)
        case index(TypedExpr, TypedExpr)
        case structConstructor(String, [TypedExpr])
        case arrayConstructor(elementType: ShaderType, count: Int, arguments: [TypedExpr])
        case lvalue(TypedTarget)
        case builtinOutput(String)
    }

    let type: ShaderType
    let kind: Kind
    let position: SourcePosition
}

enum BuiltinHelper: String, Hashable, Sendable {
    case mod
    case inverse
}

struct TypedSwitchCase: Sendable {
    let label: TypedExpr?
    let statements: [TypedStatement]
}

indirect enum TypedStatement: Sendable {
    case declaration(name: String, type: ShaderType, initializer: TypedExpr?, isConst: Bool)
    case expression(TypedExpr)
    case returnStatement(value: TypedExpr?)
    case block([TypedStatement])
    case conditional(condition: TypedExpr, thenBranch: TypedStatement, elseBranch: TypedStatement?)
    case discard
    case breakStatement
    case continueStatement
    case forLoop(initializer: TypedStatement?, condition: TypedExpr?, increment: TypedExpr?, body: TypedStatement)
    case whileLoop(condition: TypedExpr, body: TypedStatement)
    case doWhileLoop(body: TypedStatement, condition: TypedExpr)
    case switchStatement(condition: TypedExpr, cases: [TypedSwitchCase])
    case empty
}

struct TypedFunction: Sendable {
    let name: String
    let returnType: ShaderType?
    let parameters: [TypedParameter]
    let body: [TypedStatement]
    let position: SourcePosition
}

struct TypedProgram: Sendable {
    let structs: [TypedStruct]
    let constants: [TypedGlobalConstant]
    let functions: [TypedFunction]
    let mainStatements: [TypedStatement]
    let mainPosition: SourcePosition
    let declaredNames: Set<String>
    let uniforms: [ShaderUniform]
    let attributes: [ShaderAttribute]
    let varyings: [ShaderVarying]
    let samplers: [ShaderSampler]
    let usedSamplers: Set<String>
    let helpers: Set<BuiltinHelper>
}

struct TypeChecker {
    private struct VariableInfo: Sendable {
        let type: ShaderType
        let isConst: Bool
    }

    private enum GlobalKind: Sendable {
        case uniform
        case attribute
        case varying
        case constant
        case fragmentOutput
    }

    private struct GlobalSymbol: Sendable {
        let kind: GlobalKind
        let type: ShaderType
        let name: String
    }

    private struct FunctionSignature: Sendable {
        let definition: FunctionDefinition
        let returnType: ShaderType?
        let parameters: [ShaderFunctionParameter]
    }

    let stage: ShaderStage
    let program: ShaderProgram

    init(stage: ShaderStage, program: ShaderProgram) {
        self.stage = stage
        self.program = program
    }

    private var structs: [String: ShaderStructDefinition] = [:]
    private var globals: [String: GlobalSymbol] = [:]
    private var functionSignatures: [String: [FunctionSignature]] = [:]
    private var declaredNames: Set<String> = []
    private var assignedOutput = false
    private var fragmentOutputName: String?
    private var currentFunctionName = ""
    private var currentReturnType: ShaderType?
    private var currentIsMain = false
    private var loopDepth = 0
    private var switchDepth = 0
    private var helpers: Set<BuiltinHelper> = []

    mutating func check() throws -> TypedProgram {
        var typedStructs: [TypedStruct] = []
        var typedConstants: [TypedGlobalConstant] = []
        var uniforms: [ShaderUniform] = []
        var attributes: [ShaderAttribute] = []
        var varyings: [ShaderVarying] = []
        var samplers: [ShaderSampler] = []

        for definition in program.structs {
            if structs[definition.name] != nil {
                throw error(.type, "Struct '\(definition.name)' is already declared", at: definition.position)
            }
            var fields: [TypedStructField] = []
            for field in definition.fields {
                try validateValueType(field.type, context: "Struct field '\(field.name)'", at: field.position)
                fields.append(TypedStructField(name: field.name, type: field.type))
            }
            structs[definition.name] = definition
            declaredNames.insert(definition.name)
            typedStructs.append(TypedStruct(name: definition.name, fields: fields))
        }

        for declaration in program.globals {
            switch declaration.storage {
            case .constant:
                if globals[declaration.name] != nil {
                    throw error(
                        .type,
                        "Identifier '\(declaration.name)' is already declared",
                        at: declaration.namePosition,
                    )
                }
                guard let initializerExpr = declaration.initializer else {
                    throw error(
                        .parser,
                        "Expected initializer for constant '\(declaration.name)'",
                        at: declaration.namePosition,
                    )
                }
                let converted: TypedExpr
                if declaration.type.isArray, case .initializerList(let elements) = initializerExpr.kind {
                    converted = try checkArrayInitializerInScopes(
                        elements: elements,
                        type: declaration.type,
                        context: "Cannot initialize '\(declaration.name)'",
                        at: initializerExpr.position,
                        scopes: [[:]],
                    )
                } else {
                    let value = try checkExpr(initializerExpr, scopes: [[:]])
                    converted = try convert(
                        value,
                        to: declaration.type,
                        context: "Cannot initialize '\(declaration.name)'",
                        at: initializerExpr.position,
                    )
                }
                globals[declaration.name] = GlobalSymbol(
                    kind: .constant,
                    type: declaration.type,
                    name: declaration.name,
                )
                declaredNames.insert(declaration.name)
                typedConstants.append(
                    TypedGlobalConstant(
                        name: declaration.name,
                        type: declaration.type,
                        initializer: converted,
                    )
                )

            case .uniform:
                try registerGlobalName(declaration)
                let unwrapped = try unwrapInterfaceType(
                    declaration.type,
                    context: "Uniform '\(declaration.name)'",
                    at: declaration.typePosition,
                )
                if declaration.type.isSampler || unwrapped.elementType.isSampler {
                    guard unwrapped.arrayCount == 1, !declaration.type.isArray else {
                        throw error(.unsupported, "Sampler arrays are not supported", at: declaration.typePosition)
                    }
                    let sampler = ShaderSampler(name: declaration.name)
                    samplers.append(sampler)
                    uniforms.append(
                        ShaderUniform(
                            name: declaration.name,
                            type: try requirePublicType(unwrapped.elementType, at: declaration.typePosition),
                        )
                    )
                } else {
                    uniforms.append(
                        ShaderUniform(
                            name: declaration.name,
                            type: try requirePublicType(unwrapped.elementType, at: declaration.typePosition),
                            arrayCount: unwrapped.arrayCount,
                        )
                    )
                }
                globals[declaration.name] = GlobalSymbol(
                    kind: .uniform,
                    type: declaration.type,
                    name: declaration.name,
                )

            case .attribute:
                if stage != .vertex {
                    throw error(
                        .type,
                        "Attribute declarations are only valid in vertex shaders",
                        at: declaration.keywordPosition,
                    )
                }
                try registerGlobalName(declaration)
                let unwrapped = try unwrapInterfaceType(
                    declaration.type,
                    context: "Attribute '\(declaration.name)'",
                    at: declaration.typePosition,
                )
                if unwrapped.elementType.isSampler {
                    throw error(
                        .type,
                        "Type '\(unwrapped.elementType.rawValue)' is only supported for uniform declarations",
                        at: declaration.typePosition,
                    )
                }
                attributes.append(
                    ShaderAttribute(
                        name: declaration.name,
                        type: try requirePublicType(unwrapped.elementType, at: declaration.typePosition),
                        arrayCount: unwrapped.arrayCount,
                    )
                )
                globals[declaration.name] = GlobalSymbol(
                    kind: .attribute,
                    type: declaration.type,
                    name: declaration.name,
                )

            case .varying:
                try registerGlobalName(declaration)
                let unwrapped = try unwrapInterfaceType(
                    declaration.type,
                    context: "Varying '\(declaration.name)'",
                    at: declaration.typePosition,
                )
                if unwrapped.elementType.isSampler {
                    throw error(
                        .type,
                        "Type '\(unwrapped.elementType.rawValue)' is only supported for uniform declarations",
                        at: declaration.typePosition,
                    )
                }
                varyings.append(
                    ShaderVarying(
                        name: declaration.name,
                        type: try requirePublicType(unwrapped.elementType, at: declaration.typePosition),
                        arrayCount: unwrapped.arrayCount,
                    )
                )
                globals[declaration.name] = GlobalSymbol(
                    kind: .varying,
                    type: declaration.type,
                    name: declaration.name,
                )

            case .input:
                try registerGlobalName(declaration)
                let unwrapped = try unwrapInterfaceType(
                    declaration.type,
                    context: "Input '\(declaration.name)'",
                    at: declaration.typePosition,
                )
                if unwrapped.elementType.isSampler {
                    throw error(
                        .type,
                        "Type '\(unwrapped.elementType.rawValue)' is only supported for uniform declarations",
                        at: declaration.typePosition,
                    )
                }
                let publicType = try requirePublicType(unwrapped.elementType, at: declaration.typePosition)
                if stage == .vertex {
                    attributes.append(
                        ShaderAttribute(
                            name: declaration.name,
                            type: publicType,
                            arrayCount: unwrapped.arrayCount,
                        )
                    )
                    globals[declaration.name] = GlobalSymbol(
                        kind: .attribute,
                        type: declaration.type,
                        name: declaration.name,
                    )
                } else {
                    varyings.append(
                        ShaderVarying(
                            name: declaration.name,
                            type: publicType,
                            arrayCount: unwrapped.arrayCount,
                        )
                    )
                    globals[declaration.name] = GlobalSymbol(
                        kind: .varying,
                        type: declaration.type,
                        name: declaration.name,
                    )
                }

            case .output:
                try registerGlobalName(declaration)
                if stage == .vertex {
                    let unwrapped = try unwrapInterfaceType(
                        declaration.type,
                        context: "Output '\(declaration.name)'",
                        at: declaration.typePosition,
                    )
                    if unwrapped.elementType.isSampler {
                        throw error(
                            .type,
                            "Type '\(unwrapped.elementType.rawValue)' is only supported for uniform declarations",
                            at: declaration.typePosition,
                        )
                    }
                    varyings.append(
                        ShaderVarying(
                            name: declaration.name,
                            type: try requirePublicType(unwrapped.elementType, at: declaration.typePosition),
                            arrayCount: unwrapped.arrayCount,
                        )
                    )
                    globals[declaration.name] = GlobalSymbol(
                        kind: .varying,
                        type: declaration.type,
                        name: declaration.name,
                    )
                } else {
                    guard declaration.type == .vec4 else {
                        throw error(
                            .unsupported,
                            "Fragment output '\(declaration.name)' must have type vec4",
                            at: declaration.typePosition,
                        )
                    }
                    guard fragmentOutputName == nil else {
                        throw error(
                            .unsupported,
                            "Multiple fragment outputs are not supported",
                            at: declaration.namePosition,
                        )
                    }
                    fragmentOutputName = declaration.name
                    globals[declaration.name] = GlobalSymbol(
                        kind: .fragmentOutput,
                        type: .vec4,
                        name: declaration.name,
                    )
                }
            }
        }

        try registerFunctions()

        var typedFunctions: [TypedFunction] = []
        var mainStatements: [TypedStatement] = []
        var mainPosition = program.endPosition
        for definition in program.functions {
            guard let body = definition.body else { continue }
            currentFunctionName = definition.name
            currentReturnType = definition.returnType
            currentIsMain = definition.name == "main"
            loopDepth = 0
            switchDepth = 0
            if currentIsMain {
                mainPosition = definition.position
            }
            var scopes: [[String: VariableInfo]] = [[:]]
            var typedParameters: [TypedParameter] = []
            for parameter in definition.parameters {
                guard let name = parameter.name else {
                    throw error(.parser, "Expected parameter name", at: parameter.position)
                }
                if scopes[0][name] != nil {
                    throw error(
                        .type,
                        "Parameter '\(name)' is already declared",
                        at: parameter.namePosition ?? parameter.position,
                    )
                }
                if parameter.type.isSampler {
                    throw error(.unsupported, "Sampler parameters are not supported", at: parameter.position)
                }
                try validateValueType(
                    parameter.type,
                    context: "Parameter '\(name)'",
                    at: parameter.namePosition ?? parameter.position,
                )
                scopes[0][name] = VariableInfo(type: parameter.type, isConst: parameter.isConst)
                declaredNames.insert(name)
                typedParameters.append(
                    TypedParameter(
                        name: name,
                        qualifier: parameter.qualifier,
                        isConst: parameter.isConst,
                        type: parameter.type,
                    )
                )
            }
            var typedBody: [TypedStatement] = []
            for statement in body {
                typedBody.append(try checkStatement(statement, scopes: &scopes))
            }
            if currentIsMain {
                mainStatements = typedBody
            } else {
                typedFunctions.append(
                    TypedFunction(
                        name: definition.name,
                        returnType: definition.returnType,
                        parameters: typedParameters,
                        body: typedBody,
                        position: definition.position,
                    )
                )
            }
        }

        if !assignedOutput {
            switch stage {
            case .fragment:
                throw error(
                    .type,
                    "Fragment shader must assign gl_FragColor or gl_FragData[0]",
                    at: mainPosition,
                )
            case .vertex:
                throw error(.type, "Vertex shader must assign gl_Position", at: mainPosition)
            }
        }

        var usedSamplers: Set<String> = []
        for function in typedFunctions {
            collectUsedSamplers(in: function.body, into: &usedSamplers)
        }
        collectUsedSamplers(in: mainStatements, into: &usedSamplers)

        return TypedProgram(
            structs: typedStructs,
            constants: typedConstants,
            functions: typedFunctions,
            mainStatements: mainStatements,
            mainPosition: mainPosition,
            declaredNames: declaredNames,
            uniforms: uniforms,
            attributes: attributes,
            varyings: varyings,
            samplers: samplers,
            usedSamplers: usedSamplers,
            helpers: helpers,
        )
    }

    private func validateValueType(_ type: ShaderType, context: String, at position: SourcePosition) throws {
        if type == .void {
            throw error(.unsupported, "\(context) cannot have type 'void'", at: position)
        }
        if type.isSampler {
            throw error(.unsupported, "Type '\(type.rawValue)' is not supported for \(context)", at: position)
        }
        if case .array(let element, let count) = type {
            if count <= 0 {
                throw error(.type, "\(context) array size must be positive", at: position)
            }
            if element.isSampler {
                throw error(.unsupported, "Sampler arrays are not supported", at: position)
            }
            if element == .void {
                throw error(.unsupported, "\(context) cannot have type 'void'", at: position)
            }
            if case .structType(let name) = element, structs[name] == nil {
                throw error(.type, "Unknown struct type '\(name)'", at: position)
            }
        }
        if case .structType(let name) = type, structs[name] == nil {
            throw error(.type, "Unknown struct type '\(name)'", at: position)
        }
    }

    private func unwrapInterfaceType(
        _ type: ShaderType,
        context: String,
        at position: SourcePosition,
    ) throws -> (elementType: ShaderType, arrayCount: Int) {
        if case .array(let element, let count) = type {
            if count <= 0 {
                throw error(.type, "\(context) array size must be positive", at: position)
            }
            if element.isSampler {
                throw error(.unsupported, "Sampler arrays are not supported", at: position)
            }
            if case .structType = element {
                throw error(.unsupported, "Struct interface variables are not supported", at: position)
            }
            if element == .void {
                throw error(.unsupported, "\(context) cannot have type 'void'", at: position)
            }
            return (element, count)
        }
        if case .structType = type {
            throw error(.unsupported, "Struct interface variables are not supported", at: position)
        }
        if type == .void {
            throw error(.unsupported, "\(context) cannot have type 'void'", at: position)
        }
        return (type, 1)
    }

    private func requirePublicType(_ type: ShaderType, at position: SourcePosition) throws -> ShaderValueType {
        guard let publicType = ShaderValueType(type: type) else {
            throw error(
                .unsupported,
                "Type '\(type.rawValue)' is not supported in shader interface declarations",
                at: position,
            )
        }
        return publicType
    }

    private mutating func registerGlobalName(_ declaration: GlobalDeclaration) throws {
        if globals[declaration.name] != nil || declaredNames.contains(declaration.name) {
            throw error(
                .type,
                "Identifier '\(declaration.name)' is already declared",
                at: declaration.namePosition,
            )
        }
        declaredNames.insert(declaration.name)
    }

    private mutating func registerFunctions() throws {
        for definition in program.functions {
            if definition.name == "main" {
                guard definition.body != nil else {
                    throw error(.parser, "Function 'main' must have a body", at: definition.namePosition)
                }
                guard definition.returnType == nil else {
                    throw error(.type, "Entry function 'main' must return void", at: definition.position)
                }
                guard definition.parameters.isEmpty else {
                    throw error(
                        .unsupported,
                        "Function parameters are not supported for 'main'",
                        at: definition.position,
                    )
                }
                if functionSignatures["main"] != nil {
                    throw error(.type, "Function 'main' is already declared", at: definition.namePosition)
                }
                functionSignatures["main"] = [
                    FunctionSignature(definition: definition, returnType: nil, parameters: [])
                ]
                declaredNames.insert("main")
                continue
            }
            if let returnType = definition.returnType {
                if returnType.isArray {
                    throw error(.unsupported, "Array return types are not supported", at: definition.position)
                }
                if returnType.isSampler {
                    throw error(.unsupported, "Sampler return types are not supported", at: definition.position)
                }
                try validateValueType(
                    returnType,
                    context: "Return type of '\(definition.name)'",
                    at: definition.position,
                )
            }
            var seenNames: Set<String> = []
            if definition.body != nil {
                for parameter in definition.parameters {
                    guard let name = parameter.name else {
                        throw error(.parser, "Expected parameter name", at: parameter.position)
                    }
                    if !seenNames.insert(name).inserted {
                        throw error(
                            .type,
                            "Parameter '\(name)' is already declared",
                            at: parameter.namePosition ?? parameter.position,
                        )
                    }
                    if parameter.type.isSampler {
                        throw error(.unsupported, "Sampler parameters are not supported", at: parameter.position)
                    }
                    try validateValueType(
                        parameter.type,
                        context: "Parameter '\(name)'",
                        at: parameter.namePosition ?? parameter.position,
                    )
                }
            }
            var overloads = functionSignatures[definition.name] ?? []
            let signature = FunctionSignature(
                definition: definition,
                returnType: definition.returnType,
                parameters: definition.parameters,
            )
            if let existingIndex = overloads.firstIndex(where: {
                $0.parameters.map(\.type) == definition.parameters.map(\.type)
            }) {
                let existing = overloads[existingIndex]
                if existing.definition.body == nil, definition.body != nil {
                    overloads[existingIndex] = signature
                } else if existing.definition.body != nil, definition.body != nil {
                    throw error(
                        .type,
                        "Function '\(definition.name)' is already declared",
                        at: definition.namePosition,
                    )
                } else if definition.body == nil {
                    return
                }
            } else {
                overloads.append(signature)
            }
            functionSignatures[definition.name] = overloads
            declaredNames.insert(definition.name)
        }

        try detectRecursion()
    }

    private func detectRecursion() throws {
        var edges: [String: [(String, SourcePosition)]] = [:]
        for definition in program.functions {
            guard let body = definition.body else { continue }
            var calls: [(String, SourcePosition)] = []
            collectCalls(in: body, into: &calls)
            edges[definition.name] = calls
        }
        var visiting: Set<String> = []
        var visited: Set<String> = []
        for definition in program.functions where definition.body != nil {
            try detectCycle(
                from: definition.name,
                edges: edges,
                visiting: &visiting,
                visited: &visited,
            )
        }
    }

    private func detectCycle(
        from name: String,
        edges: [String: [(String, SourcePosition)]],
        visiting: inout Set<String>,
        visited: inout Set<String>,
    ) throws {
        if visited.contains(name) { return }
        visiting.insert(name)
        for (callee, position) in edges[name] ?? [] {
            if callee == "main" {
                throw error(.unsupported, "Function 'main' cannot be called", at: position)
            }
            guard functionSignatures[callee] != nil else { continue }
            if visiting.contains(callee) {
                throw error(.unsupported, "Recursive function call to '\(callee)' is not supported", at: position)
            }
            try detectCycle(from: callee, edges: edges, visiting: &visiting, visited: &visited)
        }
        visiting.remove(name)
        visited.insert(name)
    }

    private func collectCalls(in statements: [Statement], into calls: inout [(String, SourcePosition)]) {
        for statement in statements {
            collectCalls(in: statement, into: &calls)
        }
    }

    private func collectCalls(in statement: Statement, into calls: inout [(String, SourcePosition)]) {
        switch statement {
        case .declaration(_, _, let initializer, _, _, _):
            if let initializer {
                collectCalls(in: initializer, into: &calls)
            }
        case .expression(let expression, _):
            collectCalls(in: expression, into: &calls)
        case .returnStatement(let value, _):
            if let value {
                collectCalls(in: value, into: &calls)
            }
        case .block(let body, _):
            collectCalls(in: body, into: &calls)
        case .conditional(let condition, let thenBranch, let elseBranch, _):
            collectCalls(in: condition, into: &calls)
            collectCalls(in: thenBranch, into: &calls)
            if let elseBranch {
                collectCalls(in: elseBranch, into: &calls)
            }
        case .forLoop(let initializer, let condition, let increment, let body, _):
            if let initializer {
                collectCalls(in: initializer, into: &calls)
            }
            if let condition {
                collectCalls(in: condition, into: &calls)
            }
            if let increment {
                collectCalls(in: increment, into: &calls)
            }
            collectCalls(in: body, into: &calls)
        case .whileLoop(let condition, let body, _):
            collectCalls(in: condition, into: &calls)
            collectCalls(in: body, into: &calls)
        case .doWhileLoop(let body, let condition, _):
            collectCalls(in: body, into: &calls)
            collectCalls(in: condition, into: &calls)
        case .switchStatement(let condition, let cases, _):
            collectCalls(in: condition, into: &calls)
            for switchCase in cases {
                if let label = switchCase.label {
                    collectCalls(in: label, into: &calls)
                }
                collectCalls(in: switchCase.statements, into: &calls)
            }
        case .discard, .breakStatement, .continueStatement, .empty:
            break
        }
    }

    private func collectCalls(in expression: Expr, into calls: inout [(String, SourcePosition)]) {
        switch expression.kind {
        case .floatLiteral, .intLiteral, .uintLiteral, .boolLiteral, .identifier, .initializerList:
            if case .initializerList(let elements) = expression.kind {
                for element in elements {
                    collectCalls(in: element, into: &calls)
                }
            }
        case .call(let name, let arguments):
            calls.append((name, expression.position))
            for argument in arguments {
                collectCalls(in: argument, into: &calls)
            }
        case .unary(_, let operand), .postfix(_, let operand):
            collectCalls(in: operand, into: &calls)
        case .binary(_, let left, let right):
            collectCalls(in: left, into: &calls)
            collectCalls(in: right, into: &calls)
        case .assign(_, let target, let value):
            collectCalls(in: target, into: &calls)
            collectCalls(in: value, into: &calls)
        case .ternary(let condition, let thenExpression, let elseExpression):
            collectCalls(in: condition, into: &calls)
            collectCalls(in: thenExpression, into: &calls)
            collectCalls(in: elseExpression, into: &calls)
        case .comma(let left, let right):
            collectCalls(in: left, into: &calls)
            collectCalls(in: right, into: &calls)
        case .member(let base, _):
            collectCalls(in: base, into: &calls)
        case .index(let base, let index):
            collectCalls(in: base, into: &calls)
            collectCalls(in: index, into: &calls)
        case .arrayConstructor(_, _, let arguments):
            for argument in arguments {
                collectCalls(in: argument, into: &calls)
            }
        }
    }

    private mutating func checkStatement(
        _ statement: Statement,
        scopes: inout [[String: VariableInfo]],
    ) throws -> TypedStatement {
        switch statement {
        case .declaration(let type, let name, let initializer, let isConst, let typePosition, let namePosition):
            if type.isSampler {
                throw error(
                    .unsupported,
                    "Type '\(type.rawValue)' is not supported as a local variable",
                    at: typePosition,
                )
            }
            if type == .void {
                throw error(.type, "Variable '\(name)' cannot have type 'void'", at: typePosition)
            }
            if case .array(let element, let count) = type {
                if count <= 0 {
                    throw error(.type, "Array '\(name)' size must be positive", at: typePosition)
                }
                if element.isSampler {
                    throw error(.unsupported, "Sampler arrays are not supported", at: typePosition)
                }
            }
            let existing = scopes[scopes.count - 1][name] != nil || globals[name] != nil
            if existing {
                throw error(.type, "Variable '\(name)' is already declared", at: namePosition)
            }
            var typedInitializer: TypedExpr?
            if let initializer {
                if type.isArray, case .initializerList(let elements) = initializer.kind {
                    typedInitializer = try checkArrayInitializerInScopes(
                        elements: elements,
                        type: type,
                        context: "Cannot initialize '\(name)'",
                        at: initializer.position,
                        scopes: scopes,
                    )
                } else if case .initializerList = initializer.kind {
                    throw error(
                        .type,
                        "Initializer list is only valid for array declarations",
                        at: initializer.position,
                    )
                } else {
                    let value = try checkExpr(initializer, scopes: scopes)
                    typedInitializer = try convert(
                        value,
                        to: type,
                        context: "Cannot initialize '\(name)'",
                        at: initializer.position,
                    )
                }
            }
            scopes[scopes.count - 1][name] = VariableInfo(type: type, isConst: isConst)
            declaredNames.insert(name)
            return .declaration(name: name, type: type, initializer: typedInitializer, isConst: isConst)

        case .expression(let expression, _):
            let typed = try checkExpr(expression, scopes: scopes)
            return .expression(typed)

        case .returnStatement(let valueExpr, let position):
            if let valueExpr {
                let value = try checkExpr(valueExpr, scopes: scopes)
                if let returnType = currentReturnType {
                    let converted = try convert(
                        value,
                        to: returnType,
                        context: "Cannot return from '\(currentFunctionName)'",
                        at: valueExpr.position,
                    )
                    return .returnStatement(value: converted)
                }
                if currentIsMain {
                    throw error(
                        .type,
                        "Void function 'main' cannot return a value of type '\(value.type.rawValue)'",
                        at: position,
                    )
                }
                throw error(
                    .type,
                    "Void function '\(currentFunctionName)' cannot return a value of type '\(value.type.rawValue)'",
                    at: position,
                )
            }
            if let returnType = currentReturnType, !returnType.isVoid, !currentIsMain {
                throw error(
                    .type,
                    "Non-void function '\(currentFunctionName)' must return a value",
                    at: position,
                )
            }
            return .returnStatement(value: nil)

        case .block(let statements, _):
            scopes.append([:])
            var typedStatements: [TypedStatement] = []
            for inner in statements {
                typedStatements.append(try checkStatement(inner, scopes: &scopes))
            }
            scopes.removeLast()
            return .block(typedStatements)

        case .conditional(let conditionExpr, let thenBranch, let elseBranch, _):
            let condition = try checkExpr(conditionExpr, scopes: scopes)
            guard condition.type == .bool else {
                throw error(
                    .type,
                    "Condition of 'if' must be a bool, found '\(condition.type.rawValue)'",
                    at: conditionExpr.position,
                )
            }
            let typedThen = try checkStatement(thenBranch, scopes: &scopes)
            var typedElse: TypedStatement?
            if let elseBranch {
                typedElse = try checkStatement(elseBranch, scopes: &scopes)
            }
            return .conditional(
                condition: condition,
                thenBranch: typedThen,
                elseBranch: typedElse,
            )

        case .discard(let position):
            guard stage == .fragment else {
                throw error(.type, "discard is only valid in fragment shaders", at: position)
            }
            return .discard

        case .breakStatement(let position):
            guard loopDepth > 0 || switchDepth > 0 else {
                throw error(.type, "break is only valid inside a loop or switch", at: position)
            }
            return .breakStatement

        case .continueStatement(let position):
            guard loopDepth > 0 else {
                throw error(.type, "continue is only valid inside a loop", at: position)
            }
            return .continueStatement

        case .forLoop(let initializer, let condition, let increment, let body, _):
            scopes.append([:])
            loopDepth += 1
            var typedInitializer: TypedStatement?
            if let initializer {
                typedInitializer = try checkStatement(initializer, scopes: &scopes)
            }
            var typedCondition: TypedExpr?
            if let condition {
                let checked = try checkExpr(condition, scopes: scopes)
                guard checked.type == .bool else {
                    throw error(
                        .type,
                        "Condition of 'for' must be a bool, found '\(checked.type.rawValue)'",
                        at: condition.position,
                    )
                }
                typedCondition = checked
            }
            var typedIncrement: TypedExpr?
            if let increment {
                typedIncrement = try checkExpr(increment, scopes: scopes)
            }
            let typedBody = try checkStatement(body, scopes: &scopes)
            loopDepth -= 1
            scopes.removeLast()
            return .forLoop(
                initializer: typedInitializer,
                condition: typedCondition,
                increment: typedIncrement,
                body: typedBody,
            )

        case .whileLoop(let conditionExpr, let body, _):
            let condition = try checkExpr(conditionExpr, scopes: scopes)
            guard condition.type == .bool else {
                throw error(
                    .type,
                    "Condition of 'while' must be a bool, found '\(condition.type.rawValue)'",
                    at: conditionExpr.position,
                )
            }
            loopDepth += 1
            let typedBody = try checkStatement(body, scopes: &scopes)
            loopDepth -= 1
            return .whileLoop(condition: condition, body: typedBody)

        case .doWhileLoop(let body, let conditionExpr, _):
            loopDepth += 1
            let typedBody = try checkStatement(body, scopes: &scopes)
            loopDepth -= 1
            let condition = try checkExpr(conditionExpr, scopes: scopes)
            guard condition.type == .bool else {
                throw error(
                    .type,
                    "Condition of 'do' must be a bool, found '\(condition.type.rawValue)'",
                    at: conditionExpr.position,
                )
            }
            return .doWhileLoop(body: typedBody, condition: condition)

        case .switchStatement(let conditionExpr, let cases, _):
            let condition = try checkExpr(conditionExpr, scopes: scopes)
            guard condition.type == .int || condition.type == .uint else {
                throw error(
                    .type,
                    "Switch condition must be an int or uint, found '\(condition.type.rawValue)'",
                    at: conditionExpr.position,
                )
            }
            var seenDefault = false
            switchDepth += 1
            scopes.append([:])
            var typedCases: [TypedSwitchCase] = []
            for switchCase in cases {
                var label: TypedExpr?
                if let labelExpr = switchCase.label {
                    let value = try constantSwitchLabel(labelExpr, conditionType: condition.type)
                    label = value
                } else {
                    if seenDefault {
                        throw error(.type, "Duplicate 'default' label in switch", at: switchCase.position)
                    }
                    seenDefault = true
                }
                var typedStatements: [TypedStatement] = []
                for inner in switchCase.statements {
                    typedStatements.append(try checkStatement(inner, scopes: &scopes))
                }
                typedCases.append(TypedSwitchCase(label: label, statements: typedStatements))
            }
            scopes.removeLast()
            switchDepth -= 1
            return .switchStatement(condition: condition, cases: typedCases)

        case .empty:
            return .empty
        }
    }

    private func constantSwitchLabel(_ expr: Expr, conditionType: ShaderType) throws -> TypedExpr {
        let value = try evaluateConstantInteger(expr)
        let literal: String
        if conditionType == .uint {
            literal = value < 0 ? "\(value)" : "\(value)u"
            return TypedExpr(
                type: .int,
                kind: .intLiteral(literal),
                position: expr.position,
            )
        }
        literal = "\(value)"
        return TypedExpr(type: .int, kind: .intLiteral(literal), position: expr.position)
    }

    private func evaluateConstantInteger(_ expr: Expr) throws -> Int {
        switch expr.kind {
        case .intLiteral(let raw), .uintLiteral(let raw):
            var text = raw
            if text.hasPrefix("0x") || text.hasPrefix("0X") {
                let digits = String(text.dropFirst(2))
                guard let value = Int(digits, radix: 16) else {
                    throw error(.type, "Invalid integer literal '\(raw)'", at: expr.position)
                }
                return value
            }
            if text.hasSuffix("u") || text.hasSuffix("U") {
                text.removeLast()
            }
            guard let value = Int(text) else {
                throw error(.type, "Invalid integer literal '\(raw)'", at: expr.position)
            }
            return value
        case .unary(let op, let operand):
            let value = try evaluateConstantInteger(operand)
            switch op {
            case .negate: return -value
            case .plus: return value
            case .bitwiseNot: return ~value
            default:
                throw error(.unsupported, "Case label must be a constant integer expression", at: expr.position)
            }
        case .binary(let op, let left, let right):
            let leftValue = try evaluateConstantInteger(left)
            let rightValue = try evaluateConstantInteger(right)
            switch op {
            case .add: return leftValue + rightValue
            case .subtract: return leftValue - rightValue
            case .multiply: return leftValue * rightValue
            case .divide:
                guard rightValue != 0 else {
                    throw error(.type, "Division by zero in constant expression", at: expr.position)
                }
                return leftValue / rightValue
            case .modulo:
                guard rightValue != 0 else {
                    throw error(.type, "Division by zero in constant expression", at: expr.position)
                }
                return leftValue % rightValue
            case .shiftLeft: return leftValue << rightValue
            case .shiftRight: return leftValue >> rightValue
            case .bitwiseAnd: return leftValue & rightValue
            case .bitwiseXor: return leftValue ^ rightValue
            case .bitwiseOr: return leftValue | rightValue
            default:
                throw error(.unsupported, "Case label must be a constant integer expression", at: expr.position)
            }
        default:
            throw error(.unsupported, "Case label must be a constant integer expression", at: expr.position)
        }
    }

    private mutating func checkArrayInitializerInScopes(
        elements: [Expr],
        type: ShaderType,
        context: String,
        at position: SourcePosition,
        scopes: [[String: VariableInfo]],
    ) throws -> TypedExpr {
        guard case .array(let elementType, let count) = type else {
            throw error(.type, "\(context): expected array type", at: position)
        }
        guard elements.count == count else {
            throw error(
                .type,
                "\(context): expected \(count) array elements, found \(elements.count)",
                at: position,
            )
        }
        var typed: [TypedExpr] = []
        for element in elements {
            let value = try checkExpr(element, scopes: scopes)
            typed.append(
                try convert(
                    value,
                    to: elementType,
                    context: "\(context) element",
                    at: element.position,
                )
            )
        }
        return TypedExpr(
            type: type,
            kind: .arrayConstructor(elementType: elementType, count: count, arguments: typed),
            position: position,
        )
    }

    private mutating func checkExpr(
        _ expr: Expr,
        scopes: [[String: VariableInfo]],
    ) throws -> TypedExpr {
        switch expr.kind {
        case .floatLiteral(let raw):
            return TypedExpr(
                type: .float,
                kind: .floatLiteral(normalizeFloatLiteral(raw)),
                position: expr.position,
            )

        case .intLiteral(let raw):
            return TypedExpr(type: .int, kind: .intLiteral(raw), position: expr.position)

        case .uintLiteral(let raw):
            return TypedExpr(type: .uint, kind: .uintLiteral(raw), position: expr.position)

        case .boolLiteral(let value):
            return TypedExpr(type: .bool, kind: .boolLiteral(value), position: expr.position)

        case .identifier(let name):
            if let variable = variableInfo(name, in: scopes) {
                return TypedExpr(type: variable.type, kind: .variable(name), position: expr.position)
            }
            if let global = globals[name] {
                switch global.kind {
                case .uniform:
                    if global.type.isSampler {
                        throw error(
                            .unsupported,
                            "Sampler '\(name)' cannot be used in expressions",
                            at: expr.position,
                        )
                    }
                    return TypedExpr(type: global.type, kind: .uniform(name), position: expr.position)
                case .attribute:
                    return TypedExpr(type: global.type, kind: .attribute(name), position: expr.position)
                case .varying:
                    return TypedExpr(type: global.type, kind: .varying(name), position: expr.position)
                case .constant:
                    return TypedExpr(type: global.type, kind: .variable(name), position: expr.position)
                case .fragmentOutput:
                    throw error(
                        .type,
                        "Output '\(name)' can only be used as an assignment target",
                        at: expr.position,
                    )
                }
            }
            if name == "gl_FragColor" || name == "gl_Position" {
                guard name == "gl_FragColor" ? stage == .fragment : stage == .vertex else {
                    throw error(
                        .type,
                        "\(name) is only valid in \(name == "gl_FragColor" ? "fragment" : "vertex") shaders",
                        at: expr.position,
                    )
                }
                return TypedExpr(type: .vec4, kind: .builtinOutput(name), position: expr.position)
            }
            if name == "gl_FragData" {
                throw error(
                    .type,
                    "Output '\(name)' can only be used as an assignment target",
                    at: expr.position,
                )
            }
            if name == "gl_FragCoord" || name == "gl_FrontFacing" || name == "gl_PointCoord" {
                throw error(.unsupported, "'\(name)' is not supported", at: expr.position)
            }
            throw error(.type, "Unknown identifier '\(name)'", at: expr.position)

        case .call(let name, let arguments):
            return try checkCall(
                name,
                arguments: arguments,
                position: expr.position,
                scopes: scopes,
            )

        case .unary(let op, let operandExpr):
            return try checkUnary(op, operand: operandExpr, prefix: true, scopes: scopes, position: expr.position)

        case .postfix(let op, let operandExpr):
            guard op == .increment || op == .decrement else {
                throw error(.parser, "Invalid postfix operator '\(op.rawValue)'", at: expr.position)
            }
            return try checkUnary(op, operand: operandExpr, prefix: false, scopes: scopes, position: expr.position)

        case .binary(let op, let leftExpr, let rightExpr):
            let left = try checkExpr(leftExpr, scopes: scopes)
            let right = try checkExpr(rightExpr, scopes: scopes)
            return try checkBinary(op, left: left, right: right, at: expr.position)

        case .assign(let op, let targetExpr, let valueExpr):
            let (target, targetType) = try checkLValue(targetExpr, scopes: scopes)
            let value = try checkExpr(
                valueExpr,
                scopes: scopes,
            )
            let valueExpression: TypedExpr
            if let binaryOp = op.binaryOperator {
                let syntheticLeft = TypedExpr(
                    type: targetType,
                    kind: .lvalue(target),
                    position: targetExpr.position,
                )
                let combined = try checkBinary(binaryOp, left: syntheticLeft, right: value, at: expr.position)
                let assignmentContext = "Cannot assign to '\(targetAssignName(targetExpr, target))'"
                if case .binary(_, let binaryLeft, let binaryRight) = combined.kind,
                    case .lvalue = binaryLeft.kind
                {
                    valueExpression = try convert(
                        binaryRight,
                        to: targetType,
                        context: assignmentContext,
                        at: valueExpr.position,
                    )
                } else {
                    valueExpression = try convert(
                        combined,
                        to: targetType,
                        context: assignmentContext,
                        at: valueExpr.position,
                    )
                }
            } else if targetType == .vec4, let displayName = outputDisplayName(target) {
                guard value.type == .vec4 else {
                    let prefix = displayName == "gl_FragData[0]" ? "Assignment to \(displayName)" : displayName
                    throw error(
                        .type,
                        "\(prefix) requires a vec4 value, found '\(value.type.rawValue)'",
                        at: valueExpr.position,
                    )
                }
                valueExpression = value
            } else {
                valueExpression = try convert(
                    value,
                    to: targetType,
                    context: "Cannot assign to '\(targetAssignName(targetExpr, target))'",
                    at: valueExpr.position,
                )
            }
            if isOutputTarget(target) {
                assignedOutput = true
            }
            return TypedExpr(
                type: targetType,
                kind: .assign(op, target, valueExpression),
                position: expr.position,
            )

        case .ternary(let conditionExpr, let thenExpr, let elseExpr):
            let condition = try checkExpr(conditionExpr, scopes: scopes)
            guard condition.type == .bool else {
                throw error(
                    .type,
                    "Condition of '?:' must be a bool, found '\(condition.type.rawValue)'",
                    at: conditionExpr.position,
                )
            }
            let thenValue = try checkExpr(thenExpr, scopes: scopes)
            let elseValue = try checkExpr(elseExpr, scopes: scopes)
            let (resultType, convertedThen, convertedElse) = try unifyTernary(
                thenValue,
                elseValue,
                at: expr.position,
            )
            return TypedExpr(
                type: resultType,
                kind: .ternary(condition, convertedThen, convertedElse),
                position: expr.position,
            )

        case .comma(let leftExpr, let rightExpr):
            let left = try checkExpr(leftExpr, scopes: scopes)
            let right = try checkExpr(rightExpr, scopes: scopes)
            return TypedExpr(type: right.type, kind: .comma(left, right), position: expr.position)

        case .member(let baseExpr, let component):
            let base = try checkExpr(baseExpr, scopes: scopes)
            if case .structType(let name) = base.type {
                guard let definition = structs[name],
                    let field = definition.fields.first(where: { $0.name == component })
                else {
                    throw error(
                        .type,
                        "Struct '\(name)' has no field '\(component)'",
                        at: expr.position,
                    )
                }
                return TypedExpr(type: field.type, kind: .member(base, component), position: expr.position)
            }
            guard base.type.isVector else {
                throw error(
                    .type,
                    "Swizzle '.\(component)' requires a vector operand, found '\(base.type.rawValue)'",
                    at: expr.position,
                )
            }
            let resultType = try swizzleType(component, baseType: base.type, at: expr.position)
            return TypedExpr(type: resultType, kind: .member(base, component), position: expr.position)

        case .index(let baseExpr, let indexExpr):
            let base = try checkExpr(baseExpr, scopes: scopes)
            let index = try checkExpr(indexExpr, scopes: scopes)
            switch base.type {
            case .array(let elementType, _):
                guard index.type == .int || index.type == .uint else {
                    throw error(
                        .type,
                        "Array index must be an int, found '\(index.type.rawValue)'",
                        at: indexExpr.position,
                    )
                }
                return TypedExpr(type: elementType, kind: .index(base, index), position: expr.position)
            case _ where base.type.isVector:
                guard index.type == .int || index.type == .uint else {
                    throw error(
                        .type,
                        "Vector index must be an int, found '\(index.type.rawValue)'",
                        at: indexExpr.position,
                    )
                }
                guard let scalar = base.type.scalarElementType else {
                    throw error(.type, "Indexing requires a vector operand", at: expr.position)
                }
                return TypedExpr(type: scalar, kind: .index(base, index), position: expr.position)
            case _ where base.type.isMatrix:
                guard index.type == .int || index.type == .uint else {
                    throw error(
                        .type,
                        "Matrix index must be an int, found '\(index.type.rawValue)'",
                        at: indexExpr.position,
                    )
                }
                guard let dimensions = base.type.matrixDimensions,
                    let columnType = ShaderType.vectorType(componentCount: dimensions.rows, scalar: .float)
                else {
                    throw error(.type, "Indexing requires a matrix operand", at: expr.position)
                }
                return TypedExpr(type: columnType, kind: .index(base, index), position: expr.position)
            default:
                throw error(
                    .type,
                    "Indexing requires a vector, matrix, or array operand, found '\(base.type.rawValue)'",
                    at: expr.position,
                )
            }

        case .arrayConstructor(let elementType, let size, let arguments):
            try validateValueType(elementType, context: "Array constructor", at: expr.position)
            let resolvedSize: Int
            if let size {
                resolvedSize = size
            } else {
                resolvedSize = arguments.count
            }
            guard resolvedSize > 0 else {
                throw error(.type, "Array constructor size must be positive", at: expr.position)
            }
            guard arguments.count == resolvedSize else {
                throw error(
                    .type,
                    "Array constructor expects \(resolvedSize) elements, found \(arguments.count)",
                    at: expr.position,
                )
            }
            var typedArguments: [TypedExpr] = []
            for argument in arguments {
                let value = try checkExpr(argument, scopes: scopes)
                typedArguments.append(
                    try convert(
                        value,
                        to: elementType,
                        context: "Array constructor element",
                        at: argument.position,
                    )
                )
            }
            return TypedExpr(
                type: .array(elementType, resolvedSize),
                kind: .arrayConstructor(
                    elementType: elementType,
                    count: resolvedSize,
                    arguments: typedArguments,
                ),
                position: expr.position,
            )

        case .initializerList:
            throw error(.type, "Initializer list is only valid in a variable declaration", at: expr.position)
        }
    }

    private mutating func checkUnary(
        _ op: UnaryOperator,
        operand: Expr,
        prefix: Bool,
        scopes: [[String: VariableInfo]],
        position: SourcePosition,
    ) throws -> TypedExpr {
        if op == .increment || op == .decrement {
            let (target, targetType) = try checkLValue(operand, scopes: scopes)
            guard targetType.isScalarNumeric || targetType.isVector else {
                throw error(
                    .type,
                    "Operator '\(op.rawValue)' requires a numeric operand, found '\(targetType.rawValue)'",
                    at: position,
                )
            }
            return TypedExpr(
                type: targetType,
                kind: .update(op, target, prefix: prefix),
                position: position,
            )
        }
        let value = try checkExpr(operand, scopes: scopes)
        switch op {
        case .logicalNot:
            guard value.type == .bool else {
                throw error(
                    .type,
                    "Operator '!' requires a bool operand, found '\(value.type.rawValue)'",
                    at: position,
                )
            }
            return TypedExpr(type: .bool, kind: .unary(op, value), position: position)
        case .bitwiseNot:
            guard value.type.isInteger else {
                throw error(
                    .type,
                    "Operator '~' requires an integer operand, found '\(value.type.rawValue)'",
                    at: position,
                )
            }
            return TypedExpr(type: value.type, kind: .unary(op, value), position: position)
        case .negate:
            guard value.type.isScalarNumeric || value.type.isVector || value.type.isMatrix else {
                throw error(
                    .type,
                    "Operator '-' requires a numeric operand, found '\(value.type.rawValue)'",
                    at: position,
                )
            }
            return TypedExpr(type: value.type, kind: .unary(op, value), position: position)
        case .plus:
            guard value.type.isScalarNumeric || value.type.isVector || value.type.isMatrix else {
                throw error(
                    .type,
                    "Operator '+' requires a numeric operand, found '\(value.type.rawValue)'",
                    at: position,
                )
            }
            return value
        case .increment, .decrement:
            throw error(.parser, "Invalid unary operator", at: position)
        }
    }

    private mutating func checkLValue(
        _ expr: Expr,
        scopes: [[String: VariableInfo]],
    ) throws -> (TypedTarget, ShaderType) {
        switch expr.kind {
        case .identifier(let name):
            if let variable = variableInfo(name, in: scopes) {
                if variable.isConst {
                    throw error(.type, "Cannot assign to constant '\(name)'", at: expr.position)
                }
                return (.variable(name), variable.type)
            }
            if let global = globals[name] {
                switch global.kind {
                case .uniform:
                    throw error(.type, "Uniform '\(name)' is read-only", at: expr.position)
                case .attribute:
                    throw error(.type, "Attribute '\(name)' is read-only", at: expr.position)
                case .varying:
                    guard stage == .vertex else {
                        throw error(
                            .type,
                            "Varying '\(name)' is only writable in vertex shaders",
                            at: expr.position,
                        )
                    }
                    return (.varyingOutput(name), global.type)
                case .constant:
                    throw error(.type, "Cannot assign to constant '\(name)'", at: expr.position)
                case .fragmentOutput:
                    return (.fragmentOutput(name), .vec4)
                }
            }
            switch name {
            case "gl_FragColor":
                guard stage == .fragment else {
                    throw error(.type, "gl_FragColor is only valid in fragment shaders", at: expr.position)
                }
                return (.fragmentOutput(name), .vec4)
            case "gl_Position":
                guard stage == .vertex else {
                    throw error(.type, "gl_Position is only valid in vertex shaders", at: expr.position)
                }
                return (.position, .vec4)
            case "gl_FragData":
                if stage != .fragment {
                    throw error(.type, "gl_FragData is only valid in fragment shaders", at: expr.position)
                }
                throw error(.type, "gl_FragData requires an index such as gl_FragData[0]", at: expr.position)
            default:
                throw error(.type, "Unknown identifier '\(name)'", at: expr.position)
            }

        case .index(let baseExpr, let indexExpr):
            if case .identifier(let name) = baseExpr.kind {
                if name == "gl_FragData" {
                    guard stage == .fragment else {
                        throw error(.type, "gl_FragData is only valid in fragment shaders", at: baseExpr.position)
                    }
                    let index = try checkExpr(indexExpr, scopes: scopes)
                    guard index.type == .int || index.type == .uint else {
                        throw error(
                            .type,
                            "Index of gl_FragData must be an int, found '\(index.type.rawValue)'",
                            at: indexExpr.position,
                        )
                    }
                    guard case .intLiteral(let raw) = index.kind, raw == "0" else {
                        throw error(.unsupported, "Only gl_FragData[0] is supported", at: indexExpr.position)
                    }
                    return (.fragmentOutput("gl_FragData[0]"), .vec4)
                }
                if name == "gl_FragColor" || name == "gl_Position" {
                    throw error(.type, "Output '\(name)' cannot be indexed", at: baseExpr.position)
                }
            }
            let (baseTarget, baseType) = try checkLValue(baseExpr, scopes: scopes)
            let index = try checkExpr(indexExpr, scopes: scopes)
            switch baseType {
            case .array(let elementType, _):
                guard index.type == .int || index.type == .uint else {
                    throw error(
                        .type,
                        "Array index must be an int, found '\(index.type.rawValue)'",
                        at: indexExpr.position,
                    )
                }
                return (.index(baseTarget, index), elementType)
            case _ where baseType.isVector:
                guard index.type == .int || index.type == .uint else {
                    throw error(
                        .type,
                        "Vector index must be an int, found '\(index.type.rawValue)'",
                        at: indexExpr.position,
                    )
                }
                guard let scalar = baseType.scalarElementType else {
                    throw error(.type, "Indexing requires a vector operand", at: expr.position)
                }
                return (.index(baseTarget, index), scalar)
            case _ where baseType.isMatrix:
                guard index.type == .int || index.type == .uint else {
                    throw error(
                        .type,
                        "Matrix index must be an int, found '\(index.type.rawValue)'",
                        at: indexExpr.position,
                    )
                }
                guard let dimensions = baseType.matrixDimensions,
                    let columnType = ShaderType.vectorType(componentCount: dimensions.rows, scalar: .float)
                else {
                    throw error(.type, "Indexing requires a matrix operand", at: expr.position)
                }
                return (.index(baseTarget, index), columnType)
            default:
                throw error(
                    .type,
                    "Indexing requires a vector, matrix, or array operand, found '\(baseType.rawValue)'",
                    at: expr.position,
                )
            }

        case .member(let baseExpr, let component):
            let (baseTarget, baseType) = try checkLValue(baseExpr, scopes: scopes)
            if case .structType(let name) = baseType {
                guard let definition = structs[name],
                    let field = definition.fields.first(where: { $0.name == component })
                else {
                    throw error(
                        .type,
                        "Struct '\(name)' has no field '\(component)'",
                        at: expr.position,
                    )
                }
                return (.member(baseTarget, component), field.type)
            }
            guard baseType.isVector else {
                throw error(
                    .type,
                    "Swizzle '.\(component)' requires a vector operand, found '\(baseType.rawValue)'",
                    at: expr.position,
                )
            }
            if component.count > 1 {
                let characters = Array(component)
                if Set(characters).count != characters.count {
                    throw error(
                        .type,
                        "Swizzle '.\(component)' cannot be assigned because it repeats a component",
                        at: expr.position,
                    )
                }
            }
            let resultType = try swizzleType(component, baseType: baseType, at: expr.position)
            return (.member(baseTarget, component), resultType)

        default:
            throw error(.type, "Invalid assignment target", at: expr.position)
        }
    }

    private func targetAssignName(_ targetExpr: Expr, _ target: TypedTarget) -> String {
        switch target {
        case .variable(let name):
            return name
        case .fragmentOutput(let name):
            return name
        case .position:
            return "gl_Position"
        case .varyingOutput(let name):
            return name
        default:
            if case .identifier(let name) = targetExpr.kind {
                return name
            }
            return "assignment target"
        }
    }

    private func outputDisplayName(_ target: TypedTarget) -> String? {
        switch target {
        case .fragmentOutput(let name):
            return name
        case .position:
            return "gl_Position"
        default:
            return nil
        }
    }

    private func isOutputTarget(_ target: TypedTarget) -> Bool {
        switch target {
        case .fragmentOutput, .position:
            return true
        case .member(let base, _), .index(let base, _):
            return isOutputTarget(base)
        case .variable, .varyingOutput:
            return false
        }
    }

    private func variableInfo(_ name: String, in scopes: [[String: VariableInfo]]) -> VariableInfo? {
        for scope in scopes.reversed() {
            if let variable = scope[name] {
                return variable
            }
        }
        return nil
    }

    private func checkBinary(
        _ op: BinaryOperator,
        left: TypedExpr,
        right: TypedExpr,
        at position: SourcePosition,
    ) throws -> TypedExpr {
        switch op {
        case .logicalAnd, .logicalOr:
            guard left.type == .bool, right.type == .bool else {
                throw error(
                    .type,
                    "Operator '\(op.rawValue)' requires bool operands, found '\(left.type.rawValue)' and '\(right.type.rawValue)'",
                    at: position,
                )
            }
            return TypedExpr(type: .bool, kind: .binary(op, left, right), position: position)

        case .add, .subtract, .multiply, .divide:
            return try checkArithmetic(op, left: left, right: right, at: position)

        case .modulo, .bitwiseAnd, .bitwiseXor, .bitwiseOr:
            return try checkIntegerBinary(op, left: left, right: right, at: position)

        case .shiftLeft, .shiftRight:
            guard left.type.isInteger else {
                throw error(
                    .type,
                    "Operator '\(op.rawValue)' requires an integer left operand, found '\(left.type.rawValue)'",
                    at: position,
                )
            }
            guard right.type.isInteger else {
                throw error(
                    .type,
                    "Operator '\(op.rawValue)' requires an integer right operand, found '\(right.type.rawValue)'",
                    at: position,
                )
            }
            if left.type.isVector, !right.type.isVector {
                let scalar = left.type.scalarElementType ?? .int
                let converted = try convert(
                    right,
                    to: scalar,
                    context: "Operator '\(op.rawValue)'",
                    at: right.position,
                )
                let broadcast = TypedExpr(
                    type: left.type,
                    kind: .broadcast(converted, to: left.type),
                    position: right.position,
                )
                return TypedExpr(type: left.type, kind: .binary(op, left, broadcast), position: position)
            }
            if left.type.isVector, right.type.isVector, left.type != right.type {
                throw error(
                    .type,
                    "Operator '\(op.rawValue)' requires operands of the same type, found '\(left.type.rawValue)' and '\(right.type.rawValue)'",
                    at: position,
                )
            }
            if left.type != right.type, !left.type.isVector, !right.type.isVector {
                throw error(
                    .type,
                    "Operator '\(op.rawValue)' requires operands of the same type, found '\(left.type.rawValue)' and '\(right.type.rawValue)'",
                    at: position,
                )
            }
            return TypedExpr(type: left.type, kind: .binary(op, left, right), position: position)

        case .equal, .notEqual:
            if left.type == .bool, right.type == .bool {
                return TypedExpr(type: .bool, kind: .binary(op, left, right), position: position)
            }
            if left.type.isScalarNumeric, right.type.isScalarNumeric {
                let convertedLeft = convertToFloat(left)
                let convertedRight = convertToFloat(right)
                return TypedExpr(
                    type: .bool,
                    kind: .binary(op, convertedLeft, convertedRight),
                    position: position,
                )
            }
            if left.type.isVector, right.type.isVector {
                if left.type != right.type {
                    throw error(
                        .type,
                        "Operator '\(op.rawValue)' requires operands of the same type, found '\(left.type.rawValue)' and '\(right.type.rawValue)'",
                        at: position,
                    )
                }
                return TypedExpr(type: .bool, kind: .binary(op, left, right), position: position)
            }
            throw error(
                .type,
                "Operator '\(op.rawValue)' requires matching scalar operands, found '\(left.type.rawValue)' and '\(right.type.rawValue)'",
                at: position,
            )

        case .less, .greater, .lessEqual, .greaterEqual:
            guard left.type.isScalarNumeric, right.type.isScalarNumeric else {
                throw error(
                    .type,
                    "Operator '\(op.rawValue)' requires scalar numeric operands, found '\(left.type.rawValue)' and '\(right.type.rawValue)'",
                    at: position,
                )
            }
            let convertedLeft = convertToFloat(left)
            let convertedRight = convertToFloat(right)
            return TypedExpr(
                type: .bool,
                kind: .binary(op, convertedLeft, convertedRight),
                position: position,
            )
        }
    }

    private func checkIntegerBinary(
        _ op: BinaryOperator,
        left: TypedExpr,
        right: TypedExpr,
        at position: SourcePosition,
    ) throws -> TypedExpr {
        guard left.type.isInteger, right.type.isInteger else {
            throw error(
                .type,
                "Operator '\(op.rawValue)' requires integer operands, found '\(left.type.rawValue)' and '\(right.type.rawValue)'",
                at: position,
            )
        }
        if left.type.isVector, right.type.isVector {
            guard left.type == right.type else {
                throw error(
                    .type,
                    "Operator '\(op.rawValue)' requires operands of the same type, found '\(left.type.rawValue)' and '\(right.type.rawValue)'",
                    at: position,
                )
            }
            return TypedExpr(type: left.type, kind: .binary(op, left, right), position: position)
        }
        if left.type.isVector, !right.type.isVector {
            let scalarType = left.type.scalarElementType ?? .int
            let converted = try convert(
                right,
                to: scalarType,
                context: "Operator '\(op.rawValue)'",
                at: right.position,
            )
            let broadcast = TypedExpr(
                type: left.type,
                kind: .broadcast(converted, to: left.type),
                position: right.position,
            )
            return TypedExpr(type: left.type, kind: .binary(op, left, broadcast), position: position)
        }
        if !left.type.isVector, right.type.isVector {
            let scalarType = right.type.scalarElementType ?? .int
            let converted = try convert(
                left,
                to: scalarType,
                context: "Operator '\(op.rawValue)'",
                at: left.position,
            )
            let broadcast = TypedExpr(
                type: right.type,
                kind: .broadcast(converted, to: right.type),
                position: left.position,
            )
            return TypedExpr(type: right.type, kind: .binary(op, broadcast, right), position: position)
        }
        guard left.type == right.type else {
            throw error(
                .type,
                "Operator '\(op.rawValue)' requires operands of the same type, found '\(left.type.rawValue)' and '\(right.type.rawValue)'",
                at: position,
            )
        }
        return TypedExpr(type: left.type, kind: .binary(op, left, right), position: position)
    }

    private func checkArithmetic(
        _ op: BinaryOperator,
        left: TypedExpr,
        right: TypedExpr,
        at position: SourcePosition,
    ) throws -> TypedExpr {
        if left.type.isMatrix || right.type.isMatrix {
            return try checkMatrixArithmetic(op, left: left, right: right, at: position)
        }
        if left.type == .int, right.type == .int {
            return TypedExpr(type: .int, kind: .binary(op, left, right), position: position)
        }
        if left.type == .uint, right.type == .uint {
            return TypedExpr(type: .uint, kind: .binary(op, left, right), position: position)
        }
        if left.type.isScalarNumeric, right.type.isScalarNumeric {
            let convertedLeft = convertToFloat(left)
            let convertedRight = convertToFloat(right)
            return TypedExpr(type: .float, kind: .binary(op, convertedLeft, convertedRight), position: position)
        }
        if left.type.isVector, right.type.isVector {
            guard left.type == right.type else {
                throw error(
                    .type,
                    "Operator '\(op.rawValue)' requires operands of the same type, found '\(left.type.rawValue)' and '\(right.type.rawValue)'",
                    at: position,
                )
            }
            return TypedExpr(type: left.type, kind: .binary(op, left, right), position: position)
        }
        if left.type.isVector, right.type.isScalarNumeric {
            guard let scalarType = left.type.scalarElementType else {
                throw error(
                    .type,
                    "Operator '\(op.rawValue)' cannot be applied to '\(left.type.rawValue)' and '\(right.type.rawValue)'",
                    at: position,
                )
            }
            let scalar: TypedExpr
            if scalarType == .float {
                scalar = convertToFloat(right)
            } else {
                scalar = try convert(
                    right,
                    to: scalarType,
                    context: "Operator '\(op.rawValue)'",
                    at: right.position,
                )
            }
            let vector = TypedExpr(type: left.type, kind: .broadcast(scalar, to: left.type), position: right.position)
            return TypedExpr(type: left.type, kind: .binary(op, left, vector), position: position)
        }
        if left.type.isScalarNumeric, right.type.isVector {
            guard let scalarType = right.type.scalarElementType else {
                throw error(
                    .type,
                    "Operator '\(op.rawValue)' cannot be applied to '\(left.type.rawValue)' and '\(right.type.rawValue)'",
                    at: position,
                )
            }
            let scalar: TypedExpr
            if scalarType == .float {
                scalar = convertToFloat(left)
            } else {
                scalar = try convert(
                    left,
                    to: scalarType,
                    context: "Operator '\(op.rawValue)'",
                    at: left.position,
                )
            }
            let vector = TypedExpr(
                type: right.type,
                kind: .broadcast(scalar, to: right.type),
                position: left.position,
            )
            return TypedExpr(type: right.type, kind: .binary(op, vector, right), position: position)
        }
        throw error(
            .type,
            "Operator '\(op.rawValue)' cannot be applied to '\(left.type.rawValue)' and '\(right.type.rawValue)'",
            at: position,
        )
    }

    private func checkMatrixArithmetic(
        _ op: BinaryOperator,
        left: TypedExpr,
        right: TypedExpr,
        at position: SourcePosition,
    ) throws -> TypedExpr {
        switch op {
        case .add, .subtract:
            guard left.type.isMatrix, right.type.isMatrix, left.type == right.type else {
                throw error(
                    .type,
                    "Operator '\(op.rawValue)' cannot be applied to '\(left.type.rawValue)' and '\(right.type.rawValue)'",
                    at: position,
                )
            }
            return TypedExpr(type: left.type, kind: .binary(op, left, right), position: position)

        case .multiply:
            if left.type.isMatrix, right.type.isMatrix {
                guard let leftDims = left.type.matrixDimensions,
                    let rightDims = right.type.matrixDimensions,
                    leftDims.columns == rightDims.rows,
                    let resultType = ShaderType.matrixType(columns: rightDims.columns, rows: leftDims.rows)
                else {
                    throw error(
                        .type,
                        "Operator '*' cannot multiply '\(left.type.rawValue)' by '\(right.type.rawValue)'",
                        at: position,
                    )
                }
                return TypedExpr(type: resultType, kind: .binary(op, left, right), position: position)
            }
            if left.type.isMatrix, right.type.isVector {
                guard let dims = left.type.matrixDimensions,
                    right.type.vectorComponentCount == dims.columns,
                    let resultType = ShaderType.vectorType(componentCount: dims.rows, scalar: .float)
                else {
                    throw error(
                        .type,
                        "Operator '*' cannot multiply '\(left.type.rawValue)' by '\(right.type.rawValue)'",
                        at: position,
                    )
                }
                return TypedExpr(type: resultType, kind: .binary(op, left, right), position: position)
            }
            if left.type.isVector, right.type.isMatrix {
                guard let dims = right.type.matrixDimensions,
                    left.type.vectorComponentCount == dims.rows,
                    let resultType = ShaderType.vectorType(componentCount: dims.columns, scalar: .float)
                else {
                    throw error(
                        .type,
                        "Operator '*' cannot multiply '\(left.type.rawValue)' by '\(right.type.rawValue)'",
                        at: position,
                    )
                }
                return TypedExpr(type: resultType, kind: .binary(op, left, right), position: position)
            }
            if left.type.isMatrix, right.type.isScalarNumeric {
                let scalar = convertToFloat(right)
                return TypedExpr(type: left.type, kind: .binary(op, left, scalar), position: position)
            }
            if left.type.isScalarNumeric, right.type.isMatrix {
                let scalar = convertToFloat(left)
                return TypedExpr(type: right.type, kind: .binary(op, scalar, right), position: position)
            }
            throw error(
                .type,
                "Operator '*' cannot multiply '\(left.type.rawValue)' by '\(right.type.rawValue)'",
                at: position,
            )

        case .divide:
            guard left.type.isMatrix, right.type.isScalarNumeric else {
                throw error(
                    .type,
                    "Operator '/' cannot be applied to '\(left.type.rawValue)' and '\(right.type.rawValue)'",
                    at: position,
                )
            }
            let scalar = convertToFloat(right)
            return TypedExpr(type: left.type, kind: .binary(op, left, scalar), position: position)

        default:
            throw error(
                .type,
                "Operator '\(op.rawValue)' cannot be applied to '\(left.type.rawValue)' and '\(right.type.rawValue)'",
                at: position,
            )
        }
    }

    private func unifyTernary(
        _ thenValue: TypedExpr,
        _ elseValue: TypedExpr,
        at position: SourcePosition,
    ) throws -> (ShaderType, TypedExpr, TypedExpr) {
        if thenValue.type == elseValue.type {
            return (thenValue.type, thenValue, elseValue)
        }
        if thenValue.type.isScalarNumeric, elseValue.type.isScalarNumeric {
            let convertedThen = convertToFloat(thenValue)
            let convertedElse = convertToFloat(elseValue)
            return (.float, convertedThen, convertedElse)
        }
        if let thenCount = thenValue.type.vectorComponentCount,
            let elseCount = elseValue.type.vectorComponentCount,
            thenCount == elseCount,
            let thenScalar = thenValue.type.scalarElementType,
            let elseScalar = elseValue.type.scalarElementType,
            thenScalar == .float || elseScalar == .float
        {
            guard let vectorType = ShaderType.vectorType(componentCount: thenCount, scalar: .float) else {
                throw error(
                    .type,
                    "Ternary operator requires matching branch types, found '\(thenValue.type.rawValue)' and '\(elseValue.type.rawValue)'",
                    at: position,
                )
            }
            let convertedThen =
                thenValue.type == vectorType
                ? thenValue
                : TypedExpr(
                    type: vectorType,
                    kind: .conversion(thenValue, to: vectorType),
                    position: thenValue.position,
                )
            let convertedElse =
                elseValue.type == vectorType
                ? elseValue
                : TypedExpr(
                    type: vectorType,
                    kind: .conversion(elseValue, to: vectorType),
                    position: elseValue.position,
                )
            return (vectorType, convertedThen, convertedElse)
        }
        throw error(
            .type,
            "Ternary operator requires matching branch types, found '\(thenValue.type.rawValue)' and '\(elseValue.type.rawValue)'",
            at: position,
        )
    }

    private mutating func checkCall(
        _ name: String,
        arguments: [Expr],
        position: SourcePosition,
        scopes: [[String: VariableInfo]],
    ) throws -> TypedExpr {
        if name == "main" {
            throw error(.unsupported, "Function 'main' cannot be called", at: position)
        }
        if let signatures = functionSignatures[name], name != "main" {
            return try checkUserFunctionCall(
                name,
                signatures: signatures,
                arguments: arguments,
                position: position,
                scopes: scopes,
            )
        }
        if let structDefinition = structs[name] {
            guard !arguments.isEmpty else {
                throw error(
                    .type,
                    "Constructor '\(name)' requires \(structDefinition.fields.count) arguments",
                    at: position,
                )
            }
            guard arguments.count == structDefinition.fields.count else {
                throw error(
                    .type,
                    "Constructor '\(name)' expects \(structDefinition.fields.count) arguments, found \(arguments.count)",
                    at: position,
                )
            }
            var typedArguments: [TypedExpr] = []
            for (field, argumentExpr) in zip(structDefinition.fields, arguments) {
                let value = try checkExpr(argumentExpr, scopes: scopes)
                typedArguments.append(
                    try convert(
                        value,
                        to: field.type,
                        context: "Cannot construct '\(name)' field '\(field.name)'",
                        at: argumentExpr.position,
                    )
                )
            }
            return TypedExpr(
                type: .structType(name),
                kind: .structConstructor(name, typedArguments),
                position: position,
            )
        }
        switch name {
        case "float", "int", "uint":
            guard arguments.count == 1 else {
                throw error(
                    .type,
                    "Constructor '\(name)' expects 1 argument, found \(arguments.count)",
                    at: position,
                )
            }
            let argument = try checkExpr(arguments[0], scopes: scopes)
            guard argument.type.isScalarNumeric || argument.type == .bool else {
                throw error(
                    .type,
                    "Constructor '\(name)' expects a scalar argument, found '\(argument.type.rawValue)'",
                    at: arguments[0].position,
                )
            }
            let resultType: ShaderType = name == "float" ? .float : (name == "int" ? .int : .uint)
            return TypedExpr(type: resultType, kind: .call(name, [argument]), position: position)

        case "bool":
            guard arguments.count == 1 else {
                throw error(
                    .type,
                    "Constructor 'bool' expects 1 argument, found \(arguments.count)",
                    at: position,
                )
            }
            let argument = try checkExpr(arguments[0], scopes: scopes)
            guard argument.type.isScalar else {
                throw error(
                    .type,
                    "Constructor 'bool' expects a scalar argument, found '\(argument.type.rawValue)'",
                    at: arguments[0].position,
                )
            }
            return TypedExpr(type: .bool, kind: .call("bool", [argument]), position: position)

        case "vec2", "vec3", "vec4",
            "ivec2", "ivec3", "ivec4",
            "uvec2", "uvec3", "uvec4",
            "bvec2", "bvec3", "bvec4":
            return try checkVectorConstructor(
                name,
                arguments: arguments,
                position: position,
                scopes: scopes,
            )

        case "mat2", "mat2x2", "mat2x3", "mat2x4",
            "mat3x2", "mat3", "mat3x3", "mat3x4",
            "mat4x2", "mat4x3", "mat4", "mat4x4":
            return try checkMatrixConstructor(
                name,
                arguments: arguments,
                position: position,
                scopes: scopes,
            )

        case "texture2D", "texture":
            return try checkTextureSampleCall(
                name,
                arguments: arguments,
                position: position,
                scopes: scopes,
            )

        default:
            if let builtin = try checkBuiltinCall(
                name,
                arguments: arguments,
                position: position,
                scopes: scopes,
            ) {
                return builtin
            }
            if name.hasPrefix("texture") {
                throw error(.unsupported, "Texture calls ('\(name)') are not supported", at: position)
            }
            throw error(.unsupported, "Function '\(name)' is not supported", at: position)
        }
    }

    private mutating func checkUserFunctionCall(
        _ name: String,
        signatures: [FunctionSignature],
        arguments: [Expr],
        position: SourcePosition,
        scopes: [[String: VariableInfo]],
    ) throws -> TypedExpr {
        let matching = signatures.filter { $0.parameters.count == arguments.count }
        guard !matching.isEmpty else {
            throw error(
                .type,
                "Function '\(name)' expects \(signatures.first?.parameters.count ?? 0) arguments, found \(arguments.count)",
                at: position,
            )
        }
        var bestScore = -1
        var bestResult: (TypedExpr, ShaderType)?
        var firstError: ShaderTranspilerError?
        for signature in matching {
            do {
                var score = 0
                var typedArguments: [TypedExpr] = []
                for (parameter, argumentExpr) in zip(signature.parameters, arguments) {
                    if parameter.qualifier == .output || parameter.qualifier == .inputOutput {
                        let (target, targetType) = try checkLValue(argumentExpr, scopes: scopes)
                        guard targetType == parameter.type else {
                            throw error(
                                .type,
                                "Argument for \(parameter.qualifier.rawValue) parameter '\(parameter.name ?? "")' must have type '\(parameter.type.rawValue)', found '\(targetType.rawValue)'",
                                at: argumentExpr.position,
                            )
                        }
                        score += 2
                        typedArguments.append(
                            TypedExpr(
                                type: targetType,
                                kind: .lvalue(target),
                                position: argumentExpr.position,
                            )
                        )
                    } else {
                        let value = try checkExpr(argumentExpr, scopes: scopes)
                        if value.type == parameter.type {
                            score += 2
                            typedArguments.append(value)
                        } else {
                            let converted = try convert(
                                value,
                                to: parameter.type,
                                context: "Cannot pass argument to '\(name)'",
                                at: argumentExpr.position,
                            )
                            score += 1
                            typedArguments.append(converted)
                        }
                    }
                }
                if score > bestScore {
                    bestScore = score
                    bestResult = (
                        TypedExpr(
                            type: signature.returnType ?? .void,
                            kind: .userCall(name, typedArguments),
                            position: position,
                        ),
                        .void,
                    )
                }
            } catch let transpilerError as ShaderTranspilerError {
                if firstError == nil {
                    firstError = transpilerError
                }
            }
        }
        if let bestResult {
            return bestResult.0
        }
        if let firstError {
            throw firstError
        }
        throw error(.type, "No matching function for '\(name)'", at: position)
    }

    private mutating func checkVectorConstructor(
        _ name: String,
        arguments: [Expr],
        position: SourcePosition,
        scopes: [[String: VariableInfo]],
    ) throws -> TypedExpr {
        guard !arguments.isEmpty else {
            throw error(.type, "Constructor '\(name)' requires at least one argument", at: position)
        }
        let resultType = ShaderType(rawValue: name) ?? .vec4
        guard let componentCount = resultType.vectorComponentCount,
            let targetScalar = resultType.scalarElementType
        else {
            throw error(.type, "Invalid vector constructor '\(name)'", at: position)
        }
        var checkedArguments: [TypedExpr] = []
        var firstType: ShaderType?
        var componentTotal = 0
        for (argIndex, argumentExpression) in arguments.enumerated() {
            let argument = try checkExpr(argumentExpression, scopes: scopes)
            if argIndex == 0 {
                firstType = argument.type
            }
            if argument.type.isScalar {
                if argument.type == targetScalar {
                    checkedArguments.append(argument)
                } else if targetScalar == .float {
                    let converted = convertToFloat(argument)
                    checkedArguments.append(converted)
                } else {
                    checkedArguments.append(
                        TypedExpr(
                            type: targetScalar,
                            kind: .conversion(argument, to: targetScalar),
                            position: argument.position,
                        )
                    )
                }
                componentTotal += 1
            } else if argument.type.isVector {
                let argumentCount = argument.type.componentCount
                if argument.type == resultType {
                    checkedArguments.append(argument)
                } else if let convertedType = ShaderType.vectorType(
                    componentCount: argumentCount,
                    scalar: targetScalar,
                ) {
                    let converted =
                        (argument.type == convertedType || arguments.count == 1)
                        ? argument
                        : TypedExpr(
                            type: convertedType,
                            kind: .conversion(argument, to: convertedType),
                            position: argument.position,
                        )
                    checkedArguments.append(converted)
                } else {
                    throw error(
                        .type,
                        "Constructor '\(name)' cannot take a '\(argument.type.rawValue)' argument",
                        at: argumentExpression.position,
                    )
                }
                componentTotal += argumentCount
            } else {
                throw error(
                    .type,
                    "Constructor '\(name)' cannot take a '\(argument.type.rawValue)' argument",
                    at: argumentExpression.position,
                )
            }
        }
        let singleScalar = arguments.count == 1 && (firstType?.isScalar ?? false)
        if !singleScalar, componentTotal != componentCount {
            throw error(
                .type,
                "Constructor '\(name)' expects \(componentCount) components, found \(componentTotal)",
                at: position,
            )
        }
        return TypedExpr(
            type: resultType,
            kind: .call(resultType.mslName, checkedArguments),
            position: position,
        )
    }

    private mutating func checkMatrixConstructor(
        _ name: String,
        arguments: [Expr],
        position: SourcePosition,
        scopes: [[String: VariableInfo]],
    ) throws -> TypedExpr {
        let resultType = ShaderType(rawValue: name) ?? .mat4
        guard let dimensions = resultType.matrixDimensions else {
            throw error(.type, "Invalid matrix constructor '\(name)'", at: position)
        }
        guard !arguments.isEmpty else {
            throw error(.type, "Constructor '\(name)' requires at least one argument", at: position)
        }
        if arguments.count == 1 {
            let argument = try checkExpr(arguments[0], scopes: scopes)
            if argument.type.isScalarNumeric {
                let converted = convertToFloat(argument)
                return TypedExpr(
                    type: resultType,
                    kind: .call(resultType.mslName, [converted]),
                    position: position,
                )
            }
            throw error(
                .type,
                "Constructor '\(name)' expects a scalar diagonal value or \(dimensions.columns * dimensions.rows) scalar components, found '\(argument.type.rawValue)'",
                at: arguments[0].position,
            )
        }
        var components: [TypedExpr] = []
        for argumentExpression in arguments {
            let argument = try checkExpr(argumentExpression, scopes: scopes)
            if argument.type.isScalarNumeric {
                components.append(convertToFloat(argument))
            } else if argument.type.isVector,
                let count = argument.type.vectorComponentCount
            {
                for index in 0..<count {
                    let component = TypedExpr(
                        type: .float,
                        kind: .index(
                            argument,
                            TypedExpr(type: .int, kind: .intLiteral("\(index)"), position: argument.position),
                        ),
                        position: argument.position,
                    )
                    if argument.type.scalarElementType == .float {
                        components.append(component)
                    } else {
                        components.append(
                            TypedExpr(
                                type: .float,
                                kind: .conversion(component, to: .float),
                                position: argument.position,
                            )
                        )
                    }
                }
            } else {
                throw error(
                    .type,
                    "Constructor '\(name)' expects scalar components, found '\(argument.type.rawValue)'",
                    at: argumentExpression.position,
                )
            }
        }
        let expected = dimensions.columns * dimensions.rows
        guard components.count == expected else {
            throw error(
                .type,
                "Constructor '\(name)' expects \(expected) scalar components, found \(components.count)",
                at: position,
            )
        }
        return TypedExpr(
            type: resultType,
            kind: .call(resultType.mslName, components),
            position: position,
        )
    }

    private mutating func checkTextureSampleCall(
        _ name: String,
        arguments: [Expr],
        position: SourcePosition,
        scopes: [[String: VariableInfo]],
    ) throws -> TypedExpr {
        guard arguments.count == 2 else {
            throw error(
                .unsupported,
                "Texture call '\(name)' expects 2 arguments (sampler, vec2), found \(arguments.count)",
                at: position,
            )
        }
        guard case .identifier(let samplerName) = arguments[0].kind else {
            throw error(
                .type,
                "First argument to '\(name)' must be a sampler2D uniform",
                at: arguments[0].position,
            )
        }
        guard let sampler = globals[samplerName] else {
            throw error(
                .type,
                "Unknown sampler '\(samplerName)' for '\(name)'",
                at: arguments[0].position,
            )
        }
        guard sampler.kind == .uniform, sampler.type == .sampler2D else {
            throw error(
                .type,
                "First argument to '\(name)' must be a sampler2D uniform, found '\(sampler.type.rawValue)'",
                at: arguments[0].position,
            )
        }
        let uv = try checkExpr(arguments[1], scopes: scopes)
        guard uv.type == .vec2 else {
            throw error(
                .type,
                "Texture call '\(name)' requires a vec2 coordinate, found '\(uv.type.rawValue)'",
                at: arguments[1].position,
            )
        }
        return TypedExpr(
            type: .vec4,
            kind: .textureSample(sampler: samplerName, uv: uv),
            position: position,
        )
    }

    private func swizzleType(
        _ component: String,
        baseType: ShaderType,
        at position: SourcePosition,
    ) throws -> ShaderType {
        var set: String?
        for character in component {
            let componentIndex: Int
            let componentSet: String
            switch character {
            case "x":
                componentIndex = 0
                componentSet = "xyzw"
            case "y":
                componentIndex = 1
                componentSet = "xyzw"
            case "z":
                componentIndex = 2
                componentSet = "xyzw"
            case "w":
                componentIndex = 3
                componentSet = "xyzw"
            case "r":
                componentIndex = 0
                componentSet = "rgba"
            case "g":
                componentIndex = 1
                componentSet = "rgba"
            case "b":
                componentIndex = 2
                componentSet = "rgba"
            case "a":
                componentIndex = 3
                componentSet = "rgba"
            case "s":
                componentIndex = 0
                componentSet = "stpq"
            case "t":
                componentIndex = 1
                componentSet = "stpq"
            case "p":
                componentIndex = 2
                componentSet = "stpq"
            case "q":
                componentIndex = 3
                componentSet = "stpq"
            default:
                throw error(.type, "Invalid swizzle '.\(component)'", at: position)
            }
            if let existing = set, existing != componentSet {
                throw error(.type, "Swizzle '.\(component)' mixes component sets", at: position)
            }
            set = componentSet
            if componentIndex >= baseType.componentCount {
                throw error(
                    .type,
                    "Swizzle '.\(component)' is out of range for '\(baseType.rawValue)'",
                    at: position,
                )
            }
        }
        guard let scalar = baseType.scalarElementType else {
            throw error(.type, "Invalid swizzle base type '\(baseType.rawValue)'", at: position)
        }
        guard component.count >= 1, component.count <= 4 else {
            throw error(.type, "Swizzle '.\(component)' is longer than 4 components", at: position)
        }
        if component.count == 1 {
            return scalar
        }
        guard let vector = ShaderType.vectorType(componentCount: component.count, scalar: scalar) else {
            throw error(.type, "Invalid swizzle '.\(component)'", at: position)
        }
        return vector
    }

    private func convert(
        _ value: TypedExpr,
        to target: ShaderType,
        context: String,
        at position: SourcePosition,
    ) throws -> TypedExpr {
        if value.type == target {
            return value
        }
        if target == .float, value.type == .int || value.type == .uint {
            return TypedExpr(type: .float, kind: .conversion(value, to: .float), position: value.position)
        }
        if target == .uint, value.type == .int {
            let hint = "; use uint(...) to convert explicitly"
            throw error(
                .type,
                "\(context): expected 'uint', found 'int'\(hint)",
                at: position,
            )
        }
        let hint: String
        if target == .int, value.type == .float || value.type == .uint {
            hint = "; use int(...) to convert explicitly"
        } else if target.isVector, value.type == .float || value.type == .int || value.type == .uint {
            hint = "; use \(target.rawValue)(...) to convert explicitly"
        } else if target.isArray || value.type.isArray {
            hint = ""
        } else {
            hint = ""
        }
        throw error(
            .type,
            "\(context): expected '\(target.rawValue)', found '\(value.type.rawValue)'\(hint)",
            at: position,
        )
    }

    private func convertToFloat(_ value: TypedExpr) -> TypedExpr {
        guard value.type == .int || value.type == .uint else { return value }
        return TypedExpr(type: .float, kind: .conversion(value, to: .float), position: value.position)
    }

    private func isGenFloatType(_ type: ShaderType) -> Bool {
        type == .float || type == .vec2 || type == .vec3 || type == .vec4
    }

    private func isNumericShapeType(_ type: ShaderType) -> Bool {
        if type.isScalarNumeric { return true }
        return type.isVector && type.scalarElementType != .bool
    }

    private func asFloatValue(_ value: TypedExpr) -> TypedExpr {
        if value.type == .int || value.type == .uint {
            return convertToFloat(value)
        }
        return value
    }

    private func unifyFloatPair(
        _ functionName: String,
        _ left: TypedExpr,
        _ right: TypedExpr,
        at position: SourcePosition,
    ) throws -> (ShaderType, TypedExpr, TypedExpr) {
        let leftValue = asFloatValue(left)
        let rightValue = asFloatValue(right)
        guard isGenFloatType(leftValue.type), isGenFloatType(rightValue.type) else {
            throw error(
                .type,
                "Function '\(functionName)' requires float scalar or vector arguments, found '\(left.type.rawValue)' and '\(right.type.rawValue)'",
                at: position,
            )
        }
        if leftValue.type == rightValue.type {
            return (leftValue.type, leftValue, rightValue)
        }
        if leftValue.type.isVector, rightValue.type == .float {
            let broadcast = TypedExpr(
                type: leftValue.type,
                kind: .broadcast(rightValue, to: leftValue.type),
                position: rightValue.position,
            )
            return (leftValue.type, leftValue, broadcast)
        }
        if rightValue.type.isVector, leftValue.type == .float {
            let broadcast = TypedExpr(
                type: rightValue.type,
                kind: .broadcast(leftValue, to: rightValue.type),
                position: leftValue.position,
            )
            return (rightValue.type, broadcast, rightValue)
        }
        throw error(
            .type,
            "Function '\(functionName)' requires matching argument types, found '\(left.type.rawValue)' and '\(right.type.rawValue)'",
            at: position,
        )
    }

    private func coerceToFloatShape(
        _ value: TypedExpr,
        target: ShaderType,
        functionName: String,
        at position: SourcePosition,
    ) throws -> TypedExpr {
        if value.type == target {
            return value
        }
        let floatValue = asFloatValue(value)
        if target.isVector, floatValue.type == .float {
            return TypedExpr(
                type: target,
                kind: .broadcast(floatValue, to: target),
                position: floatValue.position,
            )
        }
        throw error(
            .type,
            "Function '\(functionName)' requires arguments of type '\(target.rawValue)', found '\(value.type.rawValue)'",
            at: position,
        )
    }

    private func unifyFloatShapeArguments(
        _ functionName: String,
        _ values: [TypedExpr],
        at position: SourcePosition,
    ) throws -> (ShaderType, [TypedExpr]) {
        var target: ShaderType?
        for value in values {
            let converted = asFloatValue(value)
            guard isGenFloatType(converted.type) else {
                throw error(
                    .type,
                    "Function '\(functionName)' requires float scalar or vector arguments, found '\(value.type.rawValue)'",
                    at: position,
                )
            }
            if converted.type.isVector {
                if let existing = target, existing != converted.type {
                    throw error(
                        .type,
                        "Function '\(functionName)' requires matching vector types, found '\(existing.rawValue)' and '\(converted.type.rawValue)'",
                        at: position,
                    )
                }
                target = converted.type
            }
        }
        let resultType = target ?? .float
        var convertedValues: [TypedExpr] = []
        for value in values {
            convertedValues.append(
                try coerceToFloatShape(value, target: resultType, functionName: functionName, at: value.position)
            )
        }
        return (resultType, convertedValues)
    }

    private func unifyNumericArguments(
        _ functionName: String,
        _ values: [TypedExpr],
        at position: SourcePosition,
    ) throws -> (ShaderType, [TypedExpr]) {
        var vectorType: ShaderType?
        for value in values {
            guard isNumericShapeType(value.type) else {
                throw error(
                    .type,
                    "Function '\(functionName)' requires numeric scalar or vector arguments, found '\(value.type.rawValue)'",
                    at: position,
                )
            }
            if value.type.isVector {
                if let existing = vectorType, existing != value.type {
                    throw error(
                        .type,
                        "Function '\(functionName)' requires matching vector types, found '\(existing.rawValue)' and '\(value.type.rawValue)'",
                        at: position,
                    )
                }
                vectorType = value.type
            }
        }
        if let vectorType {
            guard let scalarType = vectorType.scalarElementType else {
                throw error(.type, "Invalid vector type for '\(functionName)'", at: position)
            }
            var convertedValues: [TypedExpr] = []
            for value in values {
                if value.type == vectorType {
                    convertedValues.append(value)
                } else {
                    let scalarValue: TypedExpr
                    if value.type == scalarType {
                        scalarValue = value
                    } else {
                        scalarValue = try convert(
                            value,
                            to: scalarType,
                            context: "Function '\(functionName)'",
                            at: value.position,
                        )
                    }
                    convertedValues.append(
                        TypedExpr(
                            type: vectorType,
                            kind: .broadcast(scalarValue, to: vectorType),
                            position: value.position,
                        )
                    )
                }
            }
            return (vectorType, convertedValues)
        }
        var hasFloat = false
        var hasInt = false
        var hasUint = false
        for value in values {
            if value.type == .float { hasFloat = true }
            if value.type == .int { hasInt = true }
            if value.type == .uint { hasUint = true }
        }
        if hasFloat {
            return (.float, values.map { asFloatValue($0) })
        }
        if hasInt && hasUint {
            throw error(
                .type,
                "Function '\(functionName)' cannot mix int and uint arguments",
                at: position,
            )
        }
        let scalarType: ShaderType = hasUint ? .uint : .int
        return (scalarType, values)
    }

    private mutating func resolveSamplerArgument(
        _ expression: Expr,
        callee: String,
        allowed: Set<ShaderType>,
        at position: SourcePosition,
    ) throws -> (name: String, type: ShaderType) {
        guard case .identifier(let name) = expression.kind else {
            throw error(
                .type,
                "First argument to '\(callee)' must be a sampler uniform",
                at: expression.position,
            )
        }
        guard let sampler = globals[name] else {
            throw error(
                .type,
                "Unknown sampler '\(name)' for '\(callee)'",
                at: expression.position,
            )
        }
        guard sampler.kind == .uniform, sampler.type.isSampler, allowed.contains(sampler.type) else {
            throw error(
                .type,
                "First argument to '\(callee)' must be a sampler uniform, found '\(sampler.type.rawValue)'",
                at: expression.position,
            )
        }
        return (name, sampler.type)
    }

    private func requireArgumentCount(
        _ callee: String,
        _ arguments: [Expr],
        _ expected: Int,
        at position: SourcePosition,
    ) throws {
        guard arguments.count == expected else {
            throw error(
                .type,
                "Function '\(callee)' expects \(expected) arguments, found \(arguments.count)",
                at: position,
            )
        }
    }

    private mutating func checkBuiltinCall(
        _ name: String,
        arguments: [Expr],
        position: SourcePosition,
        scopes: [[String: VariableInfo]],
    ) throws -> TypedExpr? {
        switch name {
        case "modf":
            try requireArgumentCount(name, arguments, 2, at: position)
            let value = try checkExpr(arguments[0], scopes: scopes)
            let floatValue = asFloatValue(value)
            guard isGenFloatType(floatValue.type) else {
                throw error(
                    .type,
                    "Function 'modf' requires a float scalar or vector argument, found '\(value.type.rawValue)'",
                    at: arguments[0].position,
                )
            }
            let (target, targetType) = try checkLValue(arguments[1], scopes: scopes)
            guard targetType == floatValue.type else {
                throw error(
                    .type,
                    "Function 'modf' out argument must have type '\(floatValue.type.rawValue)', found '\(targetType.rawValue)'",
                    at: arguments[1].position,
                )
            }
            return TypedExpr(
                type: floatValue.type,
                kind: .call(
                    "modf",
                    [
                        floatValue,
                        TypedExpr(type: targetType, kind: .lvalue(target), position: arguments[1].position),
                    ],
                ),
                position: position,
            )

        case "textureLod", "texture2DLod", "textureCubeLod":
            try requireArgumentCount(name, arguments, 3, at: position)
            let allowed: Set<ShaderType> =
                name == "textureCubeLod"
                ? [.samplerCube]
                : (name == "texture2DLod" ? [.sampler2D] : [.sampler2D, .samplerCube, .sampler3D])
            let sampler = try resolveSamplerArgument(arguments[0], callee: name, allowed: allowed, at: position)
            let coordinate = try checkExpr(arguments[1], scopes: scopes)
            let expectedCoordinate: ShaderType = sampler.type == .sampler2D ? .vec2 : .vec3
            guard coordinate.type == expectedCoordinate else {
                throw error(
                    .type,
                    "Texture call '\(name)' requires a \(expectedCoordinate.rawValue) coordinate, found '\(coordinate.type.rawValue)'",
                    at: arguments[1].position,
                )
            }
            let lod = asFloatValue(try checkExpr(arguments[2], scopes: scopes))
            guard lod.type == .float else {
                throw error(
                    .type,
                    "Texture call '\(name)' requires a float level of detail, found '\(lod.type.rawValue)'",
                    at: arguments[2].position,
                )
            }
            return TypedExpr(
                type: .vec4,
                kind: .textureSampleLod(sampler: sampler.name, uv: coordinate, lod: lod),
                position: position,
            )

        case "textureCube":
            try requireArgumentCount(name, arguments, 2, at: position)
            let sampler = try resolveSamplerArgument(arguments[0], callee: name, allowed: [.samplerCube], at: position)
            let coordinate = try checkExpr(arguments[1], scopes: scopes)
            guard coordinate.type == .vec3 else {
                throw error(
                    .type,
                    "Texture call '\(name)' requires a vec3 coordinate, found '\(coordinate.type.rawValue)'",
                    at: arguments[1].position,
                )
            }
            return TypedExpr(
                type: .vec4,
                kind: .textureSample(sampler: sampler.name, uv: coordinate),
                position: position,
            )

        case "textureGrad":
            try requireArgumentCount(name, arguments, 4, at: position)
            let sampler = try resolveSamplerArgument(arguments[0], callee: name, allowed: [.sampler2D], at: position)
            let uv = try checkExpr(arguments[1], scopes: scopes)
            let dx = try checkExpr(arguments[2], scopes: scopes)
            let dy = try checkExpr(arguments[3], scopes: scopes)
            for (value, label) in [(uv, "coordinate"), (dx, "x derivative"), (dy, "y derivative")] {
                guard value.type == .vec2 else {
                    throw error(
                        .type,
                        "Texture call '\(name)' requires a vec2 \(label), found '\(value.type.rawValue)'",
                        at: arguments[1].position,
                    )
                }
            }
            return TypedExpr(
                type: .vec4,
                kind: .textureSampleGradient(sampler: sampler.name, uv: uv, dx: dx, dy: dy),
                position: position,
            )

        case "texelFetch":
            try requireArgumentCount(name, arguments, 3, at: position)
            let sampler = try resolveSamplerArgument(arguments[0], callee: name, allowed: [.sampler2D], at: position)
            let coordinate = try checkExpr(arguments[1], scopes: scopes)
            guard coordinate.type == .ivec2 else {
                throw error(
                    .type,
                    "Texture call '\(name)' requires an ivec2 coordinate, found '\(coordinate.type.rawValue)'",
                    at: arguments[1].position,
                )
            }
            let lod = try checkExpr(arguments[2], scopes: scopes)
            guard lod.type == .int || lod.type == .uint else {
                throw error(
                    .type,
                    "Texture call '\(name)' requires an int level of detail, found '\(lod.type.rawValue)'",
                    at: arguments[2].position,
                )
            }
            return TypedExpr(
                type: .vec4,
                kind: .textureTexelFetch(sampler: sampler.name, coordinate: coordinate, lod: lod),
                position: position,
            )

        case "textureSize":
            try requireArgumentCount(name, arguments, 2, at: position)
            let sampler = try resolveSamplerArgument(
                arguments[0],
                callee: name,
                allowed: [.sampler2D, .samplerCube, .sampler3D],
                at: position,
            )
            let lod = try checkExpr(arguments[1], scopes: scopes)
            guard lod.type == .int || lod.type == .uint else {
                throw error(
                    .type,
                    "Texture call '\(name)' requires an int level of detail, found '\(lod.type.rawValue)'",
                    at: arguments[1].position,
                )
            }
            let dimensions = sampler.type == .sampler3D ? 3 : 2
            let resultType: ShaderType = dimensions == 3 ? .ivec3 : .ivec2
            return TypedExpr(
                type: resultType,
                kind: .textureSize(sampler: sampler.name, lod: lod, dimensions: dimensions),
                position: position,
            )

        case "dFdx", "dFdy", "fwidth":
            try requireArgumentCount(name, arguments, 1, at: position)
            guard stage == .fragment else {
                throw error(
                    .type,
                    "Function '\(name)' is only valid in fragment shaders",
                    at: position,
                )
            }
            let value = asFloatValue(try checkExpr(arguments[0], scopes: scopes))
            guard isGenFloatType(value.type) else {
                throw error(
                    .type,
                    "Function '\(name)' requires a float scalar or vector argument, found '\(value.type.rawValue)'",
                    at: arguments[0].position,
                )
            }
            let mslName: String
            switch name {
            case "dFdx": mslName = "dfdx"
            case "dFdy": mslName = "dfdy"
            default: mslName = "fwidth"
            }
            return TypedExpr(type: value.type, kind: .call(mslName, [value]), position: position)

        case "isnan", "isinf":
            try requireArgumentCount(name, arguments, 1, at: position)
            let value = asFloatValue(try checkExpr(arguments[0], scopes: scopes))
            guard isGenFloatType(value.type) else {
                throw error(
                    .type,
                    "Function '\(name)' requires a float scalar or vector argument, found '\(value.type.rawValue)'",
                    at: arguments[0].position,
                )
            }
            let resultType: ShaderType
            if let count = value.type.vectorComponentCount {
                resultType = ShaderType.vectorType(componentCount: count, scalar: .bool) ?? .bool
            } else {
                resultType = .bool
            }
            return TypedExpr(type: resultType, kind: .call(name, [value]), position: position)

        case "any", "all":
            try requireArgumentCount(name, arguments, 1, at: position)
            let value = try checkExpr(arguments[0], scopes: scopes)
            guard value.type == .bool || value.type.isVector, value.type.scalarElementType == .bool else {
                throw error(
                    .type,
                    "Function '\(name)' requires a bool vector argument, found '\(value.type.rawValue)'",
                    at: arguments[0].position,
                )
            }
            return TypedExpr(type: .bool, kind: .call(name, [value]), position: position)

        case "not":
            try requireArgumentCount(name, arguments, 1, at: position)
            let value = try checkExpr(arguments[0], scopes: scopes)
            guard value.type == .bool || (value.type.isVector && value.type.scalarElementType == .bool) else {
                throw error(
                    .type,
                    "Function 'not' requires a bool vector argument, found '\(value.type.rawValue)'",
                    at: arguments[0].position,
                )
            }
            return TypedExpr(
                type: value.type,
                kind: .unary(.logicalNot, value),
                position: position,
            )

        case "lessThan", "lessThanEqual", "greaterThan", "greaterThanEqual", "equal", "notEqual":
            try requireArgumentCount(name, arguments, 2, at: position)
            let left = try checkExpr(arguments[0], scopes: scopes)
            let right = try checkExpr(arguments[1], scopes: scopes)
            guard isNumericShapeType(left.type), isNumericShapeType(right.type) else {
                throw error(
                    .type,
                    "Function '\(name)' requires numeric arguments, found '\(left.type.rawValue)' and '\(right.type.rawValue)'",
                    at: position,
                )
            }
            let op: BinaryOperator
            switch name {
            case "lessThan": op = .less
            case "lessThanEqual": op = .lessEqual
            case "greaterThan": op = .greater
            case "greaterThanEqual": op = .greaterEqual
            case "equal": op = .equal
            default: op = .notEqual
            }
            if left.type.isVector || right.type.isVector {
                guard left.type.isVector, right.type.isVector, left.type == right.type,
                    let count = left.type.vectorComponentCount,
                    let resultType = ShaderType.vectorType(componentCount: count, scalar: .bool)
                else {
                    throw error(
                        .type,
                        "Function '\(name)' requires matching vector arguments, found '\(left.type.rawValue)' and '\(right.type.rawValue)'",
                        at: position,
                    )
                }
                return TypedExpr(
                    type: resultType,
                    kind: .binary(op, left, right),
                    position: position,
                )
            }
            let convertedLeft = asFloatValue(left)
            let convertedRight = asFloatValue(right)
            guard convertedLeft.type == convertedRight.type else {
                throw error(
                    .type,
                    "Function '\(name)' requires matching scalar arguments, found '\(left.type.rawValue)' and '\(right.type.rawValue)'",
                    at: position,
                )
            }
            return TypedExpr(type: .bool, kind: .binary(op, convertedLeft, convertedRight), position: position)

        case "abs", "sign":
            try requireArgumentCount(name, arguments, 1, at: position)
            let value = try checkExpr(arguments[0], scopes: scopes)
            let (resultType, converted) = try unifyNumericArguments(name, [value], at: position)
            return TypedExpr(type: resultType, kind: .call(name, converted), position: position)

        case "floor", "ceil", "fract", "round", "trunc", "sqrt", "inversesqrt",
            "exp", "exp2", "log", "log2",
            "sin", "cos", "tan", "asin", "acos", "atan",
            "sinh", "cosh", "tanh", "asinh", "acosh", "atanh":
            if name == "atan", arguments.count == 2 {
                let left = try checkExpr(arguments[0], scopes: scopes)
                let right = try checkExpr(arguments[1], scopes: scopes)
                let (resultType, convertedLeft, convertedRight) = try unifyFloatPair(name, left, right, at: position)
                return TypedExpr(
                    type: resultType,
                    kind: .call("atan2", [convertedLeft, convertedRight]),
                    position: position,
                )
            }
            try requireArgumentCount(name, arguments, 1, at: position)
            let value = asFloatValue(try checkExpr(arguments[0], scopes: scopes))
            guard isGenFloatType(value.type) else {
                throw error(
                    .type,
                    "Function '\(name)' requires a float scalar or vector argument, found '\(value.type.rawValue)'",
                    at: arguments[0].position,
                )
            }
            let mslName = name == "inversesqrt" ? "rsqrt" : name
            return TypedExpr(type: value.type, kind: .call(mslName, [value]), position: position)

        case "atan2":
            try requireArgumentCount(name, arguments, 2, at: position)
            let left = try checkExpr(arguments[0], scopes: scopes)
            let right = try checkExpr(arguments[1], scopes: scopes)
            let (resultType, convertedLeft, convertedRight) = try unifyFloatPair(name, left, right, at: position)
            return TypedExpr(
                type: resultType,
                kind: .call("atan2", [convertedLeft, convertedRight]),
                position: position,
            )

        case "pow":
            try requireArgumentCount(name, arguments, 2, at: position)
            let left = try checkExpr(arguments[0], scopes: scopes)
            let right = try checkExpr(arguments[1], scopes: scopes)
            let (resultType, convertedLeft, convertedRight) = try unifyFloatPair(name, left, right, at: position)
            return TypedExpr(
                type: resultType,
                kind: .call("pow", [convertedLeft, convertedRight]),
                position: position,
            )

        case "mod":
            try requireArgumentCount(name, arguments, 2, at: position)
            let left = try checkExpr(arguments[0], scopes: scopes)
            let right = try checkExpr(arguments[1], scopes: scopes)
            let (resultType, convertedLeft, convertedRight) = try unifyFloatPair(name, left, right, at: position)
            helpers.insert(.mod)
            return TypedExpr(
                type: resultType,
                kind: .call("three_mod", [convertedLeft, convertedRight]),
                position: position,
            )

        case "min", "max":
            try requireArgumentCount(name, arguments, 2, at: position)
            let left = try checkExpr(arguments[0], scopes: scopes)
            let right = try checkExpr(arguments[1], scopes: scopes)
            let (resultType, converted) = try unifyNumericArguments(name, [left, right], at: position)
            return TypedExpr(type: resultType, kind: .call(name, converted), position: position)

        case "clamp":
            try requireArgumentCount(name, arguments, 3, at: position)
            let value = try checkExpr(arguments[0], scopes: scopes)
            let minimum = try checkExpr(arguments[1], scopes: scopes)
            let maximum = try checkExpr(arguments[2], scopes: scopes)
            let (resultType, converted) = try unifyNumericArguments(name, [value, minimum, maximum], at: position)
            return TypedExpr(type: resultType, kind: .call("clamp", converted), position: position)

        case "saturate":
            try requireArgumentCount(name, arguments, 1, at: position)
            let value = asFloatValue(try checkExpr(arguments[0], scopes: scopes))
            guard isGenFloatType(value.type) else {
                throw error(
                    .type,
                    "Function 'saturate' requires a float scalar or vector argument, found '\(value.type.rawValue)'",
                    at: arguments[0].position,
                )
            }
            return TypedExpr(type: value.type, kind: .call("saturate", [value]), position: position)

        case "step", "smoothstep":
            let expected = name == "step" ? 2 : 3
            try requireArgumentCount(name, arguments, expected, at: position)
            var values: [TypedExpr] = []
            for argument in arguments {
                values.append(try checkExpr(argument, scopes: scopes))
            }
            let (resultType, converted) = try unifyFloatShapeArguments(name, values, at: position)
            return TypedExpr(type: resultType, kind: .call(name, converted), position: position)

        case "mix":
            try requireArgumentCount(name, arguments, 3, at: position)
            let first = try checkExpr(arguments[0], scopes: scopes)
            let second = try checkExpr(arguments[1], scopes: scopes)
            let third = try checkExpr(arguments[2], scopes: scopes)
            let (resultType, convertedFirst, convertedSecond) = try unifyFloatPair(name, first, second, at: position)
            if third.type == .bool {
                guard resultType == .float else {
                    throw error(
                        .type,
                        "Function 'mix' requires a matching bool vector selector, found '\(third.type.rawValue)' for '\(resultType.rawValue)'",
                        at: arguments[2].position,
                    )
                }
                return TypedExpr(
                    type: .float,
                    kind: .ternary(third, convertedSecond, convertedFirst),
                    position: position,
                )
            }
            if third.type.isVector, third.type.scalarElementType == .bool {
                guard resultType.isVector,
                    third.type
                        == ShaderType.vectorType(
                            componentCount: resultType.vectorComponentCount ?? 0,
                            scalar: .bool,
                        )
                else {
                    throw error(
                        .type,
                        "Function 'mix' requires a bool vector selector matching '\(resultType.rawValue)', found '\(third.type.rawValue)'",
                        at: arguments[2].position,
                    )
                }
                return TypedExpr(
                    type: resultType,
                    kind: .call("select", [convertedFirst, convertedSecond, third]),
                    position: position,
                )
            }
            let convertedThird = try coerceToFloatShape(
                third,
                target: resultType,
                functionName: name,
                at: arguments[2].position,
            )
            return TypedExpr(
                type: resultType,
                kind: .call("mix", [convertedFirst, convertedSecond, convertedThird]),
                position: position,
            )

        case "length":
            try requireArgumentCount(name, arguments, 1, at: position)
            let value = asFloatValue(try checkExpr(arguments[0], scopes: scopes))
            guard isGenFloatType(value.type) else {
                throw error(
                    .type,
                    "Function 'length' requires a float scalar or vector argument, found '\(value.type.rawValue)'",
                    at: arguments[0].position,
                )
            }
            return TypedExpr(type: .float, kind: .call("length", [value]), position: position)

        case "distance", "dot", "reflect":
            try requireArgumentCount(name, arguments, 2, at: position)
            let left = try checkExpr(arguments[0], scopes: scopes)
            let right = try checkExpr(arguments[1], scopes: scopes)
            let (resultType, convertedLeft, convertedRight) = try unifyFloatPair(name, left, right, at: position)
            let returnType: ShaderType = (name == "distance" || name == "dot") ? .float : resultType
            return TypedExpr(
                type: returnType,
                kind: .call(name, [convertedLeft, convertedRight]),
                position: position,
            )

        case "cross":
            try requireArgumentCount(name, arguments, 2, at: position)
            let left = try checkExpr(arguments[0], scopes: scopes)
            let right = try checkExpr(arguments[1], scopes: scopes)
            guard left.type == .vec3, right.type == .vec3 else {
                throw error(
                    .type,
                    "Function 'cross' requires vec3 arguments, found '\(left.type.rawValue)' and '\(right.type.rawValue)'",
                    at: position,
                )
            }
            return TypedExpr(type: .vec3, kind: .call("cross", [left, right]), position: position)

        case "normalize":
            try requireArgumentCount(name, arguments, 1, at: position)
            let value = asFloatValue(try checkExpr(arguments[0], scopes: scopes))
            guard isGenFloatType(value.type) else {
                throw error(
                    .type,
                    "Function 'normalize' requires a float scalar or vector argument, found '\(value.type.rawValue)'",
                    at: arguments[0].position,
                )
            }
            return TypedExpr(type: value.type, kind: .call("normalize", [value]), position: position)

        case "refract":
            try requireArgumentCount(name, arguments, 3, at: position)
            let incident = try checkExpr(arguments[0], scopes: scopes)
            let normal = try checkExpr(arguments[1], scopes: scopes)
            let eta = asFloatValue(try checkExpr(arguments[2], scopes: scopes))
            let (resultType, convertedIncident, convertedNormal) = try unifyFloatPair(
                name,
                incident,
                normal,
                at: position,
            )
            guard eta.type == .float else {
                throw error(
                    .type,
                    "Function 'refract' requires a scalar eta, found '\(eta.type.rawValue)'",
                    at: arguments[2].position,
                )
            }
            return TypedExpr(
                type: resultType,
                kind: .call("refract", [convertedIncident, convertedNormal, eta]),
                position: position,
            )

        case "faceforward":
            try requireArgumentCount(name, arguments, 3, at: position)
            var values: [TypedExpr] = []
            for argument in arguments {
                values.append(try checkExpr(argument, scopes: scopes))
            }
            let (resultType, converted) = try unifyFloatShapeArguments(name, values, at: position)
            return TypedExpr(type: resultType, kind: .call("faceforward", converted), position: position)

        case "transpose":
            try requireArgumentCount(name, arguments, 1, at: position)
            let value = try checkExpr(arguments[0], scopes: scopes)
            guard let dimensions = value.type.matrixDimensions,
                let resultType = ShaderType.matrixType(columns: dimensions.rows, rows: dimensions.columns)
            else {
                throw error(
                    .type,
                    "Function 'transpose' requires a matrix argument, found '\(value.type.rawValue)'",
                    at: arguments[0].position,
                )
            }
            return TypedExpr(
                type: resultType,
                kind: .call("transpose", [value]),
                position: position,
            )

        case "determinant":
            try requireArgumentCount(name, arguments, 1, at: position)
            let value = try checkExpr(arguments[0], scopes: scopes)
            guard let dimensions = value.type.matrixDimensions, dimensions.columns == dimensions.rows else {
                throw error(
                    .type,
                    "Function 'determinant' requires a square matrix argument, found '\(value.type.rawValue)'",
                    at: arguments[0].position,
                )
            }
            return TypedExpr(
                type: .float,
                kind: .call("determinant", [value]),
                position: position,
            )

        case "inverse":
            try requireArgumentCount(name, arguments, 1, at: position)
            let value = try checkExpr(arguments[0], scopes: scopes)
            guard let dimensions = value.type.matrixDimensions, dimensions.columns == dimensions.rows else {
                throw error(
                    .type,
                    "Function 'inverse' requires a square matrix argument, found '\(value.type.rawValue)'",
                    at: arguments[0].position,
                )
            }
            helpers.insert(.inverse)
            return TypedExpr(
                type: value.type,
                kind: .call("three_inverse", [value]),
                position: position,
            )

        default:
            return nil
        }
    }

    private func collectUsedSamplers(in statements: [TypedStatement], into used: inout Set<String>) {
        for statement in statements {
            collectUsedSamplers(in: statement, into: &used)
        }
    }

    private func collectUsedSamplers(in statement: TypedStatement, into used: inout Set<String>) {
        switch statement {
        case .declaration(_, _, let initializer, _):
            if let initializer {
                collectUsedSamplers(in: initializer, into: &used)
            }
        case .expression(let expression):
            collectUsedSamplers(in: expression, into: &used)
        case .returnStatement(let value):
            if let value {
                collectUsedSamplers(in: value, into: &used)
            }
        case .block(let body):
            collectUsedSamplers(in: body, into: &used)
        case .conditional(let condition, let thenBranch, let elseBranch):
            collectUsedSamplers(in: condition, into: &used)
            collectUsedSamplers(in: thenBranch, into: &used)
            if let elseBranch {
                collectUsedSamplers(in: elseBranch, into: &used)
            }
        case .discard, .breakStatement, .continueStatement, .empty:
            break
        case .forLoop(let initializer, let condition, let increment, let body):
            if let initializer {
                collectUsedSamplers(in: initializer, into: &used)
            }
            if let condition {
                collectUsedSamplers(in: condition, into: &used)
            }
            if let increment {
                collectUsedSamplers(in: increment, into: &used)
            }
            collectUsedSamplers(in: body, into: &used)
        case .whileLoop(let condition, let body):
            collectUsedSamplers(in: condition, into: &used)
            collectUsedSamplers(in: body, into: &used)
        case .doWhileLoop(let body, let condition):
            collectUsedSamplers(in: body, into: &used)
            collectUsedSamplers(in: condition, into: &used)
        case .switchStatement(let condition, let cases):
            collectUsedSamplers(in: condition, into: &used)
            for switchCase in cases {
                if let label = switchCase.label {
                    collectUsedSamplers(in: label, into: &used)
                }
                collectUsedSamplers(in: switchCase.statements, into: &used)
            }
        }
    }

    private func collectUsedSamplers(in expression: TypedExpr, into used: inout Set<String>) {
        switch expression.kind {
        case .floatLiteral, .intLiteral, .uintLiteral, .boolLiteral, .variable,
            .uniform, .attribute, .varying:
            break
        case .conversion(let child, _), .broadcast(let child, _), .unary(_, let child),
            .member(let child, _):
            collectUsedSamplers(in: child, into: &used)
        case .call(_, let arguments), .userCall(_, let arguments),
            .structConstructor(_, let arguments):
            for argument in arguments {
                collectUsedSamplers(in: argument, into: &used)
            }
        case .arrayConstructor(_, _, let arguments):
            for argument in arguments {
                collectUsedSamplers(in: argument, into: &used)
            }
        case .textureSample(let sampler, let uv):
            used.insert(sampler)
            collectUsedSamplers(in: uv, into: &used)
        case .textureSampleLod(let sampler, let uv, let lod):
            used.insert(sampler)
            collectUsedSamplers(in: uv, into: &used)
            collectUsedSamplers(in: lod, into: &used)
        case .textureSampleGradient(let sampler, let uv, let dx, let dy):
            used.insert(sampler)
            collectUsedSamplers(in: uv, into: &used)
            collectUsedSamplers(in: dx, into: &used)
            collectUsedSamplers(in: dy, into: &used)
        case .textureTexelFetch(let sampler, let coordinate, let lod):
            used.insert(sampler)
            collectUsedSamplers(in: coordinate, into: &used)
            collectUsedSamplers(in: lod, into: &used)
        case .textureSize(let sampler, let lod, _):
            used.insert(sampler)
            if let lod {
                collectUsedSamplers(in: lod, into: &used)
            }
        case .binary(_, let left, let right):
            collectUsedSamplers(in: left, into: &used)
            collectUsedSamplers(in: right, into: &used)
        case .ternary(let condition, let thenExpression, let elseExpression):
            collectUsedSamplers(in: condition, into: &used)
            collectUsedSamplers(in: thenExpression, into: &used)
            collectUsedSamplers(in: elseExpression, into: &used)
        case .comma(let left, let right):
            collectUsedSamplers(in: left, into: &used)
            collectUsedSamplers(in: right, into: &used)
        case .assign(_, let target, let value):
            collectUsedSamplers(in: target, into: &used)
            collectUsedSamplers(in: value, into: &used)
        case .update(_, let target, _):
            collectUsedSamplers(in: target, into: &used)
        case .index(let base, let index):
            collectUsedSamplers(in: base, into: &used)
            collectUsedSamplers(in: index, into: &used)
        case .lvalue(let target):
            collectUsedSamplers(in: target, into: &used)
        case .builtinOutput:
            break
        }
    }

    private func collectUsedSamplers(in target: TypedTarget, into used: inout Set<String>) {
        switch target {
        case .variable, .varyingOutput, .fragmentOutput, .position:
            break
        case .member(let base, _):
            collectUsedSamplers(in: base, into: &used)
        case .index(let base, let index):
            collectUsedSamplers(in: base, into: &used)
            collectUsedSamplers(in: index, into: &used)
        }
    }

    private func normalizeFloatLiteral(_ raw: String) -> String {
        var text = raw
        if text.hasPrefix(".") {
            text = "0" + text
        }
        if let exponentIndex = text.firstIndex(where: { $0 == "e" || $0 == "E" }) {
            let mantissa = text[..<exponentIndex]
            if !mantissa.contains(".") {
                text.insert(contentsOf: ".0", at: exponentIndex)
            }
        }
        if text.hasSuffix(".") {
            text += "0"
        }
        if let dotIndex = text.firstIndex(of: ".") {
            let afterDot = text.index(after: dotIndex)
            if afterDot < text.endIndex {
                let next = text[afterDot]
                if next == "e" || next == "E" {
                    text.insert("0", at: afterDot)
                }
            }
        }
        return text
    }

    private func error(
        _ kind: ShaderTranspilerError.Kind,
        _ message: String,
        at position: SourcePosition,
    ) -> ShaderTranspilerError {
        ShaderTranspilerError(kind: kind, message: message, line: position.line, column: position.column)
    }
}
