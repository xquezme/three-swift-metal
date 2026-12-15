import SwiftDiagnostics
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

public struct ThreeFlagMacro: MemberMacro {
    public static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext,
    ) throws -> [DeclSyntax] {
        guard case .argumentList(let arguments) = node.arguments,
            let first = arguments.first,
            let literal = first.expression.as(StringLiteralExprSyntax.self),
            literal.segments.count == 1,
            let segment = literal.segments.first?.as(StringSegmentSyntax.self)
        else {
            context.diagnose(Diagnostic(node: Syntax(node), message: ThreeMacrosDiagnostic.requiresStringLiteral))
            return []
        }
        let name = segment.content.text
        guard !name.isEmpty, name.allSatisfy({ $0.isLetter || $0.isNumber || $0 == "_" }) else {
            context.diagnose(Diagnostic(node: Syntax(node), message: ThreeMacrosDiagnostic.invalidIdentifier))
            return []
        }
        return [
            """
            nonisolated public var \(raw: name): Bool { true }
            """
        ]
    }
}

enum ThreeMacrosDiagnostic: DiagnosticMessage {
    case requiresStringLiteral
    case invalidIdentifier
    case memberwiseInitRequiresStruct
    case memberwiseInitLeaksPrivateProperty(String)
    case defaultInitRequiresClass

    var message: String {
        switch self {
        case .requiresStringLiteral:
            return "@ThreeFlag requires a single string literal flag name"
        case .invalidIdentifier:
            return "@ThreeFlag requires a valid Swift identifier"
        case .memberwiseInitRequiresStruct:
            return "@ThreeMemberwiseInit can only be attached to a struct"
        case .memberwiseInitLeaksPrivateProperty(let name):
            return
                "@ThreeMemberwiseInit public init would expose private property '\(name)'; add @ThreeInit(skip: true)"
        case .defaultInitRequiresClass:
            return "@ThreeDefaultInit can only be attached to a class"
        }
    }

    var diagnosticID: MessageID {
        switch self {
        case .requiresStringLiteral:
            return MessageID(domain: "ThreeSwift.ThreeMacros", id: "requiresStringLiteral")
        case .invalidIdentifier:
            return MessageID(domain: "ThreeSwift.ThreeMacros", id: "invalidIdentifier")
        case .memberwiseInitRequiresStruct:
            return MessageID(domain: "ThreeSwift.ThreeMacros", id: "memberwiseInitRequiresStruct")
        case .memberwiseInitLeaksPrivateProperty:
            return MessageID(domain: "ThreeSwift.ThreeMacros", id: "memberwiseInitLeaksPrivateProperty")
        case .defaultInitRequiresClass:
            return MessageID(domain: "ThreeSwift.ThreeMacros", id: "defaultInitRequiresClass")
        }
    }

    var severity: DiagnosticSeverity { .error }
}
