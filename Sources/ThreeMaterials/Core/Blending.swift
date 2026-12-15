/// The blending mode of a material.
///
/// ```js
/// material.blending = THREE.AdditiveBlending;
/// ```
///
/// ```swift
/// material.blending = AdditiveBlending
/// ```
public enum Blending: Int, Sendable, Hashable {
    case noBlending = 0
    case normalBlending = 1
    case additiveBlending = 2
    case subtractiveBlending = 3
    case multiplyBlending = 4
    case customBlending = 5
    case materialBlending = 6
}

/// Disables blending.
public let NoBlending: Blending = .noBlending

/// Blends source and destination with normal alpha blending.
public let NormalBlending: Blending = .normalBlending

/// Adds the source color to the destination color.
public let AdditiveBlending: Blending = .additiveBlending

/// Subtracts the source color from the destination color.
public let SubtractiveBlending: Blending = .subtractiveBlending

/// Multiplies the source color with the destination color.
public let MultiplyBlending: Blending = .multiplyBlending

/// Uses custom blend factors and equations.
public let CustomBlending: Blending = .customBlending

/// Uses the material's own blend settings during rendering.
public let MaterialBlending: Blending = .materialBlending

extension Blending {
    /// Disables blending.
    public static let none: Blending = .noBlending
    /// Uses normal alpha blending.
    public static let normal: Blending = .normalBlending
    /// Adds source and destination colors.
    public static let additive: Blending = .additiveBlending
    /// Subtracts source from destination colors.
    public static let subtractive: Blending = .subtractiveBlending
    /// Multiplies source and destination colors.
    public static let multiply: Blending = .multiplyBlending
    /// Uses custom blend factors and equations.
    public static let custom: Blending = .customBlending
    /// Uses the material's own blend settings.
    public static let material: Blending = .materialBlending
}
