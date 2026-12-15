/// The texture coordinate wrapping mode.
///
/// ```js
/// texture.wrapS = THREE.RepeatWrapping;
/// ```
///
/// ```swift
/// texture.wrapS = RepeatWrapping
/// ```
public enum TextureWrapping: Int, Sendable, Hashable {
    case repeatMode = 1000
    case clampToEdge = 1001
    case mirroredRepeat = 1002
}

/// Repeats the texture across the coordinate range.
public let RepeatWrapping: TextureWrapping = .repeatMode

/// Clamps texture coordinates to the edge of the texture.
public let ClampToEdgeWrapping: TextureWrapping = .clampToEdge

/// Mirrors and repeats the texture across the coordinate range.
public let MirroredRepeatWrapping: TextureWrapping = .mirroredRepeat
