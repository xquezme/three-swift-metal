/// The shader precision override for a material.
///
/// ```js
/// material.precision = 'highp';
/// ```
///
/// ```swift
/// material.precision = .highp
/// ```
public enum Precision: String, Sendable, Hashable, ExpressibleByStringLiteral {
    case highp = "highp"
    case mediump = "mediump"
    case lowp = "lowp"

    /// Creates a value from a string literal.
    public init(stringLiteral value: String) {
        precondition(Precision(rawValue: value) != nil, "Unknown precision: \(value)")
        self = Precision(rawValue: value)!
    }
}
