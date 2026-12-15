import CoreGraphics
import Foundation
import ThreeMath
import ThreeTextures

/// A single flare element used by lens flare effects.
///
/// ```js
/// lensflare.addElement( new LensflareElement( textureFlare0, 512, 0 ) );
/// ```
///
/// ```swift
/// let element = LensflareElement(texture: textureFlare0, size: 512, distance: 0)
/// ```
@MainActor
public final class LensflareElement {
    /// The flare texture.
    public var texture: Texture
    /// The flare size in pixels.
    public var size: CGFloat
    /// The distance from the light source along the flare axis.
    public var distance: CGFloat
    /// The flare tint color.
    public var color: Color

    /// Creates a lens flare element.
    public init(texture: Texture, size: CGFloat = 0, distance: CGFloat = 0, color: Color = Color(0xffffff)) {
        self.texture = texture
        self.size = size
        self.distance = distance
        self.color = color
    }
}
