/// The depth comparison function used by a material.
///
/// ```js
/// material.depthFunc = THREE.AlwaysDepth;
/// ```
///
/// ```swift
/// material.depthFunc = AlwaysDepth
/// ```
public enum DepthFunc: Int, Sendable, Hashable {
    case never = 0
    case always = 1
    case less = 2
    case lessEqual = 3
    case equal = 4
    case greaterEqual = 5
    case greater = 6
    case notEqual = 7
}

/// Never passes the depth comparison.
public let NeverDepth: DepthFunc = .never

/// Always passes the depth comparison.
public let AlwaysDepth: DepthFunc = .always

/// Passes when the incoming depth is less than the stored depth.
public let LessDepth: DepthFunc = .less

/// Passes when the incoming depth is less than or equal to the stored depth.
public let LessEqualDepth: DepthFunc = .lessEqual

/// Passes when the incoming depth is equal to the stored depth.
public let EqualDepth: DepthFunc = .equal

/// Passes when the incoming depth is greater than or equal to the stored depth.
public let GreaterEqualDepth: DepthFunc = .greaterEqual

/// Passes when the incoming depth is greater than the stored depth.
public let GreaterDepth: DepthFunc = .greater

/// Passes when the incoming depth is not equal to the stored depth.
public let NotEqualDepth: DepthFunc = .notEqual
