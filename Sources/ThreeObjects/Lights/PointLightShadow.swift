import ThreeCore
import ThreeMacros
import ThreeMath

/// The shadow configuration of point lights.
///
/// ```js
/// const shadow = new THREE.PointLightShadow();
/// ```
///
/// ```swift
/// let shadow = PointLightShadow()
/// ```
@MainActor
@ThreeFlag("isPointLightShadow")
open class PointLightShadow: LightShadow {
    public required init() {
        super.init(PerspectiveCamera(90, 1, 0.5, 500))
    }
}
