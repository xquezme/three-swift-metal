import ThreeCore
import ThreeMacros
import ThreeMath

/// The shadow configuration of directional lights.
///
/// ```js
/// const shadow = new THREE.DirectionalLightShadow();
/// ```
///
/// ```swift
/// let shadow = DirectionalLightShadow()
/// ```
@MainActor
@ThreeFlag("isDirectionalLightShadow")
open class DirectionalLightShadow: LightShadow {
    public required init() {
        super.init(OrthographicCamera(-5, 5, 5, -5, 0.5, 500))
    }
}
