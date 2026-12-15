/// The texture magnification and minification filter.
///
/// ```js
/// renderTarget.texture.magFilter = THREE.NearestFilter;
/// ```
///
/// ```swift
/// renderTarget.texture.magFilter = NearestFilter
/// ```
public enum TextureFilter: Int, Sendable, Hashable {
    case nearest = 1003
    case nearestMipmapNearest = 1004
    case nearestMipmapLinear = 1005
    case linear = 1006
    case linearMipmapNearest = 1007
    case linearMipmapLinear = 1008
}

/// The nearest-neighbor texture filter.
public let NearestFilter: TextureFilter = .nearest

/// The nearest-neighbor filter with nearest mipmap filtering.
public let NearestMipmapNearestFilter: TextureFilter = .nearestMipmapNearest

/// The nearest-neighbor filter with linear mipmap filtering.
public let NearestMipmapLinearFilter: TextureFilter = .nearestMipmapLinear

/// The linear texture filter.
public let LinearFilter: TextureFilter = .linear

/// The linear filter with nearest mipmap filtering.
public let LinearMipmapNearestFilter: TextureFilter = .linearMipmapNearest

/// The linear filter with linear mipmap filtering.
public let LinearMipmapLinearFilter: TextureFilter = .linearMipmapLinear
