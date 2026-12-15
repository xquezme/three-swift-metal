/// Built-in MSL shader for `MeshDepthMaterial`, mirroring Three.js `ShaderLib.depth`.
///
/// Supported defines: `DEPTH_PACKING` (`3200` Basic, `3201` RGBA, `3202` RGB, `3203` RG),
/// `USE_MAP`, `USE_ALPHAMAP`, `USE_ALPHATEST`, `USE_DISPLACEMENTMAP`, and `RAW_SRGB_OUTPUT`.
/// Depth is taken from the interpolated clip-space `z/w`, matching the framebuffer depth value.
/// `map` and `alphaMap` drive alpha testing, while Basic packing writes `1 - depth` and `opacity`
/// and RGBA/RGB/RG packing emit the channel-packed depth values.
enum MeshDepthShader {
    /// The MeshDepth shader templates and Three.js function names.
    static let shader = BuiltinShader(
        vertex: vertexTemplate,
        fragment: fragmentTemplate,
        vertexFunction: "depth_vert",
        fragmentFunction: "depth_frag",
    )

    /// Assembles the MeshDepth shader source with sorted defines injected by `ShaderAssembler`.
    static func make(defines: [String: String] = [:]) throws -> String {
        var chunks = ShaderChunks.chunks
        for (define, chunk) in [
            ("USE_MAP", "map_pars_fragment"),
            ("USE_ALPHAMAP", "alphamap_pars_fragment"),
            ("USE_DISPLACEMENTMAP", "displacementmap_pars_vertex"),
        ] where defines[define] == nil {
            chunks[chunk] = ""
        }
        return try ShaderAssembler(chunks: chunks).assemble(source: shader.source, defines: defines)
    }

    private static let vertexTemplate = """
        #include <three:common>
        #include <three:surfaceUniforms>
        #include <three:materialExtendedUniforms>

        struct ThreeDepthVertexIn {
            float3 position [[attribute(0)]];
            float2 uv [[attribute(1)]];
            float3 normal [[attribute(3)]];
            float2 uv1 [[attribute(4)]];
            float2 uv2 [[attribute(5)]];
        };

        struct ThreeDepthVertexOut {
            float4 position [[position]];
            float2 vHighPrecisionZW;
        #include <three:lit_uv_pars_vertex>
        };

        vertex ThreeDepthVertexOut depth_vert(
            ThreeDepthVertexIn in [[stage_in]],
            constant ThreeSurfaceUniforms &uniforms [[buffer(0)]],
            constant ThreeMaterialExtendedUniforms &extended [[buffer(1)]]
            #include <three:displacementmap_pars_vertex>
        ) {
            float3 position = in.position;
            float2 uv = in.uv;
            float2 uv1 = in.uv1;
            float2 uv2 = in.uv2;
            float3 normal = in.normal;

            ThreeDepthVertexOut out;
        #include <three:lit_uv_vertex>
        #include <three:beginnormal_vertex>
        #include <three:begin_vertex>
        #include <three:displacementmap_vertex>
        #include <three:project_vertex>
            out.vHighPrecisionZW = out.position.zw;
            return out;
        }
        """

    private static let fragmentTemplate = """
        #include <three:common>
        #include <three:packing>
        #include <three:surfaceUniforms>
        #include <three:materialExtendedUniforms>
        #include <three:colorspace_pars_fragment>

        struct ThreeDepthFragmentIn {
            float4 position [[position]];
            float2 vHighPrecisionZW;
        #include <three:lit_uv_pars_fragment>
        };

        fragment float4 depth_frag(
            ThreeDepthFragmentIn in [[stage_in]],
            constant ThreeSurfaceUniforms &uniforms [[buffer(0)]],
            constant ThreeMaterialExtendedUniforms &extended [[buffer(1)]]
            #include <three:map_pars_fragment>
            #include <three:alphamap_pars_fragment>
        ) {
            float4 diffuseColor = float4( 1.0f );
        #include <three:map_fragment>
        #include <three:alphamap_fragment>
        #include <three:alphatest_fragment>
            float fragCoordZ = in.vHighPrecisionZW.x / in.vHighPrecisionZW.y;
            float4 fragColor;
        #if DEPTH_PACKING == 3200
            fragColor = float4( float3( 1.0f - fragCoordZ ), uniforms.opacity );
        #elif DEPTH_PACKING == 3201
            fragColor = packDepthToRGBA( fragCoordZ );
        #elif DEPTH_PACKING == 3202
            fragColor = float4( packDepthToRGB( fragCoordZ ), 1.0f );
        #elif DEPTH_PACKING == 3203
            fragColor = float4( packDepthToRG( fragCoordZ ), 0.0f, 1.0f );
        #else
            fragColor = float4( float3( 1.0f - fragCoordZ ), uniforms.opacity );
        #endif
        #ifdef RAW_SRGB_OUTPUT
            fragColor.rgb = threeSRGBToLinear( fragColor.rgb );
        #endif
            return fragColor;
        }
        """
}
