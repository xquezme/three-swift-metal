import ThreeMacros

/// The filtering algorithm used when sampling shadow maps.
public enum ShadowMapType: Int, Sendable, CaseIterable {
    /// A single depth comparison per fragment.
    case basic = 0
    /// A 3x3 percentage-closer filter kernel per fragment.
    case pcf = 1
    /// A 3x3 percentage-closer filter kernel with a smoother center-weighted response.
    case pcfSoft = 2
}

/// Shadow map configuration mirroring the Three.js `renderer.shadowMap` object.
///
/// Shadow maps are disabled by default. Enable them on the renderer, then mark lights with
/// `castShadow` and meshes with `castShadow` or `receiveShadow` as needed.
///
/// ```js
/// renderer.shadowMap.enabled = true;
/// renderer.shadowMap.type = THREE.PCFShadowMap;
/// renderer.shadowMap.autoUpdate = true;
/// ```
///
/// ```swift
/// renderer.shadowMap.enabled = true
/// renderer.shadowMap.type = .pcf
/// renderer.shadowMap.autoUpdate = true
/// ```
@ThreeMemberwiseInit
public struct ShadowMapConfig: Sendable, Equatable {
    /// Whether the renderer renders and samples shadow maps.
    @ThreeInit(default: false)
    public var enabled: Bool

    /// The shadow filtering algorithm used by lit material shaders.
    @ThreeInit(default: ShadowMapType.pcf)
    public var type: ShadowMapType

    /// Whether shadow maps are re-rendered every frame.
    @ThreeInit(default: true)
    public var autoUpdate: Bool

    /// Whether shadow maps are re-rendered on the next render call when `autoUpdate` is off.
    @ThreeInit(default: false)
    public var needsUpdate: Bool
}
