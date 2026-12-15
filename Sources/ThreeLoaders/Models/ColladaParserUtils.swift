import CoreGraphics
import Foundation

/// Returns the direct child nodes of `xml` matching the given node name.
///
/// Non-recursive, mirroring the Collada add-on helper.
///
/// ```js
/// const nodes = getElementsByTagName( xml, 'geometry' );
/// ```
///
/// ```swift
/// let nodes = getElementsByTagName(xml, "geometry")
/// ```
public func getElementsByTagName(_ xml: XMLNode, _ name: String) -> [XMLNode] {
    (xml.children ?? []).filter { $0.name == name }
}

/// Splits whitespace-separated text into strings.
///
/// ```js
/// const values = parseStrings( text );
/// ```
///
/// ```swift
/// let values = parseStrings(text)
/// ```
public func parseStrings(_ text: String) -> [String] {
    if text.isEmpty { return [] }
    return text.trimmingCharacters(in: .whitespacesAndNewlines)
        .split(whereSeparator: { $0.isWhitespace })
        .map(String.init)
}

/// Removes the leading prefix character from an identifier reference.
///
/// ```js
/// const id = parseId( '#geometry-0' );
/// ```
///
/// ```swift
/// let id = parseId("#geometry-0")
/// ```
public func parseId(_ text: String) -> String {
    if text.isEmpty { return "" }
    return String(text.dropFirst())
}

/// Splits whitespace-separated text into floating-point values.
///
/// ```js
/// const values = parseFloats( text );
/// ```
///
/// ```swift
/// let values = parseFloats(text)
/// ```
public func parseFloats(_ text: String) -> [CGFloat] {
    if text.isEmpty { return [] }
    return parseStrings(text).map { CGFloat($0) ?? 0 }
}

/// Splits whitespace-separated text into integer values.
///
/// ```js
/// const values = parseInts( text );
/// ```
///
/// ```swift
/// let values = parseInts(text)
/// ```
public func parseInts(_ text: String) -> [Int] {
    if text.isEmpty { return [] }
    return parseStrings(text).map { token in
        if let value = Int(token) { return value }
        if let value = Double(token), value.isFinite { return Int(value) }
        return 0
    }
}
