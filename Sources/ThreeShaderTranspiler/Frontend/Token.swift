enum TokenKind: Equatable, Sendable {
    case identifier(String)
    case intLiteral(String)
    case uintLiteral(String)
    case floatLiteral(String)
    case plus
    case minus
    case star
    case slash
    case percent
    case plusPlus
    case minusMinus
    case assign
    case plusAssign
    case minusAssign
    case starAssign
    case slashAssign
    case percentAssign
    case shiftLeftAssign
    case shiftRightAssign
    case bitwiseAndAssign
    case bitwiseXorAssign
    case bitwiseOrAssign
    case equal
    case notEqual
    case less
    case greater
    case lessEqual
    case greaterEqual
    case shiftLeft
    case shiftRight
    case logicalAnd
    case logicalOr
    case ampersand
    case pipe
    case caret
    case tilde
    case bang
    case question
    case colon
    case leftParen
    case rightParen
    case leftBrace
    case rightBrace
    case leftBracket
    case rightBracket
    case comma
    case semicolon
    case dot
    case preprocessor
    case eof
}

struct SourcePosition: Equatable, Sendable {
    let line: Int
    let column: Int
}

struct Token: Equatable, Sendable {
    let kind: TokenKind
    let lexeme: String
    let position: SourcePosition
}
