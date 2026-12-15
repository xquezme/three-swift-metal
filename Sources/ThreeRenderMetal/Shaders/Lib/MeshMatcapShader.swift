/// Built-in MSL shader for `MeshMatcapMaterial`, mirroring Three.js `ShaderLib.matcap`.
///
/// The view-space normal is converted to matcap UV coordinates with the Three.js basis
/// (`x = normalize(vec3(viewDir.z, 0, -viewDir.x))`, `y = cross(viewDir, x)`), scaled by `0.495`
/// and offset by `0.5`, then sampled from `matcap`. Without a matcap texture the default vertical
/// `0.2..0.8` gradient is used. Supported defines: `USE_MATCAP`, `USE_MAP`, `USE_NORMALMAP`
/// (tangent or object space), `USE_BUMPMAP`, `USE_DISPLACEMENTMAP`, `USE_ALPHAMAP`,
/// `USE_ALPHATEST`, `USE_COLOR`, `USE_COLOR_ALPHA`, `USE_FOG`, `FLAT_SHADED`, `DOUBLE_SIDED`,
/// `FLIP_SIDED`, tone mapping, and output color-space defines.
enum MeshMatcapShader {
    /// The MeshMatcap shader templates and Three.js function names.
    static let shader = BuiltinShader(
        vertex: vertexTemplate,
        fragment: fragmentTemplate,
        vertexFunction: "matcap_vert",
        fragmentFunction: "matcap_frag",
    )

    /// Assembles the MeshMatcap shader source with sorted defines injected by `ShaderAssembler`.
    static func make(defines: [String: String] = [:]) throws -> String {
        var chunks = ShaderChunks.chunks
        for (define, chunk) in [
            ("USE_MATCAP", "matcap_pars_fragment"),
            ("USE_MAP", "map_pars_fragment"),
            ("USE_NORMALMAP", "normalmap_pars_fragment"),
            ("USE_BUMPMAP", "bumpmap_pars_fragment"),
            ("USE_ALPHAMAP", "alphamap_pars_fragment"),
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

        struct ThreeMatcapVertexIn {
            float3 position [[attribute(0)]];
            float2 uv [[attribute(1)]];
            float3 normal [[attribute(3)]];
            float2 uv1 [[attribute(4)]];
            float2 uv2 [[attribute(5)]];
        #if defined( USE_COLOR_ALPHA )
            float4 color [[attribute(2)]];
        #elif defined( USE_COLOR )
            float3 color [[attribute(2)]];
        #endif
        };

        struct ThreeMatcapVertexOut {
            float4 position [[position]];
            float3 vViewPosition;
        #include <three:lit_uv_pars_vertex>
        #include <three:normal_pars_vertex>
        #include <three:color_pars_vertex>
        #include <three:fog_pars_vertex>
        };

        vertex ThreeMatcapVertexOut matcap_vert(
            ThreeMatcapVertexIn in [[stage_in]],
            constant ThreeSurfaceUniforms &uniforms [[buffer(0)]],
            constant ThreeMaterialExtendedUniforms &extended [[buffer(1)]]
            #include <three:displacementmap_pars_vertex>
        ) {
            float3 position = in.position;
            float2 uv = in.uv;
            float2 uv1 = in.uv1;
            float2 uv2 = in.uv2;
            float3 normal = in.normal;
        #if defined( USE_COLOR_ALPHA )
            float4 color = in.color;
        #elif defined( USE_COLOR )
            float3 color = in.color;
        #endif

            ThreeMatcapVertexOut out;
        #include <three:lit_uv_vertex>
        #include <three:color_vertex>
        #include <three:beginnormal_vertex>
        #include <three:begin_vertex>
        #include <three:displacementmap_vertex>
        #include <three:project_vertex>
            out.vViewPosition = - mvPosition.xyz;
        #include <three:normal_vertex>
        #include <three:fog_vertex>
            return out;
        }
        """

    private static let fragmentTemplate = """
        #include <three:common>
        #include <three:surfaceUniforms>
        #include <three:materialExtendedUniforms>
        #include <three:colorspace_pars_fragment>
        #include <three:tonemapping_pars_fragment>
        #include <three:alphatest_pars_fragment>
        #include <three:normalmap_common>

        struct ThreeMatcapFragmentIn {
            float4 position [[position]];
            float3 vViewPosition;
        #include <three:lit_uv_pars_fragment>
        #include <three:normal_pars_fragment>
        #include <three:color_pars_fragment>
        #include <three:fog_pars_fragment>
        };

        fragment float4 matcap_frag(
            ThreeMatcapFragmentIn in [[stage_in]],
            constant ThreeSurfaceUniforms &uniforms [[buffer(0)]],
            constant ThreeMaterialExtendedUniforms &extended [[buffer(1)]],
            bool frontFacing [[front_facing]]
            #include <three:map_pars_fragment>
            #include <three:matcap_pars_fragment>
            #include <three:normalmap_pars_fragment>
            #include <three:bumpmap_pars_fragment>
            #include <three:alphamap_pars_fragment>
        ) {
            float4 diffuseColor = float4( uniforms.color.rgb, uniforms.opacity );
        #include <three:map_fragment>
        #include <three:color_fragment>
        #include <three:alphamap_fragment>
        #include <three:alphatest_fragment>
        #include <three:normal_fragment_begin>
        #include <three:normal_fragment_maps>

            float3 viewDir = normalize( in.vViewPosition );
            float3 x = normalize( float3( viewDir.z, 0.0f, - viewDir.x ) );
            float3 y = cross( viewDir, x );
            float2 matcapUv = float2( dot( x, normal ), dot( y, normal ) ) * 0.495f + 0.5f;
        #ifdef USE_MATCAP
            float4 matcapColor = matcap.sample( matcapSampler, matcapUv );
        #else
            float4 matcapColor = float4( float3( mix( 0.2f, 0.8f, matcapUv.y ) ), 1.0f );
        #endif

            float3 outgoingLight = diffuseColor.rgb * matcapColor.rgb;
            float4 fragColor;
        #include <three:opaque_fragment>
        #include <three:tonemapping_fragment>
        #include <three:colorspace_fragment>
        #include <three:fog_fragment>
            return fragColor;
        }
        """
}
