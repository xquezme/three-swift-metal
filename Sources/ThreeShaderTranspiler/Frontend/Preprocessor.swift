struct PreprocessedSource: Sendable {
    let source: String
    let positions: [SourcePosition]
}

private struct PreprocessorMacro {
    let parameters: [String]?
    let body: String
}

struct Preprocessor {
    private struct ConditionalFrame {
        let parentActive: Bool
        var branchTaken: Bool
        var active: Bool
        var hasElse: Bool
        let position: SourcePosition
    }

    private struct Line {
        let scalars: [Unicode.Scalar]
        let newline: [Unicode.Scalar]
        let number: Int
    }

    private var macros: [String: PreprocessorMacro]
    private var conditionals: [ConditionalFrame] = []
    private var inBlockComment = false
    private var inString = false

    init(defines: [String: String]) {
        macros = defines.mapValues { PreprocessorMacro(parameters: nil, body: $0) }
    }

    mutating func process(_ source: String) throws -> PreprocessedSource {
        var outputScalars: [Unicode.Scalar] = []
        var positions: [SourcePosition] = []

        for line in splitLines(source) {
            let hashIndex = inBlockComment || inString ? nil : directiveHashIndex(line.scalars)
            if let hashIndex {
                let position = SourcePosition(line: line.number, column: hashIndex + 1)
                let cleaned = cleanDirectiveRest(Array(line.scalars[(hashIndex + 1)...]))
                let commentRemainsOpen = inBlockComment
                try processDirective(cleaned, position: position)
                if commentRemainsOpen {
                    outputScalars.append("/")
                    outputScalars.append("*")
                    positions.append(position)
                    positions.append(position)
                }
                appendNewline(
                    line.newline,
                    lineNumber: line.number,
                    column: line.scalars.count + 1,
                    to: &outputScalars,
                    positions: &positions,
                )
            } else {
                let active = currentActive
                let transformed = try transformCodeLine(
                    line.scalars,
                    lineNumber: line.number,
                    active: active,
                    macros: macros,
                )
                outputScalars.append(contentsOf: transformed.scalars)
                positions.append(contentsOf: transformed.positions)
                appendNewline(
                    line.newline,
                    lineNumber: line.number,
                    column: line.scalars.count + 1,
                    to: &outputScalars,
                    positions: &positions,
                )
            }
        }

        if let frame = conditionals.last {
            throw error(
                .parser,
                "Unterminated conditional preprocessor directive",
                at: frame.position,
            )
        }

        return PreprocessedSource(
            source: String(String.UnicodeScalarView(outputScalars)),
            positions: positions,
        )
    }

    private var currentActive: Bool {
        conditionals.last?.active ?? true
    }

    private func splitLines(_ source: String) -> [Line] {
        let scalars = Array(source.unicodeScalars)
        var lines: [Line] = []
        var index = 0
        var number = 1
        while index < scalars.count {
            var end = index
            while end < scalars.count, scalars[end] != "\n", scalars[end] != "\r" {
                end += 1
            }
            let content = Array(scalars[index..<end])
            var newline: [Unicode.Scalar] = []
            if end < scalars.count {
                if scalars[end] == "\r" {
                    if end + 1 < scalars.count, scalars[end + 1] == "\n" {
                        newline = [scalars[end], scalars[end + 1]]
                        end += 2
                    } else {
                        newline = [scalars[end]]
                        end += 1
                    }
                } else {
                    newline = [scalars[end]]
                    end += 1
                }
            }
            lines.append(Line(scalars: content, newline: newline, number: number))
            number += 1
            index = end
        }
        return lines
    }

    private func directiveHashIndex(_ scalars: [Unicode.Scalar]) -> Int? {
        var index = 0
        while index < scalars.count {
            let scalar = scalars[index]
            if scalar == " " || scalar == "\t" || scalar.value == 11 || scalar.value == 12 {
                index += 1
                continue
            }
            return scalar == "#" ? index : nil
        }
        return nil
    }

    private func appendNewline(
        _ newline: [Unicode.Scalar],
        lineNumber: Int,
        column: Int,
        to scalars: inout [Unicode.Scalar],
        positions: inout [SourcePosition],
    ) {
        for (offset, scalar) in newline.enumerated() {
            scalars.append(scalar)
            positions.append(SourcePosition(line: lineNumber, column: column + offset))
        }
    }

