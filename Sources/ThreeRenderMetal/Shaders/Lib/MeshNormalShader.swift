/// Built-in MSL shader for `MeshNormalMaterial`, mirroring Three.js `ShaderLib.normal`.
///
/// The fragment shader encodes the normalized view-space normal as `normal * 0.5 + 0.5`.
/// Supported defines: `USE_NORMALMAP` with `USE_NORMALMAP_TANGENTSPACE` or
/// `USE_NORMALMAP_OBJECTSPACE`, `USE_BUMPMAP`, `USE_DISPLACEMENTMAP`, `FLAT_SHADED`,
/// `DOUBLE_SIDED`, `FLIP_SIDED`, `USE_ALPHATEST`, and `RAW_SRGB_OUTPUT` (which applies the
/// inverse sRGB transfer so raw encodings survive an sRGB attachment). When the render target
/// performs sRGB encoding, normal values are converted with EOTF so the stored bytes match the
/// raw Three.js encoding; non-sRGB targets receive the raw values directly.
enum MeshNormalShader {
    /// The MeshNormal shader templates and Three.js function names.
    static let shader = BuiltinShader(
        vertex: vertexTemplate,
        fragment: fragmentTemplate,
        vertexFunction: "normal_vert",
        fragmentFunction: "normal_frag",
    )

    /// Assembles the MeshNormal shader source with sorted defines injected by `ShaderAssembler`.
    static func make(defines: [String: String] = [:]) throws -> String {
        var chunks = ShaderChunks.chunks
        for (define, chunk) in [
            ("USE_NORMALMAP", "normalmap_pars_fragment"),
            ("USE_BUMPMAP", "bumpmap_pars_fragment"),
            ("USE_DISPLACEMENTMAP", "displacementmap_pars_vertex"),
        ] where defines[define] == nil {
            chunks[chunk] = ""
        }
        if defines["USE_NORMALMAP"] == nil && defines["USE_BUMPMAP"] == nil {
            chunks["normalmap_common"] = ""
        }
        return try ShaderAssembler(chunks: chunks).assemble(source: shader.source, defines: defines)
    }

    private static let vertexTemplate = """
        #include <three:common>
        #include <three:surfaceUniforms>
        #include <three:materialExtendedUniforms>

        struct ThreeNormalVertexIn {
            float3 position [[attribute(0)]];
            float2 uv [[attribute(1)]];
            float3 normal [[attribute(3)]];
            float2 uv1 [[attribute(4)]];
            float2 uv2 [[attribute(5)]];
        };

        struct ThreeNormalVertexOut {
            float4 position [[position]];
            float3 vViewPosition;
        #include <three:lit_uv_pars_vertex>
        #include <three:normal_pars_vertex>
        };

        vertex ThreeNormalVertexOut normal_vert(
            ThreeNormalVertexIn in [[stage_in]],
            constant ThreeSurfaceUniforms &uniforms [[buffer(0)]],
            constant ThreeMaterialExtendedUniforms &extended [[buffer(1)]]
            #include <three:displacementmap_pars_vertex>
        ) {
            float3 position = in.position;
            float2 uv = in.uv;
            float2 uv1 = in.uv1;
            float2 uv2 = in.uv2;
            float3 normal = in.normal;

            ThreeNormalVertexOut out;
        #include <three:lit_uv_vertex>
        #include <three:beginnormal_vertex>
        #include <three:begin_vertex>
        #include <three:displacementmap_vertex>
        #include <three:project_vertex>
            out.vViewPosition = - mvPosition.xyz;
        #include <three:normal_vertex>
            return out;
        }
        """

    private static let fragmentTemplate = """
        #include <three:common>
        #include <three:surfaceUniforms>
        #include <three:materialExtendedUniforms>
        #include <three:colorspace_pars_fragment>
        #include <three:normalmap_common>

        struct ThreeNormalFragmentIn {
            float4 position [[position]];
            float3 vViewPosition;
        #include <three:lit_uv_pars_fragment>
        #include <three:normal_pars_fragment>
        };

        fragment float4 normal_frag(
            ThreeNormalFragmentIn in [[stage_in]],
            constant ThreeSurfaceUniforms &uniforms [[buffer(0)]],
            constant ThreeMaterialExtendedUniforms &extended [[buffer(1)]],
            bool frontFacing [[front_facing]]
            #include <three:normalmap_pars_fragment>
            #include <three:bumpmap_pars_fragment>
        ) {
            float4 diffuseColor = float4( 0.0f, 0.0f, 0.0f, uniforms.opacity );
        #include <three:alphatest_fragment>
        #include <three:normal_fragment_begin>
        #include <three:normal_fragment_maps>
            float3 encodedNormal = normalize( normal ) * 0.5f + 0.5f;
            float4 fragColor = float4( encodedNormal, diffuseColor.a );
        #ifdef RAW_SRGB_OUTPUT
            fragColor.rgb = threeSRGBToLinear( fragColor.rgb );
        #endif
            return fragColor;
        }
        """
}
