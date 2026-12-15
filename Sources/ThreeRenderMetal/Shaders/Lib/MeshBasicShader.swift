/// Built-in MSL shader for `MeshBasicMaterial`, mirroring Three.js `ShaderLib.basic`.
///
/// Supported defines: `USE_MAP`, `USE_COLOR`, `USE_COLOR_ALPHA`, `USE_UV`, `USE_ALPHATEST`
/// (plus `ALPHA_TO_COVERAGE`), `USE_FOG` (plus `FOG_EXP2`), `USE_INSTANCING`,
/// `USE_INSTANCING_COLOR`, `USE_BATCHING`, `USE_BATCHING_COLOR`, `TONE_MAPPING` with
/// `TONE_MAPPING_LINEAR`, `TONE_MAPPING_REINHARD`, `TONE_MAPPING_CINEON`,
/// `TONE_MAPPING_ACES`, `TONE_MAPPING_AGX`, `TONE_MAPPING_NEUTRAL`, or
/// `TONE_MAPPING_CUSTOM`, `SRGB_TRANSFER` for manual output encoding,
/// `DECODE_VIDEO_TEXTURE`, and `MAP_UV`.
///
/// The material stays unlit like `MeshBasicMaterial`: `outgoingLight` is the diffuse color,
/// matching Three.js's baked indirect-diffuse term of one. Fog uses the Three.js linear near/far
/// and exponential-squared factors and is applied after color-space output, as in Three.js. Tone
/// mapping supports Linear, Reinhard, Cineon, ACES Filmic, AgX, Neutral, and custom identity
/// operators, selected by the renderer and skipped when `toneMapped` is false.
/// `SRGB_TRANSFER` applies the manual sRGB OETF; omit it when the render target pixel format
/// already performs the transfer.
///
/// Environment maps, lightmaps, alpha maps, dithering, morph targets, skinning, clipping planes,
/// logarithmic depth, and premultiplied alpha are not implemented yet.
enum MeshBasicShader {
    /// The MeshBasic shader templates and Three.js function names.
    static let shader = BuiltinShader(
        vertex: vertexTemplate,
        fragment: fragmentTemplate,
        vertexFunction: "basic_vert",
        fragmentFunction: "basic_frag",
    )

    /// Assembles the MeshBasic shader source with sorted defines injected by `ShaderAssembler`.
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

        struct ThreeBasicVertexIn {
            float3 position [[attribute(0)]];
            float2 uv [[attribute(1)]];
        #if defined( USE_COLOR_ALPHA )
            float4 color [[attribute(2)]];
        #elif defined( USE_COLOR )
            float3 color [[attribute(2)]];
        #endif
        #if defined( USE_INSTANCING )
            float4 instanceMatrix0 [[attribute(6)]];
            float4 instanceMatrix1 [[attribute(7)]];
            float4 instanceMatrix2 [[attribute(8)]];
            float4 instanceMatrix3 [[attribute(9)]];
        #endif
        #if defined( USE_INSTANCING_COLOR )
            float3 instanceColor [[attribute(10)]];
        #endif
        #if defined( USE_BATCHING )
            float4 batchingMatrix0 [[attribute(6)]];
            float4 batchingMatrix1 [[attribute(7)]];
            float4 batchingMatrix2 [[attribute(8)]];
            float4 batchingMatrix3 [[attribute(9)]];
        #endif
        #if defined( USE_BATCHING_COLOR )
            float4 batchingColor [[attribute(10)]];
        #endif
        };

        struct ThreeBasicVertexOut {
            float4 position [[position]];
        #include <three:color_pars_vertex>
        #include <three:uv_pars_vertex>
        #include <three:fog_pars_vertex>
        };

        vertex ThreeBasicVertexOut basic_vert(
            ThreeBasicVertexIn in [[stage_in]],
            constant ThreeBasicUniforms &uniforms [[buffer(0)]]
        ) {
            float3 position = in.position;
            float2 uv = in.uv;
        #if defined( USE_COLOR_ALPHA )
            float4 color = in.color;
        #elif defined( USE_COLOR )
            float3 color = in.color;
        #endif

            ThreeBasicVertexOut out;
        #include <three:instancing_pars_vertex>
        #include <three:batching_pars_vertex>
        #include <three:uv_vertex>
        #include <three:color_vertex>
        #include <three:begin_vertex>
        #include <three:project_vertex>
        #include <three:worldpos_vertex>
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

        struct ThreeBasicFragmentIn {
            float4 position [[position]];
        #include <three:color_pars_fragment>
        #include <three:uv_pars_fragment>
        #include <three:fog_pars_fragment>
        };

        fragment float4 basic_frag(
            ThreeBasicFragmentIn in [[stage_in]],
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