    private mutating func cleanDirectiveRest(_ scalars: [Unicode.Scalar]) -> [Unicode.Scalar] {
        var result: [Unicode.Scalar] = []
        var index = 0
        var localInString = false
        while index < scalars.count {
            let scalar = scalars[index]
            if inBlockComment {
                if scalar == "*", index + 1 < scalars.count, scalars[index + 1] == "/" {
                    inBlockComment = false
                    result.append(" ")
                    index += 2
                    continue
                }
                index += 1
                continue
            }
            if localInString {
                result.append(scalar)
                if scalar == "\\", index + 1 < scalars.count {
                    result.append(scalars[index + 1])
                    index += 2
                    continue
                }
                if scalar == "\"" {
                    localInString = false
                }
                index += 1
                continue
            }
            if scalar == "/", index + 1 < scalars.count, scalars[index + 1] == "/" {
                break
            }
            if scalar == "/", index + 1 < scalars.count, scalars[index + 1] == "*" {
                inBlockComment = true
                result.append(" ")
                index += 2
                continue
            }
            if scalar == "\"" {
                localInString = true
            }
            result.append(scalar)
            index += 1
        }
        return result
    }

    private mutating func processDirective(
        _ raw: [Unicode.Scalar],
        position: SourcePosition,
    ) throws {
        let scalars = trimmed(raw)
        guard let first = scalars.first else {
            throw error(.parser, "Expected preprocessor directive name after '#'", at: position)
        }
        guard isIdentifierStart(first) else {
            throw error(.parser, "Expected preprocessor directive name after '#'", at: position)
        }
        var index = 1
        while index < scalars.count, isIdentifierContinue(scalars[index]) {
            index += 1
        }
        let directive = scalarString(Array(scalars[0..<index]))
        let rest = trimmed(Array(scalars[index...]))

        switch directive {
        case "define":
            try processDefine(rest, position: position)
        case "undef":
            try processUndef(rest, position: position)
        case "ifdef", "ifndef":
            let name = try singleName(
                rest,
                requirement: "Expected macro name after '#\(directive)'",
                position: position,
            )
            let parentActive = currentActive
            let defined = macros[name] != nil
            let conditionTrue = directive == "ifdef" ? defined : !defined
            conditionals.append(
                ConditionalFrame(
                    parentActive: parentActive,
                    branchTaken: conditionTrue,
                    active: parentActive && conditionTrue,
                    hasElse: false,
                    position: position,
                )
            )
        case "if":
            let conditionTrue = try evaluateCondition(rest, position: position, expanding: [])
            let parentActive = currentActive
            conditionals.append(
                ConditionalFrame(
                    parentActive: parentActive,
                    branchTaken: conditionTrue,
                    active: parentActive && conditionTrue,
                    hasElse: false,
                    position: position,
                )
            )
        case "elif":
            guard !conditionals.isEmpty else {
                throw error(.parser, "Unexpected '#elif' without matching conditional directive", at: position)
            }
            var frame = conditionals.removeLast()
            guard !frame.hasElse else {
                throw error(.parser, "'#elif' after '#else' in conditional directive", at: position)
            }
            let conditionTrue: Bool
            if frame.parentActive && !frame.branchTaken {
                conditionTrue = try evaluateCondition(rest, position: position, expanding: [])
            } else {
                conditionTrue = false
            }
            frame.active = frame.parentActive && !frame.branchTaken && conditionTrue
            frame.branchTaken = frame.branchTaken || conditionTrue
            conditionals.append(frame)
        case "else":
            guard !conditionals.isEmpty else {
                throw error(.parser, "Unexpected '#else' without matching conditional directive", at: position)
            }
            var frame = conditionals.removeLast()
            guard !frame.hasElse else {
                throw error(.parser, "Duplicate '#else' in conditional directive", at: position)
            }
            frame.hasElse = true
            let wasTaken = frame.branchTaken
            frame.branchTaken = true
            frame.active = frame.parentActive && !wasTaken
            conditionals.append(frame)
        case "endif":
            guard !conditionals.isEmpty else {
                throw error(.parser, "Unexpected '#endif' without matching conditional directive", at: position)
            }
            conditionals.removeLast()
        default:
            if currentActive {
                throw error(
                    .unsupported,
                    "Preprocessor directive '#\(directive)' is not supported",
                    at: position,
                )
            }
        }
    }

