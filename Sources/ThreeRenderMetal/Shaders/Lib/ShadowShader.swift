/// Built-in MSL shader for `ShadowMaterial`, mirroring Three.js `ShaderLib.shadow`.
///
/// The fragment shader writes `color` with alpha `opacity * (1 - shadowMask)`, where the shadow
/// mask is the product of the directional and spot shadow factors for meshes with
/// `receiveShadow` (`RECEIVE_SHADOW` define). Without active shadow maps the mask is `1`, leaving
/// the overlay invisible. Supported defines: `USE_SHADOWMAP` with `SHADOWMAP_TYPE_BASIC` /
/// `SHADOWMAP_TYPE_PCF` / `SHADOWMAP_TYPE_PCF_SOFT`, `NUM_DIR_LIGHT_SHADOWS`,
/// `NUM_SPOT_LIGHT_SHADOWS`, `RECEIVE_SHADOW`, `USE_FOG` (plus `FOG_EXP2`), tone mapping, and
/// output color-space defines.
enum ShadowShader {
    /// The ShadowMaterial shader templates and Three.js function names.
    static let shader = BuiltinShader(
        vertex: vertexTemplate,
        fragment: fragmentTemplate,
        vertexFunction: "shadow_vert",
        fragmentFunction: "shadow_frag",
    )

    /// Assembles the ShadowMaterial shader source with sorted defines injected by `ShaderAssembler`.
    static func make(defines: [String: String] = [:]) throws -> String {
        try ShaderAssembler(chunks: ShaderChunks.chunks).assemble(
            source: shader.source,
            defines: defines,
        )
    }

    private static let vertexTemplate = """
        #include <three:common>
        #include <three:basicUniforms>

        struct ThreeShadowVertexIn {
            float3 position [[attribute(0)]];
            float3 normal [[attribute(3)]];
        };

        struct ThreeShadowVertexOut {
            float4 position [[position]];
        #if defined( USE_SHADOWMAP )
            float3 vShadowWorldPosition;
            float3 vShadowWorldNormal;
        #endif
        #include <three:fog_pars_vertex>
        };

        vertex ThreeShadowVertexOut shadow_vert(
            ThreeShadowVertexIn in [[stage_in]],
            constant ThreeBasicUniforms &uniforms [[buffer(0)]]
        ) {
            float3 position = in.position;
            float3 normal = in.normal;

            ThreeShadowVertexOut out;
        #include <three:begin_vertex>
        #include <three:project_vertex>
        #if defined( USE_SHADOWMAP )
            out.vShadowWorldPosition = ( uniforms.modelMatrix * float4( transformed, 1.0f ) ).xyz;
            float3 shadowWorldNormal = ( uniforms.modelMatrix * float4( normal, 0.0f ) ).xyz;
            float shadowWorldNormalLength = length( shadowWorldNormal );
            out.vShadowWorldNormal = shadowWorldNormalLength > 1e-6f
                ? shadowWorldNormal / shadowWorldNormalLength
                : float3( 0.0f, 1.0f, 0.0f );
        #endif
        #include <three:fog_vertex>
            return out;
        }
        """

    private static let fragmentTemplate = """
        #include <three:common>
        #include <three:basicUniforms>
        #include <three:colorspace_pars_fragment>
        #include <three:tonemapping_pars_fragment>
        #include <three:shadowUniforms>
        #include <three:shadowmap_pars_fragment>
        #include <three:shadowmask_pars_fragment>

        struct ThreeShadowFragmentIn {
            float4 position [[position]];
        #if defined( USE_SHADOWMAP )
            float3 vShadowWorldPosition;
            float3 vShadowWorldNormal;
        #endif
        #include <three:fog_pars_fragment>
        };

        fragment float4 shadow_frag(
            ThreeShadowFragmentIn in [[stage_in]],
            constant ThreeBasicUniforms &uniforms [[buffer(0)]],
            constant ThreeShadowUniforms &shadows [[buffer(2)]]
            #include <three:shadowmap_texture_pars_fragment>
        ) {
            bool receiveShadow = false;
        #ifdef RECEIVE_SHADOW
            receiveShadow = true;
        #endif
        #if defined( USE_SHADOWMAP )
            float shadowMask = THREE_SHADOW_MASK(
                receiveShadow,
                in.vShadowWorldPosition,
                in.vShadowWorldNormal,
                shadows
            );
        #else
            float shadowMask = 1.0f;
        #endif
            float4 fragColor = float4( uniforms.color.rgb, uniforms.opacity * ( 1.0f - shadowMask ) );
        #include <three:tonemapping_fragment>
        #include <three:colorspace_fragment>
        #include <three:fog_fragment>
            return fragColor;
        }
        """
}
