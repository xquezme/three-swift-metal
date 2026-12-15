import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMaterials
import ThreeMath

/// Abstract base class for lights.
///
/// ```js
/// const light = new THREE.Light( 0xffffff, 1 );
/// ```
///
/// ```swift
/// let light = Light(0xffffff, 1)
/// ```
@MainActor
@ThreeFlag("isLight")
open class Light: Object3D {
    /// The light's color.
    public var color: Color = Color(0xffffff)

    /// The light's intensity.
    public var intensity: CGFloat = 1

    open override var usesInvertedLookAt: Bool { true }

    var shadowTarget: Object3D? { nil }

    public required init() {
        super.init()
        type = "Light"
    }

    /// Creates a light with the given color and intensity.
    public convenience init(
        _ color: any MaterialColorConvertible,
        _ intensity: CGFloat = 1,
    ) {
        self.init()
        self.color = color.materialColor
        self.intensity = intensity
    }

    @discardableResult
    open override func copy(_ source: Object3D, recursive: Bool = true) -> Self {
        super.copy(source, recursive: recursive)
        if let source = source as? Light {
            color.copy(source.color)
            intensity = source.intensity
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
            object["color"] = color.getHex()
            object["intensity"] = intensity
            data["object"] = object
        }
        return data
    }
}