    private mutating func processDefine(_ rest: [Unicode.Scalar], position: SourcePosition) throws {
        guard let first = rest.first, isIdentifierStart(first) else {
            throw error(.parser, "Expected macro name after '#define'", at: position)
        }
        var index = 1
        while index < rest.count, isIdentifierContinue(rest[index]) {
            index += 1
        }
        let name = scalarString(Array(rest[0..<index]))
        if index < rest.count, rest[index] == "(" {
            var parameters: [String] = []
            index += 1
            var parameterStart = index
            var closed = false
            while index < rest.count {
                let scalar = rest[index]
                if scalar == ")" {
                    let rawParameter = scalarString(trimmed(Array(rest[parameterStart..<index])))
                    if !rawParameter.isEmpty {
                        parameters.append(rawParameter)
                    }
                    index += 1
                    closed = true
                    break
                }
                if scalar == "," {
                    let raw = scalarString(trimmed(Array(rest[parameterStart..<index])))
                    guard !raw.isEmpty, isIdentifier(raw) else {
                        throw error(.parser, "Expected macro parameter name in '#define \(name)'", at: position)
                    }
                    parameters.append(raw)
                    index += 1
                    parameterStart = index
                    continue
                }
                index += 1
            }
            guard closed else {
                throw error(.parser, "Unterminated macro parameter list in '#define \(name)'", at: position)
            }
            for parameter in parameters where !isIdentifier(parameter) {
                throw error(.parser, "Invalid macro parameter '\(parameter)' in '#define \(name)'", at: position)
            }
            let body = scalarString(trimmed(Array(rest[index...])))
            if currentActive {
                macros[name] = PreprocessorMacro(parameters: parameters, body: body)
            }
            return
        }
        let value = scalarString(trimmed(Array(rest[index...])))
        if currentActive {
            macros[name] = PreprocessorMacro(parameters: nil, body: value)
        }
    }

    private mutating func processUndef(_ rest: [Unicode.Scalar], position: SourcePosition) throws {
        let name = try singleName(
            rest,
            requirement: "Expected macro name after '#undef'",
            position: position,
        )
        if currentActive {
            macros.removeValue(forKey: name)
        }
    }

    private func singleName(
        _ rest: [Unicode.Scalar],
        requirement: String,
        position: SourcePosition,
    ) throws -> String {
        guard let first = rest.first, isIdentifierStart(first) else {
            throw error(.parser, requirement, at: position)
        }
        var index = 1
        while index < rest.count, isIdentifierContinue(rest[index]) {
            index += 1
        }
        return scalarString(Array(rest[0..<index]))
    }

