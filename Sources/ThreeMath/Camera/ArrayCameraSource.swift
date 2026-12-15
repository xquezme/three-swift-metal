/// A multi-camera source that supplies its sub-cameras to `FrustumArray`.
///
/// The concrete `ArrayCamera` in ThreeObjects conforms to this protocol; the math module stays independent of the scene graph.
///
/// ```js
/// frustumArray.setFromArrayCamera( cameraArray );
/// ```
///
/// ```swift
/// frustumArray.setFromArrayCamera(cameraArray)
/// ```
public protocol ArrayCameraSource {
    var cameraSources: [any CameraMatrixSource] { get }
}
