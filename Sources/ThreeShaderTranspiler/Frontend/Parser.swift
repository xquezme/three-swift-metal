struct Parser {
    private let tokens: [Token]
    private var index = 0
    private var structNames: Set<String> = []

    private static let supportedTypeNames: Set<String> = [
        "float", "int", "uint", "bool",
        "vec2", "vec3", "vec4",
        "ivec2", "ivec3", "ivec4",
        "uvec2", "uvec3", "uvec4",
        "bvec2", "bvec3", "bvec4",
        "mat2", "mat2x2", "mat2x3", "mat2x4",
        "mat3x2", "mat3", "mat3x3", "mat3x4",
        "mat4x2", "mat4x3", "mat4", "mat4x4",
        "sampler2D", "samplerCube", "sampler3D", "sampler2DArray",
    ]

    private static let precisionQualifiers: Set<String> = ["highp", "mediump", "lowp"]

    private static let unsupportedTypeNames: Set<String> = [
        "double", "dvec2", "dvec3", "dvec4",
        "dmat2", "dmat3", "dmat4", "dmat2x2", "dmat2x3", "dmat2x4",
        "dmat3x2", "dmat3x3", "dmat3x4", "dmat4x2", "dmat4x3", "dmat4x4",
        "sampler1D", "sampler1DShadow", "sampler2DShadow", "samplerCubeShadow",
        "sampler2DArrayShadow", "sampler2DMS", "sampler2DMSArray",
        "isampler2D", "isampler3D", "isamplerCube", "isampler2DArray",
        "usampler2D", "usampler3D", "usamplerCube", "usampler2DArray",
        "image2D", "image3D", "imageCube", "image2DArray",
    ]

    private static let storageKeywords: Set<String> = ["uniform", "attribute", "varying", "in", "out"]

    private static let unsupportedKeywords: Set<String> = [
        "buffer", "shared", "flat", "smooth", "centroid", "invariant", "subroutine",
    ]

    private static let controlFlowKeywords: Set<String> = [
        "if", "else", "discard", "return", "for", "while", "do", "switch", "case", "default",
        "break", "continue", "struct", "const", "precision", "layout", "void", "true", "false",
    ]

    private static let reservedWords: Set<String> =
        supportedTypeNames
        .union(unsupportedTypeNames)
        .union(storageKeywords)
        .union(unsupportedKeywords)
        .union(controlFlowKeywords)
        .union(precisionQualifiers)
        .union(["inout", "texture", "texture2D"])

    init(tokens: [Token]) {
        self.tokens = tokens
    }

    mutating func parseProgram() throws -> ShaderProgram {
        var structs: [ShaderStructDefinition] = []
        var globals: [GlobalDeclaration] = []
        var functions: [FunctionDefinition] = []

        while current.kind != .eof {
            if current.kind == .preprocessor {
                throw unsupportedError("Preprocessor directives are not supported", at: current.position)
            }
            if current.kind == .semicolon {
                advance()
                continue
            }
            guard case .identifier(let name) = current.kind else {
                throw parserError("Expected function definition 'void main()'", at: current.position)
            }

            if name == "precision" {
                try skipPrecisionStatement()
                continue
            }
            if name == "layout" {
                try skipLayoutQualifier()
                continue
            }
            if name == "struct" {
                let definition = try parseStructDefinition()
                structs.append(definition)
                structNames.insert(definition.name)
                continue
            }
            if name == "const" {
                globals.append(try parseGlobalConstant())
                continue
            }
            if Self.storageKeywords.contains(name) {
                globals.append(try parseGlobalInterfaceDeclaration())
                continue
            }
            if Self.unsupportedKeywords.contains(name) {
                throw unsupportedError(Self.unsupportedMessage(for: name), at: current.position)
            }
            if name == "void" || isTypeStart(name) {
                if isFunctionStart() {
                    functions.append(try parseFunction())
                    continue
                }
                if NameMatchesType(typeName: name) {
                    throw unsupportedError("Global variable declarations are not supported", at: current.position)
                }
                throw parserError("Expected function definition 'void main()'", at: current.position)
            }
            throw parserError("Expected function definition 'void main()'", at: current.position)
        }

        let mainPosition: SourcePosition
        if let main = functions.first(where: { $0.name == "main" && $0.body != nil }) {
            mainPosition = main.position
        } else {
            mainPosition = current.position
        }
        guard functions.contains(where: { $0.name == "main" && $0.body != nil }) else {
            throw parserError("Expected function definition 'void main()'", at: mainPosition)
        }

        return ShaderProgram(
            structs: structs,
            globals: globals,
            functions: functions,
            endPosition: current.position,
        )
    }

    private func NameMatchesType(typeName: String) -> Bool {
        Self.supportedTypeNames.contains(typeName) || structNames.contains(typeName)
    }

    private func isTypeStart(_ name: String) -> Bool {
        Self.supportedTypeNames.contains(name) || structNames.contains(name) || Self.unsupportedTypeNames.contains(name)
    }

    private func isFunctionStart() -> Bool {
        guard case .identifier(let name) = current.kind else { return false }
        if name == "void" {
            let next = peekTokenIndex(1)
            return caseIdentifier(token(at: next)) && token(at: next + 1).kind == .leftParen
        }
        if !isTypeStart(name) { return false }
        var next = peekTokenIndex(1)
        if token(at: next).kind == .leftBracket {
            guard let afterBracket = skipBalancedBracket(from: next) else { return false }
            next = afterBracket
        }
        let nameToken = token(at: next)
        guard case .identifier = nameToken.kind else { return false }
        return token(at: next + 1).kind == .leftParen
    }

    private func caseIdentifier(_ token: Token) -> Bool {
        if case .identifier = token.kind { return true }
        return false
    }

    private mutating func skipPrecisionStatement() throws {
        let start = current
        advance()
        while current.kind != .semicolon {
            if current.kind == .eof {
                throw parserError("Expected ';' after precision statement", at: start.position)
            }
            advance()
        }
        advance()
    }

    private mutating func skipLayoutQualifier() throws {
        let layoutToken = advance()
        guard current.kind == .leftParen else {
            throw parserError("Expected '(' after 'layout'", at: current.position)
        }
        var depth = 0
        repeat {
            if current.kind == .eof {
                throw parserError("Expected ')' to close layout qualifier", at: layoutToken.position)
            }
            if current.kind == .leftParen { depth += 1 }
            if current.kind == .rightParen { depth -= 1 }
            advance()
        } while depth > 0
    }

    private mutating func parseStructDefinition() throws -> ShaderStructDefinition {
        let structToken = advance()
        guard case .identifier(let name) = current.kind else {
            throw parserError("Expected struct name after 'struct'", at: current.position)
        }
        let nameToken = advance()
        if Self.reservedWords.contains(name) {
            throw parserError("Reserved word '\(name)' cannot be used as a struct name", at: nameToken.position)
        }
        guard current.kind == .leftBrace else {
            throw parserError("Expected '{' after struct name '\(name)'", at: current.position)
        }
        advance()

        var fields: [StructField] = []
        while current.kind != .rightBrace {
            if current.kind == .eof {
                throw parserError(
                    "Unexpected end of input: expected '}' to close struct '\(name)'",
                    at: current.position,
                )
            }
            let (fieldType, typeToken) = try parseType()
            guard case .identifier(let fieldName) = current.kind else {
                throw parserError("Expected field name after type '\(fieldType.rawValue)'", at: current.position)
            }
            let fieldToken = advance()
            if Self.reservedWords.contains(fieldName) {
                throw parserError(
                    "Reserved word '\(fieldName)' cannot be used as a field name",
                    at: fieldToken.position,
                )
            }
            var resolvedType = fieldType
            if current.kind == .leftBracket {
                let size = try parseArraySize()
                if resolvedType.isArray {
                    throw unsupportedError("Multidimensional arrays are not supported", at: current.position)
                }
                resolvedType = .array(resolvedType, size)
            }
            guard current.kind == .semicolon else {
                throw parserError("Expected ';' after struct field", at: current.position)
            }
            advance()
            if fields.contains(where: { $0.name == fieldName }) {
                throw parserError(
                    "Field '\(fieldName)' is already declared in struct '\(name)'",
                    at: fieldToken.position,
                )
            }
            fields.append(StructField(name: fieldName, type: resolvedType, position: fieldToken.position))
            _ = typeToken
        }
        advance()

        guard current.kind == .semicolon else {
            throw parserError("Expected ';' after struct definition", at: current.position)
        }
        advance()
        return ShaderStructDefinition(name: name, fields: fields, position: structToken.position)
    }

    private mutating func parseGlobalConstant() throws -> GlobalDeclaration {
        let constToken = advance()
        let (baseType, typeToken) = try parseType()
        var type = baseType
        if case .identifier(let name) = current.kind, Self.reservedWords.contains(name) {
            throw parserError("Reserved word '\(name)' cannot be used as a variable name", at: current.position)
        }
        guard case .identifier(let name) = current.kind else {
            throw parserError("Expected variable name after type '\(type.rawValue)'", at: current.position)
        }
        let nameToken = advance()
        if current.kind == .leftBracket {
            let size = try parseArraySize()
            if type.isArray {
                throw unsupportedError("Multidimensional arrays are not supported", at: current.position)
            }
            type = .array(type, size)
        }
        guard current.kind == .assign else {
            throw parserError("Expected '=' in const declaration", at: current.position)
        }
        advance()
        let initializer: Expr
        if current.kind == .leftBrace {
            initializer = try parseInitializerList()
        } else {
            initializer = try parseExpression()
        }
        if current.kind == .comma {
            throw unsupportedError("Multiple declarations in one statement are not supported", at: current.position)
        }
        guard current.kind == .semicolon else {
            throw parserError("Expected ';' after variable declaration", at: current.position)
        }
        advance()
        return GlobalDeclaration(
            storage: .constant,
            type: type,
            name: name,
            initializer: initializer,
            keywordPosition: constToken.position,
            typePosition: typeToken.position,
            namePosition: nameToken.position,
        )
    }

    private mutating func parseGlobalInterfaceDeclaration() throws -> GlobalDeclaration {
        let keywordToken = advance()
        guard case .identifier(let keyword) = keywordToken.kind else {
            throw parserError("Expected declaration keyword", at: keywordToken.position)
        }
        let storage: ShaderGlobalStorage
        switch keyword {
        case "uniform":
            storage = .uniform
        case "attribute":
            storage = .attribute
        case "varying":
            storage = .varying
        case "in":
            storage = .input
        default:
            storage = .output
        }

        let (baseType, typeToken) = try parseType()
        var type = baseType
        guard case .identifier(let name) = current.kind else {
            throw parserError("Expected variable name after type '\(type.rawValue)'", at: current.position)
        }
        let nameToken = advance()
        if Self.reservedWords.contains(name) {
            throw parserError("Reserved word '\(name)' cannot be used as a variable name", at: nameToken.position)
        }
        if current.kind == .leftBracket {
            let size = try parseArraySize()
            if type.isArray {
                throw unsupportedError("Multidimensional arrays are not supported", at: current.position)
            }
            type = .array(type, size)
        }
        if current.kind == .assign {
            throw unsupportedError("Initializers on global declarations are not supported", at: current.position)
        }
        guard current.kind == .semicolon else {
            if current.kind == .comma {
                throw unsupportedError(
                    "Multiple declarations in one statement are not supported",
                    at: current.position,
                )
            }
            throw parserError("Expected ';' after \(keyword) declaration", at: current.position)
        }
        advance()
        return GlobalDeclaration(
            storage: storage,
            type: type,
            name: name,
            initializer: nil,
            keywordPosition: keywordToken.position,
            typePosition: typeToken.position,
            namePosition: nameToken.position,
        )
    }

    private mutating func parseFunction() throws -> FunctionDefinition {
        let returnToken = current
        let returnType: ShaderType?
        if case .identifier(let name) = current.kind, name == "void" {
            advance()
            returnType = nil
        } else {
            let (type, _) = try parseType()
            returnType = type
        }
        guard case .identifier(let name) = current.kind else {
            throw parserError("Expected function name", at: current.position)
        }
        let nameToken = advance()
        if Self.reservedWords.contains(name) {
            throw parserError("Reserved word '\(name)' cannot be used as a function name", at: nameToken.position)
        }
        guard current.kind == .leftParen else {
            throw parserError("Expected '(' after '\(name)'", at: current.position)
        }
        advance()

        var parameters: [ShaderFunctionParameter] = []
        if current.kind != .rightParen {
            while true {
                var qualifier: ParameterQualifier = .input
                var isConst = false
                var qualifierPosition = current.position
                while case .identifier(let qualifierName) = current.kind {
                    if qualifierName == "const" {
                        isConst = true
                        qualifierPosition = current.position
                        advance()
                    } else if qualifierName == "in" {
                        qualifier = .input
                        qualifierPosition = current.position
                        advance()
                    } else if qualifierName == "out" {
                        qualifier = .output
                        qualifierPosition = current.position
                        advance()
                    } else if qualifierName == "inout" {
                        qualifier = .inputOutput
                        qualifierPosition = current.position
                        advance()
                    } else if Self.precisionQualifiers.contains(qualifierName) {
                        advance()
                    } else {
                        break
                    }
                }
                let (baseType, _) = try parseType()
                var type = baseType
                var name: String?
                var namePosition: SourcePosition?
                if case .identifier(let parameterName) = current.kind {
                    let token = advance()
                    name = parameterName
                    namePosition = token.position
                    if Self.reservedWords.contains(parameterName) {
                        throw parserError(
                            "Reserved word '\(parameterName)' cannot be used as a parameter name",
                            at: token.position,
                        )
                    }
                }
                if current.kind == .leftBracket {
                    let size = try parseArraySize()
                    if type.isArray {
                        throw unsupportedError("Multidimensional arrays are not supported", at: current.position)
                    }
                    type = .array(type, size)
                }
                parameters.append(
                    ShaderFunctionParameter(
                        qualifier: qualifier,
                        isConst: isConst,
                        type: type,
                        name: name,
                        position: qualifierPosition,
                        namePosition: namePosition,
                    )
                )
                if current.kind == .comma {
                    advance()
                    continue
                }
                break
            }
        }
        guard current.kind == .rightParen else {
            throw parserError("Expected ')' after parameters to '\(name)'", at: current.position)
        }
        advance()

        var body: [Statement]?
        if current.kind == .semicolon {
            advance()
            body = nil
        } else {
            guard current.kind == .leftBrace else {
                throw parserError("Expected '{' or ';' after function signature", at: current.position)
            }
            advance()
            var statements: [Statement] = []
            while current.kind != .rightBrace {
                if current.kind == .eof {
                    throw parserError(
                        "Unexpected end of input: expected '}' to close function '\(name)'",
                        at: current.position,
                    )
                }
                statements.append(try parseStatement())
            }
            advance()
            body = statements
        }
        return FunctionDefinition(
            name: name,
            returnType: returnType,
            parameters: parameters,
            body: body,
            position: returnToken.position,
            namePosition: nameToken.position,
        )
    }

    private mutating func parseType() throws -> (ShaderType, Token) {
        guard case .identifier(let name) = current.kind else {
            throw parserError("Expected type", at: current.position)
        }
        let token = current
        if Self.unsupportedTypeNames.contains(name) {
            throw unsupportedError("Type '\(name)' is not supported", at: token.position)
        }
        let baseType: ShaderType
        if structNames.contains(name) {
            baseType = .structType(name)
        } else if let type = ShaderType(rawValue: name), Self.supportedTypeNames.contains(name) {
            baseType = type
        } else {
            throw parserError("Expected type, found '\(name)'", at: token.position)
        }
        advance()
        var type = baseType
        if current.kind == .leftBracket {
            let size = try parseArraySize()
            if type.isArray {
                throw unsupportedError("Multidimensional arrays are not supported", at: current.position)
            }
            type = .array(baseType, size)
        }
        return (type, token)
    }

    private mutating func parseArraySize() throws -> Int {
        let bracketToken = current
        guard bracketToken.kind == .leftBracket else {
            throw parserError("Expected '['", at: bracketToken.position)
        }
        advance()
        guard current.kind != .rightBracket else {
            throw parserError("Expected array size expression", at: current.position)
        }
        let sizeExpr = try parseExpression()
        guard current.kind == .rightBracket else {
            throw parserError("Expected ']' after array size", at: current.position)
        }
        advance()
        return try evaluateConstantInt(sizeExpr)
    }

    private mutating func parseStatement() throws -> Statement {
        let token = current
        switch token.kind {
        case .preprocessor:
            throw unsupportedError("Preprocessor directives are not supported", at: token.position)
        case .leftBrace:
            return try parseBlock()
        case .semicolon:
            advance()
            return .empty(position: token.position)
        case .identifier(let name):
            if name == "if" {
                return try parseConditional()
            }
            if name == "else" {
                throw parserError("Unexpected 'else' without matching 'if'", at: token.position)
            }
            if name == "discard" {
                return try parseDiscard()
            }
            if name == "return" {
                return try parseReturn()
            }
            if name == "break" || name == "continue" {
                advance()
                guard current.kind == .semicolon else {
                    throw parserError("Expected ';' after \(name)", at: current.position)
                }
                advance()
                return name == "break"
                    ? .breakStatement(position: token.position) : .continueStatement(position: token.position)
            }
            if name == "for" {
                return try parseForLoop()
            }
            if name == "while" {
                return try parseWhileLoop()
            }
            if name == "do" {
                return try parseDoWhileLoop()
            }
            if name == "switch" {
                return try parseSwitch()
            }
            if name == "case" || name == "default" {
                throw parserError("Unexpected '\(name)' outside switch", at: token.position)
            }
            if name == "struct" {
                throw unsupportedError("Struct definitions are only supported at global scope", at: token.position)
            }
            if name == "precision" {
                try skipPrecisionStatement()
                return .empty(position: token.position)
            }
            if name == "layout" {
                throw unsupportedError("Layout qualifiers are only supported at global scope", at: token.position)
            }
            if name == "uniform" || name == "attribute" || name == "varying" {
                throw unsupportedError(Self.unsupportedMessage(for: name), at: token.position)
            }
            if name == "in" || name == "out" || name == "inout" {
                throw unsupportedError(Self.unsupportedMessage(for: name), at: token.position)
            }
            if Self.unsupportedKeywords.contains(name) {
                throw unsupportedError(Self.unsupportedMessage(for: name), at: token.position)
            }
            if name == "const" || Self.precisionQualifiers.contains(name) {
                var isConst = false
                while case .identifier(let qualifier) = current.kind {
                    if qualifier == "const" {
                        isConst = true
                        advance()
                    } else if Self.precisionQualifiers.contains(qualifier) {
                        advance()
                    } else {
                        break
                    }
                }
                return try parseDeclarationStatement(isConst: isConst)
            }
            if isDeclarationStart() {
                return try parseDeclarationStatement(isConst: false)
            }
            return try parseExpressionStatement()
        default:
            return try parseExpressionStatement()
        }
    }

    private func isDeclarationStart() -> Bool {
        guard case .identifier(let name) = current.kind else { return false }
        guard isTypeStart(name) else { return false }
        var next = peekTokenIndex(1)
        if token(at: next).kind == .leftBracket {
            guard let afterBracket = skipBalancedBracket(from: next) else { return false }
            next = afterBracket
        }
        if case .identifier = token(at: next).kind {
            return true
        }
        return false
    }

    private func skipBalancedBracket(from start: Int) -> Int? {
        var position = start
        var depth = 0
        while position < tokens.count {
            switch tokens[position].kind {
            case .leftBracket:
                depth += 1
            case .rightBracket:
                depth -= 1
                if depth == 0 {
                    return position + 1
                }
            case .eof:
                return nil
            default:
                break
            }
            position += 1
        }
        return nil
    }

    private mutating func parseDeclarationStatement(isConst: Bool) throws -> Statement {
        let (baseType, typeToken) = try parseType()
        var type = baseType
        guard case .identifier(let name) = current.kind else {
            throw parserError("Expected variable name after type '\(type.rawValue)'", at: current.position)
        }
        let nameToken = advance()
        if Self.reservedWords.contains(name) {
            throw parserError("Reserved word '\(name)' cannot be used as a variable name", at: nameToken.position)
        }
        if current.kind == .leftBracket {
            let size = try parseArraySize()
            if type.isArray {
                throw unsupportedError("Multidimensional arrays are not supported", at: current.position)
            }
            type = .array(type, size)
        }
        var initializer: Expr?
        if current.kind == .assign {
            advance()
            if current.kind == .leftBrace {
                initializer = try parseInitializerList()
            } else {
                initializer = try parseExpression()
            }
        }
        guard current.kind == .semicolon else {
            if current.kind == .comma {
                throw unsupportedError(
                    "Multiple declarations in one statement are not supported",
                    at: current.position,
                )
            }
            throw parserError("Expected ';' after variable declaration", at: current.position)
        }
        advance()
        return .declaration(
            type: type,
            name: name,
            initializer: initializer,
            isConst: isConst,
            typePosition: typeToken.position,
            namePosition: nameToken.position,
        )
    }

    private mutating func parseInitializerList() throws -> Expr {
        let openToken = advance()
        var elements: [Expr] = []
        if current.kind != .rightBrace {
            while true {
                elements.append(try parseAssignmentExpression())
                if current.kind == .comma {
                    advance()
                    if current.kind == .rightBrace {
                        break
                    }
                    continue
                }
                break
            }
        }
        guard current.kind == .rightBrace else {
            throw parserError("Expected '}' to close initializer list", at: current.position)
        }
        advance()
        return Expr(kind: .initializerList(elements), position: openToken.position)
    }

    private mutating func parseBlock() throws -> Statement {
        let openToken = advance()
        var statements: [Statement] = []
        while current.kind != .rightBrace {
            if current.kind == .eof {
                throw parserError(
                    "Unexpected end of input: expected '}' to close block",
                    at: current.position,
                )
            }
            statements.append(try parseStatement())
        }
        advance()
        return .block(statements, position: openToken.position)
    }

    private mutating func parseConditional() throws -> Statement {
        let ifToken = advance()
        guard current.kind == .leftParen else {
            throw parserError("Expected '(' after 'if'", at: current.position)
        }
        advance()
        let condition = try parseExpression()
        guard current.kind == .rightParen else {
            throw parserError("Expected ')' after if condition", at: current.position)
        }
        advance()
        let thenBranch = try parseStatement()
        var elseBranch: Statement?
        if case .identifier(let name) = current.kind, name == "else" {
            advance()
            elseBranch = try parseStatement()
        }
        return .conditional(
            condition: condition,
            thenBranch: thenBranch,
            elseBranch: elseBranch,
            position: ifToken.position,
        )
    }

    private mutating func parseDiscard() throws -> Statement {
        let discardToken = advance()
        guard current.kind == .semicolon else {
            throw parserError("Expected ';' after discard", at: current.position)
        }
        advance()
        return .discard(position: discardToken.position)
    }

    private mutating func parseReturn() throws -> Statement {
        let returnToken = advance()
        if current.kind == .semicolon {
            advance()
            return .returnStatement(value: nil, position: returnToken.position)
        }
        let value = try parseExpression()
        guard current.kind == .semicolon else {
            throw parserError("Expected ';' after return statement", at: current.position)
        }
        advance()
        return .returnStatement(value: value, position: returnToken.position)
    }

    private mutating func parseForLoop() throws -> Statement {
        let forToken = advance()
        guard current.kind == .leftParen else {
            throw parserError("Expected '(' after 'for'", at: current.position)
        }
        advance()
        var initializer: Statement?
        if current.kind == .semicolon {
            advance()
        } else if isDeclarationStart() || isLocalDeclarationQualifier() {
            initializer = try parseForDeclaration()
        } else {
            let initExpr = try parseExpression()
            guard current.kind == .semicolon else {
                throw parserError("Expected ';' after for initializer", at: current.position)
            }
            advance()
            initializer = .expression(initExpr, position: initExpr.position)
        }
        var condition: Expr?
        if current.kind != .semicolon {
            condition = try parseExpression()
        }
        guard current.kind == .semicolon else {
            throw parserError("Expected ';' after for condition", at: current.position)
        }
        advance()
        var increment: Expr?
        if current.kind != .rightParen {
            increment = try parseExpression()
        }
        guard current.kind == .rightParen else {
            throw parserError("Expected ')' after for clauses", at: current.position)
        }
        advance()
        let body = try parseStatement()
        return .forLoop(
            initializer: initializer,
            condition: condition,
            increment: increment,
            body: body,
            position: forToken.position,
        )
    }

    private func isLocalDeclarationQualifier() -> Bool {
        if case .identifier(let name) = current.kind {
            return name == "const" || Self.precisionQualifiers.contains(name)
        }
        return false
    }

    private mutating func parseForDeclaration() throws -> Statement {
        var isConst = false
        while case .identifier(let qualifier) = current.kind {
            if qualifier == "const" {
                isConst = true
                advance()
            } else if Self.precisionQualifiers.contains(qualifier) {
                advance()
            } else {
                break
            }
        }
        return try parseDeclarationStatement(isConst: isConst)
    }

    private mutating func parseWhileLoop() throws -> Statement {
        let whileToken = advance()
        guard current.kind == .leftParen else {
            throw parserError("Expected '(' after 'while'", at: current.position)
        }
        advance()
        let condition = try parseExpression()
        guard current.kind == .rightParen else {
            throw parserError("Expected ')' after while condition", at: current.position)
        }
        advance()
        let body = try parseStatement()
        return .whileLoop(condition: condition, body: body, position: whileToken.position)
    }

    private mutating func parseDoWhileLoop() throws -> Statement {
        let doToken = advance()
        let body = try parseStatement()
        guard case .identifier(let name) = current.kind, name == "while" else {
            throw parserError("Expected 'while' after do body", at: current.position)
        }
        advance()
        guard current.kind == .leftParen else {
            throw parserError("Expected '(' after 'while'", at: current.position)
        }
        advance()
        let condition = try parseExpression()
        guard current.kind == .rightParen else {
            throw parserError("Expected ')' after do-while condition", at: current.position)
        }
        advance()
        guard current.kind == .semicolon else {
            throw parserError("Expected ';' after do-while statement", at: current.position)
        }
        advance()
        return .doWhileLoop(body: body, condition: condition, position: doToken.position)
    }

    private mutating func parseSwitch() throws -> Statement {
        let switchToken = advance()
        guard current.kind == .leftParen else {
            throw parserError("Expected '(' after 'switch'", at: current.position)
        }
        advance()
        let condition = try parseExpression()
        guard current.kind == .rightParen else {
            throw parserError("Expected ')' after switch condition", at: current.position)
        }
        advance()
        guard current.kind == .leftBrace else {
            throw parserError("Expected '{' after switch condition", at: current.position)
        }
        advance()
        var cases: [ShaderSwitchCase] = []
        while current.kind != .rightBrace {
            if current.kind == .eof {
                throw parserError("Unexpected end of input: expected '}' to close switch", at: current.position)
            }
            let caseToken = current
            var label: Expr?
            if case .identifier(let name) = current.kind, name == "case" {
                advance()
                label = try parseAssignmentExpression()
                guard current.kind == .colon else {
                    throw parserError("Expected ':' after case label", at: current.position)
                }
                advance()
            } else if case .identifier(let name) = current.kind, name == "default" {
                advance()
                guard current.kind == .colon else {
                    throw parserError("Expected ':' after default label", at: current.position)
                }
                advance()
            } else {
                throw parserError("Expected 'case' or 'default' in switch", at: current.position)
            }
            var statements: [Statement] = []
            while current.kind != .rightBrace {
                if case .identifier(let name) = current.kind, name == "case" || name == "default" {
                    break
                }
                if current.kind == .eof {
                    throw parserError("Unexpected end of input: expected '}' to close switch", at: current.position)
                }
                statements.append(try parseStatement())
            }
            cases.append(ShaderSwitchCase(label: label, statements: statements, position: caseToken.position))
        }
        advance()
        return .switchStatement(condition: condition, cases: cases, position: switchToken.position)
    }

    private mutating func parseExpressionStatement() throws -> Statement {
        let start = current
        let expression = try parseExpression()
        guard current.kind == .semicolon else {
            if case .assign = expression.kind {
                throw parserError("Expected ';' after assignment", at: current.position)
            }
            throw parserError("Expected ';' after expression", at: current.position)
        }
        advance()
        return .expression(expression, position: start.position)
    }

    private mutating func parseExpression() throws -> Expr {
        try parseCommaExpression()
    }

    private mutating func parseCommaExpression() throws -> Expr {
        var expression = try parseAssignmentExpression()
        while current.kind == .comma {
            let operatorToken = advance()
            let right = try parseAssignmentExpression()
            expression = Expr(kind: .comma(expression, right), position: operatorToken.position)
        }
        return expression
    }

    private mutating func parseAssignmentExpression() throws -> Expr {
        let left = try parseTernaryExpression()
        if let op = assignmentOperator(for: current.kind) {
            let operatorToken = advance()
            let right = try parseAssignmentExpression()
            return Expr(kind: .assign(op, left, right), position: operatorToken.position)
        }
        return left
    }

    private func assignmentOperator(for kind: TokenKind) -> AssignOperator? {
        switch kind {
        case .assign: .assign
        case .plusAssign: .add
        case .minusAssign: .subtract
        case .starAssign: .multiply
        case .slashAssign: .divide
        case .percentAssign: .modulo
        case .shiftLeftAssign: .shiftLeft
        case .shiftRightAssign: .shiftRight
        case .bitwiseAndAssign: .bitwiseAnd
        case .bitwiseXorAssign: .bitwiseXor
        case .bitwiseOrAssign: .bitwiseOr
        default: nil
        }
    }

    private mutating func parseTernaryExpression() throws -> Expr {
        let condition = try parseLogicalOr()
        guard current.kind == .question else { return condition }
        let questionToken = advance()
        let thenExpression = try parseExpression()
        guard current.kind == .colon else {
            throw parserError("Expected ':' in conditional expression", at: current.position)
        }
        advance()
        let elseExpression = try parseAssignmentExpression()
        return Expr(
            kind: .ternary(condition, thenExpression, elseExpression),
            position: questionToken.position,
        )
    }

    private mutating func parseLogicalOr() throws -> Expr {
        var expression = try parseLogicalAnd()
        while current.kind == .logicalOr {
            let operatorToken = advance()
            let right = try parseLogicalAnd()
            expression = Expr(kind: .binary(.logicalOr, expression, right), position: operatorToken.position)
        }
        return expression
    }

    private mutating func parseLogicalAnd() throws -> Expr {
        var expression = try parseBitwiseOr()
        while current.kind == .logicalAnd {
            let operatorToken = advance()
            let right = try parseBitwiseOr()
            expression = Expr(kind: .binary(.logicalAnd, expression, right), position: operatorToken.position)
        }
        return expression
    }

    private mutating func parseBitwiseOr() throws -> Expr {
        var expression = try parseBitwiseXor()
        while current.kind == .pipe {
            let operatorToken = advance()
            let right = try parseBitwiseXor()
            expression = Expr(kind: .binary(.bitwiseOr, expression, right), position: operatorToken.position)
        }
        return expression
    }

    private mutating func parseBitwiseXor() throws -> Expr {
        var expression = try parseBitwiseAnd()
        while current.kind == .caret {
            let operatorToken = advance()
            let right = try parseBitwiseAnd()
            expression = Expr(kind: .binary(.bitwiseXor, expression, right), position: operatorToken.position)
        }
        return expression
    }

    private mutating func parseBitwiseAnd() throws -> Expr {
        var expression = try parseEquality()
        while current.kind == .ampersand {
            let operatorToken = advance()
            let right = try parseEquality()
            expression = Expr(kind: .binary(.bitwiseAnd, expression, right), position: operatorToken.position)
        }
        return expression
    }

    private mutating func parseEquality() throws -> Expr {
        var expression = try parseRelational()
        while current.kind == .equal || current.kind == .notEqual {
            let operatorToken = advance()
            let op: BinaryOperator = operatorToken.kind == .equal ? .equal : .notEqual
            let right = try parseRelational()
            expression = Expr(kind: .binary(op, expression, right), position: operatorToken.position)
        }
        return expression
    }

    private mutating func parseRelational() throws -> Expr {
        var expression = try parseShift()
        while current.kind == .less || current.kind == .greater
            || current.kind == .lessEqual || current.kind == .greaterEqual
        {
            let operatorToken = advance()
            let op: BinaryOperator
            switch operatorToken.kind {
            case .less:
                op = .less
            case .greater:
                op = .greater
            case .lessEqual:
                op = .lessEqual
            default:
                op = .greaterEqual
            }
            let right = try parseShift()
            expression = Expr(kind: .binary(op, expression, right), position: operatorToken.position)
        }
        return expression
    }

    private mutating func parseShift() throws -> Expr {
        var expression = try parseAdditive()
        while current.kind == .shiftLeft || current.kind == .shiftRight {
            let operatorToken = advance()
            let op: BinaryOperator = operatorToken.kind == .shiftLeft ? .shiftLeft : .shiftRight
            let right = try parseAdditive()
            expression = Expr(kind: .binary(op, expression, right), position: operatorToken.position)
        }
        return expression
    }

    private mutating func parseAdditive() throws -> Expr {
        var expression = try parseMultiplicative()
        while current.kind == .plus || current.kind == .minus {
            let operatorToken = advance()
            let op: BinaryOperator = operatorToken.kind == .plus ? .add : .subtract
            let right = try parseMultiplicative()
            expression = Expr(kind: .binary(op, expression, right), position: operatorToken.position)
        }
        return expression
    }

    private mutating func parseMultiplicative() throws -> Expr {
        var expression = try parseUnary()
        while current.kind == .star || current.kind == .slash || current.kind == .percent {
            let operatorToken = advance()
            let op: BinaryOperator
            switch operatorToken.kind {
            case .star:
                op = .multiply
            case .slash:
                op = .divide
            default:
                op = .modulo
            }
            let right = try parseUnary()
            expression = Expr(kind: .binary(op, expression, right), position: operatorToken.position)
        }
        return expression
    }

    private mutating func parseUnary() throws -> Expr {
        switch current.kind {
        case .bang:
            let operatorToken = advance()
            let operand = try parseUnary()
            return Expr(kind: .unary(.logicalNot, operand), position: operatorToken.position)
        case .tilde:
            let operatorToken = advance()
            let operand = try parseUnary()
            return Expr(kind: .unary(.bitwiseNot, operand), position: operatorToken.position)
        case .minus:
            let operatorToken = advance()
            let operand = try parseUnary()
            return Expr(kind: .unary(.negate, operand), position: operatorToken.position)
        case .plus:
            let operatorToken = advance()
            let operand = try parseUnary()
            return Expr(kind: .unary(.plus, operand), position: operatorToken.position)
        case .plusPlus:
            let operatorToken = advance()
            let operand = try parseUnary()
            return Expr(kind: .unary(.increment, operand), position: operatorToken.position)
        case .minusMinus:
            let operatorToken = advance()
            let operand = try parseUnary()
            return Expr(kind: .unary(.decrement, operand), position: operatorToken.position)
        default:
            return try parsePostfix()
        }
    }

    private mutating func parsePostfix() throws -> Expr {
        var expression = try parsePrimary()
        while true {
            if current.kind == .dot {
                let dotToken = advance()
                guard case .identifier(let component) = current.kind else {
                    throw parserError("Expected swizzle name after '.'", at: current.position)
                }
                advance()
                expression = Expr(kind: .member(expression, component), position: dotToken.position)
            } else if current.kind == .leftBracket {
                let bracketToken = advance()
                let indexExpression = try parseExpression()
                guard current.kind == .rightBracket else {
                    throw parserError("Expected ']' after index expression", at: current.position)
                }
                advance()
                expression = Expr(kind: .index(expression, indexExpression), position: bracketToken.position)
            } else if current.kind == .plusPlus || current.kind == .minusMinus {
                let operatorToken = advance()
                let op: UnaryOperator = operatorToken.kind == .plusPlus ? .increment : .decrement
                expression = Expr(kind: .postfix(op, expression), position: operatorToken.position)
            } else {
                break
            }
        }
        return expression
    }

    private mutating func parsePrimary() throws -> Expr {
        let token = current
        switch token.kind {
        case .preprocessor:
            throw unsupportedError("Preprocessor directives are not supported", at: token.position)
        case .intLiteral(let text):
            advance()
            return Expr(kind: .intLiteral(text), position: token.position)
        case .uintLiteral(let text):
            advance()
            return Expr(kind: .uintLiteral(text), position: token.position)
        case .floatLiteral(let text):
            advance()
            return Expr(kind: .floatLiteral(text), position: token.position)
        case .leftParen:
            advance()
            let expression = try parseExpression()
            guard current.kind == .rightParen else {
                throw parserError("Expected ')' to close expression", at: current.position)
            }
            advance()
            return expression
        case .identifier(let name):
            if Self.unsupportedTypeNames.contains(name) {
                throw unsupportedError("Type '\(name)' is not supported", at: token.position)
            }
            if Self.unsupportedKeywords.contains(name) {
                throw unsupportedError(Self.unsupportedMessage(for: name), at: token.position)
            }
            if name == "true" || name == "false" {
                advance()
                return Expr(kind: .boolLiteral(name == "true"), position: token.position)
            }
            if isTypeStart(name), peekToken(1).kind == .leftBracket {
                advance()
                guard current.kind == .leftBracket else {
                    throw parserError("Expected '[' after type '\(name)'", at: current.position)
                }
                advance()
                var size: Int?
                if current.kind != .rightBracket {
                    let sizeExpr = try parseExpression()
                    size = try evaluateConstantInt(sizeExpr)
                }
                guard current.kind == .rightBracket else {
                    throw parserError("Expected ']' after array size", at: current.position)
                }
                advance()
                guard current.kind == .leftParen else {
                    throw parserError("Expected '(' after array type", at: current.position)
                }
                advance()
                let arguments = try parseCallArguments(callee: name)
                let elementType =
                    structNames.contains(name) ? ShaderType.structType(name) : (ShaderType(rawValue: name) ?? .float)
                return Expr(
                    kind: .arrayConstructor(type: elementType, size: size, arguments: arguments),
                    position: token.position,
                )
            }
            if peekToken(1).kind == .leftParen {
                advance()
                advance()
                let arguments = try parseCallArguments(callee: name)
                return Expr(kind: .call(name, arguments), position: token.position)
            }
            advance()
            return Expr(kind: .identifier(name), position: token.position)
        default:
            if token.kind == .eof {
                throw parserError("Unexpected end of input while parsing expression", at: token.position)
            }
            throw parserError("Expected expression, found \(tokenDescription(token))", at: token.position)
        }
    }

    private mutating func parseCallArguments(callee: String) throws -> [Expr] {
        var arguments: [Expr] = []
        if current.kind != .rightParen {
            arguments.append(try parseAssignmentExpression())
            while current.kind == .comma {
                advance()
                arguments.append(try parseAssignmentExpression())
            }
        }
        guard current.kind == .rightParen else {
            throw parserError("Expected ')' after arguments to '\(callee)'", at: current.position)
        }
        advance()
        return arguments
    }

    private func evaluateConstantInt(_ expr: Expr) throws -> Int {
        switch expr.kind {
        case .intLiteral(let raw):
            guard let value = parseIntegerLiteral(raw) else {
                throw parserError("Invalid integer literal '\(raw)'", at: expr.position)
            }
            return value
        case .uintLiteral(let raw):
            guard let value = parseIntegerLiteral(raw) else {
                throw parserError("Invalid integer literal '\(raw)'", at: expr.position)
            }
            return value
        case .unary(let op, let operand):
            let value = try evaluateConstantInt(operand)
            switch op {
            case .negate: return -value
            case .plus: return value
            case .bitwiseNot: return ~value
            default:
                throw parserError("Array size must be a constant integer expression", at: expr.position)
            }
        case .binary(let op, let left, let right):
            let leftValue = try evaluateConstantInt(left)
            let rightValue = try evaluateConstantInt(right)
            switch op {
            case .add: return leftValue + rightValue
            case .subtract: return leftValue - rightValue
            case .multiply: return leftValue * rightValue
            case .divide:
                guard rightValue != 0 else {
                    throw parserError("Division by zero in constant expression", at: expr.position)
                }
                return leftValue / rightValue
            case .modulo:
                guard rightValue != 0 else {
                    throw parserError("Division by zero in constant expression", at: expr.position)
                }
                return leftValue % rightValue
            case .shiftLeft: return leftValue << rightValue
            case .shiftRight: return leftValue >> rightValue
            case .bitwiseAnd: return leftValue & rightValue
            case .bitwiseXor: return leftValue ^ rightValue
            case .bitwiseOr: return leftValue | rightValue
            default:
                throw parserError("Array size must be a constant integer expression", at: expr.position)
            }
        default:
            throw parserError("Array size must be a constant integer expression", at: expr.position)
        }
    }

    private func parseIntegerLiteral(_ raw: String) -> Int? {
        if raw.hasPrefix("0x") || raw.hasPrefix("0X") {
            let text = String(raw.dropFirst(2))
            return Int(text, radix: 16)
        }
        var text = raw
        if text.hasSuffix("u") || text.hasSuffix("U") {
            text.removeLast()
        }
        return Int(text)
    }

    private var current: Token {
        tokens[index]
    }

    private func peekToken(_ offset: Int) -> Token {
        token(at: index + offset)
    }

    private func token(at absoluteIndex: Int) -> Token {
        let position = min(max(absoluteIndex, 0), tokens.count - 1)
        return tokens[position]
    }

    private func peekTokenIndex(_ offset: Int) -> Int {
        min(index + offset, tokens.count - 1)
    }

    @discardableResult
    private mutating func advance() -> Token {
        let token = tokens[index]
        if index < tokens.count - 1 {
            index += 1
        }
        return token
    }

    private func tokenDescription(_ token: Token) -> String {
        switch token.kind {
        case .eof:
            return "end of input"
        default:
            return "'\(token.lexeme)'"
        }
    }

    private func parserError(_ message: String, at position: SourcePosition) -> ShaderTranspilerError {
        ShaderTranspilerError(kind: .parser, message: message, line: position.line, column: position.column)
    }

    private func unsupportedError(_ message: String, at position: SourcePosition) -> ShaderTranspilerError {
        ShaderTranspilerError(kind: .unsupported, message: message, line: position.line, column: position.column)
    }

    private static func unsupportedMessage(for keyword: String) -> String {
        switch keyword {
        case "uniform":
            return "Uniform declarations are only supported at global scope"
        case "attribute":
            return "Attribute declarations are only supported at global scope"
        case "varying":
            return "Varying declarations are only supported at global scope"
        case "in", "out", "inout":
            return "Parameter qualifiers ('\(keyword)') are not supported here"
        default:
            return "'\(keyword)' is not supported"
        }
    }
}
