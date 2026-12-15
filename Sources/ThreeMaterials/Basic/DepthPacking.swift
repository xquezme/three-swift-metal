/// The depth packing format of a depth material.
///
/// ```js
/// material.depthPacking = THREE.RGBADepthPacking;
/// ```
///
/// ```swift
/// material.depthPacking = RGBADepthPacking
/// ```
public enum DepthPacking: Int, Sendable, Hashable {
    case basic = 3200
    case rgba = 3201
    case rgb = 3202
    case rg = 3203
}

/// Packs depth into a single channel.
public let BasicDepthPacking: DepthPacking = .basic

/// Packs depth into all four RGBA channels.
public let RGBADepthPacking: DepthPacking = .rgba

/// Packs depth into the RGB channels.
public let RGBDepthPacking: DepthPacking = .rgb

/// Packs depth into the RG channels.
public let RGDepthPacking: DepthPacking = .rg
