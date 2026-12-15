import ThreeCore
import ThreeMacros
import ThreeMath

/// A light emitted in a specific direction, pointing from its position to its target.
///
/// ```js
/// const directionalLight = new THREE.DirectionalLight( 0xffffff, 0.5 );
/// scene.add( directionalLight );
/// ```
///
/// ```swift
/// let directionalLight = DirectionalLight(0xffffff, 0.5)
/// scene.add(directionalLight)
/// ```
@MainActor
@ThreeFlag("isDirectionalLight")
open class DirectionalLight: Light {
    /// The target the light points toward.
    public var target: Object3D = Object3D()

    /// The light's shadow configuration.
    public var shadow: DirectionalLightShadow = DirectionalLightShadow()

    override var shadowTarget: Object3D? { target }

    public required init() {
        super.init()
        type = "DirectionalLight"
        position.copy(Object3D.DEFAULT_UP)
        updateMatrix()
    }

    open override func dispose() {
        super.dispose()
        shadow.dispose()
    }

    @discardableResult
    open override func copy(_ source: Object3D, recursive: Bool = true) -> Self {
        super.copy(source, recursive: recursive)
        if let source = source as? DirectionalLight {
            target = source.target.clone()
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
            object["shadow"] = shadow.toJSON()
            object["target"] = target.uuid
            data["object"] = object
        }
        return data
    }
}
