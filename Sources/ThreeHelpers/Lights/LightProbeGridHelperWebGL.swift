import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

/// Visualizes a light-probe grid with spheres shaded by L2 spherical harmonics.
///
/// Native Swift equivalent of the WebGL helper: it uses the same instanced
/// geometry, probe position mapping, atlas UVW mapping, and SH shader.
///
/// ```js
/// const helper = new LightProbeGridHelperWebGL( probes );
/// ```
///
/// ```swift
/// let helper = LightProbeGridHelperWebGL(probes: grid)
/// ```
@MainActor
public final class LightProbeGridHelperWebGL: InstancedMesh {
    /// The visualized probe grid.
    public var probes: LightProbeGrid
    private var instanceUVW = InstancedBufferAttribute()

    /// Creates an empty probe grid helper.
    public required init() {
        probes = LightProbeGrid()
        super.init()
        configure()
        type = "LightProbeGridHelperWebGL"
    }

    /// Creates a helper visualizing the given probe grid.
    public init(probes: LightProbeGrid, sphereSize: CGFloat = 0.12) {
        self.probes = probes
        super.init()
        configure(sphereSize: sphereSize)
        type = "LightProbeGridHelperWebGL"
        update()
    }

    private func configure(sphereSize: CGFloat = 0.12) {
        let material = ShaderMaterial(
            parameters: .init(
                name: "LightProbeGridHelperWebGL",
                uniforms: [
                    "probesSH": Uniform(Texture()),
                    "probesResolution": Uniform(Vector3()),
                ],
                vertexShader: Self.vertexShader,
                fragmentShader: Self.fragmentShader,
            )
        )
        let res = probes.resolution
        let count = max(1, Int(res.x) * Int(res.y) * Int(res.z))
        self.geometry = SphereGeometry(sphereSize, 16, 16)
        self.material = material
        self.count = count
        instanceMatrix = InstancedBufferAttribute(
            TypedArray(kind: .float32, length: count * 16),
            16,
        )
    }

    /// Rebuilds instance matrices, UVW attributes, and shader uniforms.
    public func update() {
        let res = probes.resolution
        let rx = max(1, Int(res.x))
        let ry = max(1, Int(res.y))
        let rz = max(1, Int(res.z))
        let count = rx * ry * rz
        if instanceMatrix.count != count {
            instanceMatrix = InstancedBufferAttribute(
                TypedArray(kind: .float32, length: count * 16),
                16,
            )
        }
        self.count = count
        var uvw = [CGFloat](repeating: 0, count: count * 3)
        var matrix = Matrix4()
        var probePosition = Vector3()
        var index = 0
        for iz in 0..<rz {
            for iy in 0..<ry {
                for ix in 0..<rx {
                    uvw[index * 3] = (CGFloat(ix) + 0.5) / CGFloat(rx)
                    uvw[index * 3 + 1] = (CGFloat(iy) + 0.5) / CGFloat(ry)
                    uvw[index * 3 + 2] = (CGFloat(iz) + 0.5) / CGFloat(rz)
                    probes.getProbePosition(ix, iy, iz, target: &probePosition)
                    matrix.makeTranslation(probePosition.x, probePosition.y, probePosition.z)
                    setMatrixAt(index, matrix)
                    index += 1
                }
            }
        }
        instanceMatrix.needsUpdate = true
        instanceUVW = InstancedBufferAttribute(TypedArray(uvw, kind: .float32), 3)
        geometry.setAttribute("instanceUVW", instanceUVW)
        if let material = material as? ShaderMaterial {
            material.uniforms["probesSH"]?.value = probes.texture ?? Texture()
            material.uniforms["probesResolution"]?.value = probes.resolution
        }
    }

    /// Releases geometry and material resources.
    public override func dispose() {
        super.dispose()
        geometry.dispose()
        material.dispose()
    }

    private static let vertexShader = """
        attribute vec3 instanceUVW;
        varying vec3 vWorldNormal;
        varying vec3 vUVW;
        void main() {
            vUVW = instanceUVW;
            vWorldNormal = normalize(mat3(modelMatrix) * normal);
            gl_Position = projectionMatrix * modelViewMatrix * instanceMatrix * vec4(position, 1.0);
        }
        """

    private static let fragmentShader = """
        precision highp sampler3D;
        uniform sampler3D probesSH;
        uniform vec3 probesResolution;
        varying vec3 vWorldNormal;
        varying vec3 vUVW;
        void main() {
            float nz = probesResolution.z;
            float paddedSlices = nz + 2.0;
            float atlasDepth = 7.0 * paddedSlices;
            float uvZBase = vUVW.z * nz + 1.0;
            vec4 s0 = texture(probesSH, vec3(vUVW.xy, (uvZBase) / atlasDepth));
            vec4 s1 = texture(probesSH, vec3(vUVW.xy, (uvZBase + paddedSlices) / atlasDepth));
            vec4 s2 = texture(probesSH, vec3(vUVW.xy, (uvZBase + 2.0 * paddedSlices) / atlasDepth));
            vec4 s3 = texture(probesSH, vec3(vUVW.xy, (uvZBase + 3.0 * paddedSlices) / atlasDepth));
            vec4 s4 = texture(probesSH, vec3(vUVW.xy, (uvZBase + 4.0 * paddedSlices) / atlasDepth));
            vec4 s5 = texture(probesSH, vec3(vUVW.xy, (uvZBase + 5.0 * paddedSlices) / atlasDepth));
            vec4 s6 = texture(probesSH, vec3(vUVW.xy, (uvZBase + 6.0 * paddedSlices) / atlasDepth));
            vec3 c0 = s0.xyz;
            vec3 c1 = vec3(s0.w, s1.xy);
            vec3 c2 = vec3(s1.zw, s2.x);
            vec3 c3 = s2.yzw;
            vec3 c4 = s3.xyz;
            vec3 c5 = vec3(s3.w, s4.xy);
            vec3 c6 = vec3(s4.zw, s5.x);
            vec3 c7 = s5.yzw;
            vec3 c8 = s6.xyz;
            vec3 n = normalize(vWorldNormal);
            float x = n.x, y = n.y, z = n.z;
            vec3 result = c0 * 0.886227;
            result += c1 * 2.0 * 0.511664 * y;
            result += c2 * 2.0 * 0.511664 * z;
            result += c3 * 2.0 * 0.511664 * x;
            result += c4 * 2.0 * 0.429043 * x * y;
            result += c5 * 2.0 * 0.429043 * y * z;
            result += c6 * (0.743125 * z * z - 0.247708);
            result += c7 * 2.0 * 0.429043 * x * z;
            result += c8 * 0.429043 * (x * x - y * y);
            gl_FragColor = vec4(max(result, vec3(0.0)), 1.0);
            #include <tonemapping_fragment>
            #include <colorspace_fragment>
        }
        """
}
