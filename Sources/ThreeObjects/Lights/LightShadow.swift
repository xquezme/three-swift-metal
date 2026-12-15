import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// Abstract base class for light shadow configuration.
///
/// ```js
/// const shadow = new THREE.LightShadow( new THREE.OrthographicCamera( -5, 5, 5, -5, 0.5, 500 ) );
/// shadow.mapSize.set( 1024, 1024 );
/// ```
///
/// ```swift
/// let shadow = LightShadow(OrthographicCamera(-5, 5, 5, -5, 0.5, 500))
/// shadow.mapSize.set(1024, 1024)
/// ```
@MainActor
open class LightShadow {
    /// The light's view of the world.
    public var camera: Camera

    /// The intensity of the shadow.
    public var intensity: CGFloat = 1

    /// The shadow map bias.
    public var bias: CGFloat = 0

    /// An optional node-based bias override.
    public var biasNode: AnyObject?

    /// The offset applied along the surface normal when reading the shadow map.
    public var normalBias: CGFloat = 0

    /// The blur radius of the shadow edges.
    public var radius: CGFloat = 1

    /// The number of samples used when blurring a VSM shadow map.
    public var blurSamples: Int = 8

    /// The width and height of the shadow map.
    public var mapSize: Vector2 = Vector2(512, 512)

    /// The data type of the shadow map texture.
    public var mapType: TextureDataType = UnsignedByteType

    /// The shadow map render target, computed during rendering.
    public var map: RenderTarget?

    /// The distribution map render target, computed during rendering.
    public var mapPass: RenderTarget?

    /// The matrix mapping world space to shadow map space.
    public var matrix: Matrix4 = Matrix4()

    /// Whether the shadow map is updated automatically each frame.
    public var autoUpdate: Bool = true

    /// Whether the shadow map needs an update in the next render call.
    public var needsUpdate: Bool = false

    private var _frustum = Frustum()
    private var _frameExtents = Vector2(1, 1)
    private var _viewportCount = 1
    private var _viewports: [Vector4] = [Vector4(0, 0, 1, 1)]

    public required init() {
        camera = OrthographicCamera(-5, 5, 5, -5, 0.5, 500)
    }

    /// Creates a light shadow using the given shadow camera.
    public init(_ camera: Camera) {
        self.camera = camera
    }

    /// Returns the number of viewports that need to be rendered for this shadow.
    open func getViewportCount() -> Int {
        _viewportCount
    }

    /// Returns the camera that renders the shadow for the given viewport.
    open func getCamera(_ viewportIndex: Int = 0) -> Camera {
        camera
    }

    /// Returns the shadow camera frustum used for culling.
    public func getFrustum() -> Frustum {
        _frustum
    }

    /// Updates the shadow matrices and frustum for the given light.
    open func updateMatrices(_ light: Light) {
        var lightPositionWorld = Vector3()
        lightPositionWorld.setFromMatrixPosition(light.matrixWorld)
        camera.position.copy(lightPositionWorld)

        if let target = light.shadowTarget {
            var lookTarget = Vector3()
            lookTarget.setFromMatrixPosition(target.matrixWorld)
            camera.lookAt(lookTarget)
        } else {
            camera.lookAt(lightPositionWorld)
        }
        camera.updateMatrixWorld()
        updateMatrix(camera, &matrix, &_frustum)
    }

    func updateMatrix(
        _ shadowCamera: Camera,
        _ shadowMatrix: inout Matrix4,
        _ frustum: inout Frustum,
        _ viewport: Vector4? = nil,
    ) {
        var projScreenMatrix = Matrix4()
        projScreenMatrix.multiplyMatrices(
            shadowCamera.projectionMatrix,
            shadowCamera.matrixWorldInverse,
        )
        frustum.setFromProjectionMatrix(
            projScreenMatrix,
            shadowCamera.coordinateSystem,
            shadowCamera.reversedDepth,
        )

        let frameExtents = _frameExtents
        let scaleX = viewport != nil ? viewport!.z / frameExtents.x : 1
        let scaleY = viewport != nil ? viewport!.w / frameExtents.y : 1
        let offsetX = viewport != nil ? viewport!.x / frameExtents.x : 0
        let offsetY = viewport != nil ? viewport!.y / frameExtents.y : 0

        if shadowCamera.coordinateSystem == WebGPUCoordinateSystem || shadowCamera.reversedDepth {
            shadowMatrix.set(
                0.5 * scaleX,
                0.0,
                0.0,
                0.5 * scaleX + offsetX,
                0.0,
                0.5 * scaleY,
                0.0,
                0.5 * scaleY + offsetY,
                0.0,
                0.0,
                1.0,
                0.0,
                0.0,
                0.0,
                0.0,
                1.0,
            )
        } else {
            shadowMatrix.set(
                0.5 * scaleX,
                0.0,
                0.0,
                0.5 * scaleX + offsetX,
                0.0,
                0.5 * scaleY,
                0.0,
                0.5 * scaleY + offsetY,
                0.0,
                0.0,
                0.5,
                0.5,
                0.0,
                0.0,
                0.0,
                1.0,
            )
        }
        shadowMatrix.multiply(projScreenMatrix)
    }

    /// Returns the viewport definition for the given viewport index.
    open func getViewport(_ viewportIndex: Int) -> Vector4? {
        guard viewportIndex >= 0, viewportIndex < _viewports.count else { return nil }
        return _viewports[viewportIndex]
    }

    /// Returns the frame extents of the shadow atlas.
    open func getFrameExtents() -> Vector2 {
        _frameExtents
    }

    /// Releases the shadow map resources.
    open func dispose() {
        map?.dispose()
        mapPass?.dispose()
    }

    /// Copies values from the given light shadow.
    @discardableResult
    open func copy(_ source: LightShadow) -> Self {
        camera = source.camera.clone()
        intensity = source.intensity
        bias = source.bias
        radius = source.radius
        autoUpdate = source.autoUpdate
        needsUpdate = source.needsUpdate
        normalBias = source.normalBias
        blurSamples = source.blurSamples
        mapSize.copy(source.mapSize)
        mapType = source.mapType
        biasNode = source.biasNode
        return self
    }

    /// Returns a new light shadow with copied values.
    open func clone() -> Self {
        let cloned = Self.init()
        return cloned.copy(self)
    }

    /// Serializes the light shadow into a JSON-compatible dictionary.
    open func toJSON() -> [String: Any] {
        var object: [String: Any] = [
            "intensity": intensity,
            "bias": bias,
            "normalBias": normalBias,
            "radius": radius,
            "blurSamples": blurSamples,
            "mapSize": mapSize.toArray(),
            "mapType": mapType.rawValue,
        ]
        if var cameraObject = camera.toJSON()["object"] as? [String: Any] {
            cameraObject.removeValue(forKey: "matrix")
            object["camera"] = cameraObject
        }
        return object
    }
}
