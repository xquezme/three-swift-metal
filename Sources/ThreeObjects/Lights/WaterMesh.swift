import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeTextures

/// A node-style reflective water mesh with flowing normals and Fresnel scattering.
///
/// ```js
/// const water = new WaterMesh( geometry, { waterNormals: texture, alpha: 1 } );
/// scene.add( water );
/// ```
///
/// ```swift
/// let water = WaterMesh(geometry: PlaneGeometry(10, 10), options: .init(alpha: 1))
/// scene.add(water)
/// ```
@MainActor
public final class WaterMesh: Mesh {
    /// Configuration options for the node-style water mesh.
    @ThreeMemberwiseInit
    public struct Options: Sendable {
        @ThreeInit(default: 0.5)
        public var resolutionScale: CGFloat
        @ThreeInit(default: nil)
        public var waterNormals: Texture?
        @ThreeInit(default: 1)
        public var alpha: CGFloat
        @ThreeInit(default: 1)
        public var size: CGFloat
        @ThreeInit(default: Color(0xffffff))
        public var sunColor: Color
        @ThreeInit(default: Vector3(0.70707, 0.70707, 0))
        public var sunDirection: Vector3
        @ThreeInit(default: Color(0x7f7f7f))
        public var waterColor: Color
        @ThreeInit(default: 20)
        public var distortionScale: CGFloat
    }

    /// Whether this object is a node-style water mesh.
    public let isWaterMesh: Bool = true
    /// The reflection resolution scale.
    public var resolutionScale: CGFloat
    /// The water normal map texture.
    public var waterNormals: Texture
    /// The water opacity.
    public var alpha: CGFloat {
        get { (material as? ShaderMaterial)?.uniforms["alpha"]?.value as? CGFloat ?? 1 }
        set { (material as? ShaderMaterial)?.uniforms["alpha"]?.value = newValue }
    }
    /// The noise sampling size.
    public var size: CGFloat {
        get { (material as? ShaderMaterial)?.uniforms["size"]?.value as? CGFloat ?? 1 }
        set { (material as? ShaderMaterial)?.uniforms["size"]?.value = newValue }
    }
    /// The sun tint color.
    public var sunColor: Color {
        get { (material as? ShaderMaterial)?.uniforms["sunColor"]?.value as? Color ?? Color(0xffffff) }
        set { (material as? ShaderMaterial)?.uniforms["sunColor"]?.value = newValue }
    }
    /// The sun direction.
    public var sunDirection: Vector3 {
        get {
            (material as? ShaderMaterial)?.uniforms["sunDirection"]?.value as? Vector3 ?? Vector3(0.70707, 0.70707, 0)
        }
        set { (material as? ShaderMaterial)?.uniforms["sunDirection"]?.value = newValue }
    }
    /// The water scatter color.
    public var waterColor: Color {
        get { (material as? ShaderMaterial)?.uniforms["waterColor"]?.value as? Color ?? Color(0x7f7f7f) }
        set { (material as? ShaderMaterial)?.uniforms["waterColor"]?.value = newValue }
    }
    /// The normal distortion scale.
    public var distortionScale: CGFloat {
        get { (material as? ShaderMaterial)?.uniforms["distortionScale"]?.value as? CGFloat ?? 20 }
        set { (material as? ShaderMaterial)?.uniforms["distortionScale"]?.value = newValue }
    }

    public init(geometry: BufferGeometry, options: Options = Options()) {
        resolutionScale = options.resolutionScale
        let normal = options.waterNormals ?? Texture()
        normal.wrapS = RepeatWrapping
        normal.wrapT = RepeatWrapping
        waterNormals = normal
        super.init()
        self.geometry = geometry
        material = ShaderMaterial(
            parameters: .init(
                name: "WaterMeshShader",
                defines: [:],
                uniforms: [
                    "normalSampler": Uniform(normal),
                    "mirrorSampler": Uniform(Texture()),
                    "alpha": Uniform(options.alpha),
                    "time": Uniform(CGFloat(0)),
                    "size": Uniform(options.size),
                    "distortionScale": Uniform(options.distortionScale),
                    "textureMatrix": Uniform(Matrix4()),
                    "sunColor": Uniform(options.sunColor),
                    "sunDirection": Uniform(options.sunDirection),
                    "eye": Uniform(Vector3()),
                    "waterColor": Uniform(options.waterColor),
                ],
                vertexShader: WaterMesh.defaultVertexShader,
                fragmentShader: WaterMesh.defaultFragmentShader,
            )
        )
        material.transparent = true
        type = "WaterMesh"
    }

    public required init() {
        resolutionScale = 0.5
        waterNormals = Texture()
        super.init()
        geometry = PlaneGeometry(1, 1)
        material = ShaderMaterial(
            parameters: .init(
                name: "WaterMeshShader",
                uniforms: [
                    "normalSampler": Uniform(Texture()),
                    "mirrorSampler": Uniform(Texture()),
                    "alpha": Uniform(CGFloat(1)),
                    "time": Uniform(CGFloat(0)),
                    "size": Uniform(CGFloat(1)),
                    "distortionScale": Uniform(CGFloat(20)),
                    "textureMatrix": Uniform(Matrix4()),
                    "sunColor": Uniform(Color(0xffffff)),
                    "sunDirection": Uniform(Vector3(0.70707, 0.70707, 0)),
                    "eye": Uniform(Vector3()),
                    "waterColor": Uniform(Color(0x7f7f7f)),
                ],
                vertexShader: WaterMesh.defaultVertexShader,
                fragmentShader: WaterMesh.defaultFragmentShader,
            )
        )
        material.transparent = true
        type = "WaterMesh"
    }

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
            vec4 noise = texture2D( normalSampler, noiseUv / 103.0 + vec2( time / 17.0, time / 29.0 ) )
                + texture2D( normalSampler, noiseUv / 107.0 - vec2( time / -19.0, time / 31.0 ) );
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
            vec3 albedo = mix( sunColor * diffuseLight * 0.3 + scatter, reflectionSample + specularLight, reflectance );
            gl_FragColor = vec4( albedo, alpha );
            #include <tonemapping_fragment>
            #include <colorspace_fragment>
        }
        """
}
