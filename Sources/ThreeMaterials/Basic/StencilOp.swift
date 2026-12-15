/// A stencil operation used by a material.
///
/// ```js
/// material.stencilFail = THREE.InvertStencilOp;
/// ```
///
/// ```swift
/// material.stencilFail = InvertStencilOp
/// ```
public enum StencilOp: Int, Sendable, Hashable {
    case zero = 0
    case keep = 7680
    case replace = 7681
    case increment = 7682
    case decrement = 7683
    case incrementWrap = 34055
    case decrementWrap = 34056
    case invert = 5386
}

/// Sets the stencil buffer value to zero.
public let ZeroStencilOp: StencilOp = .zero

/// Keeps the current stencil buffer value.
public let KeepStencilOp: StencilOp = .keep

/// Replaces the stencil buffer value with the reference value.
public let ReplaceStencilOp: StencilOp = .replace

/// Increments the stencil buffer value.
public let IncrementStencilOp: StencilOp = .increment

/// Decrements the stencil buffer value.
public let DecrementStencilOp: StencilOp = .decrement

/// Increments the stencil buffer value, wrapping at the maximum.
public let IncrementWrapStencilOp: StencilOp = .incrementWrap

/// Decrements the stencil buffer value, wrapping at zero.
public let DecrementWrapStencilOp: StencilOp = .decrementWrap

/// Bitwise inverts the stencil buffer value.
public let InvertStencilOp: StencilOp = .invert
