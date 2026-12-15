import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeTextures

/// A node-style dual-flow water mesh with two animated normal maps.
///
/// ```js
/// const water = new WaterMesh( geometry, { normalMap0, normalMap1, flowSpeed: 0.03 } );
/// scene.add( water );
/// ```
///
/// ```swift
/// let water = Water2Mesh(geometry: PlaneGeometry(10, 10), options: .init(flowSpeed: 0.03))
/// scene.add(water)
/// ```
@MainActor
public final class Water2Mesh: Mesh {
    /// Configuration options for the dual-flow water mesh.
    @ThreeMemberwiseInit
    public struct Options: Sendable {
        @ThreeInit(default: nil)
        public var normalMap0: Texture?
        @ThreeInit(default: nil)
        public var normalMap1: Texture?
        @ThreeInit(default: nil)
        public var flowMap: Texture?
        @ThreeInit(default: Color(0xffffff))
        public var color: Color
        @ThreeInit(default: Vector2(1, 0))
        public var flowDirection: Vector2
        @ThreeInit(default: 0.03)
        public var flowSpeed: CGFloat
        @ThreeInit(default: 0.02)
        public var reflectivity: CGFloat
        @ThreeInit(default: 1)
        public var scale: CGFloat
    }

    /// Whether this object is a water mesh.
    public let isWater: Bool = true
    /// The first normal map.
    public var normalMap0: Texture
    /// The second normal map.
    public var normalMap1: Texture
    /// The optional flow map.
    public var flowMap: Texture?
    /// The flow speed.
    public var flowSpeed: CGFloat
    /// The water color.
    public var color: Color {
        get { (material as? ShaderMaterial)?.uniforms["color"]?.value as? Color ?? Color(0xffffff) }
        set { (material as? ShaderMaterial)?.uniforms["color"]?.value = newValue }
    }
    /// The flow direction.
    public var flowDirection: Vector2 {
        get { (material as? ShaderMaterial)?.uniforms["flowDirection"]?.value as? Vector2 ?? Vector2(1, 0) }
        set { (material as? ShaderMaterial)?.uniforms["flowDirection"]?.value = newValue }
    }
    /// The reflection mixing factor.
    public var reflectivity: CGFloat {
        get { (material as? ShaderMaterial)?.uniforms["reflectivity"]?.value as? CGFloat ?? 0.02 }
        set { (material as? ShaderMaterial)?.uniforms["reflectivity"]?.value = newValue }
    }
    /// The normal map scale.
    public var normalScale: CGFloat {
        get { (material as? ShaderMaterial)?.uniforms["scale"]?.value as? CGFloat ?? 1 }
        set { (material as? ShaderMaterial)?.uniforms["scale"]?.value = newValue }
    }

    public init(geometry: BufferGeometry, options: Options = Options()) {
        let map0 = options.normalMap0 ?? Texture()
        let map1 = options.normalMap1 ?? Texture()
        map0.wrapS = RepeatWrapping
        map0.wrapT = RepeatWrapping
        map1.wrapS = RepeatWrapping
        map1.wrapT = RepeatWrapping
        normalMap0 = map0
        normalMap1 = map1
        flowMap = options.flowMap
        flowSpeed = options.flowSpeed
        super.init()
        self.geometry = geometry
        material = ShaderMaterial(
            parameters: .init(
                name: "Water2MeshShader",
                defines: [:],
                uniforms: [
                    "color": Uniform(options.color),
                    "flowDirection": Uniform(options.flowDirection),
                    "flowSpeed": Uniform(options.flowSpeed),
                    "reflectivity": Uniform(options.reflectivity),
                    "scale": Uniform(options.scale),
                    "flowConfig": Uniform(Vector3()),
                    "normalMap0": Uniform(map0),
                    "normalMap1": Uniform(map1),
                    "time": Uniform(CGFloat(0)),
                ],
                vertexShader: Water2Mesh.defaultVertexShader,
                fragmentShader: Water2Mesh.defaultFragmentShader,
            )
        )
        material.transparent = true
        type = "Water2Mesh"
    }

    public required init() {
        normalMap0 = Texture()
        normalMap1 = Texture()
        flowMap = nil
        flowSpeed = 0.03
        super.init()
        geometry = PlaneGeometry(1, 1)
        material = ShaderMaterial(
            parameters: .init(
                name: "Water2MeshShader",
                uniforms: [
                    "color": Uniform(Color(0xffffff)),
                    "flowDirection": Uniform(Vector2(1, 0)),
                    "flowSpeed": Uniform(CGFloat(0.03)),
                    "reflectivity": Uniform(CGFloat(0.02)),
                    "scale": Uniform(CGFloat(1)),
                    "flowConfig": Uniform(Vector3()),
                    "normalMap0": Uniform(Texture()),
                    "normalMap1": Uniform(Texture()),
                    "time": Uniform(CGFloat(0)),
                ],
                vertexShader: Water2Mesh.defaultVertexShader,
                fragmentShader: Water2Mesh.defaultFragmentShader,
            )
        )
        material.transparent = true
        type = "Water2Mesh"
    }

    public static let defaultVertexShader = """
        varying vec2 vUv;
        varying vec3 vToEye;
        void main() {
            vUv = uv;
            vec4 worldPosition = modelMatrix * vec4( position, 1.0 );
            vToEye = cameraPosition - worldPosition.xyz;
            gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );
        }
        """

    public static let defaultFragmentShader = """
        uniform vec3 color;
        uniform vec2 flowDirection;
        uniform float flowSpeed;
        uniform float reflectivity;
        uniform float scale;
        uniform vec3 flowConfig;
        uniform sampler2D normalMap0;
        uniform sampler2D normalMap1;
        uniform float time;
        varying vec2 vUv;
        varying vec3 vToEye;
        void main() {
            vec2 uvs = vUv * scale;
            vec3 n0 = texture2D( normalMap0, uvs + flowDirection * time ).rgb;
            vec3 n1 = texture2D( normalMap1, uvs - flowDirection * time * 0.5 ).rgb;
            vec3 normal = normalize( mix( n0, n1, 0.5 ) * 2.0 - 1.0 );
            vec3 toEye = normalize( vToEye );
            float theta = max( dot( toEye, normal ), 0.0 );
            float reflectance = reflectivity + ( 1.0 - reflectivity ) * pow( 1.0 - theta, 5.0 );
            vec3 sky = vec3( 0.45, 0.6, 0.8 );
            vec3 albedo = mix( color * 0.4, sky, reflectance );
            gl_FragColor = vec4( albedo, 1.0 );
            #include <tonemapping_fragment>
            #include <colorspace_fragment>
        }
        """
}
