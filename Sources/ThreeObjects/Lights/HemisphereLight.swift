import CoreGraphics
import ThreeCore
import ThreeMacros
import ThreeMaterials
import ThreeMath

/// A light positioned above the scene with color fading from sky to ground.
///
/// ```js
/// const light = new THREE.HemisphereLight( 0xffffbb, 0x080820, 1 );
/// scene.add( light );
/// ```
///
/// ```swift
/// let light = HemisphereLight(0xffffbb, 0x080820, 1)
/// scene.add(light)
/// ```
@MainActor
@ThreeFlag("isHemisphereLight")
open class HemisphereLight: Light {
    /// The light's ground color.
    public var groundColor: Color = Color(0xffffff)

    public required init() {
        super.init()
        type = "HemisphereLight"
        position.copy(Object3D.DEFAULT_UP)
        updateMatrix()
    }

    /// Creates a hemisphere light with sky, ground, and intensity values.
    public convenience init(
        _ skyColor: any MaterialColorConvertible,
        _ groundColor: any MaterialColorConvertible = Color(0xffffff),
        _ intensity: CGFloat = 1,
    ) {
        self.init()
        self.color = skyColor.materialColor
        self.groundColor = groundColor.materialColor
        self.intensity = intensity
    }

    @discardableResult
    open override func copy(_ source: Object3D, recursive: Bool = true) -> Self {
        super.copy(source, recursive: recursive)
        if let source = source as? HemisphereLight {
            groundColor.copy(source.groundColor)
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
            object["groundColor"] = groundColor.getHex()
            data["object"] = object
        }
        return data
    }
}
