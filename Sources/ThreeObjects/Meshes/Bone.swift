import ThreeCore
import ThreeMacros

/// A bone which is part of a `Skeleton`.
///
/// The skeleton in turn is used by the `SkinnedMesh`.
///
/// ```js
/// const root = new THREE.Bone();
/// const child = new THREE.Bone();
/// root.add( child );
/// child.position.y = 5;
/// ```
///
/// ```swift
/// let root = Bone()
/// let child = Bone()
/// root.add(child)
/// child.position.y = 5
/// ```
@MainActor
@ThreeFlag("isBone")
open class Bone: Object3D {
    /// The XR hand joint name assigned when the bone is resolved from a hand model.
    public var jointName: String = ""
    public required init() {
        super.init()
        type = "Bone"
    }
}
