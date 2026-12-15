/// Built-in MSL shader for `MeshToonMaterial`, mirroring Three.js `ShaderLib.toon`.
///
/// Direct lighting samples a step gradient from `gradientMap` (nearest lookup by default texture
/// sampling) when present, or the Three.js default smoothstep band when absent, and applies it to
/// Lambertian diffuse lighting. Ambient, hemisphere, and light map irradiance use plain Lambert
/// diffuse. Supported defines mirror the lit shader family: `USE_MAP`, `USE_GRADIENTMAP`,
/// `USE_EMISSIVEMAP`, `USE_NORMALMAP` (tangent or object space), `USE_BUMPMAP`, `USE_AOMAP`,
/// `USE_LIGHTMAP`, `USE_ALPHAMAP`, `USE_DISPLACEMENTMAP`, `USE_COLOR`, `USE_COLOR_ALPHA`,
/// `USE_ALPHATEST`, `USE_FOG`, `FLAT_SHADED`, `DOUBLE_SIDED`, `FLIP_SIDED`, light count and
/// shadow defines, tone mapping, and output color-space defines. Environment maps, light probes,
/// and tangent vertex attributes are not implemented yet.
enum MeshToonShader {
    /// The MeshToon shader templates and Three.js function names.
    static let shader = BuiltinShader(
        vertex: LitShaderSupport.vertexTemplate(functionName: "toon_vert"),
        fragment: fragmentTemplate,
        vertexFunction: "toon_vert",
        fragmentFunction: "toon_frag",
    )

    /// Assembles the MeshToon shader source with sorted defines injected by `ShaderAssembler`.
    static func make(defines: [String: String] = [:]) throws -> String {
        var chunks = ShaderChunks.chunks
        for (define, chunk) in [
            ("USE_MAP", "map_pars_fragment"),
            ("USE_EMISSIVEMAP", "emissivemap_pars_fragment"),
            ("USE_NORMALMAP", "normalmap_pars_fragment"),
            ("USE_BUMPMAP", "bumpmap_pars_fragment"),
            ("USE_ALPHAMAP", "alphamap_pars_fragment"),
            ("USE_AOMAP", "aomap_pars_fragment"),
            ("USE_LIGHTMAP", "lightmap_pars_fragment"),
            ("USE_GRADIENTMAP", "gradientmap_pars_fragment"),
            ("USE_DISPLACEMENTMAP", "displacementmap_pars_vertex"),
        ] where defines[define] == nil {
            chunks[chunk] = ""
        }
        if defines["USE_NORMALMAP"] == nil && defines["USE_BUMPMAP"] == nil {
            chunks["normalmap_common"] = ""
        }
        return try ShaderAssembler(chunks: chunks).assemble(source: shader.source, defines: defines)
    }

