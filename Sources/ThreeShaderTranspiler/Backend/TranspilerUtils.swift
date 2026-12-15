import Foundation
import ThreeMacros

/// Flag-based statement descriptor used by transpiler utility helpers.
@ThreeMemberwiseInit
public struct TranspilerStatementInfo: Sendable, Equatable {
    @ThreeInit(default: false)
    public var isFunctionDeclaration: Bool
    @ThreeInit(default: false)
    public var isFor: Bool
    @ThreeInit(default: false)
    public var isWhile: Bool
    @ThreeInit(default: false)
    public var isConditional: Bool
    @ThreeInit(default: false)
    public var isSwitch: Bool
    @ThreeInit(default: false)
    public var isStructDefinition: Bool
}

/// Pure utility helpers used by the transpiler.
///
/// ```js
/// toFloatType( 'ivec3' );
/// ```
///
/// ```swift
/// TranspilerUtils.toFloatType("ivec3")
/// ```
public enum TranspilerUtils: Sendable {
    /// Returns whether a statement descriptor is an expression statement.
    public static func isExpression(_ statement: TranspilerStatementInfo) -> Bool {
        !statement.isFunctionDeclaration
            && !statement.isFor
            && !statement.isWhile
            && !statement.isConditional
            && !statement.isSwitch
            && !statement.isStructDefinition
    }

    /// Returns whether a literal string represents a GLSL primitive value.
    public static func isPrimitive(_ value: String) -> Bool {
        guard let regex = try? NSRegularExpression(pattern: #"^(true|false|-?(\d|\.\d))"#) else { return false }
        let range = NSRange(value.startIndex..<value.endIndex, in: value)
        return regex.firstMatch(in: value, range: range) != nil
    }

    /// Returns whether a type name is a GLSL builtin type.
    public static func isBuiltinType(_ value: String) -> Bool {
        let pattern = #"^(void|bool|float|u?int|mat[234]|mat[234]x[234]|(u|i|b)?vec[234])$"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return false }
        let range = NSRange(value.startIndex..<value.endIndex, in: value)
        return regex.firstMatch(in: value, range: range) != nil
    }

    /// Converts integer and signed/unsigned vector types to their float equivalents.
    public static func toFloatType(_ type: String) -> String {
        if type == "int" || type == "uint" || type == "iint" { return "float" }
        if let regex = try? NSRegularExpression(pattern: #"^(i|u)?vec([234])$"#) {
            let range = NSRange(type.startIndex..<type.endIndex, in: type)
            if let match = regex.firstMatch(in: type, range: range),
                let componentRange = Range(match.range(at: 2), in: type)
            {
                return "vec\(type[componentRange])"
            }
        }
        return type
    }
}
