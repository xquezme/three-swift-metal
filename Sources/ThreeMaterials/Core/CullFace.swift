/// Which faces are culled during rasterization.
///
/// ```js
/// material.side = THREE.FrontSide;
/// renderer.setFaceCulling( THREE.CullFaceBack );
/// ```
///
/// ```swift
/// let face = CullFace.back
/// ```
public enum CullFace: Int, Sendable, Hashable {
    /// Disables face culling.
    case none = 0
    /// Culls back faces.
    case back = 1
    /// Culls front faces.
    case front = 2
    /// Culls front and back faces.
    case frontBack = 3
}

/// Disables face culling.
public let CullFaceNone: Int = CullFace.none.rawValue

/// Culls back faces.
public let CullFaceBack: Int = CullFace.back.rawValue

/// Culls front faces.
public let CullFaceFront: Int = CullFace.front.rawValue

/// Culls front and back faces.
public let CullFaceFrontBack: Int = CullFace.frontBack.rawValue