    private static let fragmentTemplate = """
        #include <three:common>
        #include <three:litUniforms>
        #include <three:materialExtendedUniforms>
        #include <three:lightingUniforms>
        #include <three:colorspace_pars_fragment>
        #include <three:tonemapping_pars_fragment>
        #include <three:alphatest_pars_fragment>
        #include <three:lights_pars_begin>
        #include <three:bsdfs>
        #include <three:shadowUniforms>
        #include <three:shadowmap_pars_fragment>
        #include <three:normalmap_common>
        #include <three:gradientmap_common>

        struct ThreeToonFragmentIn {
            float4 position [[position]];
            float3 vViewPosition;
        #include <three:lit_uv_pars_fragment>
        #include <three:normal_pars_fragment>
        #include <three:color_pars_fragment>
        #include <three:fog_pars_fragment>
        #include <three:shadow_pars_fragment>
        };

        fragment float4 toon_frag(
            ThreeToonFragmentIn in [[stage_in]],
            constant ThreeLitUniforms &uniforms [[buffer(0)]],
            constant ThreeLightingUniforms &lights [[buffer(1)]],
            constant ThreeShadowUniforms &shadows [[buffer(2)]],
            constant ThreeMaterialExtendedUniforms &extended [[buffer(3)]],
            bool frontFacing [[front_facing]]
            #include <three:map_pars_fragment>
            #include <three:emissivemap_pars_fragment>
            #include <three:normalmap_pars_fragment>
            #include <three:bumpmap_pars_fragment>
            #include <three:alphamap_pars_fragment>
            #include <three:aomap_pars_fragment>
            #include <three:lightmap_pars_fragment>
            #include <three:gradientmap_pars_fragment>
            #include <three:shadowmap_texture_pars_fragment>
        ) {
            float4 diffuseColor = float4( uniforms.color.rgb, uniforms.opacity );
            float3 totalEmissiveRadiance = uniforms.emissive.rgb;
        #include <three:map_fragment>
        #include <three:color_fragment>
        #include <three:alphamap_fragment>
        #include <three:alphatest_fragment>
        #include <three:emissivemap_fragment>

            float3 geometryPosition = - in.vViewPosition;
            float3 geometryViewDir = threeSafeNormalize( in.vViewPosition, float3( 0.0f, 0.0f, 1.0f ) );
        #include <three:normal_fragment_begin>
        #include <three:normal_fragment_maps>

            ThreeReflectedLight reflectedLight;
            reflectedLight.directDiffuse = float3( 0.0f );
            reflectedLight.directSpecular = float3( 0.0f );
            reflectedLight.indirectDiffuse = float3( 0.0f );
            reflectedLight.indirectSpecular = float3( 0.0f );

            float3 diffuseBRDF = threeBRDFLambert( diffuseColor.rgb );
            bool receiveShadow = uniforms.material.z > 0.5f;
            float3 irradiance = threeAmbientIrradiance( lights, normal );
        #include <three:lightmap_irradiance_fragment>
            reflectedLight.indirectDiffuse += irradiance * diffuseBRDF;

        #if NUM_DIR_LIGHTS > 0
            uint directionalCount = lights.counts.x;
            for ( uint i = 0u; i < directionalCount; i++ ) {
                float3 lightDirection = lights.directionalLights[ i ].direction.xyz;
                float3 lightColor = lights.directionalLights[ i ].color.rgb;
                float dotNL = dot( normal, lightDirection );
                float shadowFactor = 1.0f;
            #if defined( USE_SHADOWMAP ) && NUM_DIR_LIGHT_SHADOWS > 0
                if ( receiveShadow ) {
                    shadowFactor = threeDirectionalShadowFactor(
                        i,
                        shadows.directional[ i ],
                        in.vShadowWorldPosition,
                        in.vShadowWorldNormal,
                        dirShadowMap0, dirShadowSampler0,
                        dirShadowMap1, dirShadowSampler1,
                        dirShadowMap2, dirShadowSampler2,
                        dirShadowMap3, dirShadowSampler3
                    );
                }
            #endif
                float3 toonIrradiance = THREE_GRADIENT_IRRADIANCE( dotNL )
                    * shadowFactor * lightColor;
                reflectedLight.directDiffuse += toonIrradiance * diffuseBRDF;
            }
        #endif

        #if NUM_POINT_LIGHTS > 0
            uint pointCount = lights.counts.y;
            for ( uint i = 0u; i < pointCount; i++ ) {
                ThreePointLight light = lights.pointLights[ i ];
                float3 lVector = light.positionDistance.xyz - geometryPosition;
                float lightDistance = length( lVector );
                float3 lightDirection = threeSafeNormalize( lVector, normal );
                float attenuation = threeDistanceAttenuation(
                    lightDistance,
                    light.positionDistance.w,
                    light.colorDecay.w
                );
                float dotNL = dot( normal, lightDirection );
                float3 toonIrradiance = THREE_GRADIENT_IRRADIANCE( dotNL )
                    * light.colorDecay.rgb * attenuation;
                reflectedLight.directDiffuse += toonIrradiance * diffuseBRDF;
            }
        #endif

        #if NUM_SPOT_LIGHTS > 0
            uint spotCount = lights.counts.z;
            for ( uint i = 0u; i < spotCount; i++ ) {
                ThreeSpotLight light = lights.spotLights[ i ];
                float3 lVector = light.positionDistance.xyz - geometryPosition;
                float lightDistance = length( lVector );
                float3 lightDirection = threeSafeNormalize( lVector, normal );
                float angleCos = dot( lightDirection, light.directionConeCos.xyz );
                float spotAttenuation = threeSpotAttenuation(
                    light.directionConeCos.w,
                    light.penumbraCos.x,
                    angleCos
                );
                float attenuation = spotAttenuation * threeDistanceAttenuation(
                    lightDistance,
                    light.positionDistance.w,
                    light.colorDecay.w
                );
                float dotNL = dot( normal, lightDirection );
                float shadowFactor = 1.0f;
            #if defined( USE_SHADOWMAP ) && NUM_SPOT_LIGHT_SHADOWS > 0
                if ( receiveShadow ) {
                    shadowFactor = threeSpotShadowFactor(
                        i,
                        shadows.spot[ i ],
                        in.vShadowWorldPosition,
                        in.vShadowWorldNormal,
                        spotShadowMap0, spotShadowSampler0,
                        spotShadowMap1, spotShadowSampler1,
                        spotShadowMap2, spotShadowSampler2,
                        spotShadowMap3, spotShadowSampler3
                    );
                }
            #endif
                float3 toonIrradiance = THREE_GRADIENT_IRRADIANCE( dotNL )
                    * shadowFactor * light.colorDecay.rgb * attenuation;
                reflectedLight.directDiffuse += toonIrradiance * diffuseBRDF;
            }
        #endif

        #include <three:aomap_fragment>

            float3 outgoingLight = reflectedLight.directDiffuse
                + reflectedLight.indirectDiffuse
                + totalEmissiveRadiance;
            float4 fragColor;
        #include <three:opaque_fragment>
        #include <three:tonemapping_fragment>
        #include <three:colorspace_fragment>
        #include <three:fog_fragment>
            return fragColor;
        }
        """
}
