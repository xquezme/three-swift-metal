import CoreGraphics
import Foundation
import Metal
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeRenderMetal
import ThreeTextures

/// Creates an anaglyph stereo effect using off-axis stereo projections.
///
/// ```js
/// const effect = new AnaglyphEffect( renderer, width, height );
/// effect.render( scene, camera );
/// ```
///
/// ```swift
/// let effect = AnaglyphEffect(renderer: renderer, width: width, height: height)
/// effect.render(scene, camera)
/// ```
@MainActor
public final class AnaglyphEffect {
    /// The color matrix for the left eye.
    public var colorMatrixLeft: Matrix3
    /// The color matrix for the right eye.
    public var colorMatrixRight: Matrix3
    /// The interpupillary distance in world units.
    public var eyeSep: CGFloat = 0.064
    /// The distance to the zero-parallax virtual screen plane.
    public var planeDistance: CGFloat = 0.5

    private let renderer: MetalRenderer
    private let cameraL = PerspectiveCamera()
    private let cameraR = PerspectiveCamera()
    private var renderTargetL: MetalRenderTarget?
    private var renderTargetR: MetalRenderTarget?
    private let material: ShaderMaterial
    private let quad: FullScreenQuad
    private var width: Int
    private var height: Int

    /// Creates an anaglyph effect.
    public init(renderer: MetalRenderer, width: Int = 512, height: Int = 512) {
        self.renderer = renderer
        self.width = max(1, width)
        self.height = max(1, height)
        colorMatrixLeft = Matrix3()
        colorMatrixLeft.fromArray([
            0.456100, -0.0400822, -0.0152161,
            0.500484, -0.0378246, -0.0205971,
            0.176381, -0.0157589, -0.00546856,
        ])
        colorMatrixRight = Matrix3()
        colorMatrixRight.fromArray([
            -0.0434706, 0.378476, -0.0721527,
            -0.0879388, 0.73364, -0.112961,
            -0.00155529, -0.0184503, 1.2264,
        ])
        cameraL.layers.enable(1)
        cameraR.layers.enable(2)
        let left = try? MetalRenderTarget(
            width: self.width,
            height: self.height,
            pixelFormat: .rgba8Unorm,
            depthFormat: .depth32Float,
        )
        let right = try? MetalRenderTarget(
            width: self.width,
            height: self.height,
            pixelFormat: .rgba8Unorm,
            depthFormat: .depth32Float,
        )
        renderTargetL = left
        renderTargetR = right
        material = ShaderMaterial(
            parameters: .init(
                name: "AnaglyphEffectShader",
                uniforms: [
                    "mapLeft": Uniform(left?.texture ?? Texture()),
                    "mapRight": Uniform(right?.texture ?? Texture()),
                    "colorMatrixLeft": Uniform(colorMatrixLeft),
                    "colorMatrixRight": Uniform(colorMatrixRight),
                ],
                vertexShader: """
                    varying vec2 vUv;
                    void main() {
                        vUv = vec2( uv.x, uv.y );
                        gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );
                    }
                    """,
                fragmentShader: """
                    uniform sampler2D mapLeft;
                    uniform sampler2D mapRight;
                    varying vec2 vUv;
                    uniform mat3 colorMatrixLeft;
                    uniform mat3 colorMatrixRight;
                    void main() {
                        vec2 uv = vUv;
                        vec4 colorL = texture2D( mapLeft, uv );
                        vec4 colorR = texture2D( mapRight, uv );
                        vec3 color = clamp(
                            colorMatrixLeft * colorL.rgb +
                            colorMatrixRight * colorR.rgb, 0., 1. );
                        gl_FragColor = vec4(
                            color.r, color.g, color.b,
                            max( colorL.a, colorR.a ) );
                        #include <tonemapping_fragment>
                        #include <colorspace_fragment>
                    }
                    """,
            )
        )
        quad = FullScreenQuad(material: material)
    }

