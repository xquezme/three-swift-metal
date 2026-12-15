import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeTextures

/// A value type that can be assigned as a scene background.
///
/// Both `Color` and `Texture` conform to this protocol, matching the
/// Three.js `Scene.background` accepting either a color or a texture.
public protocol SceneBackground {
    /// Returns a copy of the background suitable for `Scene.copy`.
    func cloneBackground() -> any SceneBackground
}

extension Color: SceneBackground {
    public func cloneBackground() -> any SceneBackground {
        self
    }
}

extension Texture: @MainActor SceneBackground {
    public func cloneBackground() -> any SceneBackground {
        clone()
    }
}

/// A fog implementation that can be assigned to a scene.
///
/// Both `Fog` and `FogExp2` conform to this protocol.
@MainActor
public protocol SceneFog: AnyObject {
    /// The name of the fog.
    var name: String { get set }

    /// The fog color.
    var color: Color { get set }

    /// Returns a copy of the fog.
    func cloneFog() -> any SceneFog

    /// Serializes the fog into a JSON-compatible dictionary.
    func toJSON() -> [String: Any]
}

/// A scene that defines what is rendered and where.
///
/// ```js
/// const scene = new THREE.Scene();
/// scene.background = new THREE.Color( 0x000000 );
/// scene.add( mesh );
/// ```
///
/// ```swift
/// let scene = Scene()
/// scene.background = Color(0x000000)
/// scene.add(mesh)
/// ```
@MainActor
@ThreeFlag("isScene")
open class Scene: Object3D {
    /// The scene background: a color or a texture.
    public var background: (any SceneBackground)?

    /// The environment map applied to physical materials in the scene.
    public var environment: Texture?

    /// The fog affecting objects rendered in the scene.
    public var fog: (any SceneFog)?

    /// The blurriness of the background environment map.
    public var backgroundBlurriness: CGFloat = 0

    /// The intensity multiplier for the background.
    public var backgroundIntensity: CGFloat = 1

    /// The rotation of the background in radians.
    public var backgroundRotation: Euler = Euler()

    /// The intensity multiplier for the environment map.
    public var environmentIntensity: CGFloat = 1

    /// The rotation of the environment map in radians.
    public var environmentRotation: Euler = Euler()

    /// A material that overrides all materials in the scene.
    public var overrideMaterial: Material?

    /// Whether the renderer updates the scene automatically.
    public var autoUpdate: Bool = true

    public required init() {
        super.init()
        type = "Scene"
    }

    @discardableResult
    open override func copy(_ source: Object3D, recursive: Bool = true) -> Self {
        super.copy(source, recursive: recursive)
        if let source = source as? Scene {
            background = source.background?.cloneBackground()
            if let environment = source.environment {
                self.environment = environment.clone()
            } else {
                self.environment = nil
            }
            fog = source.fog?.cloneFog()
            backgroundBlurriness = source.backgroundBlurriness
            backgroundIntensity = source.backgroundIntensity
            backgroundRotation.copy(source.backgroundRotation)
            environmentIntensity = source.environmentIntensity
            environmentRotation.copy(source.environmentRotation)
            if let overrideMaterial = source.overrideMaterial {
                self.overrideMaterial = overrideMaterial.clone()
            } else {
                self.overrideMaterial = nil
            }
            matrixAutoUpdate = source.matrixAutoUpdate
            autoUpdate = source.autoUpdate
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
            if let fog {
                object["fog"] = fog.toJSON()
            }
            object["backgroundBlurriness"] = backgroundBlurriness
            object["backgroundIntensity"] = backgroundIntensity
            object["backgroundRotation"] = backgroundRotation.toArray()
            object["environmentIntensity"] = environmentIntensity
            object["environmentRotation"] = environmentRotation.toArray()
            data["object"] = object
        }
        return data
    }
}
