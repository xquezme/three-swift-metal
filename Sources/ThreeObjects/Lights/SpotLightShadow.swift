import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// The shadow configuration of spot lights.
///
/// ```js
/// const shadow = new THREE.SpotLightShadow();
/// shadow.focus = 0.5;
/// ```
///
/// ```swift
/// let shadow = SpotLightShadow()
/// shadow.focus = 0.5
/// ```
@MainActor
@ThreeFlag("isSpotLightShadow")
open class SpotLightShadow: LightShadow {
    /// The focus of the shadow camera as a fraction of the spotlight cone.
    public var focus: CGFloat = 1

    /// The texture aspect ratio of the shadow map.
    public var aspect: CGFloat = 1

    public required init() {
        super.init(PerspectiveCamera(50, 1, 0.5, 500))
    }

    open override func updateMatrices(_ light: Light) {
        guard let camera = camera as? PerspectiveCamera else {
            super.updateMatrices(light)
            return
        }
        let spot = light as? SpotLight
        let angle = spot?.angle ?? 0
        let fov = MathUtils.RAD2DEG * 2 * angle * focus
        let shadowAspect = (mapSize.x / mapSize.y) * aspect
        let far: CGFloat
        if let spot, spot.distance != 0 {
            far = spot.distance
        } else {
            far = camera.far
        }
        if fov != camera.fov || shadowAspect != camera.aspect || far != camera.far {
            camera.fov = fov
            camera.aspect = shadowAspect
            camera.far = far
            camera.updateProjectionMatrix()
        }
        super.updateMatrices(light)
    }

    @discardableResult
    open override func copy(_ source: LightShadow) -> Self {
        super.copy(source)
        if let source = source as? SpotLightShadow {
            focus = source.focus
            aspect = source.aspect
        }
        return self
    }

    open override func toJSON() -> [String: Any] {
        var object = super.toJSON()
        object["focus"] = focus
        object["aspect"] = aspect
        return object
    }
}
