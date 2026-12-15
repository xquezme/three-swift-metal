import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMaterials
import ThreeMath

/// A linear fog that grows linearly denser with distance.
///
/// ```js
/// const scene = new THREE.Scene();
/// scene.fog = new THREE.Fog( 0xcccccc, 10, 15 );
/// ```
///
/// ```swift
/// let scene = Scene()
/// scene.fog = Fog(0xcccccc, 10, 15)
/// ```
@MainActor
@ThreeFlag("isFog")
open class Fog {
    /// The name of the fog.
    public var name: String = ""

    /// The fog color.
    public var color: Color

    /// The minimum distance at which fog starts to be applied.
    public var near: CGFloat

    /// The maximum distance at which fog stops being applied.
    public var far: CGFloat

    public required init() {
        color = Color(0xffffff)
        near = 1
        far = 1000
    }

    /// Creates fog with the given color, near distance, and far distance.
    public convenience init(
        _ color: any MaterialColorConvertible,
        _ near: CGFloat = 1,
        _ far: CGFloat = 1000,
    ) {
        self.init()
        self.color = color.materialColor
        self.near = near
        self.far = far
    }

    /// Returns a new fog with copied values from this instance.
    open func clone() -> Self {
        let cloned = Self.init()
        cloned.color.copy(color)
        cloned.near = near
        cloned.far = far
        return cloned
    }

    /// Serializes the fog into a JSON-compatible dictionary.
    public func toJSON() -> [String: Any] {
        [
            "type": "Fog",
            "name": name,
            "color": color.getHex(),
            "near": near,
            "far": far,
        ]
    }
}

extension Fog: SceneFog {
    public func cloneFog() -> any SceneFog {
        clone()
    }
}
