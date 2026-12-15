import ThreeCore
import ThreeMacros
import ThreeMath

/// A group that applies clipping planes to its descendants.
///
/// Clipping state is encoded in the scene graph, so every descendant of a
/// clipping group is affected by its clipping planes.
///
/// ```js
/// const clippingGroup = new THREE.ClippingGroup();
/// clippingGroup.clippingPlanes = [ plane ];
/// scene.add( clippingGroup );
/// ```
///
/// ```swift
/// let clippingGroup = ClippingGroup()
/// clippingGroup.clippingPlanes = [plane]
/// scene.add(clippingGroup)
/// ```
@MainActor
@ThreeFlag("isClippingGroup")
open class ClippingGroup: Group {
    /// The clipping planes applied to descendants.
    public var clippingPlanes: [Plane] = []

    /// Whether clipping is enabled.
    public var enabled: Bool = true

    /// Whether to clip to the intersection rather than the union of the planes.
    public var clipIntersection: Bool = false

    /// Whether shadows are clipped.
    public var clipShadows: Bool = false

    public required init() {
        super.init()
        type = "ClippingGroup"
    }
}
