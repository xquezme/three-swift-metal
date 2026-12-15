/// Built-in MSL shader for `LineBasicMaterial`, mirroring Three.js `ShaderLib.basic`.
///
/// Supported defines: `USE_MAP`, `USE_COLOR`, `USE_COLOR_ALPHA`, `USE_UV`, `USE_ALPHATEST`
/// (plus `ALPHA_TO_COVERAGE`), `USE_FOG` (plus `FOG_EXP2`), `TONE_MAPPING` with all renderer
/// tone mapping mode defines, `SRGB_TRANSFER` for manual output encoding, and `MAP_UV`.
///
/// The shader stays unlit and shares the `ThreeBasicUniforms` layout. Metal line primitives
/// are one pixel wide, so `LineBasicMaterial.linewidth` has no effect.
enum LineBasicShader {
    /// The line shader templates and function names.
    static let shader = BuiltinShader(
        vertex: vertexTemplate,
        fragment: fragmentTemplate,
        vertexFunction: "linebasic_vert",
        fragmentFunction: "linebasic_frag",
    )

    /// Assembles the line shader source with sorted defines injected by `ShaderAssembler`.
    static func make(defines: [String: String] = [:]) throws -> String {
        var chunks = ShaderChunks.chunks
        if defines["USE_MAP"] == nil {
            chunks["map_pars_fragment"] = ""
        }
        return try ShaderAssembler(chunks: chunks).assemble(
            source: shader.source,
            defines: defines,
        )
    }

    private static let vertexTemplate = """
        #include <three:common>
        #include <three:basicUniforms>

        struct ThreeLineVertexIn {
            float3 position [[attribute(0)]];
            float2 uv [[attribute(1)]];
        #if defined( USE_COLOR_ALPHA )
            float4 color [[attribute(2)]];
        #elif defined( USE_COLOR )
            float3 color [[attribute(2)]];
        #endif
        };

        struct ThreeLineVertexOut {
            float4 position [[position]];
        #include <three:color_pars_vertex>
        #include <three:uv_pars_vertex>
        #include <three:fog_pars_vertex>
        };

        vertex ThreeLineVertexOut linebasic_vert(
            ThreeLineVertexIn in [[stage_in]],
            constant ThreeBasicUniforms &uniforms [[buffer(0)]]
        ) {
            float3 position = in.position;
            float2 uv = in.uv;
        #if defined( USE_COLOR_ALPHA )
            float4 color = in.color;
        #elif defined( USE_COLOR )
            float3 color = in.color;
        #endif

            ThreeLineVertexOut out;
        #include <three:uv_vertex>
        #include <three:color_vertex>
        #include <three:begin_vertex>
        #include <three:project_vertex>
        #include <three:fog_vertex>
            return out;
        }
        """

    private static let fragmentTemplate = """
        #include <three:common>
        #include <three:basicUniforms>
        #include <three:colorspace_pars_fragment>
        #include <three:tonemapping_pars_fragment>
        #include <three:alphatest_pars_fragment>

        struct ThreeLineFragmentIn {
            float4 position [[position]];
        #include <three:color_pars_fragment>
        #include <three:uv_pars_fragment>
        #include <three:fog_pars_fragment>
        };

        fragment float4 linebasic_frag(
            ThreeLineFragmentIn in [[stage_in]],
            constant ThreeBasicUniforms &uniforms [[buffer(0)]]
            #include <three:map_pars_fragment>
        ) {
            float4 diffuseColor = float4( uniforms.color.rgb, uniforms.opacity );
        #include <three:map_fragment>
        #include <three:color_fragment>
        #include <three:alphatest_fragment>

            float3 outgoingLight = diffuseColor.rgb;
            float4 fragColor;
        #include <three:opaque_fragment>
        #include <three:tonemapping_fragment>
        #include <three:colorspace_fragment>
        #include <three:fog_fragment>
            return fragColor;
        }
        """
}
