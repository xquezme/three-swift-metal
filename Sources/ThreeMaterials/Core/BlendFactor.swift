/// A blend factor used by custom blending.
///
/// ```js
/// material.blendSrc = THREE.OneFactor;
/// ```
///
/// ```swift
/// material.blendSrc = OneFactor
/// ```
public enum BlendFactor: Int, Sendable, Hashable {
    case zero = 200
    case one = 201
    case srcColor = 202
    case oneMinusSrcColor = 203
    case srcAlpha = 204
    case oneMinusSrcAlpha = 205
    case dstAlpha = 206
    case oneMinusDstAlpha = 207
    case dstColor = 208
    case oneMinusDstColor = 209
    case srcAlphaSaturate = 210
    case constantColor = 211
    case oneMinusConstantColor = 212
    case constantAlpha = 213
    case oneMinusConstantAlpha = 214
}

/// Multiplies by zero.
public let ZeroFactor: BlendFactor = .zero

/// Multiplies by one.
public let OneFactor: BlendFactor = .one

/// Multiplies by the source color.
public let SrcColorFactor: BlendFactor = .srcColor

/// Multiplies by one minus the source color.
public let OneMinusSrcColorFactor: BlendFactor = .oneMinusSrcColor

/// Multiplies by the source alpha.
public let SrcAlphaFactor: BlendFactor = .srcAlpha

/// Multiplies by one minus the source alpha.
public let OneMinusSrcAlphaFactor: BlendFactor = .oneMinusSrcAlpha

/// Multiplies by the destination alpha.
public let DstAlphaFactor: BlendFactor = .dstAlpha

/// Multiplies by one minus the destination alpha.
public let OneMinusDstAlphaFactor: BlendFactor = .oneMinusDstAlpha

/// Multiplies by the destination color.
public let DstColorFactor: BlendFactor = .dstColor

/// Multiplies by one minus the destination color.
public let OneMinusDstColorFactor: BlendFactor = .oneMinusDstColor

/// Multiplies by the saturated source alpha.
public let SrcAlphaSaturateFactor: BlendFactor = .srcAlphaSaturate

/// Multiplies by the constant blend color.
public let ConstantColorFactor: BlendFactor = .constantColor

/// Multiplies by one minus the constant blend color.
public let OneMinusConstantColorFactor: BlendFactor = .oneMinusConstantColor

/// Multiplies by the constant blend alpha.
public let ConstantAlphaFactor: BlendFactor = .constantAlpha

/// Multiplies by one minus the constant blend alpha.
public let OneMinusConstantAlphaFactor: BlendFactor = .oneMinusConstantAlpha
