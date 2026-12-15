/// The mapping applied when sampling a texture.
///
/// ```js
/// texture.mapping = THREE.EquirectangularReflectionMapping;
/// ```
///
/// ```swift
/// texture.mapping = EquirectangularReflectionMapping
/// ```
public enum TextureMapping: Int, Sendable, Hashable {
    case uv = 300
    case cubeReflection = 301
    case cubeRefraction = 302
    case equirectangularReflection = 303
    case equirectangularRefraction = 304
}

/// Default UV mapping.
public let UVMapping: TextureMapping = .uv

/// Cube reflection mapping.
public let CubeReflectionMapping: TextureMapping = .cubeReflection

/// Cube refraction mapping.
public let CubeRefractionMapping: TextureMapping = .cubeRefraction

/// Equirectangular reflection mapping.
public let EquirectangularReflectionMapping: TextureMapping = .equirectangularReflection

/// Equirectangular refraction mapping.
public let EquirectangularRefractionMapping: TextureMapping = .equirectangularRefraction
