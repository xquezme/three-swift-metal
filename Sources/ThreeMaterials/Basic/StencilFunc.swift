/// The stencil comparison function used by a material.
///
/// ```js
/// material.stencilFunc = THREE.LessEqualStencilFunc;
/// ```
///
/// ```swift
/// material.stencilFunc = LessEqualStencilFunc
/// ```
public enum StencilFunc: Int, Sendable, Hashable {
    case never = 512
    case less = 513
    case equal = 514
    case lessEqual = 515
    case greater = 516
    case notEqual = 517
    case greaterEqual = 518
    case always = 519
}

/// Never passes the stencil comparison.
public let NeverStencilFunc: StencilFunc = .never

/// Passes when the reference value is less than the stored value.
public let LessStencilFunc: StencilFunc = .less

/// Passes when the reference value equals the stored value.
public let EqualStencilFunc: StencilFunc = .equal

/// Passes when the reference value is less than or equal to the stored value.
public let LessEqualStencilFunc: StencilFunc = .lessEqual

/// Passes when the reference value is greater than the stored value.
public let GreaterStencilFunc: StencilFunc = .greater

/// Passes when the reference value does not equal the stored value.
public let NotEqualStencilFunc: StencilFunc = .notEqual

/// Passes when the reference value is greater than or equal to the stored value.
public let GreaterEqualStencilFunc: StencilFunc = .greaterEqual

/// Always passes the stencil comparison.
public let AlwaysStencilFunc: StencilFunc = .always
