/// The axis order used by Euler angles.
///
/// Each raw value matches the string stored in Three.js `Euler.order`.
///
/// ```js
/// const euler = new THREE.Euler( 0, 1, 0, 'YXZ' );
/// ```
///
/// ```swift
/// let euler = Euler(0, 1, 0, .yxz)
/// ```
public enum EulerOrder: String, Sendable, Hashable, CaseIterable {
    case xyz = "XYZ"
    case yxz = "YXZ"
    case zxy = "ZXY"
    case zyx = "ZYX"
    case yzx = "YZX"
    case xzy = "XZY"
}
