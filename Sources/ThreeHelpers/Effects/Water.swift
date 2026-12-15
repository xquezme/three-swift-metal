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

/// A reflective water surface with animated normal distortion and Fresnel mixing.
///
/// ```js
/// const water = new Water( new THREE.PlaneGeometry( 100, 100 ), { textureWidth: 512, textureHeight: 512 } );
/// scene.add( water );
/// ```
///
/// ```swift
/// let water = Water(geometry: PlaneGeometry(100, 100), options: .init(textureWidth: 512, textureHeight: 512))
/// scene.add(water)
/// ```
@MainActor
public final class Water: Mesh {
    /// Configuration options for water.
    @ThreeMemberwiseInit
    public struct Options: Sendable {
        @ThreeInit(default: 512)
        public var textureWidth: Int
        @ThreeInit(default: 512)
        public var textureHeight: Int
        @ThreeInit(default: 0)
        public var clipBias: CGFloat
        @ThreeInit(default: 1)
        public var alpha: CGFloat
        @ThreeInit(default: 0)
        public var time: CGFloat
        @ThreeInit(default: nil)
        public var waterNormals: Texture?
        @ThreeInit(default: Vector3(0.70707, 0.70707, 0))
        public var sunDirection: Vector3
        @ThreeInit(default: Color(0xffffff))
        public var sunColor: Color
        @ThreeInit(default: Color(0x7F7F7F))
        public var waterColor: Color
        @ThreeInit(default: Vector3(0, 0, 0))
        public var eye: Vector3
        @ThreeInit(default: 20)
        public var distortionScale: CGFloat
        @ThreeInit(default: FrontSide)
        public var side: Side
    }

    /// Whether this object is water.
    public let isWater: Bool = true

    private var renderTarget: MetalRenderTarget?
    private let clipBias: CGFloat
    private var textureMatrix = Matrix4()
    private let mirrorCamera = PerspectiveCamera()
    private let materialValue: ShaderMaterial
    private let eyeUniform: Vector3
    private let optionsTime: CGFloat

