import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMaterials
import ThreeMath

/// An exponential squared fog.
///
/// ```js
/// const scene = new THREE.Scene();
/// scene.fog = new THREE.FogExp2( 0xcccccc, 0.002 );
/// ```
///
/// ```swift
/// let scene = Scene()
/// scene.fog = FogExp2(0xcccccc, 0.002)
/// ```
@MainActor
@ThreeFlag("isFogExp2")
open class FogExp2 {
    /// The name of the fog.
    public var name: String = ""

    /// The fog color.
    public var color: Color

    /// How quickly the fog grows dense.
    public var density: CGFloat

    public required init() {
        color = Color(0xffffff)
        density = 0.00025
    }

    /// Creates fog with the given color and density.
    public convenience init(
        _ color: any MaterialColorConvertible,
        _ density: CGFloat = 0.00025,
    ) {
        self.init()
        self.color = color.materialColor
        self.density = density
    }

    /// Returns a new fog with copied values from this instance.
    open func clone() -> Self {
        let cloned = Self.init()
        cloned.color.copy(color)
        cloned.density = density
        return cloned
    }

    /// Serializes the fog into a JSON-compatible dictionary.
    public func toJSON() -> [String: Any] {
        [
            "type": "FogExp2",
            "name": name,
            "color": color.getHex(),
            "density": density,
        ]
    }
}

extension FogExp2: SceneFog {
    public func cloneFog() -> any SceneFog {
        clone()
    }
}
