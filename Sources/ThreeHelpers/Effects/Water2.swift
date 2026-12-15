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

/// A dual reflection and refraction water surface with flowing normal maps.
///
/// ```js
/// const water = new Water2( geometry, { color: 0xffffff, textureWidth: 512, textureHeight: 512 } );
/// scene.add( water );
/// ```
///
/// ```swift
/// let water = Water2(geometry: PlaneGeometry(10, 10), options: .init(textureWidth: 512, textureHeight: 512))
/// scene.add(water)
/// ```
@MainActor
public final class Water2: Mesh {
    /// Configuration options for dual-pass water.
    @ThreeMemberwiseInit
    public struct Options: Sendable {
        @ThreeInit(default: Color(0xffffff))
        public var color: Color
        @ThreeInit(default: 512)
        public var textureWidth: Int
        @ThreeInit(default: 512)
        public var textureHeight: Int
        @ThreeInit(default: 0)
        public var clipBias: CGFloat
        @ThreeInit(default: Vector2(1, 0))
        public var flowDirection: Vector2
        @ThreeInit(default: 0.03)
        public var flowSpeed: CGFloat
        @ThreeInit(default: 0.02)
        public var reflectivity: CGFloat
        @ThreeInit(default: 1)
        public var scale: CGFloat
        @ThreeInit(default: nil)
        public var normalMap0: Texture?
        @ThreeInit(default: nil)
        public var normalMap1: Texture?
    }

    /// Whether this object is water.
    public let isWater: Bool = true

    private let reflector: Reflector
    private let refractor: Refractor
    private var textureMatrix = Matrix4()
    private let materialValue: ShaderMaterial
    private let flowSpeed: CGFloat
    private let cycle: CGFloat = 0.15
    private var lastTime: CGFloat = 0

    public init(geometry: BufferGeometry, options: Options = Options()) {
        reflector = Reflector(
            geometry: geometry,
            options: .init(
                textureWidth: options.textureWidth,
                textureHeight: options.textureHeight,
                clipBias: options.clipBias,
            ),
        )
        refractor = Refractor(
            geometry: geometry,
            options: .init(
                textureWidth: options.textureWidth,
                textureHeight: options.textureHeight,
                clipBias: options.clipBias,
            ),
        )
        flowSpeed = options.flowSpeed
        let normal0 = options.normalMap0 ?? Texture()
        let normal1 = options.normalMap1 ?? Texture()
        normal0.wrapS = RepeatWrapping
        normal0.wrapT = RepeatWrapping
        normal1.wrapS = RepeatWrapping
        normal1.wrapT = RepeatWrapping
        var config = Vector4()
        config.x = 0
        config.y = cycle * 0.5
        config.z = cycle * 0.5
        config.w = options.scale
        materialValue = ShaderMaterial(
            parameters: .init(
                name: "WaterShader",
                defines: [:],
                uniforms: [
                    "color": Uniform(options.color),
                    "reflectivity": Uniform(options.reflectivity),
                    "tReflectionMap": Uniform(reflector.getRenderTarget()?.texture ?? Texture()),
                    "tRefractionMap": Uniform(refractor.getRenderTarget()?.texture ?? Texture()),
                    "tNormalMap0": Uniform(normal0),
                    "tNormalMap1": Uniform(normal1),
                    "textureMatrix": Uniform(textureMatrix),
                    "config": Uniform(config),
                    "flowDirection": Uniform(options.flowDirection),
                ],
                vertexShader: Water2.defaultVertexShader,
                fragmentShader: Water2.defaultFragmentShader,
            )
        )
        super.init()
        self.geometry = geometry
        material = materialValue
        materialValue.transparent = true
        type = "Water2"
        reflector.matrixAutoUpdate = false
        refractor.matrixAutoUpdate = false
        onBeforeRender = { [weak self] rendererValue, sceneValue, cameraValue, _, _, _ in
            guard let self,
                let renderer = rendererValue as? MetalRenderer,
                let scene = sceneValue as? Scene,
                let camera = cameraValue as? Camera
            else { return }
            self.renderWater2(renderer: renderer, scene: scene, camera: camera)
        }
    }