    private mutating func transformCodeLine(
        _ scalars: [Unicode.Scalar],
        lineNumber: Int,
        active: Bool,
        macros: [String: PreprocessorMacro],
    ) throws -> (scalars: [Unicode.Scalar], positions: [SourcePosition]) {
        var outputScalars: [Unicode.Scalar] = []
        var outputPositions: [SourcePosition] = []
        var index = 0

        while index < scalars.count {
            let scalar = scalars[index]
            let position = SourcePosition(line: lineNumber, column: index + 1)

            if inBlockComment {
                if active {
                    outputScalars.append(scalar)
                    outputPositions.append(position)
                }
                if scalar == "*", index + 1 < scalars.count, scalars[index + 1] == "/" {
                    if active {
                        outputScalars.append(scalars[index + 1])
                        outputPositions.append(SourcePosition(line: lineNumber, column: index + 2))
                    }
                    inBlockComment = false
                    index += 2
                } else {
                    index += 1
                }
                continue
            }

            if inString {
                if active {
                    outputScalars.append(scalar)
                    outputPositions.append(position)
                }
                if scalar == "\\", index + 1 < scalars.count {
                    if active {
                        outputScalars.append(scalars[index + 1])
                        outputPositions.append(SourcePosition(line: lineNumber, column: index + 2))
                    }
                    index += 2
                    continue
                }
                if scalar == "\"" {
                    inString = false
                }
                index += 1
                continue
            }

            if scalar == "/", index + 1 < scalars.count, scalars[index + 1] == "/" {
                if active {
                    for rest in index..<scalars.count {
                        outputScalars.append(scalars[rest])
                        outputPositions.append(SourcePosition(line: lineNumber, column: rest + 1))
                    }
                }
                break
            }

            if scalar == "/", index + 1 < scalars.count, scalars[index + 1] == "*" {
                if active {
                    outputScalars.append(scalar)
                    outputScalars.append(scalars[index + 1])
                    outputPositions.append(position)
                    outputPositions.append(SourcePosition(line: lineNumber, column: index + 2))
                }
                inBlockComment = true
                index += 2
                continue
            }

            if scalar == "\"" {
                if active {
                    outputScalars.append(scalar)
                    outputPositions.append(position)
                }
                inString = true
                index += 1
                continue
            }

            if isIdentifierStart(scalar) {
                var end = index + 1
                while end < scalars.count, isIdentifierContinue(scalars[end]) {
                    end += 1
                }
                let name = scalarString(Array(scalars[index..<end]))
                if active, let macro = macros[name] {
                    if let parameters = macro.parameters {
                        var openIndex = end
                        while openIndex < scalars.count, isWhitespace(scalars[openIndex]) {
                            openIndex += 1
                        }
                        if openIndex >= scalars.count || scalars[openIndex] != "(" {
                            for original in index..<end {
                                outputScalars.append(scalars[original])
                                outputPositions.append(SourcePosition(line: lineNumber, column: original + 1))
                            }
                            index = end
                            continue
                        }
                        let parsed = try parseInvocation(
                            scalars,
                            openIndex: openIndex,
                            macroName: name,
                            expectedCount: parameters.count,
                            lineNumber: lineNumber,
                            startPosition: position,
                        )
                        let expanded = try expandMacroInvocation(
                            name: name,
                            macro: macro,
                            arguments: parsed.arguments,
                            macros: macros,
                            expanding: [],
                        )
                        for expandedScalar in expanded.unicodeScalars {
                            outputScalars.append(expandedScalar)
                            outputPositions.append(position)
                        }
                        index = parsed.nextIndex
                        continue
                    } else {
                        let expanded = try expandMacroValue(
                            macro.body,
                            macros: macros,
                            expanding: [name],
                        )
                        for expandedScalar in expanded.unicodeScalars {
                            outputScalars.append(expandedScalar)
                            outputPositions.append(position)
                        }
                        index = end
                        continue
                    }
                } else if active {
                    for original in index..<end {
                        outputScalars.append(scalars[original])
                        outputPositions.append(SourcePosition(line: lineNumber, column: original + 1))
                    }
                }
                index = end
                continue
            }

            if active {
                outputScalars.append(scalar)
                outputPositions.append(position)
            }
            index += 1
        }

        inString = false
        return (outputScalars, outputPositions)
    }

    private func parseInvocation(
        _ scalars: [Unicode.Scalar],
        openIndex: Int,
        macroName: String,
        expectedCount: Int,
        lineNumber: Int,
        startPosition: SourcePosition,
    ) throws -> (arguments: [String], nextIndex: Int) {
        var index = openIndex + 1
        var arguments: [String] = []
        var argumentStart = index
        var depth = 1
        while index < scalars.count {
            let scalar = scalars[index]
            if scalar == "(" || scalar == "[" || scalar == "{" {
                depth += 1
            } else if scalar == ")" {
                depth -= 1
                if depth == 0 {
                    let raw = scalarString(trimmed(Array(scalars[argumentStart..<index])))
                    if !(raw.isEmpty && arguments.isEmpty && expectedCount == 0) {
                        arguments.append(raw)
                    }
                    index += 1
                    break
                }
            } else if scalar == "]" || scalar == "}" {
                depth -= 1
            } else if scalar == ",", depth == 1 {
                arguments.append(scalarString(trimmed(Array(scalars[argumentStart..<index]))))
                index += 1
                argumentStart = index
                continue
            }
            index += 1
        }
        if depth != 0 {
            throw ShaderTranspilerError(
                kind: .parser,
                message: "Unterminated argument list for macro '\(macroName)'",
                line: lineNumber,
                column: startPosition.column,
            )
        }
        guard arguments.count == expectedCount else {
            throw ShaderTranspilerError(
                kind: .parser,
                message: "Macro '\(macroName)' expects \(expectedCount) arguments, found \(arguments.count)",
                line: lineNumber,
                column: startPosition.column,
            )
        }
        return (arguments, index)
    }

