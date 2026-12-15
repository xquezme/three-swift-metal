/// A sprite-like object that supplies its center and world matrix to `Frustum`.
///
/// The concrete `Sprite` in ThreeObjects conforms to this protocol; the math module stays independent of the scene graph.
///
/// ```js
/// const frustum = new THREE.Frustum();
/// const visible = frustum.intersectsSprite( sprite );
/// ```
///
/// ```swift
/// let frustum = Frustum()
/// let visible = frustum.intersectsSprite(sprite)
/// ```
public protocol SpriteFrustumSource {
    var center: Vector2 { get }
    var matrixWorld: Matrix4 { get }
}
