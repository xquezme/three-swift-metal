/// Built-in MSL shader for `LineDashedMaterial`, mirroring Three.js `ShaderLib.linedashed`.
///
/// The vertex shader scales the per-vertex `lineDistance` attribute (vertex attribute 6) by
/// `ThreeDashedParams.scale`; the fragment shader discards fragments where
/// `fmod(vLineDistance, totalSize) > dashSize`. The renderer computes cumulative line distances
/// when the geometry does not carry a `lineDistance` attribute. Map, vertex color, alpha test, fog,
/// tone mapping, and output color-space handling match `LineBasicShader`. Metal line primitives
/// are one pixel wide, so `linewidth`, `linecap`, and `linejoin` have no effect.
enum LineDashedShader {
    /// The dashed line shader templates and Three.js function names.
    static let shader = BuiltinShader(
        vertex: vertexTemplate,
        fragment: fragmentTemplate,
        vertexFunction: "linedashed_vert",
        fragmentFunction: "linedashed_frag",
    )

    /// Assembles the dashed line shader source with sorted defines injected by `ShaderAssembler`.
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
        #include <three:dashedParams>

        struct ThreeLineDashedVertexIn {
            float3 position [[attribute(0)]];
            float2 uv [[attribute(1)]];
            float lineDistance [[attribute(6)]];
        #if defined( USE_COLOR_ALPHA )
            float4 color [[attribute(2)]];
        #elif defined( USE_COLOR )
            float3 color [[attribute(2)]];
        #endif
        };

        struct ThreeLineDashedVertexOut {
            float4 position [[position]];
            float vLineDistance;
        #include <three:color_pars_vertex>
        #include <three:uv_pars_vertex>
        #include <three:fog_pars_vertex>
        };

        vertex ThreeLineDashedVertexOut linedashed_vert(
            ThreeLineDashedVertexIn in [[stage_in]],
            constant ThreeBasicUniforms &uniforms [[buffer(0)]],
            constant ThreeDashedParams &dashed [[buffer(2)]]
        ) {
            float3 position = in.position;
            float2 uv = in.uv;
        #if defined( USE_COLOR_ALPHA )
            float4 color = in.color;
        #elif defined( USE_COLOR )
            float3 color = in.color;
        #endif

            ThreeLineDashedVertexOut out;
            out.vLineDistance = dashed.scale * in.lineDistance;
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
        #include <three:dashedParams>
        #include <three:colorspace_pars_fragment>
        #include <three:tonemapping_pars_fragment>
        #include <three:alphatest_pars_fragment>

        struct ThreeLineDashedFragmentIn {
            float4 position [[position]];
            float vLineDistance;
        #include <three:color_pars_fragment>
        #include <three:uv_pars_fragment>
        #include <three:fog_pars_fragment>
        };

        fragment float4 linedashed_frag(
            ThreeLineDashedFragmentIn in [[stage_in]],
            constant ThreeBasicUniforms &uniforms [[buffer(0)]],
            constant ThreeDashedParams &dashed [[buffer(1)]]
            #include <three:map_pars_fragment>
        ) {
            float4 diffuseColor = float4( uniforms.color.rgb, uniforms.opacity );
        #include <three:map_fragment>
        #include <three:color_fragment>
        #include <three:alphatest_fragment>

            float pattern = fmod( in.vLineDistance, dashed.totalSize );
            if ( pattern > dashed.dashSize ) {
                discard_fragment();
            }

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
