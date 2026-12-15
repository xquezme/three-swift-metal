/// Which side of faces is rendered.
///
/// ```js
/// material.side = THREE.DoubleSide;
/// ```
///
/// ```swift
/// material.side = DoubleSide
/// ```
public enum Side: Int, Sendable, Hashable {
    case front = 0
    case back = 1
    case double = 2
}

/// Renders the front side of faces.
public let FrontSide: Side = .front

/// Renders the back side of faces.
public let BackSide: Side = .back

/// Renders both sides of faces.
public let DoubleSide: Side = .double
