/// How an environment map is combined with the surface color.
///
/// ```js
/// material.combine = THREE.MixOperation;
/// ```
///
/// ```swift
/// material.combine = MixOperation
/// ```
public enum CombineOperation: Int, Sendable, Hashable {
    case multiply = 0
    case mix = 1
    case add = 2
}

/// Multiplies the surface color with the environment map.
public let MultiplyOperation: CombineOperation = .multiply

/// Mixes the surface color and the environment map using reflectivity.
public let MixOperation: CombineOperation = .mix

/// Adds the environment map to the surface color.
public let AddOperation: CombineOperation = .add
