/// Shared vertex template and source assembly for lit built-in shaders.
enum LitShaderSupport {
    static func vertexTemplate(functionName: String) -> String {
        """
        #include <three:common>
        #include <three:litUniforms>
        #include <three:materialExtendedUniforms>

        struct ThreeLitVertexIn {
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

        struct ThreeLitVertexOut {
            float4 position [[position]];
            float3 vViewPosition;
        #if defined( USE_SHADOWMAP )
            float3 vShadowWorldPosition;
            float3 vShadowWorldNormal;
        #endif
        #include <three:lit_uv_pars_vertex>
        #include <three:normal_pars_vertex>
        #include <three:color_pars_vertex>
        #include <three:fog_pars_vertex>
        };

        vertex ThreeLitVertexOut \(functionName)(
            ThreeLitVertexIn in [[stage_in]],
            constant ThreeLitUniforms &uniforms [[buffer(0)]],
            constant ThreeMaterialExtendedUniforms &extended [[buffer(3)]]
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

            ThreeLitVertexOut out;
        #include <three:instancing_pars_vertex>
        #include <three:batching_pars_vertex>
        #include <three:lit_uv_vertex>
        #include <three:color_vertex>
        #include <three:beginnormal_vertex>
        #include <three:begin_vertex>
        #include <three:displacementmap_vertex>
        #include <three:project_vertex>
            out.vViewPosition = - mvPosition.xyz;
        #include <three:normal_vertex>
        #include <three:fog_vertex>
        #if defined( USE_SHADOWMAP )
            float4 shadowObjectPosition = float4( transformed, 1.0f );
            float3 shadowObjectNormal = normal;
        #ifdef USE_BATCHING
            shadowObjectPosition = batchingMatrix * shadowObjectPosition;
            float3x3 shadowBatchingNormalMatrix = float3x3(
                batchingMatrix[ 0 ].xyz,
                batchingMatrix[ 1 ].xyz,
                batchingMatrix[ 2 ].xyz
            );
            shadowObjectNormal /= float3(
                dot( shadowBatchingNormalMatrix[ 0 ], shadowBatchingNormalMatrix[ 0 ] ),
                dot( shadowBatchingNormalMatrix[ 1 ], shadowBatchingNormalMatrix[ 1 ] ),
                dot( shadowBatchingNormalMatrix[ 2 ], shadowBatchingNormalMatrix[ 2 ] )
            );
            shadowObjectNormal = shadowBatchingNormalMatrix * shadowObjectNormal;
        #endif
        #ifdef USE_INSTANCING
            shadowObjectPosition = instanceMatrix * shadowObjectPosition;
            float3x3 shadowInstancingNormalMatrix = float3x3(
                instanceMatrix[ 0 ].xyz,
                instanceMatrix[ 1 ].xyz,
                instanceMatrix[ 2 ].xyz
            );
            shadowObjectNormal /= float3(
                dot( shadowInstancingNormalMatrix[ 0 ], shadowInstancingNormalMatrix[ 0 ] ),
                dot( shadowInstancingNormalMatrix[ 1 ], shadowInstancingNormalMatrix[ 1 ] ),
                dot( shadowInstancingNormalMatrix[ 2 ], shadowInstancingNormalMatrix[ 2 ] )
            );
            shadowObjectNormal = shadowInstancingNormalMatrix * shadowObjectNormal;
        #endif
            float4 shadowWorldPosition = uniforms.modelMatrix * shadowObjectPosition;
            out.vShadowWorldPosition = shadowWorldPosition.xyz;
            float3 shadowWorldNormal = ( uniforms.modelMatrix * float4( shadowObjectNormal, 0.0f ) ).xyz;
            float shadowWorldNormalLength = length( shadowWorldNormal );
            out.vShadowWorldNormal = shadowWorldNormalLength > 1e-6f
                ? shadowWorldNormal / shadowWorldNormalLength
                : float3( 0.0f, 1.0f, 0.0f );
        #endif
            return out;
        }
        """
    }

    static func make(shader: BuiltinShader, defines: [String: String]) throws -> String {
        var chunks = ShaderChunks.chunks
        let parameterChunks: [(String, String)] = [
            ("USE_MAP", "map_pars_fragment"),
            ("USE_EMISSIVEMAP", "emissivemap_pars_fragment"),
            ("USE_ROUGHNESSMAP", "roughnessmap_pars_fragment"),
            ("USE_METALNESSMAP", "metalnessmap_pars_fragment"),
            ("USE_NORMALMAP", "normalmap_pars_fragment"),
            ("USE_BUMPMAP", "bumpmap_pars_fragment"),
            ("USE_ALPHAMAP", "alphamap_pars_fragment"),
            ("USE_AOMAP", "aomap_pars_fragment"),
            ("USE_LIGHTMAP", "lightmap_pars_fragment"),
            ("USE_SPECULARMAP", "specularmap_pars_fragment"),
            ("USE_DISPLACEMENTMAP", "displacementmap_pars_vertex"),
        ]
        for (define, chunk) in parameterChunks where defines[define] == nil {
            chunks[chunk] = ""
        }
        let clearcoatDefines = [
            "USE_CLEARCOATMAP",
            "USE_CLEARCOAT_ROUGHNESSMAP",
            "USE_CLEARCOAT_NORMALMAP",
        ]
        if clearcoatDefines.allSatisfy({ defines[$0] == nil }) {
            chunks["clearcoat_pars_fragment"] = ""
        }
        let transmissionDefines = ["USE_TRANSMISSIONMAP", "USE_THICKNESSMAP"]
        if transmissionDefines.allSatisfy({ defines[$0] == nil }) {
            chunks["transmission_pars_fragment"] = ""
        }
        if defines["USE_NORMALMAP"] == nil
            && defines["USE_BUMPMAP"] == nil
            && defines["USE_CLEARCOAT_NORMALMAP"] == nil
        {
            chunks["normalmap_common"] = ""
        }
        return try ShaderAssembler(chunks: chunks).assemble(source: shader.source, defines: defines)
    }
}