    private func expandMacroInvocation(
        name: String,
        macro: PreprocessorMacro,
        arguments: [String],
        macros: [String: PreprocessorMacro],
        expanding: Set<String>,
    ) throws -> String {
        let parameters = macro.parameters ?? []
        var expandedArguments: [String] = []
        for argument in arguments {
            expandedArguments.append(
                try expandMacroValue(argument, macros: macros, expanding: expanding)
            )
        }
        let substituted = substituteParameters(
            macro.body,
            parameters: parameters,
            arguments: expandedArguments,
        )
        return try expandMacroValue(
            substituted,
            macros: macros,
            expanding: expanding.union([name]),
        )
    }

    private func substituteParameters(
        _ body: String,
        parameters: [String],
        arguments: [String],
    ) -> String {
        guard !parameters.isEmpty else { return body }
        let parameterIndex = Dictionary(uniqueKeysWithValues: zip(parameters, arguments))
        let scalars = Array(body.unicodeScalars)
        var result = String.UnicodeScalarView()
        var index = 0
        while index < scalars.count {
            let scalar = scalars[index]
            if scalar == "\"" {
                result.append(scalar)
                index += 1
                while index < scalars.count {
                    let inner = scalars[index]
                    result.append(inner)
                    if inner == "\\", index + 1 < scalars.count {
                        result.append(scalars[index + 1])
                        index += 2
                        continue
                    }
                    if inner == "\"" {
                        index += 1
                        break
                    }
                    index += 1
                }
                continue
            }
            if isIdentifierStart(scalar) {
                var end = index + 1
                while end < scalars.count, isIdentifierContinue(scalars[end]) {
                    end += 1
                }
                let identifier = scalarString(Array(scalars[index..<end]))
                if let argument = parameterIndex[identifier] {
                    for expanded in argument.unicodeScalars {
                        result.append(expanded)
                    }
                } else {
                    for original in index..<end {
                        result.append(scalars[original])
                    }
                }
                index = end
                continue
            }
            result.append(scalar)
            index += 1
        }
        return String(result)
    }

    private func expandMacroValue(
        _ value: String,
        macros: [String: PreprocessorMacro],
        expanding: Set<String>,
    ) throws -> String {
        let scalars = Array(value.unicodeScalars)
        var result = String.UnicodeScalarView()
        var index = 0

        while index < scalars.count {
            let scalar = scalars[index]

            if scalar == "/", index + 1 < scalars.count, scalars[index + 1] == "/" {
                for rest in index..<scalars.count {
                    result.append(scalars[rest])
                }
                break
            }

            if scalar == "/", index + 1 < scalars.count, scalars[index + 1] == "*" {
                result.append(scalar)
                result.append(scalars[index + 1])
                index += 2
                while index < scalars.count {
                    result.append(scalars[index])
                    if scalars[index] == "*", index + 1 < scalars.count, scalars[index + 1] == "/" {
                        result.append(scalars[index + 1])
                        index += 2
                        break
                    }
                    index += 1
                }
                continue
            }

            if scalar == "\"" {
                result.append(scalar)
                index += 1
                while index < scalars.count {
                    let inner = scalars[index]
                    result.append(inner)
                    if inner == "\\", index + 1 < scalars.count {
                        result.append(scalars[index + 1])
                        index += 2
                        continue
                    }
                    if inner == "\"" {
                        index += 1
                        break
                    }
                    index += 1
                }
                continue
            }

            if isIdentifierStart(scalar) {
                var end = index + 1
                while end < scalars.count, isIdentifierContinue(scalars[end]) {
                    end += 1
                }
                let name = scalarString(Array(scalars[index..<end]))
                if !expanding.contains(name), let macro = macros[name] {
                    if let parameters = macro.parameters {
                        var openIndex = end
                        while openIndex < scalars.count, isWhitespace(scalars[openIndex]) {
                            openIndex += 1
                        }
                        if openIndex < scalars.count, scalars[openIndex] == "(" {
                            let parsed = try parseInvocation(
                                scalars,
                                openIndex: openIndex,
                                macroName: name,
                                expectedCount: parameters.count,
                                lineNumber: 1,
                                startPosition: SourcePosition(line: 1, column: index + 1),
                            )
                            let expanded = try expandMacroInvocation(
                                name: name,
                                macro: macro,
                                arguments: parsed.arguments,
                                macros: macros,
                                expanding: expanding,
                            )
                            for expandedScalar in expanded.unicodeScalars {
                                result.append(expandedScalar)
                            }
                            index = parsed.nextIndex
                            continue
                        }
                    } else {
                        let expanded = try expandMacroValue(
                            macro.body,
                            macros: macros,
                            expanding: expanding.union([name]),
                        )
                        for expandedScalar in expanded.unicodeScalars {
                            result.append(expandedScalar)
                        }
                        index = end
                        continue
                    }
                }
                for original in index..<end {
                    result.append(scalars[original])
                }
                index = end
                continue
            }

            result.append(scalar)
            index += 1
        }

        return String(result)
    }

