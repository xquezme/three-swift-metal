import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeRenderMetal
import ThreeTextures

/// Renders a cube texture over the full screen as a background pass.
///
/// ```js
/// const pass = new CubeTexturePass( camera, cubeTexture );
/// composer.addPass( pass );
/// ```
///
/// ```swift
/// let pass = CubeTexturePass(camera: camera, cubeTexture: cubeTexture)
/// composer.addPass(pass)
/// ```
@MainActor
public final class CubeTexturePass: Pass {
    public let camera: PerspectiveCamera
    public var cubeTexture: CubeTexture
    public var opacity: CGFloat
    public let scene = Scene()
    public let cubeCamera = PerspectiveCamera()
    public let mesh: Mesh
    public let material: MeshBasicMaterial

    public init(camera: PerspectiveCamera, cubeTexture: CubeTexture, opacity: CGFloat = 1) {
        self.camera = camera
        self.cubeTexture = cubeTexture
        self.opacity = opacity
        material = MeshBasicMaterial()
        material.envMap = cubeTexture
        material.depthTest = false
        material.depthWrite = false
        material.side = BackSide
        material.transparent = opacity < 1
        material.opacity = opacity
        mesh = Mesh(BoxGeometry(10, 10, 10), material)
        scene.add(mesh)
        super.init()
        needsSwap = false
    }

    public override func render(
        renderer: MetalRenderer,
        writeBuffer: MetalRenderTarget,
        readBuffer: MetalRenderTarget,
        deltaTime: CGFloat,
        maskActive: Bool,
    ) {
        cubeCamera.projectionMatrix.copy(camera.projectionMatrix)
        cubeCamera.quaternion.setFromRotationMatrix(camera.matrixWorld)
        material.opacity = opacity
        material.transparent = opacity < 1
        renderer.setRenderTarget(renderToScreen ? nil : readBuffer)
        if clear { renderer.clear() }
        renderer.render(scene, cubeCamera)
    }

    public override func dispose() {
        mesh.geometry.dispose()
        material.dispose()
    }
}
