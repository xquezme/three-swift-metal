import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// A camera that captures its surroundings into a cube render target.
///
/// The renderer is supplied through the `onRender` closure hook: each face of
/// the cube invokes it with the corresponding face camera and cube face index.
///
/// ```js
/// const cubeCamera = new THREE.CubeCamera( 1, 100000, cubeRenderTarget );
/// scene.add( cubeCamera );
/// cubeCamera.update( renderer, scene );
/// ```
///
/// ```swift
/// let cubeCamera = CubeCamera(1, 100000, cubeRenderTarget)
/// scene.add(cubeCamera)
/// cubeCamera.onRender = { camera, scene, faceCamera, face in
///     renderScene(scene, faceCamera, face)
/// }
/// cubeCamera.update(scene)
/// ```
@MainActor
open class CubeCamera: Object3D {
    /// The cube render target, or `nil` when none is attached.
    public var renderTarget: RenderTarget?

    /// The coordinate system used to orient the face cameras.
    public var coordinateSystem: CoordinateSystem?

    /// The active mipmap level.
    public var activeMipmapLevel: Int = 0

    /// A closure invoked for each cube face when `update(_:)` runs.
    public var onRender: (@MainActor (CubeCamera, Scene, PerspectiveCamera, Int) -> Void)?

    public required init() {
        super.init()
        type = "CubeCamera"
        renderTarget = nil
        coordinateSystem = nil
        addFaceCameras(near: 1, far: 100000)
    }

    /// Creates a cube camera with the given near/far planes and render target.
    public convenience init(_ near: CGFloat, _ far: CGFloat, _ renderTarget: RenderTarget? = nil) {
        self.init()
        self.renderTarget = renderTarget
        for case let camera as PerspectiveCamera in children {
            camera.near = near
            camera.far = far
            camera.updateProjectionMatrix()
        }
    }

    private func addFaceCameras(near: CGFloat, far: CGFloat) {
        for _ in 0..<6 {
            let camera = PerspectiveCamera(-90, 1, near, far)
            camera.layers = layers
            add(camera)
        }
    }

    /// Reorients the face cameras for the current coordinate system.
    public func updateCoordinateSystem() {
        guard let coordinateSystem else { return }
        let cameras = children.compactMap { $0 as? PerspectiveCamera }
        guard cameras.count == 6 else { return }
        let cameraPX = cameras[0]
        let cameraNX = cameras[1]
        let cameraPY = cameras[2]
        let cameraNY = cameras[3]
        let cameraPZ = cameras[4]
        let cameraNZ = cameras[5]

        for camera in cameras {
            remove(camera)
        }

        switch coordinateSystem {
        case .webGL:
            cameraPX.up.set(0, 1, 0)
            cameraPX.lookAt(1, 0, 0)
            cameraNX.up.set(0, 1, 0)
            cameraNX.lookAt(-1, 0, 0)
            cameraPY.up.set(0, 0, -1)
            cameraPY.lookAt(0, 1, 0)
            cameraNY.up.set(0, 0, 1)
            cameraNY.lookAt(0, -1, 0)
            cameraPZ.up.set(0, 1, 0)
            cameraPZ.lookAt(0, 0, 1)
            cameraNZ.up.set(0, 1, 0)
            cameraNZ.lookAt(0, 0, -1)
        case .webGPU:
            cameraPX.up.set(0, -1, 0)
            cameraPX.lookAt(-1, 0, 0)
            cameraNX.up.set(0, -1, 0)
            cameraNX.lookAt(1, 0, 0)
            cameraPY.up.set(0, 0, 1)
            cameraPY.lookAt(0, 1, 0)
            cameraNY.up.set(0, 0, -1)
            cameraNY.lookAt(0, -1, 0)
            cameraPZ.up.set(0, -1, 0)
            cameraPZ.lookAt(0, 0, 1)
            cameraNZ.up.set(0, -1, 0)
            cameraNZ.lookAt(0, 0, -1)
        }

        for camera in cameras {
            add(camera)
            camera.updateMatrixWorld()
        }
    }

    /// Updates the cube camera by invoking the render hook for each face.
    public func update(_ scene: Scene) {
        if parent == nil {
            updateMatrixWorld()
        }
        guard let onRender else { return }
        let cameras = children.compactMap { $0 as? PerspectiveCamera }
        guard cameras.count == 6 else { return }
        for (face, camera) in cameras.enumerated() {
            onRender(self, scene, camera, face)
        }
    }

    /// Updates the cube camera with an explicit per-face render closure.
    public func update(
        _ scene: Scene,
        _ render: @escaping @MainActor (Scene, PerspectiveCamera, Int) -> Void,
    ) {
        if parent == nil {
            updateMatrixWorld()
        }
        let cameras = children.compactMap { $0 as? PerspectiveCamera }
        guard cameras.count == 6 else { return }
        for (face, camera) in cameras.enumerated() {
            render(scene, camera, face)
        }
    }
}