    private func evaluateCondition(
        _ scalars: [Unicode.Scalar],
        position: SourcePosition,
        expanding: Set<String>,
    ) throws -> Bool {
        var parser = ConditionParser(
            scalars: scalars,
            macros: macros,
            position: position,
            expanding: expanding,
        )
        let value = try parser.parseExpression()
        try parser.expectEnd()
        return value != 0
    }

    private func trimmed(_ scalars: [Unicode.Scalar]) -> [Unicode.Scalar] {
        var start = 0
        var end = scalars.count
        while start < end, isWhitespace(scalars[start]) {
            start += 1
        }
        while end > start, isWhitespace(scalars[end - 1]) {
            end -= 1
        }
        return Array(scalars[start..<end])
    }

    private func scalarString(_ scalars: [Unicode.Scalar]) -> String {
        String(String.UnicodeScalarView(scalars))
    }

    private func isIdentifier(_ value: String) -> Bool {
        let scalars = Array(value.unicodeScalars)
        guard let first = scalars.first, isIdentifierStart(first) else { return false }
        for scalar in scalars.dropFirst() where !isIdentifierContinue(scalar) {
            return false
        }
        return true
    }

    private func isWhitespace(_ scalar: Unicode.Scalar) -> Bool {
        let value = scalar.value
        return value == 32 || value == 9 || value == 10 || value == 11 || value == 12 || value == 13
    }

    private func isDigit(_ scalar: Unicode.Scalar) -> Bool {
        scalar.value >= 48 && scalar.value <= 57
    }

    private func isIdentifierStart(_ scalar: Unicode.Scalar) -> Bool {
        let value = scalar.value
        return (value >= 65 && value <= 90) || (value >= 97 && value <= 122) || value == 95
    }

    private func isIdentifierContinue(_ scalar: Unicode.Scalar) -> Bool {
        isIdentifierStart(scalar) || isDigit(scalar)
    }

    private func error(
        _ kind: ShaderTranspilerError.Kind,
        _ message: String,
        at position: SourcePosition,
    ) -> ShaderTranspilerError {
        ShaderTranspilerError(
            kind: kind,
            message: message,
            line: position.line,
            column: position.column,
        )
    }
}

private struct ConditionParser {
    private struct Cursor {
        let scalars: [Unicode.Scalar]
        var index = 0

        mutating func skipWhitespace() {
            while index < scalars.count {
                let value = scalars[index].value
                if value == 32 || value == 9 || value == 10 || value == 11 || value == 12 || value == 13 {
                    index += 1
                } else {
                    break
                }
            }
        }

        mutating func peek() -> Unicode.Scalar? {
            skipWhitespace()
            return index < scalars.count ? scalars[index] : nil
        }
    }

    let macros: [String: PreprocessorMacro]
    let position: SourcePosition
    let expanding: Set<String>
    private var cursor: Cursor

    init(
        scalars: [Unicode.Scalar],
        macros: [String: PreprocessorMacro],
        position: SourcePosition,
        expanding: Set<String>,
    ) {
        self.macros = macros
        self.position = position
        self.expanding = expanding
        self.cursor = Cursor(scalars: scalars)
    }

    mutating func parseExpression() throws -> Int {
        try parseConditional()
    }

    mutating func expectEnd() throws {
        if cursor.peek() != nil {
            throw error("Unexpected token in preprocessor condition")
        }
    }

