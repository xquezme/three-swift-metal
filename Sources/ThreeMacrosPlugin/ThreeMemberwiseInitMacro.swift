import Foundation
import SwiftDiagnostics
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

public struct ThreeMemberwiseInitMacro: MemberMacro {
    public static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext,
    ) throws -> [DeclSyntax] {
        guard let structDecl = declaration.as(StructDeclSyntax.self) else {
            context.diagnose(
                Diagnostic(node: Syntax(node), message: ThreeMacrosDiagnostic.memberwiseInitRequiresStruct)
            )
            return []
        }

        var optionalsDefaultNil = false
        var accessOverride: String?
        if case .argumentList(let arguments) = node.arguments {
            for argument in arguments {
                switch argument.label?.text {
                case "optionalsDefaultNil":
                    if let literal = argument.expression.as(BooleanLiteralExprSyntax.self) {
                        optionalsDefaultNil = literal.literal.text == "true"
                    }
                case "access":
                    if let literal = argument.expression.as(StringLiteralExprSyntax.self) {
                        accessOverride = literal.representedLiteralValue
                    }
                default:
                    break
                }
            }
        }

        let isPublic = structDecl.modifiers.contains { $0.name.text == "public" || $0.name.text == "open" }
        let isPackage = structDecl.modifiers.contains { $0.name.text == "package" }
        let accessPrefix: String
        if let accessOverride {
            accessPrefix = accessOverride + " "
        } else {
            accessPrefix = isPublic ? "public " : isPackage ? "package " : ""
        }

        var parameters: [String] = []
        var assignments: [String] = []

        for member in structDecl.memberBlock.members {
            guard let variable = member.decl.as(VariableDeclSyntax.self) else { continue }
            let modifiers = variable.modifiers.map { $0.name.text }
            if modifiers.contains("static") || modifiers.contains("class") { continue }
            if variable.bindings.count != 1 { continue }
            guard let binding = variable.bindings.first else { continue }
            if binding.accessorBlock != nil { continue }
            guard let pattern = binding.pattern.as(IdentifierPatternSyntax.self) else { continue }
            guard let typeAnnotation = binding.typeAnnotation else { continue }

            var marker: InitMarker?
            for attribute in variable.attributes {
                guard let attributeSyntax = attribute.as(AttributeSyntax.self),
                    attributeSyntax.attributeName.trimmedDescription == "ThreeInit"
                else { continue }
                marker = InitMarker(attribute: attributeSyntax)
            }
            if marker?.skip == true { continue }

            let isLet = variable.bindingSpecifier.text == "let"
            if isLet && binding.initializer != nil { continue }

            let propertyName = pattern.identifier.text
            if isPublic && (modifiers.contains("private") || modifiers.contains("fileprivate")) {
                context.diagnose(
                    Diagnostic(
                        node: Syntax(variable),
                        message: ThreeMacrosDiagnostic.memberwiseInitLeaksPrivateProperty(propertyName),
                    )
                )
                continue
            }

            let parameterName = marker?.name ?? propertyName
            let parameterLabel = marker?.label
            var parameterType = marker?.type ?? typeAnnotation.type.trimmedDescription
            let trimmedParameterType = parameterType.trimmingCharacters(in: .whitespacesAndNewlines)
            if parameterType.contains("->")
                && !parameterType.contains("@escaping")
                && !parameterType.contains("@autoclosure")
                && !trimmedParameterType.hasSuffix("?")
                && !trimmedParameterType.hasPrefix("[")
            {
                parameterType = "@escaping " + parameterType
            }
            let defaultValue: String?
            if let explicitDefault = marker?.defaultValue {
                defaultValue = explicitDefault
            } else if let initializer = binding.initializer {
                defaultValue = initializer.value.trimmedDescription
            } else if optionalsDefaultNil
                && parameterType.trimmingCharacters(in: .whitespacesAndNewlines).hasSuffix("?")
            {
                defaultValue = "nil"
            } else {
                defaultValue = nil
            }

            let prefix: String
            if let parameterLabel {
                prefix = parameterLabel == "_" ? "_ \(parameterName)" : "\(parameterLabel) \(parameterName)"
            } else {
                prefix = parameterName
            }
            let parameter =
                defaultValue.map { "\(prefix): \(parameterType) = \($0)" }
                ?? "\(prefix): \(parameterType)"
            parameters.append(parameter)
            let value = marker?.transform.map { "\(parameterName).\($0)" } ?? parameterName
            assignments.append("self.\(propertyName) = \(value)")
        }

        let indentation = "    "
        let parameterList =
            parameters
            .map { indentation + $0 }
            .joined(separator: ",\n")
        let body =
            assignments
            .map { indentation + $0 }
            .joined(separator: "\n")
        let declarationText: String
        if parameters.isEmpty {
            declarationText = "\(accessPrefix)init() {}"
        } else {
            declarationText = """
                \(accessPrefix)init(
                \(parameterList)
                ) {
                \(body)
                }
                """
        }
        return [DeclSyntax(stringLiteral: declarationText)]
    }
}

private struct InitMarker {
    var skip = false
    var name: String?
    var label: String?
    var type: String?
    var defaultValue: String?
    var transform: String?

    init(attribute: AttributeSyntax) {
        guard case .argumentList(let arguments) = attribute.arguments else { return }
        for argument in arguments {
            switch argument.label?.text {
            case "skip":
                if let literal = argument.expression.as(BooleanLiteralExprSyntax.self) {
                    skip = literal.literal.text == "true"
                }
            case "name":
                name = Self.string(from: argument.expression)
            case "label":
                label = Self.string(from: argument.expression)
            case "type":
                type = Self.string(from: argument.expression)
            case "default":
                defaultValue = argument.expression.trimmedDescription
            case "transform":
                transform = Self.string(from: argument.expression)
            default:
                break
            }
        }
    }

    private static func string(from expression: ExprSyntax) -> String? {
        guard let literal = expression.as(StringLiteralExprSyntax.self) else { return nil }
        return literal.representedLiteralValue
    }
}

public struct ThreeInitMacro: PeerMacro {
    public static func expansion(
        of node: AttributeSyntax,
        providingPeersOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext,
    ) throws -> [DeclSyntax] {
        []
    }
}
