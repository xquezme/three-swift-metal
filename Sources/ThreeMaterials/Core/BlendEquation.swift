/// The blend equation used for custom blending.
///
/// ```js
/// material.blendEquation = THREE.SubtractEquation;
/// ```
///
/// ```swift
/// material.blendEquation = SubtractEquation
/// ```
public enum BlendEquation: Int, Sendable, Hashable {
    case add = 100
    case subtract = 101
    case reverseSubtract = 102
    case min = 103
    case max = 104
}

/// Adds the source and destination values.
public let AddEquation: BlendEquation = .add

/// Subtracts the destination from the source.
public let SubtractEquation: BlendEquation = .subtract

/// Subtracts the source from the destination.
public let ReverseSubtractEquation: BlendEquation = .reverseSubtract

/// Keeps the minimum of source and destination.
public let MinEquation: BlendEquation = .min

/// Keeps the maximum of source and destination.
public let MaxEquation: BlendEquation = .max
