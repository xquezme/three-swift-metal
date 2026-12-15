/// The depth comparison function used for depth textures.
///
/// ```js
/// depthTexture.compareFunction = THREE.LessEqualCompare;
/// ```
///
/// ```swift
/// depthTexture.compareFunction = LessEqualCompare
/// ```
public enum DepthCompareFunction: Int, Sendable, Hashable {
    case never = 512
    case less = 513
    case equal = 514
    case lessEqual = 515
    case greater = 516
    case notEqual = 517
    case greaterEqual = 518
    case always = 519
}

/// Never passes the depth comparison.
public let NeverCompare: DepthCompareFunction = .never

/// Passes when the incoming depth is less than the stored depth.
public let LessCompare: DepthCompareFunction = .less

/// Passes when the incoming depth is equal to the stored depth.
public let EqualCompare: DepthCompareFunction = .equal

/// Passes when the incoming depth is less than or equal to the stored depth.
public let LessEqualCompare: DepthCompareFunction = .lessEqual

/// Passes when the incoming depth is greater than the stored depth.
public let GreaterCompare: DepthCompareFunction = .greater

/// Passes when the incoming depth is not equal to the stored depth.
public let NotEqualCompare: DepthCompareFunction = .notEqual

/// Passes when the incoming depth is greater than or equal to the stored depth.
public let GreaterEqualCompare: DepthCompareFunction = .greaterEqual

/// Always passes the depth comparison.
public let AlwaysCompare: DepthCompareFunction = .always