    private mutating func parseConditional() throws -> Int {
        let condition = try parseLogicalOr()
        guard cursor.peek() == "?" else { return condition }
        cursor.index += 1
        let thenValue = try parseConditional()
        guard cursor.peek() == ":" else {
            throw error("Expected ':' in preprocessor conditional expression")
        }
        cursor.index += 1
        let elseValue = try parseConditional()
        return condition != 0 ? thenValue : elseValue
    }

    private mutating func parseLogicalOr() throws -> Int {
        var value = try parseLogicalAnd()
        while match("||") {
            let right = try parseLogicalAnd()
            value = (value != 0 || right != 0) ? 1 : 0
        }
        return value
    }

    private mutating func parseLogicalAnd() throws -> Int {
        var value = try parseBitwiseOr()
        while match("&&") {
            let right = try parseBitwiseOr()
            value = (value != 0 && right != 0) ? 1 : 0
        }
        return value
    }

    private mutating func parseBitwiseOr() throws -> Int {
        var value = try parseBitwiseXor()
        while cursor.peek() == "|", !peekSecond("|") {
            cursor.index += 1
            value |= try parseBitwiseXor()
        }
        return value
    }

    private mutating func parseBitwiseXor() throws -> Int {
        var value = try parseBitwiseAnd()
        while cursor.peek() == "^" {
            cursor.index += 1
            value ^= try parseBitwiseAnd()
        }
        return value
    }

    private mutating func parseBitwiseAnd() throws -> Int {
        var value = try parseEquality()
        while cursor.peek() == "&", !peekSecond("&") {
            cursor.index += 1
            value &= try parseEquality()
        }
        return value
    }

    private mutating func parseEquality() throws -> Int {
        var value = try parseRelational()
        while true {
            if match("==") {
                let right = try parseRelational()
                value = value == right ? 1 : 0
            } else if match("!=") {
                let right = try parseRelational()
                value = value != right ? 1 : 0
            } else {
                return value
            }
        }
    }

    private mutating func parseRelational() throws -> Int {
        var value = try parseShift()
        while true {
            if match("<=") {
                value = value <= (try parseShift()) ? 1 : 0
            } else if match(">=") {
                value = value >= (try parseShift()) ? 1 : 0
            } else if cursor.peek() == "<", !peekSecond("<") {
                cursor.index += 1
                value = value < (try parseShift()) ? 1 : 0
            } else if cursor.peek() == ">", !peekSecond(">") {
                cursor.index += 1
                value = value > (try parseShift()) ? 1 : 0
            } else {
                return value
            }
        }
    }

    private mutating func parseShift() throws -> Int {
        var value = try parseAdditive()
        while true {
            if match("<<") {
                value <<= try parseAdditive()
            } else if match(">>") {
                value >>= try parseAdditive()
            } else {
                return value
            }
        }
    }

    private mutating func parseAdditive() throws -> Int {
        var value = try parseMultiplicative()
        while true {
            if cursor.peek() == "+" {
                cursor.index += 1
                value += try parseMultiplicative()
            } else if cursor.peek() == "-" {
                cursor.index += 1
                value -= try parseMultiplicative()
            } else {
                return value
            }
        }
    }

    private mutating func parseMultiplicative() throws -> Int {
        var value = try parseUnary()
        while true {
            if cursor.peek() == "*" {
                cursor.index += 1
                value *= try parseUnary()
            } else if cursor.peek() == "/" {
                cursor.index += 1
                let divisor = try parseUnary()
                guard divisor != 0 else { throw error("Division by zero in preprocessor condition") }
                value /= divisor
            } else if cursor.peek() == "%" {
                cursor.index += 1
                let divisor = try parseUnary()
                guard divisor != 0 else { throw error("Division by zero in preprocessor condition") }
                value %= divisor
            } else {
                return value
            }
        }
    }

    private mutating func parseUnary() throws -> Int {
        if match("!") {
            return try parseUnary() == 0 ? 1 : 0
        }
        if match("~") {
            return ~(try parseUnary())
        }
        if cursor.peek() == "-" {
            cursor.index += 1
            return -(try parseUnary())
        }
        if cursor.peek() == "+" {
            cursor.index += 1
            return try parseUnary()
        }
        return try parsePrimary()
    }

