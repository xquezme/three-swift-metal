import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMaterials
import ThreeMath

/// A light probe that stores lighting information using spherical harmonics.
///
/// ```js
/// const lightProbe = new THREE.LightProbe();
/// scene.add( lightProbe );
/// ```
///
/// ```swift
/// let lightProbe = LightProbe()
/// scene.add(lightProbe)
/// ```
@MainActor
@ThreeFlag("isLightProbe")
open class LightProbe: Light {
    /// The spherical harmonics encoding the lighting information.
    public var sh: SphericalHarmonics3 = SphericalHarmonics3()

    public required init() {
        super.init()
        type = "LightProbe"
    }

    /// Creates a light probe with the given spherical harmonics and intensity.
    public convenience init(
        _ sh: SphericalHarmonics3,
        _ intensity: CGFloat = 1,
    ) {
        self.init()
        self.sh = sh
        self.intensity = intensity
    }

    @discardableResult
    open override func copy(_ source: Object3D, recursive: Bool = true) -> Self {
        super.copy(source, recursive: recursive)
        if let source = source as? LightProbe {
            sh.copy(source.sh)
        }
        return self
    }

    open override func toJSON() -> [String: Any] {
        var meta: [String: Any] = [:]
        return addingObjectJSONMetadata(toJSON(&meta))
    }

    open override func toJSON(_ meta: inout [String: Any]) -> [String: Any] {
        var data = super.toJSON(&meta)
        if var object = data["object"] as? [String: Any] {
            object["sh"] = sh.toArray()
            data["object"] = object
        }
        return data
    }
}
