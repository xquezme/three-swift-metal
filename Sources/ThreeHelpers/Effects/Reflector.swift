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

/// A flat reflective surface that renders a mirrored view of the scene.
///
/// ```js
/// const reflector = new Reflector( new THREE.PlaneGeometry( 100, 100 ), { clipBias: 0.003 } );
/// scene.add( reflector );
/// ```
///
/// ```swift
/// let reflector = Reflector(geometry: PlaneGeometry(100, 100), options: .init(clipBias: 0.003))
/// scene.add(reflector)
/// ```
@MainActor
public final class Reflector: Mesh {
    /// Configuration options for a reflector.
    @ThreeMemberwiseInit
    public struct Options: Sendable {
        /// The tint color blended over the reflection. Defaults to `0x7F7F7F`.
        @ThreeInit(default: Color(0x7F7F7F))
        public var color: Color
        /// The reflection texture width. Defaults to `512`.
        @ThreeInit(default: 512)
        public var textureWidth: Int
        /// The reflection texture height. Defaults to `512`.
        @ThreeInit(default: 512)
        public var textureHeight: Int
        /// The clip-plane bias. Defaults to `0`.
        @ThreeInit(default: 0)
        public var clipBias: CGFloat
        /// The shader used to project the reflection. Defaults to `ReflectorShader()`.
        @ThreeInit(default: nil)
        public var shader: ReflectorShader?
        /// The requested MSAA sample count. Defaults to `4`.
        @ThreeInit(default: 4)
        public var multisample: Int
    }

    /// Whether to update the reflection even when the reflector faces away.
    public var forceUpdate: Bool = false
    /// Whether this object is a reflector.
    public let isReflector: Bool = true

    private var renderTarget: MetalRenderTarget?
    private let clipBias: CGFloat
    private var textureMatrix = Matrix4()
    private var reflectionCameras: [ObjectIdentifier: Camera] = [:]
    private let materialValue: ShaderMaterial

    /// Creates a reflector for the given geometry.
    public init(geometry: BufferGeometry, options: Options = Options()) {
        let color = options.color
        clipBias = options.clipBias
        let shader = options.shader ?? ReflectorShader()
        let width = max(1, options.textureWidth)
        let height = max(1, options.textureHeight)
        let target = try? MetalRenderTarget(
            width: width,
            height: height,
            pixelFormat: .rgba16Float,
            depthFormat: .depth32Float,
        )
        renderTarget = target
        var uniforms: [String: Uniform] = [:]
        for (name, uniform) in shader.uniforms {
            uniforms[name] = uniform.clone()
        }
        uniforms["tDiffuse"] = Uniform(target?.texture ?? Texture())
        uniforms["color"] = Uniform(color)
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
        self.material = materialValue
        type = "Reflector"
        onBeforeRender = { [weak self] rendererValue, sceneValue, cameraValue, _, _, _ in
            guard let self,
                let renderer = rendererValue as? MetalRenderer,
                let scene = sceneValue as? Scene,
                let camera = cameraValue as? Camera
            else { return }
            self.updateReflection(renderer: renderer, scene: scene, camera: camera)
        }
    }

    public required init() {
        clipBias = 0
        let shader = ReflectorShader()
        renderTarget = try? MetalRenderTarget(
            width: 512,
            height: 512,
            pixelFormat: .rgba16Float,
            depthFormat: .depth32Float,
        )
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
        type = "Reflector"
        onBeforeRender = { [weak self] rendererValue, sceneValue, cameraValue, _, _, _ in
            guard let self,
                let renderer = rendererValue as? MetalRenderer,
                let scene = sceneValue as? Scene,
                let camera = cameraValue as? Camera
            else { return }
            self.updateReflection(renderer: renderer, scene: scene, camera: camera)
        }
    }

    /// Returns the internal reflection render target.
    public func getRenderTarget() -> MetalRenderTarget? {
        renderTarget
    }

    /// Returns the reflection camera associated with the given scene camera.
    public func getReflectionCamera(_ camera: Camera) -> Camera {
        let key = ObjectIdentifier(camera)
        if let existing = reflectionCameras[key] {
            return existing
        }
        let clone = camera.clone()
        reflectionCameras[key] = clone
        return clone
    }

    /// Releases render target and material resources.
    public override func dispose() {
        renderTarget?.dispose()
        renderTarget = nil
        materialValue.dispose()
    }

