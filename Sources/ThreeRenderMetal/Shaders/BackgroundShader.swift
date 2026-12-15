import CoreGraphics
import simd

/// Swift mirror of the `ThreeBackgroundUniforms` MSL struct.
///
/// Layout offsets in bytes: inverseViewProjection 0, rotation 64, uvTransform 112,
/// backgroundIntensity 160, backgroundBlurriness 164, envMapMaxLod 168, reversedDepth 172,
/// toneMappingExposure 176; size 180, stride 192.
struct ThreeBackgroundUniforms: Sendable {
    var inverseViewProjection: simd_double4x4
    var rotation: simd_double3x3
    var uvTransform: simd_double3x3
    var backgroundIntensity: CGFloat
    var backgroundBlurriness: CGFloat
    var envMapMaxLod: CGFloat
    var reversedDepth: CGFloat
    var toneMappingExposure: CGFloat
}

/// Internal MSL shaders for scene background textures, mirroring Three.js `ShaderLib.background`
/// and `ShaderLib.backgroundCube`.
enum BackgroundShader {
    static let vertexFunction = "threeBackgroundVertex"
    static let fragmentFunction = "threeBackgroundFragment"

    static let shader = BuiltinShader(
        vertex: vertexTemplate,
        fragment: fragmentTemplate,
        vertexFunction: vertexFunction,
        fragmentFunction: fragmentFunction,
    )

    static func make(defines: [String: String]) throws -> String {
        try ShaderAssembler(chunks: ShaderChunks.chunks).assemble(
            source: shader.source,
            defines: defines,
        )
    }

    private static let vertexTemplate = """
        #include <three:common>

        struct ThreeBackgroundOut {
            float4 position [[position]];
            float2 ndc;
        };

        vertex ThreeBackgroundOut threeBackgroundVertex(uint vertexID [[vertex_id]]) {
            float2 position = float2(
                vertexID == 2u ? 3.0f : -1.0f,
                vertexID == 1u ? 3.0f : -1.0f
            );
            ThreeBackgroundOut out;
            out.position = float4(position, 0.0f, 1.0f);
            out.ndc = position;
            return out;
        }
        """

    private static let fragmentTemplate = """
        #include <three:common>
        #include <three:backgroundUniforms>
        #include <three:colorspace_pars_fragment>
        #include <three:tonemapping_pars_fragment>

        fragment float4 threeBackgroundFragment(
            ThreeBackgroundOut in [[stage_in]],
            constant ThreeBackgroundUniforms &uniforms [[buffer(0)]]
        #ifdef BACKGROUND_CUBE
            , texturecube<float> envMap [[texture(0)]]
            , sampler envMapSampler [[sampler(0)]]
        #else
            , texture2d<float> map [[texture(0)]]
            , sampler mapSampler [[sampler(0)]]
        #endif
        ) {
        #ifdef BACKGROUND_PLANE
            float2 uv = in.ndc * 0.5f + 0.5f;
            float2 transformed = (uniforms.uvTransform * float3(uv, 1.0f)).xy;
            float4 texColor = map.sample(mapSampler, transformed);
        #else
            float nearZ = uniforms.reversedDepth > 0.5f ? 1.0f : -1.0f;
            float farZ = -nearZ;
            float4 pNear = uniforms.inverseViewProjection * float4(in.ndc, nearZ, 1.0f);
            float4 pFar = uniforms.inverseViewProjection * float4(in.ndc, farZ, 1.0f);
            float3 direction = normalize(pFar.xyz / pFar.w - pNear.xyz / pNear.w);
            direction = normalize(uniforms.rotation * direction);
        #ifdef BACKGROUND_EQUIRECT
            float2 equirect = threeEquirectUv(direction);
            float4 texColor = map.sample(mapSampler, equirect);
        #else
            float lod = 0.0f;
        #ifdef BACKGROUND_PMREM
            float r = clamp(uniforms.backgroundBlurriness, 0.0f, 1.0f);
            lod = uniforms.envMapMaxLod * r * (2.0f - r);
        #endif
            float4 texColor = envMap.sample(envMapSampler, direction, level(lod));
        #endif
        #endif
            texColor.rgb *= uniforms.backgroundIntensity;
            float4 fragColor = texColor;
        #include <three:tonemapping_fragment>
        #include <three:colorspace_fragment>
            return fragColor;
        }
        """
}
