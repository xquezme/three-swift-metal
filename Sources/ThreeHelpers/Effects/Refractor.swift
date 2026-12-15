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

/// A flat refractive surface that renders the scene through a clipped virtual camera.
///
/// ```js
/// const refractor = new Refractor( new THREE.PlaneGeometry( 100, 100 ), { color: 0xcbcbcb } );
/// scene.add( refractor );
/// ```
///
/// ```swift
/// let refractor = Refractor(geometry: PlaneGeometry(100, 100), options: .init(color: Color(0xcbcbcb)))
/// scene.add(refractor)
/// ```
@MainActor
public final class Refractor: Mesh {
    /// Configuration options for a refractor.
    @ThreeMemberwiseInit
    public struct Options: Sendable {
        /// The tint color blended over the refraction. Defaults to `0x7F7F7F`.
        @ThreeInit(default: Color(0x7F7F7F))
        public var color: Color
        /// The refraction texture width. Defaults to `512`.
        @ThreeInit(default: 512)
        public var textureWidth: Int
        /// The refraction texture height. Defaults to `512`.
        @ThreeInit(default: 512)
        public var textureHeight: Int
        /// The clip-plane bias. Defaults to `0`.
        @ThreeInit(default: 0)
        public var clipBias: CGFloat
        /// The shader used to project the refraction. Defaults to `RefractorShader()`.
        @ThreeInit(default: nil)
        public var shader: RefractorShader?
        /// The requested MSAA sample count. Defaults to `4`.
        @ThreeInit(default: 4)
        public var multisample: Int
    }

    /// Whether this object is a refractor.
    public let isRefractor: Bool = true
    /// The virtual camera used to render the refracted scene.
    public let camera = PerspectiveCamera()

    private var renderTarget: MetalRenderTarget?
    private let clipBias: CGFloat
    private var textureMatrix = Matrix4()
    private let materialValue: ShaderMaterial

    /// Creates a refractor for the given geometry.
    public init(geometry: BufferGeometry, options: Options = Options()) {
        clipBias = options.clipBias
        let width = max(1, options.textureWidth)
        let height = max(1, options.textureHeight)
        let target = try? MetalRenderTarget(
            width: width,
            height: height,
            pixelFormat: .rgba16Float,
            depthFormat: .depth32Float,
        )
        renderTarget = target
        let shader = options.shader ?? RefractorShader()
        var uniforms: [String: Uniform] = [:]
        for (name, uniform) in shader.uniforms {
            uniforms[name] = uniform.clone()
        }
        uniforms["tDiffuse"] = Uniform(target?.texture ?? Texture())
        uniforms["color"] = Uniform(options.color)
        uniforms["textureMatrix"] = Uniform(textureMatrix)
        materialValue = ShaderMaterial(
            parameters: .init(
                name: shader.name,
                uniforms: uniforms,
                vertexShader: shader.vertexShader,
                fragmentShader: shader.fragmentShader,
            )
        )
        super.init()
        self.geometry = geometry
        material = materialValue
        materialValue.transparent = true
        camera.matrixAutoUpdate = false
        type = "Refractor"
        onBeforeRender = { [weak self] rendererValue, sceneValue, cameraValue, _, _, _ in
            guard let self,
                let renderer = rendererValue as? MetalRenderer,
                let scene = sceneValue as? Scene,
                let camera = cameraValue as? Camera
            else { return }
            self.updateRefraction(renderer: renderer, scene: scene, camera: camera)
        }
    }

    public required init() {
        clipBias = 0
        renderTarget = try? MetalRenderTarget(
            width: 512,
            height: 512,
            pixelFormat: .rgba16Float,
            depthFormat: .depth32Float,
        )
        let shader = RefractorShader()
        var uniforms = shader.uniforms
        uniforms["tDiffuse"] = Uniform(renderTarget?.texture ?? Texture())
        uniforms["color"] = Uniform(Color(0x7F7F7F))
        uniforms["textureMatrix"] = Uniform(textureMatrix)
        materialValue = ShaderMaterial(
            parameters: .init(
                name: shader.name,
                uniforms: uniforms,
                vertexShader: shader.vertexShader,
                fragmentShader: shader.fragmentShader,
            )
        )
        super.init()
        material = materialValue
        materialValue.transparent = true
        camera.matrixAutoUpdate = false
        type = "Refractor"
        onBeforeRender = { [weak self] rendererValue, sceneValue, cameraValue, _, _, _ in
            guard let self,
                let renderer = rendererValue as? MetalRenderer,
                let scene = sceneValue as? Scene,
                let camera = cameraValue as? Camera
            else { return }
            self.updateRefraction(renderer: renderer, scene: scene, camera: camera)
        }
    }

    /// Returns the internal refraction render target.
    public func getRenderTarget() -> MetalRenderTarget? {
        renderTarget
    }

