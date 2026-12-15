import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMaterials
import ThreeMath

/// A camera that uses orthographic projection.
///
/// ```js
/// const camera = new THREE.OrthographicCamera( width / - 2, width / 2, height / 2, height / - 2, 1, 1000 );
/// scene.add( camera );
/// ```
///
/// ```swift
/// let camera = OrthographicCamera(width / -2, width / 2, height / 2, height / -2, 1, 1000)
/// scene.add(camera)
/// ```
@MainActor
@ThreeFlag("isOrthographicCamera")
open class OrthographicCamera: Camera {
    /// The zoom factor of the camera.
    public var zoom: CGFloat = 1

    /// The frustum window specification, or `nil` when no view offset is used.
    public var view: CameraView?

    /// The left plane of the camera's frustum.
    public var left: CGFloat = -1

    /// The right plane of the camera's frustum.
    public var right: CGFloat = 1

    /// The top plane of the camera's frustum.
    public var top: CGFloat = 1

    /// The bottom plane of the camera's frustum.
    public var bottom: CGFloat = -1

    /// The camera's near plane.
    public var near: CGFloat = 0.1

    /// The camera's far plane.
    public var far: CGFloat = 2000

    /// Whether this camera is a perspective camera.
    public var isPerspectiveCamera: Bool { false }

    public required init() {
        super.init()
        type = "OrthographicCamera"
        updateProjectionMatrix()
    }

    /// Creates an orthographic camera with the given frustum planes.
    public convenience init(
        _ left: CGFloat = -1,
        _ right: CGFloat = 1,
        _ top: CGFloat = 1,
        _ bottom: CGFloat = -1,
        _ near: CGFloat = 0.1,
        _ far: CGFloat = 2000,
    ) {
        self.init()
        self.left = left
        self.right = right
        self.top = top
        self.bottom = bottom
        self.near = near
        self.far = far
        updateProjectionMatrix()
    }

    @discardableResult
    open override func copy(_ source: Object3D, recursive: Bool = true) -> Self {
        super.copy(source, recursive: recursive)
        if let source = source as? OrthographicCamera {
            left = source.left
            right = source.right
            top = source.top
            bottom = source.bottom
            near = source.near
            far = source.far
            zoom = source.zoom
            view = source.view
        }
        return self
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
        let dx = (right - left) / (2 * zoom)
        let dy = (top - bottom) / (2 * zoom)
        let cx = (right + left) / 2
        let cy = (top + bottom) / 2

        var left = cx - dx
        var right = cx + dx
        var top = cy + dy
        var bottom = cy - dy

        if let view, view.enabled {
            let scaleW = (self.right - self.left) / view.fullWidth / zoom
            let scaleH = (self.top - self.bottom) / view.fullHeight / zoom
            left += scaleW * view.offsetX
            right = left + scaleW * view.width
            top -= scaleH * view.offsetY
            bottom = top - scaleH * view.height
        }

        projectionMatrix.makeOrthographic(
            left,
            right,
            top,
            bottom,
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
            object["zoom"] = zoom
            object["left"] = left
            object["right"] = right
            object["top"] = top
            object["bottom"] = bottom
            object["near"] = near
            object["far"] = far
            if let view {
                object["view"] = view.toDictionary()
            }
            data["object"] = object
        }
        return data
    }
}

extension OrthographicCamera: @MainActor RaycasterCamera {}
