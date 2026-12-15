import Foundation
import ThreeMath

/// Perspective camera framing helpers.
///
/// ```js
/// CameraUtils.frameCorners( camera, bottomLeft, bottomRight, topLeft );
/// ```
///
/// ```swift
/// CameraUtils.frameCorners(camera, bottomLeftCorner: bottomLeft, bottomRightCorner: bottomRight, topLeftCorner: topLeft)
/// ```
@MainActor
public enum CameraUtils {
    /// Sets the camera rotation and projection matrix to frame the given rectangle.
    /// This function ignores the camera FOV. Do not call `updateProjectionMatrix()` after it.
    public static func frameCorners(
        _ camera: PerspectiveCamera,
        bottomLeftCorner pa: Vector3,
        bottomRightCorner pb: Vector3,
        topLeftCorner pc: Vector3,
        estimateViewFrustum: Bool = false,
    ) {
        let pe = camera.position
        let n = camera.near
        let f = camera.far
        var vr = pb.clone()
        vr.sub(pa)
        vr.normalize()
        var vu = pc.clone()
        vu.sub(pa)
        vu.normalize()
        var vn = Vector3()
        vn.crossVectors(vr, vu)
        vn.normalize()
        var va = pa.clone()
        va.sub(pe)
        var vb = pb.clone()
        vb.sub(pe)
        var vc = pc.clone()
        vc.sub(pe)
        let d = -va.dot(vn)
        let l = vr.dot(va) * n / d
        let r = vr.dot(vb) * n / d
        let b = vu.dot(va) * n / d
        let t = vu.dot(vc) * n / d
        var quat = Quaternion()
        quat.setFromUnitVectors(Vector3(0, 1, 0), vu)
        var forward = Vector3(0, 0, 1)
        forward.applyQuaternion(quat)
        camera.quaternion.setFromUnitVectors(forward, vn)
        camera.quaternion.multiply(quat)
        camera.projectionMatrix.set(
            2 * n / (r - l),
            0,
            (r + l) / (r - l),
            0,
            0,
            2 * n / (t - b),
            (t + b) / (t - b),
            0,
            0,
            0,
            (f + n) / (n - f),
            2 * f * n / (n - f),
            0,
            0,
            -1,
            0,
        )
        camera.projectionMatrixInverse.copy(camera.projectionMatrix)
        camera.projectionMatrixInverse.invert()
        if estimateViewFrustum {
            var edgeBottom = pb.clone()
            edgeBottom.sub(pa)
            var edgeLeft = pc.clone()
            edgeLeft.sub(pa)
            let width = edgeBottom.length() + edgeLeft.length()
            let angle = atan(width / va.length())
            camera.fov = MathUtils.radToDeg(angle) / max(1, min(1, camera.aspect))
        }
    }
}
