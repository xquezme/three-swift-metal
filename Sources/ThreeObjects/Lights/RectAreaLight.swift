import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMaterials
import ThreeMath

/// A light emitted uniformly across a rectangular plane.
///
/// ```js
/// const rectLight = new THREE.RectAreaLight( 0xffffff, 1, 10, 10 );
/// rectLight.position.set( 5, 5, 0 );
/// rectLight.lookAt( 0, 0, 0 );
/// scene.add( rectLight );
/// ```
///
/// ```swift
/// let rectLight = RectAreaLight(0xffffff, 1, 10, 10)
/// rectLight.position.set(5, 5, 0)
/// rectLight.lookAt(0, 0, 0)
/// scene.add(rectLight)
/// ```
@MainActor
@ThreeFlag("isRectAreaLight")
open class RectAreaLight: Light {
    /// The width of the light.
    public var width: CGFloat = 10

    /// The height of the light.
    public var height: CGFloat = 10

    public required init() {
        super.init()
        type = "RectAreaLight"
    }

    /// Creates a rectangular area light with color, intensity, width, and height.
    public convenience init(
        _ color: any MaterialColorConvertible,
        _ intensity: CGFloat = 1,
        _ width: CGFloat = 10,
        _ height: CGFloat = 10,
    ) {
        self.init()
        self.color = color.materialColor
        self.intensity = intensity
        self.width = width
        self.height = height
    }

    /// The light's luminous power in lumens.
    public var power: CGFloat {
        get { intensity * width * height * CGFloat.pi }
        set { intensity = newValue / (width * height * CGFloat.pi) }
    }

    @discardableResult
    open override func copy(_ source: Object3D, recursive: Bool = true) -> Self {
        super.copy(source, recursive: recursive)
        if let source = source as? RectAreaLight {
            width = source.width
            height = source.height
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
            object["width"] = width
            object["height"] = height
            data["object"] = object
        }
        return data
    }
}
