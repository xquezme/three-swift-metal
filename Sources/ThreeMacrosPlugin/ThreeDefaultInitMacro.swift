import SwiftDiagnostics
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

public struct ThreeDefaultInitMacro: MemberMacro {
    public static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext,
    ) throws -> [DeclSyntax] {
        guard let classDecl = declaration.as(ClassDeclSyntax.self) else {
            context.diagnose(Diagnostic(node: Syntax(node), message: ThreeMacrosDiagnostic.defaultInitRequiresClass))
            return []
        }
        guard case .argumentList(let arguments) = node.arguments,
            let first = arguments.first,
            let literal = first.expression.as(StringLiteralExprSyntax.self),
            literal.segments.count == 1,
            let segment = literal.segments.first?.as(StringSegmentSyntax.self)
        else {
            context.diagnose(Diagnostic(node: Syntax(node), message: ThreeMacrosDiagnostic.requiresStringLiteral))
            return []
        }
        let typeName = segment.content.text
        guard !typeName.isEmpty else {
            context.diagnose(Diagnostic(node: Syntax(node), message: ThreeMacrosDiagnostic.invalidIdentifier))
            return []
        }
        let isPublic = classDecl.modifiers.contains { $0.name.text == "public" || $0.name.text == "open" }
        let isPackage = classDecl.modifiers.contains { $0.name.text == "package" }
        let access = isPublic ? "public " : isPackage ? "package " : ""
        let required = "required "
        let superCall = classDecl.inheritanceClause == nil ? "" : "super.init()\n    "
        let declarationText = """
            \(access)\(required)init() {
                \(superCall)type = "\(typeName)"
            }
            """
        return [DeclSyntax(stringLiteral: declarationText)]
    }
}
