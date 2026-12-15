/// The coordinate space of a normal map.
///
/// ```js
/// material.normalMapType = THREE.ObjectSpaceNormalMap;
/// ```
///
/// ```swift
/// material.normalMapType = ObjectSpaceNormalMap
/// ```
public enum NormalMapType: Int, Sendable, Hashable {
    case tangentSpace = 0
    case objectSpace = 1
}

/// Interprets normal maps in tangent space.
public let TangentSpaceNormalMap: NormalMapType = .tangentSpace

/// Interprets normal maps in object space.
public let ObjectSpaceNormalMap: NormalMapType = .objectSpace
