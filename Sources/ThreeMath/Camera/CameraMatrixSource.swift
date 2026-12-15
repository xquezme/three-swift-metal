/// The camera matrices needed by `Vector3.project(_:)` and `Vector3.unproject(_:)`.
///
/// Cameras in ThreeObjects conform to this protocol; the math module stays independent of the scene graph.
///
/// ```js
/// const v = new THREE.Vector3( 2, 3, 4 );
/// v.project( camera );
/// ```
///
/// ```swift
/// var v = Vector3(2, 3, 4)
/// v.project(camera)
/// ```
public protocol CameraMatrixSource {
    var matrixWorldInverse: Matrix4 { get }
    var projectionMatrix: Matrix4 { get }
    var projectionMatrixInverse: Matrix4 { get }
    var matrixWorld: Matrix4 { get }
    var coordinateSystem: CoordinateSystem { get }
    var reversedDepth: Bool { get }
}

extension CameraMatrixSource {
    public var coordinateSystem: CoordinateSystem { WebGLCoordinateSystem }
    public var reversedDepth: Bool { false }
}
