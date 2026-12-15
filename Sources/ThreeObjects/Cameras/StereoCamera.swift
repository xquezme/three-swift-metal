import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// A camera that renders with two perspective cameras for stereoscopic output.
///
/// ```js
/// const stereoCamera = new THREE.StereoCamera();
/// stereoCamera.aspect = 0.5;
/// stereoCamera.update( camera );
/// ```
///
/// ```swift
/// let stereoCamera = StereoCamera()
/// stereoCamera.aspect = 0.5
/// stereoCamera.update(camera)
/// ```
@MainActor
open class StereoCamera {
    /// The type used for serialization and type detection.
    public var type: String = "StereoCamera"

    /// The aspect multiplier applied to the source camera's aspect ratio.
    public var aspect: CGFloat = 1

    /// The distance between the left and right eye cameras.
    public var eyeSep: CGFloat = 0.064

    /// The camera representing the left eye.
    public let cameraL: PerspectiveCamera

    /// The camera representing the right eye.
    public let cameraR: PerspectiveCamera

    private struct Cache {
        var focus: CGFloat?
        var fov: CGFloat?
        var aspect: CGFloat?
        var near: CGFloat?
        var far: CGFloat?
        var zoom: CGFloat?
        var eyeSep: CGFloat?
    }

    private var cache = Cache()

    public init() {
        cameraL = PerspectiveCamera()
        cameraL.layers.enable(1)
        cameraL.matrixAutoUpdate = false

        cameraR = PerspectiveCamera()
        cameraR.layers.enable(2)
        cameraR.matrixAutoUpdate = false
    }

    /// Updates the stereo cameras from the given perspective camera.
    public func update(_ camera: PerspectiveCamera) {
        let cachedAspect = camera.aspect * aspect
        let needsUpdate =
            cache.focus != camera.focus
            || cache.fov != camera.fov
            || cache.aspect != cachedAspect
            || cache.near != camera.near
            || cache.far != camera.far
            || cache.zoom != camera.zoom
            || cache.eyeSep != eyeSep

        var eyeLeft = Matrix4()
        var eyeRight = Matrix4()

        if needsUpdate {
            cache.focus = camera.focus
            cache.fov = camera.fov
            cache.aspect = cachedAspect
            cache.near = camera.near
            cache.far = camera.far
            cache.zoom = camera.zoom
            cache.eyeSep = eyeSep

            var projectionMatrix = camera.projectionMatrix
            let eyeSepHalf = eyeSep / 2
            let eyeSepOnProjection = eyeSepHalf * camera.near / camera.focus
            let ymax = (camera.near * tan(MathUtils.DEG2RAD * camera.fov * 0.5)) / camera.zoom

            eyeLeft.elements[12] = -eyeSepHalf
            eyeRight.elements[12] = eyeSepHalf

            var xmin = -ymax * cachedAspect + eyeSepOnProjection
            var xmax = ymax * cachedAspect + eyeSepOnProjection
            projectionMatrix.elements[0] = 2 * camera.near / (xmax - xmin)
            projectionMatrix.elements[8] = (xmax + xmin) / (xmax - xmin)
            cameraL.projectionMatrix.copy(projectionMatrix)
            cameraL.projectionMatrixInverse.copy(projectionMatrix)
            cameraL.projectionMatrixInverse.invert()

            xmin = -ymax * cachedAspect - eyeSepOnProjection
            xmax = ymax * cachedAspect - eyeSepOnProjection
            projectionMatrix.elements[0] = 2 * camera.near / (xmax - xmin)
            projectionMatrix.elements[8] = (xmax + xmin) / (xmax - xmin)
            cameraR.projectionMatrix.copy(projectionMatrix)
            cameraR.projectionMatrixInverse.copy(projectionMatrix)
            cameraR.projectionMatrixInverse.invert()
        } else {
            eyeLeft = Matrix4()
            eyeRight = Matrix4()
            eyeLeft.elements[12] = -eyeSep / 2
            eyeRight.elements[12] = eyeSep / 2
        }

        cameraL.matrix.copy(camera.matrixWorld)
        cameraL.matrix.multiply(eyeLeft)
        cameraL.matrixWorldNeedsUpdate = true

        cameraR.matrix.copy(camera.matrixWorld)
        cameraR.matrix.multiply(eyeRight)
        cameraR.matrixWorldNeedsUpdate = true
    }
}
