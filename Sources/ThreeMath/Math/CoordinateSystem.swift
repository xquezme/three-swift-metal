/// The coordinate system used by projection matrix builders.
///
/// ```js
/// const m = new THREE.Matrix4().makePerspective( -1, 1, 1, -1, 1, 100, THREE.WebGLCoordinateSystem );
/// ```
///
/// ```swift
/// let m = Matrix4().makePerspective(-1, 1, 1, -1, 1, 100, WebGLCoordinateSystem)
/// ```
public enum CoordinateSystem: Int, Sendable, Hashable {
    case webGL = 2000
    case webGPU = 2001
}

/// The WebGL/OpenGL clip-space coordinate system.
public let WebGLCoordinateSystem: CoordinateSystem = .webGL

/// The WebGPU/Metal clip-space coordinate system.
public let WebGPUCoordinateSystem: CoordinateSystem = .webGPU