    public required init() {
        let geometry = PlaneGeometry(1, 1)
        reflector = Reflector(geometry: PlaneGeometry(1, 1))
        refractor = Refractor(geometry: PlaneGeometry(1, 1))
        flowSpeed = 0.03
        var config = Vector4()
        config.y = cycle * 0.5
        config.z = cycle * 0.5
        config.w = 1
        materialValue = ShaderMaterial(
            parameters: .init(
                name: "WaterShader",
                defines: [:],
                uniforms: [
                    "color": Uniform(Color(0xffffff)),
                    "reflectivity": Uniform(CGFloat(0.02)),
                    "tReflectionMap": Uniform(reflector.getRenderTarget()?.texture ?? Texture()),
                    "tRefractionMap": Uniform(refractor.getRenderTarget()?.texture ?? Texture()),
                    "tNormalMap0": Uniform(Texture()),
                    "tNormalMap1": Uniform(Texture()),
                    "textureMatrix": Uniform(textureMatrix),
                    "config": Uniform(config),
                    "flowDirection": Uniform(Vector2(1, 0)),
                ],
                vertexShader: Water2.defaultVertexShader,
                fragmentShader: Water2.defaultFragmentShader,
            )
        )
        super.init()
        self.geometry = geometry
        material = materialValue
        materialValue.transparent = true
        type = "Water2"
        onBeforeRender = { [weak self] rendererValue, sceneValue, cameraValue, _, _, _ in
            guard let self,
                let renderer = rendererValue as? MetalRenderer,
                let scene = sceneValue as? Scene,
                let camera = cameraValue as? Camera
            else { return }
            self.renderWater2(renderer: renderer, scene: scene, camera: camera)
        }
    }

    /// Releases reflection and refraction resources.
    public override func dispose() {
        reflector.dispose()
        refractor.dispose()
        materialValue.dispose()
    }

    private func renderWater2(renderer: MetalRenderer, scene: Scene, camera: Camera) {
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
        textureMatrix.multiply(camera.projectionMatrix)
        textureMatrix.multiply(camera.matrixWorldInverse)
        textureMatrix.multiply(matrixWorld)
        materialValue.uniforms["textureMatrix"]?.value = textureMatrix
        if let config = materialValue.uniforms["config"]?.value as? Vector4 {
            var updated = config
            updated.x += flowSpeed / 60
            updated.y = updated.x + cycle * 0.5
            if updated.x >= cycle {
                updated.x = 0
                updated.y = cycle * 0.5
            } else if updated.y >= cycle {
                updated.y -= cycle
            }
            materialValue.uniforms["config"]?.value = updated
        }
        visible = false
        reflector.matrixWorld.copy(matrixWorld)
        refractor.matrixWorld.copy(matrixWorld)
        reflector.onBeforeRender?(renderer, scene, camera, nil, nil, nil)
        refractor.onBeforeRender?(renderer, scene, camera, nil, nil, nil)
        visible = true
    }

    /// The default vertex shader source.
    public static let defaultVertexShader = """
        uniform mat4 textureMatrix;
        varying vec4 vCoord;
        varying vec2 vUv;
        varying vec3 vToEye;
        void main() {
            vUv = uv;
            vCoord = textureMatrix * vec4( position, 1.0 );
            vec4 worldPosition = modelMatrix * vec4( position, 1.0 );
            vToEye = cameraPosition - worldPosition.xyz;
            vec4 mvPosition = viewMatrix * worldPosition;
            gl_Position = projectionMatrix * mvPosition;
        }
        """

    /// The default fragment shader source.
    public static let defaultFragmentShader = """
        uniform vec3 color;
        uniform float reflectivity;
        uniform sampler2D tReflectionMap;
        uniform sampler2D tRefractionMap;
        uniform sampler2D tNormalMap0;
        uniform sampler2D tNormalMap1;
        uniform vec4 config;
        uniform vec2 flowDirection;
        varying vec4 vCoord;
        varying vec2 vUv;
        varying vec3 vToEye;
        void main() {
            vec4 n0 = texture2D( tNormalMap0, vUv + flowDirection * config.x + vec2( 0.0, config.y ) );
            vec4 n1 = texture2D( tNormalMap1, vUv - flowDirection * config.y + vec2( config.z, 0.0 ) );
            vec3 normal = normalize( ( n0.rgb + n1.rgb ) * 2.0 - 2.0 );
            vec2 distortion = normal.xy * 0.05 * config.w;
            vec2 uv = vCoord.xy / vCoord.w;
            vec3 reflection = texture2D( tReflectionMap, uv + distortion ).rgb;
            vec3 refraction = texture2D( tRefractionMap, uv - distortion ).rgb;
            vec3 outgoing = mix( refraction, reflection, reflectivity ) * color;
            gl_FragColor = vec4( outgoing, 1.0 );
            #include <tonemapping_fragment>
            #include <colorspace_fragment>
        }
        """
}
