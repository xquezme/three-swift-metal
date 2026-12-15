import ThreeMacros
import ThreeMath

/// The Frenet frames computed for a 3D curve.
///
/// ```js
/// const frames = curve.computeFrenetFrames( 8, false );
/// const tangent = frames.tangents[ 0 ];
/// ```
///
/// ```swift
/// let frames = curve.computeFrenetFrames(8, false)
/// let tangent = frames.tangents[0]
/// ```
@ThreeMemberwiseInit
public struct FrenetFrames: Sendable, Equatable {
    /// The tangent vectors at each sampled position.
    @ThreeInit(default: [])
    public var tangents: [Vector3]

    /// The normal vectors at each sampled position.
    @ThreeInit(default: [])
    public var normals: [Vector3]

    /// The binormal vectors at each sampled position.
    @ThreeInit(default: [])
    public var binormals: [Vector3]
}
