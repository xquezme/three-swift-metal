import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMaterials
import ThreeMath

/// A light emitted from a single point in all directions.
///
/// ```js
/// const light = new THREE.PointLight( 0xff0000, 1, 100 );
/// light.position.set( 50, 50, 50 );
/// scene.add( light );
/// ```
///
/// ```swift
/// let light = PointLight(0xff0000, 1, 100)
/// light.position.set(50, 50, 50)
/// scene.add(light)
/// ```
@MainActor
@ThreeFlag("isPointLight")
open class PointLight: Light {
    /// The maximum range of the light, where `0` means no limit.
    public var distance: CGFloat = 0

    /// How much the light dims along its distance.
    public var decay: CGFloat = 2

    /// The light's shadow configuration.
    public var shadow: PointLightShadow = PointLightShadow()

    public required init() {
        super.init()
        type = "PointLight"
    }

    /// Creates a point light with color, intensity, distance, and decay.
    public convenience init(
        _ color: any MaterialColorConvertible,
        _ intensity: CGFloat = 1,
        _ distance: CGFloat = 0,
        _ decay: CGFloat = 2,
    ) {
        self.init()
        self.color = color.materialColor
        self.intensity = intensity
        self.distance = distance
        self.decay = decay
    }

    /// The light's luminous power in lumens.
    public var power: CGFloat {
        get { intensity * 4 * CGFloat.pi }
        set { intensity = newValue / (4 * CGFloat.pi) }
    }

    open override func dispose() {
        super.dispose()
        shadow.dispose()
    }

    @discardableResult
    open override func copy(_ source: Object3D, recursive: Bool = true) -> Self {
        super.copy(source, recursive: recursive)
        if let source = source as? PointLight {
            distance = source.distance
            decay = source.decay
            shadow = source.shadow.clone()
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
            object["distance"] = distance
            object["decay"] = decay
            object["shadow"] = shadow.toJSON()
            data["object"] = object
        }
        return data
    }
}
