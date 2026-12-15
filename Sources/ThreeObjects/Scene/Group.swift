import ThreeCore
import ThreeMacros

/// A group of objects.
///
/// This is almost identical to `Object3D`. Its purpose is to make working with
/// groups of objects syntactically clearer.
///
/// ```js
/// const group = new THREE.Group();
/// group.add( meshA );
/// group.add( meshB );
/// scene.add( group );
/// ```
///
/// ```swift
/// let group = Group()
/// group.add(meshA)
/// group.add(meshB)
/// scene.add(group)
/// ```
@MainActor
@ThreeFlag("isGroup")
open class Group: Object3D {
    public required init() {
        super.init()
        type = "Group"
    }
}