    private func updateReflection(renderer: MetalRenderer, scene: Scene, camera: Camera) {
        guard let renderTarget else { return }
        let reflectionCamera = getReflectionCamera(camera)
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
        let isFacingAway = view.dot(normal) > 0
        if isFacingAway && !forceUpdate { return }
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
        reflectionCamera.position.copy(view)
        reflectionCamera.up.set(0, 1, 0)
        reflectionCamera.up.applyMatrix4(rotationMatrix)
        reflectionCamera.up.reflect(normal)
        reflectionCamera.lookAt(target)
        if let perspective = reflectionCamera as? PerspectiveCamera {
            if let camera = camera as? PerspectiveCamera {
                perspective.far = camera.far
            }
        } else if let orthographic = reflectionCamera as? OrthographicCamera {
            if let camera = camera as? OrthographicCamera {
                orthographic.far = camera.far
            }
        }
        reflectionCamera.updateMatrixWorld()
        reflectionCamera.projectionMatrix.copy(camera.projectionMatrix)
        var projectionElements = reflectionCamera.projectionMatrix.elements
        projectionElements[8] *= -1
        projectionElements[12] *= -1
        reflectionCamera.projectionMatrix.elements = projectionElements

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
        textureMatrix.multiply(reflectionCamera.projectionMatrix)
        textureMatrix.multiply(reflectionCamera.matrixWorldInverse)
        textureMatrix.multiply(matrixWorld)
        materialValue.uniforms["textureMatrix"]?.value = textureMatrix

        var reflectorPlane = Plane()
        reflectorPlane.setFromNormalAndCoplanarPoint(normal, reflectorWorldPosition)
        reflectorPlane.applyMatrix4(reflectionCamera.matrixWorldInverse)
        var clipPlane = Vector4(
            reflectorPlane.normal.x,
            reflectorPlane.normal.y,
            reflectorPlane.normal.z,
            reflectorPlane.constant,
        )
        var projectionMatrix = reflectionCamera.projectionMatrix
        var q = Vector4()
        func sign(_ value: CGFloat) -> CGFloat {
            value > 0 ? 1 : (value < 0 ? -1 : 0)
        }
        if reflectionCamera is OrthographicCamera {
            q.x = (sign(clipPlane.x) + projectionMatrix.elements[8]) / projectionMatrix.elements[0]
            q.y = (sign(clipPlane.y) + projectionMatrix.elements[9]) / projectionMatrix.elements[5]
            let cameraFar: CGFloat
            if let orthographicCamera = camera as? OrthographicCamera {
                cameraFar = orthographicCamera.far
            } else if let perspectiveCamera = camera as? PerspectiveCamera {
                cameraFar = perspectiveCamera.far
            } else {
                cameraFar = 2000
            }
            q.z = -cameraFar
            q.w = 1
        } else {
            q.x = (sign(clipPlane.x) + projectionMatrix.elements[8]) / projectionMatrix.elements[0]
            q.y = (sign(clipPlane.y) + projectionMatrix.elements[9]) / projectionMatrix.elements[5]
            q.z = -1
            q.w = (1 + projectionMatrix.elements[10]) / projectionMatrix.elements[14]
        }
        clipPlane.multiplyScalar(2 / clipPlane.dot(q))
        var elements = projectionMatrix.elements
        elements[2] = clipPlane.x
        elements[6] = clipPlane.y
        if reflectionCamera is OrthographicCamera {
            elements[10] = clipPlane.z - clipBias
            elements[14] = clipPlane.w - 1
        } else {
            elements[10] = clipPlane.z + 1 - clipBias
            elements[14] = clipPlane.w
        }
        projectionMatrix.elements = elements
        reflectionCamera.projectionMatrix.copy(projectionMatrix)
        reflectionCamera.projectionMatrixInverse.copy(projectionMatrix)
        reflectionCamera.projectionMatrixInverse.invert()

        visible = false
        let currentRenderTarget = renderer.renderTarget
        renderer.setRenderTarget(renderTarget)
        renderer.render(scene, reflectionCamera)
        renderer.setRenderTarget(currentRenderTarget)
        visible = true
        forceUpdate = false
    }
}

/// The default reflection projection shader for ``Reflector``.
@MainActor
public struct ReflectorShader: Sendable {
    public var name: String
    public var uniforms: [String: Uniform]
    public var vertexShader: String
    public var fragmentShader: String

    public init(
        name: String = "ReflectorShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = ReflectorShader.defaultVertexShader,
        fragmentShader: String = ReflectorShader.defaultFragmentShader,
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