    private mutating func parsePrimary() throws -> Int {
        guard let scalar = cursor.peek() else {
            throw error("Expected expression in preprocessor condition")
        }
        if scalar == "(" {
            cursor.index += 1
            let value = try parseExpression()
            guard cursor.peek() == ")" else {
                throw error("Expected ')' in preprocessor condition")
            }
            cursor.index += 1
            return value
        }
        if isDigit(scalar) {
            return try parseNumber()
        }
        if isIdentifierStart(scalar) {
            let identifier = parseIdentifier()
            if identifier == "defined" {
                let parenthesized = cursor.peek() == "("
                if parenthesized {
                    cursor.index += 1
                }
                let name = parseIdentifier()
                if parenthesized {
                    guard cursor.peek() == ")" else {
                        throw error("Expected ')' after defined name")
                    }
                    cursor.index += 1
                }
                return macros[name] != nil ? 1 : 0
            }
            if !expanding.contains(identifier), let macro = macros[identifier], macro.parameters == nil {
                var subParser = ConditionParser(
                    scalars: Array(macro.body.unicodeScalars),
                    macros: macros,
                    position: position,
                    expanding: expanding.union([identifier]),
                )
                let value = try subParser.parseExpression()
                try subParser.expectEnd()
                return value
            }
            return 0
        }
        throw error("Unexpected token in preprocessor condition")
    }

    private mutating func parseNumber() throws -> Int {
        let start = cursor.index
        if cursor.scalars[cursor.index] == "0",
            cursor.index + 1 < cursor.scalars.count,
            cursor.scalars[cursor.index + 1] == "x" || cursor.scalars[cursor.index + 1] == "X"
        {
            cursor.index += 2
            let digitStart = cursor.index
            while cursor.index < cursor.scalars.count, isHexDigit(cursor.scalars[cursor.index]) {
                cursor.index += 1
            }
            let text = String(String.UnicodeScalarView(cursor.scalars[digitStart..<cursor.index]))
            guard !text.isEmpty, let value = Int(text, radix: 16) else {
                throw error("Invalid hexadecimal literal in preprocessor condition")
            }
            skipSuffix()
            return value
        }
        while cursor.index < cursor.scalars.count, isDigit(cursor.scalars[cursor.index]) {
            cursor.index += 1
        }
        let text = String(String.UnicodeScalarView(cursor.scalars[start..<cursor.index]))
        skipSuffix()
        guard let value = Int(text) else {
            throw error("Invalid integer literal in preprocessor condition")
        }
        return value
    }

    private mutating func skipSuffix() {
        if cursor.index < cursor.scalars.count {
            let scalar = cursor.scalars[cursor.index]
            if scalar == "u" || scalar == "U" {
                cursor.index += 1
            }
        }
    }

    private mutating func parseIdentifier() -> String {
        cursor.skipWhitespace()
        guard cursor.index < cursor.scalars.count, isIdentifierStart(cursor.scalars[cursor.index]) else {
            return ""
        }
        let start = cursor.index
        cursor.index += 1
        while cursor.index < cursor.scalars.count, isIdentifierContinue(cursor.scalars[cursor.index]) {
            cursor.index += 1
        }
        return String(String.UnicodeScalarView(cursor.scalars[start..<cursor.index]))
    }

    private mutating func match(_ text: String) -> Bool {
        cursor.skipWhitespace()
        let target = Array(text.unicodeScalars)
        guard cursor.index + target.count <= cursor.scalars.count else { return false }
        for (offset, scalar) in target.enumerated() where cursor.scalars[cursor.index + offset] != scalar {
            return false
        }
        cursor.index += target.count
        return true
    }

    private mutating func peekSecond(_ expected: Unicode.Scalar) -> Bool {
        cursor.skipWhitespace()
        guard cursor.index + 1 < cursor.scalars.count else { return false }
        var next = cursor.index + 1
        while next < cursor.scalars.count {
            let value = cursor.scalars[next].value
            if value == 32 || value == 9 || value == 10 || value == 11 || value == 12 || value == 13 {
                next += 1
                continue
            }
            return cursor.scalars[next] == expected
        }
        return false
    }

    private func isWhitespace(_ scalar: Unicode.Scalar) -> Bool {
        let value = scalar.value
        return value == 32 || value == 9 || value == 10 || value == 11 || value == 12 || value == 13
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

    private func error(_ message: String) -> ShaderTranspilerError {
        ShaderTranspilerError(
            kind: .parser,
            message: message,
            line: position.line,
            column: position.column,
        )
    }
}
