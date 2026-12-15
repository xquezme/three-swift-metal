/// Built-in MSL shader for `PointsMaterial`, mirroring Three.js `ShaderLib.points`.
///
/// Supported defines: `USE_MAP`, `USE_COLOR`, `USE_COLOR_ALPHA`, `USE_ALPHATEST`,
/// `USE_FOG` (plus `FOG_EXP2`), `USE_SIZEATTENUATION`, `TONE_MAPPING` with all renderer tone
/// mapping mode defines, `SRGB_TRANSFER`, and `DECODE_VIDEO_TEXTURE`.
///
/// Point sprites sample `map` with the Metal `[[point_coord]]` coordinate using the point
/// texture transform, matching Three.js's `gl_PointCoord` sampling. `PointsMaterial.alphaMap`
/// and geometry `uv` point mapping are not implemented yet.
enum PointsShader {
    /// The points shader templates and function names.
    static let shader = BuiltinShader(
        vertex: vertexTemplate,
        fragment: fragmentTemplate,
        vertexFunction: "points_vert",
        fragmentFunction: "points_frag",
    )

    /// Assembles the points shader source with sorted defines injected by `ShaderAssembler`.
    static func make(defines: [String: String] = [:]) throws -> String {
        var chunks = ShaderChunks.chunks
        if defines["USE_MAP"] == nil {
            chunks["map_particle_pars_fragment"] = ""
        }
        return try ShaderAssembler(chunks: chunks).assemble(
            source: shader.source,
            defines: defines,
        )
    }

    private static let vertexTemplate = """
        #include <three:common>
        #include <three:pointsUniforms>

        struct ThreePointsVertexIn {
            float3 position [[attribute(0)]];
            float2 uv [[attribute(1)]];
        #if defined( USE_COLOR_ALPHA )
            float4 color [[attribute(2)]];
        #elif defined( USE_COLOR )
            float3 color [[attribute(2)]];
        #endif
        };

        struct ThreePointsVertexOut {
            float4 position [[position]];
            float pointSize [[point_size]];
        #include <three:color_pars_vertex>
        #include <three:fog_pars_vertex>
        };

        vertex ThreePointsVertexOut points_vert(
            ThreePointsVertexIn in [[stage_in]],
            constant ThreePointsUniforms &uniforms [[buffer(0)]]
        ) {
            float3 position = in.position;
            float2 uv = in.uv;
        #if defined( USE_COLOR_ALPHA )
            float4 color = in.color;
        #elif defined( USE_COLOR )
            float3 color = in.color;
        #endif

            ThreePointsVertexOut out;
        #include <three:color_vertex>
        #include <three:begin_vertex>
        #include <three:project_vertex>
        #include <three:fog_vertex>
            float pointSize = uniforms.size;
        #ifdef USE_SIZEATTENUATION
            if ( isPerspectiveMatrix( uniforms.projectionMatrix ) ) {
                pointSize *= uniforms.scale / - mvPosition.z;
            }
        #endif
            out.pointSize = pointSize;
            return out;
        }
        """

    private static let fragmentTemplate = """
        #include <three:common>
        #include <three:pointsUniforms>
        #include <three:colorspace_pars_fragment>
        #include <three:tonemapping_pars_fragment>
        #include <three:alphatest_pars_fragment>

        struct ThreePointsFragmentIn {
            float4 position [[position]];
        #include <three:color_pars_fragment>
        #include <three:fog_pars_fragment>
        };

        fragment float4 points_frag(
            ThreePointsFragmentIn in [[stage_in]],
            constant ThreePointsUniforms &uniforms [[buffer(0)]],
            float2 pointCoord [[point_coord]]
            #include <three:map_particle_pars_fragment>
        ) {
            float4 diffuseColor = float4( uniforms.color.rgb, uniforms.opacity );
        #include <three:map_particle_fragment>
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