    /// Releases render target and material resources.
    public override func dispose() {
        renderTarget?.dispose()
        renderTarget = nil
        materialValue.dispose()
    }

    private func updateRefraction(renderer: MetalRenderer, scene: Scene, camera: Camera) {
        guard let renderTarget else { return }
        if camera.userData["refractor"] as? Bool == true { return }
        var refractorWorldPosition = Vector3()
        refractorWorldPosition.setFromMatrixPosition(matrixWorld)
        var cameraWorldPosition = Vector3()
        cameraWorldPosition.setFromMatrixPosition(camera.matrixWorld)
        var view = Vector3()
        view.subVectors(refractorWorldPosition, cameraWorldPosition)
        var rotationMatrix = Matrix4()
        rotationMatrix.extractRotation(matrixWorld)
        var normal = Vector3(0, 0, 1)
        normal.applyMatrix4(rotationMatrix)
        if !(view.dot(normal) < 0) { return }

        var position = Vector3()
        var quaternion = Quaternion()
        var scale = Vector3()
        matrixWorld.decompose(&position, &quaternion, &scale)
        normal = Vector3(0, 0, 1)
        normal.applyQuaternion(quaternion)
        normal.normalize()
        normal.negate()
        var refractorPlane = Plane()
        refractorPlane.setFromNormalAndCoplanarPoint(normal, position)

        let virtualCamera = self.camera
        virtualCamera.userData["refractor"] = true
        virtualCamera.matrixWorld.copy(camera.matrixWorld)
        virtualCamera.matrixWorldInverse.copy(virtualCamera.matrixWorld)
        virtualCamera.matrixWorldInverse.invert()
        virtualCamera.projectionMatrix.copy(camera.projectionMatrix)
        if let perspective = camera as? PerspectiveCamera {
            virtualCamera.far = perspective.far
        }

        var clipPlane = Plane()
        clipPlane.copy(refractorPlane)
        clipPlane.applyMatrix4(virtualCamera.matrixWorldInverse)
        var clipVector = Vector4(
            clipPlane.normal.x,
            clipPlane.normal.y,
            clipPlane.normal.z,
            clipPlane.constant,
        )
        var projectionMatrix = virtualCamera.projectionMatrix
        var q = Vector4()
        func sign(_ value: CGFloat) -> CGFloat {
            value > 0 ? 1 : (value < 0 ? -1 : 0)
        }
        q.x = (sign(clipVector.x) + projectionMatrix.elements[8]) / projectionMatrix.elements[0]
        q.y = (sign(clipVector.y) + projectionMatrix.elements[9]) / projectionMatrix.elements[5]
        q.z = -1
        q.w = (1 + projectionMatrix.elements[10]) / projectionMatrix.elements[14]
        clipVector.multiplyScalar(2 / clipVector.dot(q))
        var elements = projectionMatrix.elements
        elements[2] = clipVector.x
        elements[6] = clipVector.y
        elements[10] = clipVector.z + 1 - clipBias
        elements[14] = clipVector.w
        projectionMatrix.elements = elements
        virtualCamera.projectionMatrix.copy(projectionMatrix)
        virtualCamera.projectionMatrixInverse.copy(projectionMatrix)
        virtualCamera.projectionMatrixInverse.invert()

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

        visible = false
        let currentRenderTarget = renderer.renderTarget
        renderer.setRenderTarget(renderTarget)
        renderer.render(scene, virtualCamera)
        renderer.setRenderTarget(currentRenderTarget)
        visible = true
    }
}

/// The default refraction projection shader for ``Refractor``.
@MainActor
public struct RefractorShader: Sendable {
    public var name: String
    public var uniforms: [String: Uniform]
    public var vertexShader: String
    public var fragmentShader: String

    public init(
        name: String = "RefractorShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = RefractorShader.defaultVertexShader,
        fragmentShader: String = RefractorShader.defaultFragmentShader,
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "color": Uniform(Color()),
                "tDiffuse": Uniform(Texture()),
                "textureMatrix": Uniform(Matrix4()),
            ]
        self.vertexShader = vertexShader
        self.fragmentShader = fragmentShader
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
        varying vec4 vUv;
        void main() {
            vec2 projected = vUv.xy / vUv.w;
            vec4 base = texture2D(tDiffuse, projected);
            float r = mix(1.0 - 2.0 * (1.0 - base.r) * (1.0 - color.r), 2.0 * base.r * color.r, step(0.5, base.r));
            float g = mix(1.0 - 2.0 * (1.0 - base.g) * (1.0 - color.g), 2.0 * base.g * color.g, step(0.5, base.g));
            float b = mix(1.0 - 2.0 * (1.0 - base.b) * (1.0 - color.b), 2.0 * base.b * color.b, step(0.5, base.b));
            gl_FragColor = vec4(r, g, b, 1.0);
            #include <tonemapping_fragment>
            #include <colorspace_fragment>
        }
        """
}
