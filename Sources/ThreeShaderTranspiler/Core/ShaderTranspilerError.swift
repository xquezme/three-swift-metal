import ThreeMacros

/// A diagnostic produced while translating a GLSL shader to Metal Shading Language.
///
/// Each error records a 1-based line and column in the original GLSL source.
@ThreeMemberwiseInit
public struct ShaderTranspilerError: Error, Equatable, CustomStringConvertible, Sendable {
    /// The category of a translation failure.
    public enum Kind: String, Equatable, Sendable {
        /// The source could not be tokenized.
        case lexer
        /// The token stream did not match the supported grammar.
        case parser
        /// The shader used types or operations inconsistently.
        case type
        /// The shader used a construct outside the supported subset.
        case unsupported
    }

    /// The category of the failure.
    public let kind: Kind

    /// A human-readable explanation of the failure.
    public let message: String

    /// The 1-based line in the GLSL source where the failure occurred.
    public let line: Int

    /// The 1-based column in the GLSL source where the failure occurred.
    public let column: Int

    /// A formatted description containing the kind, source location, and message.
    public var description: String {
        "\(kind.rawValue) error at line \(line), column \(column): \(message)"
    }
}
