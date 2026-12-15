struct Lexer {
    private let scalars: [Unicode.Scalar]
    private let positions: [SourcePosition]
    private var index = 0
    private var line = 1
    private var column = 1

    init(_ source: String, positions: [SourcePosition]? = nil) {
        let sourceScalars = Array(source.unicodeScalars)
        scalars = sourceScalars
        if let positions, positions.count == sourceScalars.count {
            self.positions = positions
        } else {
            self.positions = Self.sourcePositions(for: sourceScalars)
        }
    }

    private static func sourcePositions(for scalars: [Unicode.Scalar]) -> [SourcePosition] {
        var positions: [SourcePosition] = []
        positions.reserveCapacity(scalars.count)
        var line = 1
        var column = 1
        for (index, scalar) in scalars.enumerated() {
            positions.append(SourcePosition(line: line, column: column))
            if scalar.value == 10 {
                line += 1
                column = 1
            } else if scalar.value == 13 {
                if index + 1 < scalars.count, scalars[index + 1].value == 10 {
                    column += 1
                } else {
                    line += 1
                    column = 1
                }
            } else {
                column += 1
            }
        }
        return positions
    }

    mutating func tokenize() throws -> [Token] {
        var tokens: [Token] = []
        while let scalar = peek() {
            if isWhitespace(scalar) {
                advance()
                continue
            }

            let startPosition = positions[index]
            let startLine = startPosition.line
            let startColumn = startPosition.column

            if scalar == "/", peekIs("/", offset: 1) {
                advance()
                advance()
                while let next = peek(), next.value != 10, next.value != 13 {
                    advance()
                }
                continue
            }

            if scalar == "/", peekIs("*", offset: 1) {
                advance()
                advance()
                var closed = false
                while let next = peek() {
                    if next == "*", peekIs("/", offset: 1) {
                        advance()
                        advance()
                        closed = true
                        break
                    }
                    advance()
                }
                if !closed {
                    throw ShaderTranspilerError(
                        kind: .lexer,
                        message: "Unterminated block comment",
                        line: startLine,
                        column: startColumn,
                    )
                }
                continue
            }

            if scalar == "#" {
                advance()
                while let next = peek() {
                    if next.value == 10 || next.value == 13 {
                        break
                    }
                    if next == "\\" {
                        advance()
                        if let newline = peek(), newline.value == 10 || newline.value == 13 {
                            advance()
                            if newline.value == 13, peekIs("\n") {
                                advance()
                            }
                            continue
                        }
                        continue
                    }
                    advance()
                }
                tokens.append(Token(kind: .preprocessor, lexeme: "#", position: startPosition))
                continue
            }

            if isIdentifierStart(scalar) {
                let start = index
                advance()
                while let next = peek(), isIdentifierContinue(next) {
                    advance()
                }
                let lexeme = string(from: start, to: index)
                tokens.append(Token(kind: .identifier(lexeme), lexeme: lexeme, position: startPosition))
                continue
            }

            if isDigit(scalar) || (scalar == "." && peek(1).map(isDigit) == true) {
                tokens.append(
                    try lexNumber(startLine: startLine, startColumn: startColumn, startPosition: startPosition)
                )
                continue
            }

            switch scalar {
            case "(":
                advance()
                tokens.append(Token(kind: .leftParen, lexeme: "(", position: startPosition))
            case ")":
                advance()
                tokens.append(Token(kind: .rightParen, lexeme: ")", position: startPosition))
            case "{":
                advance()
                tokens.append(Token(kind: .leftBrace, lexeme: "{", position: startPosition))
            case "}":
                advance()
                tokens.append(Token(kind: .rightBrace, lexeme: "}", position: startPosition))
            case "[":
                advance()
                tokens.append(Token(kind: .leftBracket, lexeme: "[", position: startPosition))
            case "]":
                advance()
                tokens.append(Token(kind: .rightBracket, lexeme: "]", position: startPosition))
            case ",":
                advance()
                tokens.append(Token(kind: .comma, lexeme: ",", position: startPosition))
            case ";":
                advance()
                tokens.append(Token(kind: .semicolon, lexeme: ";", position: startPosition))
            case ".":
                advance()
                tokens.append(Token(kind: .dot, lexeme: ".", position: startPosition))
            case "?":
                advance()
                tokens.append(Token(kind: .question, lexeme: "?", position: startPosition))
            case ":":
                advance()
                tokens.append(Token(kind: .colon, lexeme: ":", position: startPosition))
            case "~":
                advance()
                tokens.append(Token(kind: .tilde, lexeme: "~", position: startPosition))
            case "+":
                advance()
                if peekIs("+") {
                    advance()
                    tokens.append(Token(kind: .plusPlus, lexeme: "++", position: startPosition))
                } else if peekIs("=") {
                    advance()
                    tokens.append(Token(kind: .plusAssign, lexeme: "+=", position: startPosition))
                } else {
                    tokens.append(Token(kind: .plus, lexeme: "+", position: startPosition))
                }
            case "-":
                advance()
                if peekIs("-") {
                    advance()
                    tokens.append(Token(kind: .minusMinus, lexeme: "--", position: startPosition))
                } else if peekIs("=") {
                    advance()
                    tokens.append(Token(kind: .minusAssign, lexeme: "-=", position: startPosition))
                } else {
                    tokens.append(Token(kind: .minus, lexeme: "-", position: startPosition))
                }
            case "*":
                advance()
                if peekIs("=") {
                    advance()
                    tokens.append(Token(kind: .starAssign, lexeme: "*=", position: startPosition))
                } else {
                    tokens.append(Token(kind: .star, lexeme: "*", position: startPosition))
                }
            case "/":
                advance()
                if peekIs("=") {
                    advance()
                    tokens.append(Token(kind: .slashAssign, lexeme: "/=", position: startPosition))
                } else {
                    tokens.append(Token(kind: .slash, lexeme: "/", position: startPosition))
                }
            case "%":
                advance()
                if peekIs("=") {
                    advance()
                    tokens.append(Token(kind: .percentAssign, lexeme: "%=", position: startPosition))
                } else {
                    tokens.append(Token(kind: .percent, lexeme: "%", position: startPosition))
                }
            case "=":
                advance()
                if peekIs("=") {
                    advance()
                    tokens.append(Token(kind: .equal, lexeme: "==", position: startPosition))
                } else {
                    tokens.append(Token(kind: .assign, lexeme: "=", position: startPosition))
                }
            case "!":
                advance()
                if peekIs("=") {
                    advance()
                    tokens.append(Token(kind: .notEqual, lexeme: "!=", position: startPosition))
                } else {
                    tokens.append(Token(kind: .bang, lexeme: "!", position: startPosition))
                }
            case "<":
                advance()
                if peekIs("<") {
                    advance()
                    if peekIs("=") {
                        advance()
                        tokens.append(Token(kind: .shiftLeftAssign, lexeme: "<<=", position: startPosition))
                    } else {
                        tokens.append(Token(kind: .shiftLeft, lexeme: "<<", position: startPosition))
                    }
                } else if peekIs("=") {
                    advance()
                    tokens.append(Token(kind: .lessEqual, lexeme: "<=", position: startPosition))
                } else {
                    tokens.append(Token(kind: .less, lexeme: "<", position: startPosition))
                }
            case ">":
                advance()
                if peekIs(">") {
                    advance()
                    if peekIs("=") {
                        advance()
                        tokens.append(Token(kind: .shiftRightAssign, lexeme: ">>=", position: startPosition))
                    } else {
                        tokens.append(Token(kind: .shiftRight, lexeme: ">>", position: startPosition))
                    }
                } else if peekIs("=") {
                    advance()
                    tokens.append(Token(kind: .greaterEqual, lexeme: ">=", position: startPosition))
                } else {
                    tokens.append(Token(kind: .greater, lexeme: ">", position: startPosition))
                }
            case "&":
                advance()
                if peekIs("&") {
                    advance()
                    tokens.append(Token(kind: .logicalAnd, lexeme: "&&", position: startPosition))
                } else if peekIs("=") {
                    advance()
                    tokens.append(Token(kind: .bitwiseAndAssign, lexeme: "&=", position: startPosition))
                } else {
                    tokens.append(Token(kind: .ampersand, lexeme: "&", position: startPosition))
                }
            case "|":
                advance()
                if peekIs("|") {
                    advance()
                    tokens.append(Token(kind: .logicalOr, lexeme: "||", position: startPosition))
                } else if peekIs("=") {
                    advance()
                    tokens.append(Token(kind: .bitwiseOrAssign, lexeme: "|=", position: startPosition))
                } else {
                    tokens.append(Token(kind: .pipe, lexeme: "|", position: startPosition))
                }
            case "^":
                advance()
                if peekIs("=") {
                    advance()
                    tokens.append(Token(kind: .bitwiseXorAssign, lexeme: "^=", position: startPosition))
                } else {
                    tokens.append(Token(kind: .caret, lexeme: "^", position: startPosition))
                }
            default:
                throw ShaderTranspilerError(
                    kind: .lexer,
                    message: "Unexpected character '\(String(scalar))'",
                    line: startLine,
                    column: startColumn,
                )
            }
        }

        tokens.append(Token(kind: .eof, lexeme: "", position: SourcePosition(line: line, column: column)))
        return tokens
    }

    private func peek(_ offset: Int = 0) -> Unicode.Scalar? {
        let position = index + offset
        return position < scalars.count ? scalars[position] : nil
    }

    private func peekIs(_ target: Unicode.Scalar, offset: Int = 0) -> Bool {
        guard let scalar = peek(offset) else { return false }
        return scalar == target
    }

    @discardableResult
    private mutating func advance() -> Unicode.Scalar {
        let scalar = scalars[index]
        index += 1
        if scalar.value == 10 {
            line += 1
            column = 1
        } else if scalar.value == 13 {
            if peek()?.value == 10 {
                column += 1
            } else {
                line += 1
                column = 1
            }
        } else {
            column += 1
        }
        return scalar
    }

    private func string(from start: Int, to end: Int) -> String {
        String(String.UnicodeScalarView(scalars[start..<end]))
    }

    private mutating func lexNumber(startLine: Int, startColumn: Int, startPosition: SourcePosition) throws -> Token {
        let start = index
        var isFloat = false
        var isUnsigned = false

        if peek() == "0", let marker = peek(1), marker == "x" || marker == "X" {
            advance()
            advance()
            let digitStart = index
            while let next = peek(), isHexDigit(next) {
                advance()
            }
            guard index > digitStart else {
                let raw = string(from: start, to: index)
                throw ShaderTranspilerError(
                    kind: .lexer,
                    message: "Invalid numeric literal '\(raw)'",
                    line: startLine,
                    column: startColumn,
                )
            }
            if let suffix = peek(), suffix == "u" || suffix == "U" {
                isUnsigned = true
                advance()
            } else if let suffix = peek(), isIdentifierStart(suffix) {
                let raw = string(from: start, to: index) + String(suffix)
                throw ShaderTranspilerError(
                    kind: .lexer,
                    message: "Invalid numeric literal '\(raw)'",
                    line: startLine,
                    column: startColumn,
                )
            }
            let lexeme = string(from: start, to: index)
            let kind: TokenKind = isUnsigned ? .uintLiteral(lexeme) : .intLiteral(lexeme)
            return Token(kind: kind, lexeme: lexeme, position: startPosition)
        }

        if peek() == "." {
            isFloat = true
            advance()
            while let next = peek(), isDigit(next) {
                advance()
            }
        } else {
            while let next = peek(), isDigit(next) {
                advance()
            }
            if peek() == "." {
                isFloat = true
                advance()
                while let next = peek(), isDigit(next) {
                    advance()
                }
            }
        }

        if let next = peek(), next == "e" || next == "E" {
            isFloat = true
            advance()
            if let sign = peek(), sign == "+" || sign == "-" {
                advance()
            }
            guard let digit = peek(), isDigit(digit) else {
                let raw = string(from: start, to: index)
                throw ShaderTranspilerError(
                    kind: .lexer,
                    message: "Invalid numeric literal '\(raw)'",
                    line: startLine,
                    column: startColumn,
                )
            }
            while let digit = peek(), isDigit(digit) {
                advance()
            }
        }

        if let suffix = peek(), isIdentifierStart(suffix) {
            if isFloat, suffix == "f" || suffix == "F" {
                advance()
            } else if !isFloat, suffix == "u" || suffix == "U" {
                isUnsigned = true
                advance()
            } else {
                let raw = string(from: start, to: index) + String(suffix)
                throw ShaderTranspilerError(
                    kind: .lexer,
                    message: "Invalid numeric literal '\(raw)'",
                    line: startLine,
                    column: startColumn,
                )
            }
        }

        var lexeme = string(from: start, to: index)
        if isFloat, let last = lexeme.last, last == "f" || last == "F" {
            lexeme.removeLast()
        }
        if let suffix = peek(), isIdentifierStart(suffix) {
            let raw = lexeme + String(suffix)
            throw ShaderTranspilerError(
                kind: .lexer,
                message: "Invalid numeric literal '\(raw)'",
                line: startLine,
                column: startColumn,
            )
        }
        let kind: TokenKind
        if isFloat {
            kind = .floatLiteral(lexeme)
        } else if isUnsigned {
            kind = .uintLiteral(lexeme)
        } else {
            kind = .intLiteral(lexeme)
        }
        return Token(kind: kind, lexeme: lexeme, position: startPosition)
    }

    private func isWhitespace(_ scalar: Unicode.Scalar) -> Bool {
        let value = scalar.value
        return value == 32 || value == 9 || value == 10 || value == 13 || value == 12
    }

    private func isDigit(_ scalar: Unicode.Scalar) -> Bool {
        scalar.value >= 48 && scalar.value <= 57
    }

    private func isHexDigit(_ scalar: Unicode.Scalar) -> Bool {
        let value = scalar.value
        return (value >= 48 && value <= 57) || (value >= 65 && value <= 70) || (value >= 97 && value <= 102)
    }

    private func isIdentifierStart(_ scalar: Unicode.Scalar) -> Bool {
        let value = scalar.value
        return (value >= 65 && value <= 90) || (value >= 97 && value <= 122) || value == 95
    }

    private func isIdentifierContinue(_ scalar: Unicode.Scalar) -> Bool {
        isIdentifierStart(scalar) || isDigit(scalar)
    }
}
