/// Built-in MSL shader for `MeshDistanceMaterial`, mirroring Three.js `ShaderLib.distance`.
///
/// The fragment shader computes the distance from the uniform reference position, normalizes it
/// by `nearDistance` and `farDistance`, clamps to `[0, 1]`, and writes it to the red channel.
/// Supported defines: `USE_MAP`, `USE_ALPHAMAP`, `USE_ALPHATEST`, `USE_DISPLACEMENTMAP`, and
/// `RAW_SRGB_OUTPUT`. Point light shadow rendering is not wired yet, so the renderer passes the
/// active camera position and camera near/far planes as the reference and distance range when a
/// `MeshDistanceMaterial` is drawn as a scene material.
enum MeshDistanceShader {
    /// The MeshDistance shader templates and Three.js function names.
    static let shader = BuiltinShader(
        vertex: vertexTemplate,
        fragment: fragmentTemplate,
        vertexFunction: "distance_vert",
        fragmentFunction: "distance_frag",
    )

    /// Assembles the MeshDistance shader source with sorted defines injected by `ShaderAssembler`.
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

        struct ThreeDistanceVertexIn {
            float3 position [[attribute(0)]];
            float2 uv [[attribute(1)]];
            float3 normal [[attribute(3)]];
            float2 uv1 [[attribute(4)]];
            float2 uv2 [[attribute(5)]];
        };

        struct ThreeDistanceVertexOut {
            float4 position [[position]];
            float3 vWorldPosition;
        #include <three:lit_uv_pars_vertex>
        };

        vertex ThreeDistanceVertexOut distance_vert(
            ThreeDistanceVertexIn in [[stage_in]],
            constant ThreeSurfaceUniforms &uniforms [[buffer(0)]],
            constant ThreeMaterialExtendedUniforms &extended [[buffer(1)]]
            #include <three:displacementmap_pars_vertex>
        ) {
            float3 position = in.position;
            float2 uv = in.uv;
            float2 uv1 = in.uv1;
            float2 uv2 = in.uv2;
            float3 normal = in.normal;

            ThreeDistanceVertexOut out;
        #include <three:lit_uv_vertex>
        #include <three:beginnormal_vertex>
        #include <three:begin_vertex>
        #include <three:displacementmap_vertex>
        #include <three:project_vertex>
            out.vWorldPosition = ( uniforms.modelMatrix * float4( transformed, 1.0f ) ).xyz;
            return out;
        }
        """

    private static let fragmentTemplate = """
        #include <three:common>
        #include <three:surfaceUniforms>
        #include <three:materialExtendedUniforms>
        #include <three:colorspace_pars_fragment>

        struct ThreeDistanceFragmentIn {
            float4 position [[position]];
            float3 vWorldPosition;
        #include <three:lit_uv_pars_fragment>
        };

        fragment float4 distance_frag(
            ThreeDistanceFragmentIn in [[stage_in]],
            constant ThreeSurfaceUniforms &uniforms [[buffer(0)]],
            constant ThreeMaterialExtendedUniforms &extended [[buffer(1)]]
            #include <three:map_pars_fragment>
            #include <three:alphamap_pars_fragment>
        ) {
            float4 diffuseColor = float4( 1.0f );
        #include <three:map_fragment>
        #include <three:alphamap_fragment>
        #include <three:alphatest_fragment>
            float distanceValue = length( in.vWorldPosition - uniforms.reference.xyz );
            float distanceRange = uniforms.params.y - uniforms.params.x;
            if ( abs( distanceRange ) < 1e-6f ) {
                distanceRange = 1.0f;
            }
            distanceValue = saturate( ( distanceValue - uniforms.params.x ) / distanceRange );
            float4 fragColor = float4( distanceValue, 0.0f, 0.0f, 1.0f );
        #ifdef RAW_SRGB_OUTPUT
            fragColor.rgb = threeSRGBToLinear( fragColor.rgb );
        #endif
            return fragColor;
        }
        """
}
