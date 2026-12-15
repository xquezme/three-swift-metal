import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMaterials
import ThreeMath

/// A camera that uses perspective projection.
///
/// ```js
/// const camera = new THREE.PerspectiveCamera( 45, width / height, 1, 1000 );
/// scene.add( camera );
/// ```
///
/// ```swift
/// let camera = PerspectiveCamera(45, width / height, 1, 1000)
/// scene.add(camera)
/// ```
@MainActor
@ThreeFlag("isPerspectiveCamera")
open class PerspectiveCamera: Camera {
    /// The vertical field of view in degrees.
    public var fov: CGFloat = 50

    /// The zoom factor of the camera.
    public var zoom: CGFloat = 1

    /// The camera's near plane.
    public var near: CGFloat = 0.1

    /// The camera's far plane.
    public var far: CGFloat = 2000

    /// The object distance used for stereoscopy and depth-of-field effects.
    public var focus: CGFloat = 10

    /// The aspect ratio of the camera.
    public var aspect: CGFloat = 1

    /// The frustum window specification, or `nil` when no view offset is used.
    public var view: CameraView?

    /// The film gauge used for focal length calculations.
    public var filmGauge: CGFloat = 35

    /// The horizontal off-center film offset.
    public var filmOffset: CGFloat = 0

    /// Whether this camera is an orthographic camera.
    public var isOrthographicCamera: Bool { false }

    public required init() {
        super.init()
        type = "PerspectiveCamera"
        updateProjectionMatrix()
    }

    /// Creates a perspective camera with the given parameters.
    public convenience init(
        _ fov: CGFloat,
        _ aspect: CGFloat = 1,
        _ near: CGFloat = 0.1,
        _ far: CGFloat = 2000,
    ) {
        self.init()
        self.fov = fov
        self.aspect = aspect
        self.near = near
        self.far = far
        updateProjectionMatrix()
    }

    @discardableResult
    open override func copy(_ source: Object3D, recursive: Bool = true) -> Self {
        super.copy(source, recursive: recursive)
        if let source = source as? PerspectiveCamera {
            fov = source.fov
            zoom = source.zoom
            near = source.near
            far = source.far
            focus = source.focus
            aspect = source.aspect
            view = source.view
            filmGauge = source.filmGauge
            filmOffset = source.filmOffset
        }
        return self
    }

    /// Sets the field of view from a focal length using the current film gauge.
    public func setFocalLength(_ focalLength: CGFloat) {
        let vExtentSlope = 0.5 * getFilmHeight() / focalLength
        fov = MathUtils.RAD2DEG * 2 * atan(vExtentSlope)
        updateProjectionMatrix()
    }

    /// Returns the focal length computed from the current field of view and film gauge.
    public func getFocalLength() -> CGFloat {
        let vExtentSlope = tan(MathUtils.DEG2RAD * 0.5 * fov)
        return 0.5 * getFilmHeight() / vExtentSlope
    }

    /// Returns the effective vertical field of view in degrees, accounting for zoom.
    public func getEffectiveFOV() -> CGFloat {
        MathUtils.RAD2DEG * 2 * atan(tan(MathUtils.DEG2RAD * 0.5 * fov) / zoom)
    }

    /// Returns the width of the image on the film.
    public func getFilmWidth() -> CGFloat {
        filmGauge * min(aspect, 1)
    }

    /// Returns the height of the image on the film.
    public func getFilmHeight() -> CGFloat {
        filmGauge / max(aspect, 1)
    }

    /// Computes the view rectangle bounds at the given distance.
    public func getViewBounds(
        _ distance: CGFloat,
        _ minTarget: inout Vector2,
        _ maxTarget: inout Vector2,
    ) {
        var v = Vector3()
        v.set(-1, -1, 0.5)
        v.applyMatrix4(projectionMatrixInverse)
        minTarget.set(v.x, v.y)
        minTarget.multiplyScalar(-distance / v.z)

        v.set(1, 1, 0.5)
        v.applyMatrix4(projectionMatrixInverse)
        maxTarget.set(v.x, v.y)
        maxTarget.multiplyScalar(-distance / v.z)
    }

    /// Computes the viewable rectangle width and height at the given distance.
    @discardableResult
    public func getViewSize(_ distance: CGFloat, _ target: inout Vector2) -> Vector2 {
        var minTarget = Vector2()
        var maxTarget = Vector2()
        getViewBounds(distance, &minTarget, &maxTarget)
        return target.subVectors(maxTarget, minTarget)
    }

    /// Sets an offset in a larger frustum for multi-monitor setups.
    public func setViewOffset(
        _ fullWidth: CGFloat,
        _ fullHeight: CGFloat,
        _ x: CGFloat,
        _ y: CGFloat,
        _ width: CGFloat,
        _ height: CGFloat,
    ) {
        aspect = fullWidth / fullHeight
        var value = view ?? CameraView()
        value.enabled = true
        value.fullWidth = fullWidth
        value.fullHeight = fullHeight
        value.offsetX = x
        value.offsetY = y
        value.width = width
        value.height = height
        view = value
        updateProjectionMatrix()
    }

    /// Removes the view offset from the projection matrix.
    public func clearViewOffset() {
        if var value = view {
            value.enabled = false
            view = value
        }
        updateProjectionMatrix()
    }

    /// Updates the camera's projection matrix from its properties.
    public func updateProjectionMatrix() {
        let near = self.near
        var top = near * tan(MathUtils.DEG2RAD * 0.5 * fov) / zoom
        var height = 2 * top
        var width = aspect * height
        var left = -0.5 * width
        if let view, view.enabled {
            let fullWidth = view.fullWidth
            let fullHeight = view.fullHeight
            left += view.offsetX * width / fullWidth
            top -= view.offsetY * height / fullHeight
            width *= view.width / fullWidth
            height *= view.height / fullHeight
        }
        let skew = filmOffset
        if skew != 0 {
            left += near * skew / getFilmWidth()
        }
        projectionMatrix.makePerspective(
            left,
            left + width,
            top,
            top - height,
            near,
            far,
            coordinateSystem,
            reversedDepth,
        )
        projectionMatrixInverse.copy(projectionMatrix)
        projectionMatrixInverse.invert()
    }

    open override func toJSON() -> [String: Any] {
        var meta: [String: Any] = [:]
        return addingObjectJSONMetadata(toJSON(&meta))
    }

    open override func toJSON(_ meta: inout [String: Any]) -> [String: Any] {
        var data = super.toJSON(&meta)
        if var object = data["object"] as? [String: Any] {
            object["fov"] = fov
            object["zoom"] = zoom
            object["near"] = near
            object["far"] = far
            object["focus"] = focus
            object["aspect"] = aspect
            if let view {
                object["view"] = view.toDictionary()
            }
            object["filmGauge"] = filmGauge
            object["filmOffset"] = filmOffset
            data["object"] = object
        }
        return data
    }
}

extension PerspectiveCamera: @MainActor RaycasterCamera {}