    /// Resizes the effect and its eye render targets.
    public func setSize(width: Int, height: Int) {
        let newWidth = max(1, width)
        let newHeight = max(1, height)
        self.width = newWidth
        self.height = newHeight
        renderer.setSize(width: newWidth, height: newHeight)
        let left = try? MetalRenderTarget(
            width: newWidth,
            height: newHeight,
            pixelFormat: .rgba8Unorm,
            depthFormat: .depth32Float,
        )
        let right = try? MetalRenderTarget(
            width: newWidth,
            height: newHeight,
            pixelFormat: .rgba8Unorm,
            depthFormat: .depth32Float,
        )
        renderTargetL?.dispose()
        renderTargetR?.dispose()
        renderTargetL = left
        renderTargetR = right
        material.uniforms["mapLeft"]?.value = left?.texture ?? Texture()
        material.uniforms["mapRight"]?.value = right?.texture ?? Texture()
    }

    /// Renders the scene for both eyes and composites the anaglyph image.
    public func render(_ scene: Scene, _ camera: PerspectiveCamera) {
        let currentRenderTarget = renderer.renderTarget
        if scene.matrixWorldAutoUpdate {
            scene.updateMatrixWorld()
        }
        if camera.parent == nil && camera.matrixWorldAutoUpdate {
            camera.updateMatrixWorld()
        }
        material.uniforms["colorMatrixLeft"]?.value = colorMatrixLeft
        material.uniforms["colorMatrixRight"]?.value = colorMatrixRight

        var right = Vector3()
        var up = Vector3()
        var forward = Vector3()
        camera.matrixWorld.extractBasis(&right, &up, &forward)
        right.normalize()
        up.normalize()
        forward.normalize()

        let halfSep = eyeSep / 2
        var eyeL = Vector3()
        eyeL.copy(camera.position)
        eyeL.addScaledVector(right, -halfSep)
        var eyeR = Vector3()
        eyeR.copy(camera.position)
        eyeR.addScaledVector(right, halfSep)
        var screenCenter = Vector3()
        screenCenter.copy(camera.position)
        screenCenter.addScaledVector(forward, -planeDistance)
        let halfHeight = planeDistance * tan(CGFloat.pi / 180 * camera.fov / 2)
        let halfWidth = halfHeight * camera.aspect
        var bottomLeft = Vector3()
        bottomLeft.copy(screenCenter)
        bottomLeft.addScaledVector(right, -halfWidth)
        bottomLeft.addScaledVector(up, -halfHeight)
        var bottomRight = Vector3()
        bottomRight.copy(screenCenter)
        bottomRight.addScaledVector(right, halfWidth)
        bottomRight.addScaledVector(up, -halfHeight)
        var topLeft = Vector3()
        topLeft.copy(screenCenter)
        topLeft.addScaledVector(right, -halfWidth)
        topLeft.addScaledVector(up, halfHeight)

        cameraL.position.copy(eyeL)
        cameraL.near = camera.near
        cameraL.far = camera.far
        CameraUtils.frameCorners(
            cameraL,
            bottomLeftCorner: bottomLeft,
            bottomRightCorner: bottomRight,
            topLeftCorner: topLeft,
            estimateViewFrustum: true,
        )
        cameraL.matrixWorld.compose(cameraL.position, cameraL.quaternion, cameraL.scale)
        cameraL.matrixWorldInverse.copy(cameraL.matrixWorld)
        cameraL.matrixWorldInverse.invert()

        cameraR.position.copy(eyeR)
        cameraR.near = camera.near
        cameraR.far = camera.far
        CameraUtils.frameCorners(
            cameraR,
            bottomLeftCorner: bottomLeft,
            bottomRightCorner: bottomRight,
            topLeftCorner: topLeft,
            estimateViewFrustum: true,
        )
        cameraR.matrixWorld.compose(cameraR.position, cameraR.quaternion, cameraR.scale)
        cameraR.matrixWorldInverse.copy(cameraR.matrixWorld)
        cameraR.matrixWorldInverse.invert()

        if let renderTargetL {
            renderer.setRenderTarget(renderTargetL)
            renderer.clear()
            renderer.render(scene, cameraL)
        }
        if let renderTargetR {
            renderer.setRenderTarget(renderTargetR)
            renderer.clear()
            renderer.render(scene, cameraR)
        }
        renderer.setRenderTarget(nil)
        quad.render(renderer)
        renderer.setRenderTarget(currentRenderTarget)
    }

    /// Releases render targets, material, and full-screen quad resources.
    public func dispose() {
        renderTargetL?.dispose()
        renderTargetR?.dispose()
        renderTargetL = nil
        renderTargetR = nil
        material.dispose()
        quad.dispose()
    }
}
