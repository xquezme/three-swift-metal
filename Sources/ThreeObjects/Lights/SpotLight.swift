import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeTextures

/// A light emitted from a single point in one direction along a cone.
///
/// ```js
/// const spotLight = new THREE.SpotLight( 0xffffff );
/// spotLight.position.set( 100, 1000, 100 );
/// spotLight.castShadow = true;
/// scene.add( spotLight );
/// ```
///
/// ```swift
/// let spotLight = SpotLight(0xffffff)
/// spotLight.position.set(100, 1000, 100)
/// spotLight.castShadow = true
/// scene.add(spotLight)
/// ```
@MainActor
@ThreeFlag("isSpotLight")
open class SpotLight: Light {
    /// The target the light points toward.
    public var target: Object3D = Object3D()

    /// The maximum range of the light, where `0` means no limit.
    public var distance: CGFloat = 0

    /// The maximum angle of light dispersion from the light direction.
    public var angle: CGFloat = .pi / 3

    /// The percentage of the cone attenuated due to penumbra.
    public var penumbra: CGFloat = 0

    /// How much the light dims along its distance.
    public var decay: CGFloat = 2

    /// An optional texture modulating the light color.
    public var map: Texture?

    /// The light's shadow configuration.
    public var shadow: SpotLightShadow = SpotLightShadow()

    override var shadowTarget: Object3D? { target }

    public required init() {
        super.init()
        type = "SpotLight"
        position.copy(Object3D.DEFAULT_UP)
        updateMatrix()
    }

    /// Creates a spot light with color, intensity, distance, angle, penumbra, and decay.
    public convenience init(
        _ color: any MaterialColorConvertible,
        _ intensity: CGFloat = 1,
        _ distance: CGFloat = 0,
        _ angle: CGFloat = .pi / 3,
        _ penumbra: CGFloat = 0,
        _ decay: CGFloat = 2,
    ) {
        self.init()
        self.color = color.materialColor
        self.intensity = intensity
        self.distance = distance
        self.angle = angle
        self.penumbra = penumbra
        self.decay = decay
    }

    /// The light's luminous power in lumens.
    public var power: CGFloat {
        get { intensity * CGFloat.pi }
        set { intensity = newValue / CGFloat.pi }
    }

    open override func dispose() {
        super.dispose()
        shadow.dispose()
    }

    @discardableResult
    open override func copy(_ source: Object3D, recursive: Bool = true) -> Self {
        super.copy(source, recursive: recursive)
        if let source = source as? SpotLight {
            distance = source.distance
            angle = source.angle
            penumbra = source.penumbra
            decay = source.decay
            target = source.target.clone()
            map = source.map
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
            object["angle"] = angle
            object["decay"] = decay
            object["penumbra"] = penumbra
            object["target"] = target.uuid
            if let map {
                object["map"] = map.uuid
            }
            object["shadow"] = shadow.toJSON()
            data["object"] = object
        }
        return data
    }
}
