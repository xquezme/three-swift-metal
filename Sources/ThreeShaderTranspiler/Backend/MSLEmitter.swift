struct MSLEmitter {
    let stage: ShaderStage
    let program: TypedProgram

    private struct EmitContext {
        let uniformName: String
        let inName: String
        let outputName: String
        let isMain: Bool
        let functionName: String
        let returnType: ShaderType?
    }

    private var hasVaryings: Bool {
        !program.varyings.isEmpty
    }

    private var hasAttributes: Bool {
        !program.attributes.isEmpty
    }

    private var hasStageInput: Bool {
        (stage == .fragment && hasVaryings) || (stage == .vertex && hasAttributes)
    }

    private var uniformFields: [ShaderUniform] {
        program.uniforms.filter { !$0.type.isSampler }
    }

    private var usesOutputStruct: Bool {
        stage == .vertex && hasVaryings
    }

    private var usedSamplers: [ShaderUniform] {
        program.uniforms.filter {
            $0.type.isSampler && program.usedSamplers.contains($0.name)
        }
    }

    private var helperInName: String {
        if !program.declaredNames.contains("threeIn") {
            return "threeIn"
        }
        var suffix = 0
        while program.declaredNames.contains("threeIn\(suffix)") {
            suffix += 1
        }
        return "threeIn\(suffix)"
    }

    func emit() -> String {
        let functionKeyword: String
        let functionName: String
        switch stage {
        case .fragment:
            functionKeyword = "fragment"
            functionName = "fragment_main"
        case .vertex:
            functionKeyword = "vertex"
            functionName = "vertex_main"
        }

        let outputName = outputVariableName()
        let mainContext = EmitContext(
            uniformName: "threeUniforms",
            inName: "in",
            outputName: outputName,
            isMain: true,
            functionName: "main",
            returnType: nil,
        )
        var lines: [String] = [
            "#include <metal_stdlib>",
            "using namespace metal;",
        ]

        var sections: [[String]] = []
        if !program.helpers.isEmpty {
            sections.append(helperLines())
        }
        for structure in program.structs {
            sections.append(
                structLines(
                    name: structure.name,
                    declarations: structure.fields.map { "\($0.type.mslName) \($0.name)" },
                )
            )
        }
        if !program.constants.isEmpty {
            sections.append(
                program.constants.map { constant in
                    "constant \(constant.type.mslName) \(constant.name) = \(emitExpression(constant.initializer, context: mainContext));"
                }
            )
        }
        let uniforms = uniformFields
        if !uniforms.isEmpty {
            sections.append(
                structLines(
                    name: "ThreeUniforms",
                    declarations: uniforms.map { uniformFieldDeclaration($0) },
                )
            )
        }
        if hasAttributes {
            sections.append(
                structLines(
                    name: "ThreeAttributes",
                    declarations: program.attributes.map { attribute in
                        "\(attributeFieldDeclaration(attribute))"
                    },
                )
            )
        }
        if hasVaryings {
            sections.append(
                structLines(
                    name: "ThreeVaryings",
                    declarations: program.varyings.map { varying in
                        "\(varyingFieldDeclaration(varying))"
                    },
                )
            )
        }
        if usesOutputStruct {
            var declarations = ["float4 position [[position]]"]
            declarations.append(contentsOf: program.varyings.map { varyingFieldDeclaration($0) })
            sections.append(structLines(name: "ThreeVertexOutput", declarations: declarations))
        }

        if sections.isEmpty {
            lines.append("")
        } else {
            for section in sections {
                lines.append("")
                lines.append(contentsOf: section)
            }
            lines.append("")
        }

        if !program.functions.isEmpty {
            let helperContext = EmitContext(
                uniformName: "threeUniforms",
                inName: helperInName,
                outputName: outputName,
                isMain: false,
                functionName: "",
                returnType: nil,
            )
            for function in program.functions {
                lines.append(
                    "\(functionReturnName(function.returnType)) \(function.name)(\(functionParameterList(function, context: helperContext)));"
                )
            }
            lines.append("")
            for (index, function) in program.functions.enumerated() {
                let context = EmitContext(
                    uniformName: "threeUniforms",
                    inName: helperInName,
                    outputName: outputName,
                    isMain: false,
                    functionName: function.name,
                    returnType: function.returnType,
                )
                lines.append(
                    "\(functionReturnName(function.returnType)) \(function.name)(\(functionParameterList(function, context: context))) {"
                )
                emitStatements(function.body, indent: 1, context: context, into: &lines)
                lines.append("}")
                if index < program.functions.count - 1 {
                    lines.append("")
                }
            }
            lines.append("")
        }

        var parameters: [String] = []
        if stage == .fragment {
            if hasVaryings {
                parameters.append("ThreeVaryings in [[stage_in]]")
            }
        } else if hasAttributes {
            parameters.append("ThreeAttributes in [[stage_in]]")
        }
        if !uniforms.isEmpty {
            parameters.append("constant ThreeUniforms& threeUniforms [[buffer(0)]]")
        }
        for (index, sampler) in program.samplers.enumerated()
        where program.usedSamplers.contains(sampler.name) {
            let uniform = program.uniforms.first(where: { $0.name == sampler.name })
            let samplerType = uniform?.type ?? .sampler2D
            parameters.append("\(samplerType.mslName) \(sampler.name) [[texture(\(index))]]")
            parameters.append("sampler \(sampler.name)Sampler [[sampler(\(index))]]")
        }
        let parameterClause = "(\(parameters.joined(separator: ", ")))"
        let returnType = usesOutputStruct ? "ThreeVertexOutput" : "float4"

        lines.append("\(functionKeyword) \(returnType) \(functionName)\(parameterClause) {")
        if usesOutputStruct {
            lines.append("    ThreeVertexOutput \(outputName) = {};")
        } else {
            lines.append("    float4 \(outputName) = float4(0.0, 0.0, 0.0, 0.0);")
        }

        emitStatements(program.mainStatements, indent: 1, context: mainContext, into: &lines)

        if !(program.mainStatements.last.map(isReturnStatement) ?? false) {
            lines.append("    return \(outputName);")
        }
        lines.append("}")
        return lines.joined(separator: "\n") + "\n"
    }

    private func helperLines() -> [String] {
        var lines: [String] = []
        if program.helpers.contains(.mod) {
            if !lines.isEmpty { lines.append("") }
            lines.append(contentsOf: [
                "float three_mod(float x, float y) {",
                "    return x - y * floor(x / y);",
                "}",
                "float2 three_mod(float2 x, float2 y) {",
                "    return x - y * floor(x / y);",
                "}",
                "float3 three_mod(float3 x, float3 y) {",
                "    return x - y * floor(x / y);",
                "}",
                "float4 three_mod(float4 x, float4 y) {",
                "    return x - y * floor(x / y);",
                "}",
            ])
        }
        if program.helpers.contains(.inverse) {
            if !lines.isEmpty { lines.append("") }
            lines.append(contentsOf: [
                "float2x2 three_inverse(float2x2 m) {",
                "    float a = m[0][0];",
                "    float b = m[1][0];",
                "    float c = m[0][1];",
                "    float d = m[1][1];",
                "    float det = a * d - b * c;",
                "    return float2x2(float2(d, -c) / det, float2(-b, a) / det);",
                "}",
                "float3x3 three_inverse(float3x3 m) {",
                "    float a = m[0][0];",
                "    float b = m[1][0];",
                "    float c = m[2][0];",
                "    float d = m[0][1];",
                "    float e = m[1][1];",
                "    float f = m[2][1];",
                "    float g = m[0][2];",
                "    float h = m[1][2];",
                "    float i = m[2][2];",
                "    float det = a * (e * i - f * h) - b * (d * i - f * g) + c * (d * h - e * g);",
                "    return float3x3(",
                "        float3(e * i - f * h, f * g - d * i, d * h - e * g) / det,",
                "        float3(c * h - b * i, a * i - c * g, b * g - a * h) / det,",
                "        float3(b * f - c * e, c * d - a * f, a * e - b * d) / det",
                "    );",
                "}",
                "float4x4 three_inverse(float4x4 m) {",
                "    float4x4 a = m;",
                "    float4x4 result = float4x4(1.0);",
                "    for (int col = 0; col < 4; ++col) {",
                "        int pivot = col;",
                "        for (int row = col + 1; row < 4; ++row) {",
                "            if (abs(a[col][row]) > abs(a[col][pivot])) {",
                "                pivot = row;",
                "            }",
                "        }",
                "        if (pivot != col) {",
                "            for (int c = 0; c < 4; ++c) {",
                "                float t = a[c][col];",
                "                a[c][col] = a[c][pivot];",
                "                a[c][pivot] = t;",
                "                t = result[c][col];",
                "                result[c][col] = result[c][pivot];",
                "                result[c][pivot] = t;",
                "            }",
                "        }",
                "        float diagonal = a[col][col];",
                "        for (int c = 0; c < 4; ++c) {",
                "            a[c][col] /= diagonal;",
                "            result[c][col] /= diagonal;",
                "        }",
                "        for (int row = 0; row < 4; ++row) {",
                "            if (row == col) {",
                "                continue;",
                "            }",
                "            float factor = a[col][row];",
                "            for (int c = 0; c < 4; ++c) {",
                "                a[c][row] -= factor * a[c][col];",
                "                result[c][row] -= factor * result[c][col];",
                "            }",
                "        }",
                "    }",
                "    return result;",
                "}",
            ])
        }
        return lines
    }

    private func uniformFieldDeclaration(_ uniform: ShaderUniform) -> String {
        if uniform.arrayCount > 1 {
            return "array<\(uniform.type.mslName), \(uniform.arrayCount)> \(uniform.name)"
        }
        return "\(uniform.type.mslName) \(uniform.name)"
    }

    private func attributeFieldDeclaration(_ attribute: ShaderAttribute) -> String {
        let type: String
        if attribute.arrayCount > 1 {
            type = "array<\(attribute.type.mslName), \(attribute.arrayCount)>"
        } else {
            type = attribute.type.mslName
        }
        let index = program.attributes.firstIndex(where: { $0.name == attribute.name }) ?? 0
        return "\(type) \(attribute.name) [[attribute(\(index))]]"
    }

    private func varyingFieldDeclaration(_ varying: ShaderVarying) -> String {
        if varying.arrayCount > 1 {
            return "array<\(varying.type.mslName), \(varying.arrayCount)> \(varying.name)"
        }
        return "\(varying.type.mslName) \(varying.name)"
    }

    private func functionReturnName(_ type: ShaderType?) -> String {
        type?.mslName ?? "void"
    }

    private func functionParameterList(_ function: TypedFunction, context: EmitContext) -> String {
        var parameters: [String] = []
        for parameter in function.parameters {
            switch parameter.qualifier {
            case .output, .inputOutput:
                parameters.append("thread \(parameter.type.mslName)& \(parameter.name)")
            case .input:
                parameters.append("\(parameter.type.mslName) \(parameter.name)")
            }
        }
        for hidden in hiddenParameters(context: context) {
            parameters.append(hidden.declaration)
        }
        return parameters.joined(separator: ", ")
    }

    private struct HiddenParameter {
        let declaration: String
        let arguments: [String]
    }

    private func hiddenParameters(context: EmitContext) -> [HiddenParameter] {
        var result: [HiddenParameter] = []
        if !uniformFields.isEmpty {
            result.append(
                HiddenParameter(
                    declaration: "constant ThreeUniforms& \(context.uniformName)",
                    arguments: [context.uniformName],
                )
            )
        }
        if hasStageInput {
            if stage == .fragment {
                result.append(
                    HiddenParameter(
                        declaration: "ThreeVaryings \(context.inName)",
                        arguments: [context.inName],
                    )
                )
            } else {
                result.append(
                    HiddenParameter(
                        declaration: "ThreeAttributes \(context.inName)",
                        arguments: [context.inName],
                    )
                )
            }
        }
        let outputDeclaration: String
        if usesOutputStruct {
            outputDeclaration = "thread ThreeVertexOutput& \(context.outputName)"
        } else {
            outputDeclaration = "thread float4& \(context.outputName)"
        }
        result.append(
            HiddenParameter(
                declaration: outputDeclaration,
                arguments: [context.outputName],
            )
        )
        for sampler in usedSamplers {
            result.append(
                HiddenParameter(
                    declaration: "\(sampler.type.mslName) \(sampler.name), sampler \(sampler.name)Sampler",
                    arguments: [sampler.name, "\(sampler.name)Sampler"],
                )
            )
        }
        return result
    }

    private func hiddenCallArguments(context: EmitContext) -> [String] {
        hiddenParameters(context: context).flatMap { $0.arguments }
    }

    private func structLines(name: String, declarations: [String]) -> [String] {
        var lines = ["struct \(name) {"]
        for declaration in declarations {
            lines.append("    \(declaration);")
        }
        lines.append("};")
        return lines
    }

    private func emitStatements(
        _ statements: [TypedStatement],
        indent: Int,
        context: EmitContext,
        into lines: inout [String],
    ) {
        for statement in statements {
            emitStatement(statement, indent: indent, context: context, into: &lines)
        }
    }

    private func emitStatement(
        _ statement: TypedStatement,
        indent: Int,
        context: EmitContext,
        into lines: inout [String],
    ) {
        let padding = String(repeating: "    ", count: indent)
        switch statement {
        case .declaration(let name, let type, let initializer, let isConst):
            let prefix = isConst ? "const " : ""
            if let initializer {
                lines.append(
                    "\(padding)\(prefix)\(type.mslName) \(name) = \(emitInitializer(initializer, context: context));"
                )
            } else {
                lines.append("\(padding)\(prefix)\(type.mslName) \(name);")
            }
        case .expression(let expression):
            lines.append("\(padding)\(emitExpression(expression, context: context));")
        case .returnStatement(let value):
            if context.isMain {
                lines.append("\(padding)return \(context.outputName);")
            } else if let value {
                lines.append("\(padding)return \(emitExpression(value, context: context));")
            } else {
                lines.append("\(padding)return;")
            }
        case .block(let body):
            lines.append("\(padding){")
            emitStatements(body, indent: indent + 1, context: context, into: &lines)
            lines.append("\(padding)}")
        case .conditional(let condition, let thenBranch, let elseBranch):
            emitConditional(
                condition: condition,
                thenBranch: thenBranch,
                elseBranch: elseBranch,
                indent: indent,
                context: context,
                into: &lines,
                isElseIf: false,
            )
        case .discard:
            lines.append("\(padding)discard_fragment();")
        case .breakStatement:
            lines.append("\(padding)break;")
        case .continueStatement:
            lines.append("\(padding)continue;")
        case .forLoop(let initializer, let condition, let increment, let body):
            let initializerText = initializer.map { emitInlineStatement($0, context: context) } ?? ""
            let conditionText = condition.map { emitExpression($0, context: context) } ?? ""
            let incrementText = increment.map { emitExpression($0, context: context) } ?? ""
            lines.append("\(padding)for (\(initializerText); \(conditionText); \(incrementText)) {")
            emitBranchBody(body, indent: indent + 1, context: context, into: &lines)
            lines.append("\(padding)}")
        case .whileLoop(let condition, let body):
            lines.append("\(padding)while (\(emitExpression(condition, context: context))) {")
            emitBranchBody(body, indent: indent + 1, context: context, into: &lines)
            lines.append("\(padding)}")
        case .doWhileLoop(let body, let condition):
            lines.append("\(padding)do {")
            emitBranchBody(body, indent: indent + 1, context: context, into: &lines)
            lines.append("\(padding)} while (\(emitExpression(condition, context: context)));")
        case .switchStatement(let condition, let cases):
            lines.append("\(padding)switch (\(emitExpression(condition, context: context))) {")
            let casePadding = String(repeating: "    ", count: indent + 1)
            for switchCase in cases {
                if let label = switchCase.label {
                    lines.append("\(casePadding)case \(emitExpression(label, context: context)):")
                } else {
                    lines.append("\(casePadding)default:")
                }
                emitStatements(switchCase.statements, indent: indent + 2, context: context, into: &lines)
            }
            lines.append("\(padding)}")
        case .empty:
            break
        }
    }

    private func emitInlineStatement(_ statement: TypedStatement, context: EmitContext) -> String {
        switch statement {
        case .declaration(let name, let type, let initializer, let isConst):
            let prefix = isConst ? "const " : ""
            if let initializer {
                return "\(prefix)\(type.mslName) \(name) = \(emitExpression(initializer, context: context))"
            }
            return "\(prefix)\(type.mslName) \(name)"
        case .expression(let expression):
            return emitExpression(expression, context: context)
        default:
            return ""
        }
    }

    private func emitConditional(
        condition: TypedExpr,
        thenBranch: TypedStatement,
        elseBranch: TypedStatement?,
        indent: Int,
        context: EmitContext,
        into lines: inout [String],
        isElseIf: Bool,
    ) {
        let padding = String(repeating: "    ", count: indent)
        let keyword = isElseIf ? "} else if" : "if"
        lines.append("\(padding)\(keyword) (\(emitExpression(condition, context: context))) {")
        emitBranchBody(thenBranch, indent: indent + 1, context: context, into: &lines)
        if let elseBranch {
            if case .conditional(let nextCondition, let nextThen, let nextElse) = elseBranch {
                emitConditional(
                    condition: nextCondition,
                    thenBranch: nextThen,
                    elseBranch: nextElse,
                    indent: indent,
                    context: context,
                    into: &lines,
                    isElseIf: true,
                )
            } else {
                lines.append("\(padding)} else {")
                emitBranchBody(elseBranch, indent: indent + 1, context: context, into: &lines)
                lines.append("\(padding)}")
            }
        } else {
            lines.append("\(padding)}")
        }
    }

    private func emitBranchBody(
        _ branch: TypedStatement,
        indent: Int,
        context: EmitContext,
        into lines: inout [String],
    ) {
        if case .block(let body) = branch {
            emitStatements(body, indent: indent, context: context, into: &lines)
        } else {
            emitStatement(branch, indent: indent, context: context, into: &lines)
        }
    }

    private func outputVariableName() -> String {
        let base = "threeOutput"
        if !program.declaredNames.contains(base) {
            return base
        }
        var suffix = 0
        while program.declaredNames.contains("\(base)\(suffix)") {
            suffix += 1
        }
        return "\(base)\(suffix)"
    }

    private func isReturnStatement(_ statement: TypedStatement) -> Bool {
        if case .returnStatement = statement {
            return true
        }
        return false
    }

    private func emitExpression(_ expression: TypedExpr, context: EmitContext) -> String {
        switch expression.kind {
        case .floatLiteral(let text):
            return text
        case .intLiteral(let text):
            return text
        case .uintLiteral(let text):
            return text
        case .boolLiteral(let value):
            return value ? "true" : "false"
        case .variable(let name):
            return name
        case .uniform(let name):
            return "\(context.uniformName).\(name)"
        case .attribute(let name):
            return "\(context.inName).\(name)"
        case .varying(let name):
            switch stage {
            case .fragment:
                return "\(context.inName).\(name)"
            case .vertex:
                return "\(context.outputName).\(name)"
            }
        case .conversion(let child, let type):
            return "\(type.mslName)(\(emitExpression(child, context: context)))"
        case .broadcast(let child, let type):
            return "\(type.mslName)(\(emitExpression(child, context: context)))"
        case .call(let name, let arguments):
            let emittedArguments = arguments.map { emitArgument($0, context: context) }.joined(separator: ", ")
            return "\(name)(\(emittedArguments))"
        case .userCall(let name, let arguments):
            var emittedArguments = arguments.map { emitArgument($0, context: context) }
            emittedArguments.append(contentsOf: hiddenCallArguments(context: context))
            return "\(name)(\(emittedArguments.joined(separator: ", ")))"
        case .textureSample(let sampler, let uv):
            return "\(sampler).sample(\(sampler)Sampler, \(emitExpression(uv, context: context)))"
        case .textureSampleLod(let sampler, let uv, let lod):
            return
                "\(sampler).sample(\(sampler)Sampler, \(emitExpression(uv, context: context)), level(\(emitExpression(lod, context: context))))"
        case .textureSampleGradient(let sampler, let uv, let dx, let dy):
            return
                "\(sampler).sample(\(sampler)Sampler, \(emitExpression(uv, context: context)), gradient2d(\(emitExpression(dx, context: context)), \(emitExpression(dy, context: context))))"
        case .textureTexelFetch(let sampler, let coordinate, let lod):
            return
                "\(sampler).read(uint2(\(emitExpression(coordinate, context: context))), uint(\(emitExpression(lod, context: context))))"
        case .textureSize(let sampler, _, let dimensions):
            if dimensions == 3 {
                return "int3(\(sampler).get_width(), \(sampler).get_height(), \(sampler).get_depth())"
            }
            return "int2(\(sampler).get_width(), \(sampler).get_height())"
        case .unary(let op, let operand):
            let child = emitUnaryOperand(operand, context: context)
            switch op {
            case .negate:
                return "-\(child)"
            case .plus:
                return child
            case .logicalNot:
                return "!\(child)"
            case .bitwiseNot:
                return "~\(child)"
            case .increment:
                return "++\(child)"
            case .decrement:
                return "--\(child)"
            }
        case .binary(let op, let left, let right):
            let parentPrecedence = binaryPrecedence(op)
            let leftText = emitBinaryOperand(
                left,
                parentPrecedence: parentPrecedence,
                isRightOperand: false,
                context: context,
            )
            let rightText = emitBinaryOperand(
                right,
                parentPrecedence: parentPrecedence,
                isRightOperand: true,
                context: context,
            )
            if op == .equal || op == .notEqual, expression.type == .bool,
                left.type.isVector || right.type.isVector
            {
                return "all(\(leftText) \(op.rawValue) \(rightText))"
            }
            return "\(leftText) \(op.rawValue) \(rightText)"
        case .ternary(let condition, let thenExpression, let elseExpression):
            let conditionText = emitChild(condition, parentPrecedence: 2, isRightOperand: false, context: context)
            let thenText = emitChild(thenExpression, parentPrecedence: 2, isRightOperand: false, context: context)
            let elseText = emitChild(elseExpression, parentPrecedence: 2, isRightOperand: true, context: context)
            return "\(conditionText) ? \(thenText) : \(elseText)"
        case .comma(let left, let right):
            let leftText = emitChild(left, parentPrecedence: 0, isRightOperand: false, context: context)
            let rightText = emitChild(right, parentPrecedence: 0, isRightOperand: true, context: context)
            return "\(leftText), \(rightText)"
        case .assign(let op, let target, let value):
            let targetText = emitTarget(target, context: context)
            let valueText = emitChild(value, parentPrecedence: 1, isRightOperand: true, context: context)
            return "\(targetText) \(op.rawValue) \(valueText)"
        case .update(let op, let target, let prefix):
            let targetText = emitTarget(target, context: context)
            switch op {
            case .increment:
                return prefix ? "++\(targetText)" : "\(targetText)++"
            case .decrement:
                return prefix ? "--\(targetText)" : "\(targetText)--"
            default:
                return targetText
            }
        case .member(let base, let component):
            return "\(emitPostfixBase(base, context: context)).\(component)"
        case .index(let base, let index):
            return "\(emitPostfixBase(base, context: context))[\(emitExpression(index, context: context))]"
        case .structConstructor(let name, let arguments):
            let emittedArguments = arguments.map { emitArgument($0, context: context) }.joined(separator: ", ")
            return "\(name){\(emittedArguments)}"
        case .arrayConstructor(let elementType, let count, let arguments):
            let emittedArguments = arguments.map { emitArgument($0, context: context) }.joined(separator: ", ")
            return "array<\(elementType.mslName), \(count)>{\(emittedArguments)}"
        case .lvalue(let target):
            return emitTarget(target, context: context)
        case .builtinOutput(let name):
            switch name {
            case "gl_Position":
                return usesOutputStruct ? "\(context.outputName).position" : context.outputName
            default:
                return context.outputName
            }
        }
    }

    private func emitInitializer(_ expression: TypedExpr, context: EmitContext) -> String {
        let text = emitExpression(expression, context: context)
        if precedence(of: expression) <= 1 {
            return "(\(text))"
        }
        return text
    }

    private func emitArgument(_ expression: TypedExpr, context: EmitContext) -> String {
        let text = emitExpression(expression, context: context)
        if case .comma = expression.kind {
            return "(\(text))"
        }
        return text
    }

    private func emitTarget(_ target: TypedTarget, context: EmitContext) -> String {
        switch target {
        case .variable(let name):
            return name
        case .varyingOutput(let name):
            return "\(context.outputName).\(name)"
        case .fragmentOutput:
            return context.outputName
        case .position:
            return usesOutputStruct ? "\(context.outputName).position" : context.outputName
        case .member(let base, let component):
            return "\(emitTarget(base, context: context)).\(component)"
        case .index(let base, let index):
            return "\(emitTarget(base, context: context))[\(emitExpression(index, context: context))]"
        }
    }

    private func emitBinaryOperand(
        _ operand: TypedExpr,
        parentPrecedence: Int,
        isRightOperand: Bool,
        context: EmitContext,
    ) -> String {
        emitChild(
            operand,
            parentPrecedence: parentPrecedence,
            isRightOperand: isRightOperand,
            context: context,
        )
    }

    private func emitChild(
        _ operand: TypedExpr,
        parentPrecedence: Int,
        isRightOperand: Bool,
        context: EmitContext,
    ) -> String {
        let text = emitExpression(operand, context: context)
        let operandPrecedence = precedence(of: operand)
        let needsParentheses =
            operandPrecedence < parentPrecedence
            || (isRightOperand && operandPrecedence == parentPrecedence)
        return needsParentheses ? "(\(text))" : text
    }

    private func emitUnaryOperand(_ operand: TypedExpr, context: EmitContext) -> String {
        let text = emitExpression(operand, context: context)
        if precedence(of: operand) < 13 || isUnary(operand) {
            return "(\(text))"
        }
        return text
    }

    private func emitPostfixBase(_ expression: TypedExpr, context: EmitContext) -> String {
        let text = emitExpression(expression, context: context)
        if precedence(of: expression) < 14 {
            return "(\(text))"
        }
        return text
    }

    private func binaryPrecedence(_ op: BinaryOperator) -> Int {
        op.precedence + 2
    }

    private func precedence(of expression: TypedExpr) -> Int {
        switch expression.kind {
        case .comma:
            return 0
        case .assign:
            return 1
        case .ternary:
            return 2
        case .binary(let op, _, _):
            return binaryPrecedence(op)
        case .update(_, _, let prefix):
            return prefix ? 13 : 14
        case .unary:
            return 13
        case .member, .index, .conversion, .broadcast, .call, .userCall,
            .textureSample, .textureSampleLod, .textureSampleGradient,
            .textureTexelFetch, .textureSize, .structConstructor,
            .arrayConstructor, .lvalue:
            return 14
        case .floatLiteral, .intLiteral, .uintLiteral, .boolLiteral, .variable,
            .uniform, .attribute, .varying, .builtinOutput:
            return 15
        }
    }

    private func isUnary(_ expression: TypedExpr) -> Bool {
        if case .unary = expression.kind {
            return true
        }
        return false
    }
}
