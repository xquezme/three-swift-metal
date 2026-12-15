import Metal
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeRenderMetal
import ThreeTextures

/// Creates a parallax barrier stereo effect using left and right eye render targets.
///
/// ```js
/// const effect = new ParallaxBarrierEffect( renderer );
/// effect.render( scene, camera );
/// ```
///
/// ```swift
/// let effect = ParallaxBarrierEffect(renderer: renderer)
/// effect.render(scene, camera)
/// ```
@MainActor
public final class ParallaxBarrierEffect {
    private let renderer: MetalRenderer
    private let stereo = StereoCamera()
    private var renderTargetL: MetalRenderTarget?
    private var renderTargetR: MetalRenderTarget?
    private let material: ShaderMaterial
    private let quad: FullScreenQuad

    /// Creates a parallax barrier effect for the given renderer.
    public init(renderer: MetalRenderer) {
        self.renderer = renderer
        var targets: (MetalRenderTarget?, MetalRenderTarget?) = (nil, nil)
        if let left = try? MetalRenderTarget(
            width: 512,
            height: 512,
            pixelFormat: .rgba8Unorm,
            depthFormat: .depth32Float,
        ),
            let right = try? MetalRenderTarget(
                width: 512,
                height: 512,
                pixelFormat: .rgba8Unorm,
                depthFormat: .depth32Float,
            )
        {
            targets = (left, right)
        }
        renderTargetL = targets.0
        renderTargetR = targets.1
        material = ShaderMaterial(
            parameters: .init(
                name: "ParallaxBarrierEffectShader",
                uniforms: [
                    "mapLeft": Uniform(targets.0?.texture ?? Texture()),
                    "mapRight": Uniform(targets.1?.texture ?? Texture()),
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
                    void main() {
                        vec2 uv = vUv;
                        if ( ( mod( gl_FragCoord.y, 2.0 ) ) > 1.00 ) {
                            gl_FragColor = texture2D( mapLeft, uv );
                        } else {
                            gl_FragColor = texture2D( mapRight, uv );
                        }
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

    /// Renders the scene into the left and right eye targets and composites them.
    public func render(_ scene: Scene, _ camera: PerspectiveCamera) {
        let currentRenderTarget = renderer.renderTarget
        if scene.matrixWorldAutoUpdate {
            scene.updateMatrixWorld()
        }
        if camera.parent == nil && camera.matrixWorldAutoUpdate {
            camera.updateMatrixWorld()
        }
        stereo.update(camera)
        if let renderTargetL {
            renderer.setRenderTarget(renderTargetL)
            renderer.clear()
            renderer.render(scene, stereo.cameraL)
        }
        if let renderTargetR {
            renderer.setRenderTarget(renderTargetR)
            renderer.clear()
            renderer.render(scene, stereo.cameraR)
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
