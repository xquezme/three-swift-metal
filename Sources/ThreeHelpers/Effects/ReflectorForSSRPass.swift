import CoreGraphics
import Foundation
import Metal
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeRenderMetal
import ThreeTextures

/// A reflector variant that exposes its reflection pass for screen-space reflection chains.
///
/// ```js
/// const reflector = new ReflectorForSSRPass( geometry, { maxDistance: 120 } );
/// reflector.doRender( renderer, scene, camera );
/// ```
///
/// ```swift
/// let reflector = ReflectorForSSRPass(geometry: PlaneGeometry(10, 10), options: .init(maxDistance: 120))
/// reflector.doRender(renderer: renderer, scene: scene, camera: camera)
/// ```
@MainActor
public final class ReflectorForSSRPass: Mesh {
    /// Configuration options for the SSR reflector.
    @ThreeMemberwiseInit
    public struct Options: Sendable {
        @ThreeInit(default: Color(0x7F7F7F))
        public var color: Color
        @ThreeInit(default: 512)
        public var textureWidth: Int
        @ThreeInit(default: 512)
        public var textureHeight: Int
        @ThreeInit(default: 0)
        public var clipBias: CGFloat
        @ThreeInit(default: Vector2(512, 512))
        public var resolution: Vector2
        @ThreeInit(default: 180)
        public var maxDistance: CGFloat
        @ThreeInit(default: 0.5)
        public var opacity: CGFloat
    }

    /// Whether this object is an SSR reflector.
    public let isReflectorForSSRPass: Bool = true
    /// Whether the reflector needs an update.
    public var needsUpdate: Bool = false
    /// The maximum reflection distance used by the shader.
    public var maxDistance: CGFloat
    /// The reflection opacity used by the shader.
    public var opacity: CGFloat
    /// The reflection tint color.
    public var color: Color
    /// The screen resolution used by the shader.
    public var resolution: Vector2
    /// Whether distance attenuation is enabled.
    public var distanceAttenuation: Bool = true
    /// Whether the Fresnel term is enabled.
    public var fresnel: Bool = true

    private var renderTarget: MetalRenderTarget?
    private let clipBias: CGFloat
    private var textureMatrix = Matrix4()
    private let virtualCamera = PerspectiveCamera()
    private let materialValue: ShaderMaterial

    public init(geometry: BufferGeometry, options: Options = Options()) {
        clipBias = options.clipBias
        maxDistance = options.maxDistance
        opacity = options.opacity
        color = options.color
        resolution = options.resolution
        let width = max(1, options.textureWidth)
        let height = max(1, options.textureHeight)
        let target = try? MetalRenderTarget(
            width: width,
            height: height,
            pixelFormat: .rgba16Float,
            depthFormat: .depth32Float,
        )
        renderTarget = target
        materialValue = ShaderMaterial(
            parameters: .init(
                name: "ReflectorShader",
                defines: [:],
                uniforms: [
                    "color": Uniform(options.color),
                    "tDiffuse": Uniform(target?.texture ?? Texture()),
                    "textureMatrix": Uniform(textureMatrix),
                    "maxDistance": Uniform(options.maxDistance),
                    "opacity": Uniform(options.opacity),
                    "fresnelCoe": Uniform(CGFloat(1)),
                    "resolution": Uniform(options.resolution),
                ],
                vertexShader: ReflectorForSSRPass.defaultVertexShader,
                fragmentShader: ReflectorForSSRPass.defaultFragmentShader,
            )
        )
        super.init()
        self.geometry = geometry
        material = materialValue
        type = "ReflectorForSSRPass"
    }

    public required init() {
        clipBias = 0
        maxDistance = 180
        opacity = 0.5
        color = Color(0x7F7F7F)
        resolution = Vector2(512, 512)
        renderTarget = try? MetalRenderTarget(
            width: 512,
            height: 512,
            pixelFormat: .rgba16Float,
            depthFormat: .depth32Float,
        )
        materialValue = ShaderMaterial(
            parameters: .init(
                name: "ReflectorShader",
                defines: [:],
                uniforms: [
                    "color": Uniform(Color(0x7F7F7F)),
                    "tDiffuse": Uniform(renderTarget?.texture ?? Texture()),
                    "textureMatrix": Uniform(textureMatrix),
                    "maxDistance": Uniform(CGFloat(180)),
                    "opacity": Uniform(CGFloat(0.5)),
                    "fresnelCoe": Uniform(CGFloat(1)),
                    "resolution": Uniform(Vector2(512, 512)),
                ],
                vertexShader: ReflectorForSSRPass.defaultVertexShader,
                fragmentShader: ReflectorForSSRPass.defaultFragmentShader,
            )
        )
        super.init()
        material = materialValue
        type = "ReflectorForSSRPass"
    }