    /// Creates water for the given geometry.
    public init(geometry: BufferGeometry, options: Options = Options()) {
        clipBias = options.clipBias
        optionsTime = options.time
        eyeUniform = options.eye.clone()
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
                name: "MirrorShader",
                defines: [:],
                uniforms: [
                    "normalSampler": Uniform(options.waterNormals ?? Texture()),
                    "mirrorSampler": Uniform(target?.texture ?? Texture()),
                    "alpha": Uniform(options.alpha),
                    "time": Uniform(options.time),
                    "size": Uniform(CGFloat(1)),
                    "distortionScale": Uniform(options.distortionScale),
                    "textureMatrix": Uniform(textureMatrix),
                    "sunColor": Uniform(options.sunColor),
                    "sunDirection": Uniform(options.sunDirection),
                    "eye": Uniform(options.eye),
                    "waterColor": Uniform(options.waterColor),
                ],
                vertexShader: Water.defaultVertexShader,
                fragmentShader: Water.defaultFragmentShader,
            )
        )
        super.init()
        self.geometry = geometry
        material = materialValue
        materialValue.side = options.side
        type = "Water"
        onBeforeRender = { [weak self] rendererValue, sceneValue, cameraValue, _, _, _ in
            guard let self,
                let renderer = rendererValue as? MetalRenderer,
                let scene = sceneValue as? Scene,
                let camera = cameraValue as? Camera
            else { return }
            self.updateWater(renderer: renderer, scene: scene, camera: camera)
        }
    }

    public required init() {
        clipBias = 0
        optionsTime = 0
        eyeUniform = Vector3()
        renderTarget = try? MetalRenderTarget(
            width: 512,
            height: 512,
            pixelFormat: .rgba16Float,
            depthFormat: .depth32Float,
        )
        materialValue = ShaderMaterial(
            parameters: .init(
                name: "MirrorShader",
                defines: [:],
                uniforms: [
                    "normalSampler": Uniform(Texture()),
                    "mirrorSampler": Uniform(renderTarget?.texture ?? Texture()),
                    "alpha": Uniform(CGFloat(1)),
                    "time": Uniform(CGFloat(0)),
                    "size": Uniform(CGFloat(1)),
                    "distortionScale": Uniform(CGFloat(20)),
                    "textureMatrix": Uniform(textureMatrix),
                    "sunColor": Uniform(Color(0xffffff)),
                    "sunDirection": Uniform(Vector3(0.70707, 0.70707, 0)),
                    "eye": Uniform(Vector3()),
                    "waterColor": Uniform(Color(0x7F7F7F)),
                ],
                vertexShader: Water.defaultVertexShader,
                fragmentShader: Water.defaultFragmentShader,
            )
        )
        super.init()
        material = materialValue
        type = "Water"
        onBeforeRender = { [weak self] rendererValue, sceneValue, cameraValue, _, _, _ in
            guard let self,
                let renderer = rendererValue as? MetalRenderer,
                let scene = sceneValue as? Scene,
                let camera = cameraValue as? Camera
            else { return }
            self.updateWater(renderer: renderer, scene: scene, camera: camera)
        }
    }

    /// Returns the internal reflection render target.
    public func getRenderTarget() -> MetalRenderTarget? {
        renderTarget
    }

    /// Advances the water time uniform.
    public func setTime(_ time: CGFloat) {
        materialValue.uniforms["time"]?.value = time
    }

    /// Releases render target and material resources.
    public override func dispose() {
        renderTarget?.dispose()
        renderTarget = nil
        materialValue.dispose()
    }

    private func updateWater(renderer: MetalRenderer, scene: Scene, camera: Camera) {
        guard let renderTarget else { return }
        var mirrorWorldPosition = Vector3()
        mirrorWorldPosition.setFromMatrixPosition(matrixWorld)
        var cameraWorldPosition = Vector3()
        cameraWorldPosition.setFromMatrixPosition(camera.matrixWorld)
        var rotationMatrix = Matrix4()
        rotationMatrix.extractRotation(matrixWorld)
        var normal = Vector3(0, 0, 1)
        normal.applyMatrix4(rotationMatrix)
        var view = Vector3()
        view.subVectors(mirrorWorldPosition, cameraWorldPosition)
        if view.dot(normal) > 0 { return }
        view.reflect(normal)
        view.negate()
        view.add(mirrorWorldPosition)
        rotationMatrix.extractRotation(camera.matrixWorld)
        var lookAtPosition = Vector3(0, 0, -1)
        lookAtPosition.applyMatrix4(rotationMatrix)
        lookAtPosition.add(cameraWorldPosition)
        var target = Vector3()
        target.subVectors(mirrorWorldPosition, lookAtPosition)
        target.reflect(normal)
        target.negate()
        target.add(mirrorWorldPosition)
        mirrorCamera.position.copy(view)
        mirrorCamera.up.set(0, 1, 0)
        mirrorCamera.up.applyMatrix4(rotationMatrix)
        mirrorCamera.up.reflect(normal)
        mirrorCamera.lookAt(target)
        if let perspective = camera as? PerspectiveCamera {
            mirrorCamera.far = perspective.far
        }
        mirrorCamera.updateMatrixWorld()
        mirrorCamera.projectionMatrix.copy(camera.projectionMatrix)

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
        textureMatrix.multiply(mirrorCamera.projectionMatrix)
        textureMatrix.multiply(mirrorCamera.matrixWorldInverse)
        materialValue.uniforms["textureMatrix"]?.value = textureMatrix

        var mirrorPlane = Plane()
        mirrorPlane.setFromNormalAndCoplanarPoint(normal, mirrorWorldPosition)
        mirrorPlane.applyMatrix4(mirrorCamera.matrixWorldInverse)
        var clipPlane = Vector4(
            mirrorPlane.normal.x,
            mirrorPlane.normal.y,
            mirrorPlane.normal.z,
            mirrorPlane.constant,
        )
        var projectionMatrix = mirrorCamera.projectionMatrix
        var q = Vector4()
        func sign(_ value: CGFloat) -> CGFloat {
            value > 0 ? 1 : (value < 0 ? -1 : 0)
        }
        q.x = (sign(clipPlane.x) + projectionMatrix.elements[8]) / projectionMatrix.elements[0]
        q.y = (sign(clipPlane.y) + projectionMatrix.elements[9]) / projectionMatrix.elements[5]
        q.z = -1
        q.w = (1 + projectionMatrix.elements[10]) / projectionMatrix.elements[14]
        clipPlane.multiplyScalar(2 / clipPlane.dot(q))
        var elements = projectionMatrix.elements
        elements[2] = clipPlane.x
        elements[6] = clipPlane.y
        elements[10] = clipPlane.z + 1 - clipBias
        elements[14] = clipPlane.w
        projectionMatrix.elements = elements
        mirrorCamera.projectionMatrix.copy(projectionMatrix)
        mirrorCamera.projectionMatrixInverse.copy(projectionMatrix)
        mirrorCamera.projectionMatrixInverse.invert()

        var eyePosition = Vector3()
        eyePosition.setFromMatrixPosition(camera.matrixWorld)
        materialValue.uniforms["eye"]?.value = eyePosition
        materialValue.uniforms["time"]?.value = optionsTime

        visible = false
        let currentRenderTarget = renderer.renderTarget
        renderer.setRenderTarget(renderTarget)
        renderer.render(scene, mirrorCamera)
        renderer.setRenderTarget(currentRenderTarget)
        visible = true
    }

    /// The default water vertex shader source.
    public static let defaultVertexShader = """
        uniform mat4 textureMatrix;
        uniform float time;
        varying vec4 mirrorCoord;
        varying vec4 worldPosition;
        void main() {
            worldPosition = modelMatrix * vec4( position, 1.0 );
            mirrorCoord = textureMatrix * worldPosition;
            gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );
        }
        """

    /// The default water fragment shader source.
    public static let defaultFragmentShader = """
        uniform sampler2D mirrorSampler;
        uniform float alpha;
        uniform float time;
        uniform float size;
        uniform float distortionScale;
        uniform sampler2D normalSampler;
        uniform vec3 sunColor;
        uniform vec3 sunDirection;
        uniform vec3 eye;
        uniform vec3 waterColor;
        varying vec4 mirrorCoord;
        varying vec4 worldPosition;
        void main() {
            vec2 noiseUv = worldPosition.xz * size;
            vec2 uv0 = ( noiseUv / 103.0 ) + vec2( time / 17.0, time / 29.0 );
            vec2 uv1 = noiseUv / 107.0 - vec2( time / -19.0, time / 31.0 );
            vec2 uv2 = noiseUv / vec2( 8907.0, 9803.0 ) + vec2( time / 101.0, time / 97.0 );
            vec2 uv3 = noiseUv / vec2( 1091.0, 1027.0 ) - vec2( time / 109.0, time / -113.0 );
            vec4 noise = texture2D( normalSampler, uv0 ) + texture2D( normalSampler, uv1 )
                + texture2D( normalSampler, uv2 ) + texture2D( normalSampler, uv3 );
            noise = noise * 0.5 - 1.0;
            vec3 surfaceNormal = normalize( noise.xzy * vec3( 1.5, 1.0, 1.5 ) );
            vec3 worldToEye = eye - worldPosition.xyz;
            vec3 eyeDirection = normalize( worldToEye );
            vec3 incident = -sunDirection;
            vec3 reflected = incident - 2.0 * dot( incident, surfaceNormal ) * surfaceNormal;
            vec3 reflection = normalize( reflected );
            float direction = max( 0.0, dot( eyeDirection, reflection ) );
            vec3 specularLight = pow( direction, 100.0 ) * sunColor * 2.0;
            vec3 diffuseLight = max( dot( sunDirection, surfaceNormal ), 0.0 ) * sunColor * 0.5;
            float distance = length( worldToEye );
            vec2 distortion = surfaceNormal.xz * ( 0.001 + 1.0 / distance ) * distortionScale;
            vec3 reflectionSample = vec3( texture2D( mirrorSampler, mirrorCoord.xy / mirrorCoord.w + distortion ) );
            float theta = max( dot( eyeDirection, surfaceNormal ), 0.0 );
            float rf0 = 0.02;
            float reflectance = rf0 + ( 1.0 - rf0 ) * pow( 1.0 - theta, 5.0 );
            vec3 scatter = max( 0.0, dot( surfaceNormal, eyeDirection ) ) * waterColor;
            vec3 albedo = mix( ( sunColor * diffuseLight * 0.3 + scatter ), reflectionSample + specularLight, reflectance );
            gl_FragColor = vec4( albedo, alpha );
            #include <tonemapping_fragment>
            #include <colorspace_fragment>
        }
        """
}