    /// Returns the internal reflection render target.
    public func getRenderTarget() -> MetalRenderTarget? {
        renderTarget
    }

    /// Releases render target and material resources.
    public override func dispose() {
        renderTarget?.dispose()
        renderTarget = nil
        materialValue.dispose()
    }

    /// Renders the reflected scene into the internal render target.
    public func doRender(renderer: MetalRenderer, scene: Scene, camera: Camera) {
        guard let renderTarget else { return }
        materialValue.uniforms["maxDistance"]?.value = maxDistance
        materialValue.uniforms["color"]?.value = color
        materialValue.uniforms["opacity"]?.value = opacity
        materialValue.uniforms["resolution"]?.value = resolution
        let yAxis = Vector3(0, 1, 0)
        var temp0 = camera.position.clone()
        temp0.normalize()
        var temp1 = temp0
        temp1.reflect(yAxis)
        materialValue.uniforms["fresnelCoe"]?.value = (temp0.dot(temp1) + 1) / 2

        var reflectorWorldPosition = Vector3()
        reflectorWorldPosition.setFromMatrixPosition(matrixWorld)
        var cameraWorldPosition = Vector3()
        cameraWorldPosition.setFromMatrixPosition(camera.matrixWorld)
        var rotationMatrix = Matrix4()
        rotationMatrix.extractRotation(matrixWorld)
        var normal = Vector3(0, 0, 1)
        normal.applyMatrix4(rotationMatrix)
        var view = Vector3()
        view.subVectors(reflectorWorldPosition, cameraWorldPosition)
        if view.dot(normal) > 0 { return }
        view.reflect(normal)
        view.negate()
        view.add(reflectorWorldPosition)
        rotationMatrix.extractRotation(camera.matrixWorld)
        var lookAtPosition = Vector3(0, 0, -1)
        lookAtPosition.applyMatrix4(rotationMatrix)
        lookAtPosition.add(cameraWorldPosition)
        var target = Vector3()
        target.subVectors(reflectorWorldPosition, lookAtPosition)
        target.reflect(normal)
        target.negate()
        target.add(reflectorWorldPosition)
        virtualCamera.position.copy(view)
        virtualCamera.up.set(0, 1, 0)
        virtualCamera.up.applyMatrix4(rotationMatrix)
        virtualCamera.up.reflect(normal)
        virtualCamera.lookAt(target)
        if let perspective = camera as? PerspectiveCamera {
            virtualCamera.far = perspective.far
            virtualCamera.near = perspective.near
        }
        virtualCamera.updateMatrixWorld()
        virtualCamera.projectionMatrix.copy(camera.projectionMatrix)
        virtualCamera.projectionMatrixInverse.copy(camera.projectionMatrixInverse)

        textureMatrix.set(
            0.5,
            0.0,
            0.0,
            0.5,
            0.0,
            0.5,
            0.0,
            0.5,
            0.0,
            0.0,
            0.5,
            0.5,
            0.0,
            0.0,
            0.0,
            1.0,
        )
        textureMatrix.multiply(virtualCamera.projectionMatrix)
        textureMatrix.multiply(virtualCamera.matrixWorldInverse)
        textureMatrix.multiply(matrixWorld)
        materialValue.uniforms["textureMatrix"]?.value = textureMatrix
        let currentRenderTarget = renderer.renderTarget
        renderer.setRenderTarget(renderTarget)
        renderer.render(scene, virtualCamera)
        renderer.setRenderTarget(currentRenderTarget)
    }

    public static let defaultVertexShader = """
        uniform mat4 textureMatrix;
        varying vec4 vUv;
        void main() {
            vUv = textureMatrix * vec4( position, 1.0 );
            gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );
        }
        """

    public static let defaultFragmentShader = """
        uniform vec3 color;
        uniform sampler2D tDiffuse;
        uniform float opacity;
        uniform float fresnelCoe;
        uniform vec2 resolution;
        varying vec4 vUv;
        void main() {
            vec2 uv = vUv.xy / vUv.w;
            vec4 base = texture2D( tDiffuse, uv );
            float r = mix( 1.0 - 2.0 * ( 1.0 - base.r ) * ( 1.0 - color.r ), 2.0 * base.r * color.r, step( 0.5, base.r ) );
            float g = mix( 1.0 - 2.0 * ( 1.0 - base.g ) * ( 1.0 - color.g ), 2.0 * base.g * color.g, step( 0.5, base.g ) );
            float b = mix( 1.0 - 2.0 * ( 1.0 - base.b ) * ( 1.0 - color.b ), 2.0 * base.b * color.b, step( 0.5, base.b ) );
            gl_FragColor = vec4( r, g, b, opacity * fresnelCoe );
            #include <tonemapping_fragment>
            #include <colorspace_fragment>
        }
        """
}
