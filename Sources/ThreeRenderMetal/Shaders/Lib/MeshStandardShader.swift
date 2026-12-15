/// Built-in MSL shader for `MeshStandardMaterial` and `MeshPhysicalMaterial`, mirroring the
/// metallic-roughness core of Three.js `ShaderLib.standard` and `ShaderLib.physical`.
///
/// Supported defines match `MeshLambertShader` plus `USE_ROUGHNESSMAP` (green channel),
/// Supported defines match `MeshLambertShader` plus `USE_ROUGHNESSMAP` (green channel),
/// `USE_METALNESSMAP` (blue channel), `USE_ENVMAP` with a PMREM cube environment map,
/// `PHYSICAL`, `USE_CLEARCOAT`, `USE_CLEARCOATMAP`, `USE_CLEARCOAT_ROUGHNESSMAP`,
/// `USE_CLEARCOAT_NORMALMAP`, `USE_TRANSMISSION`, `USE_TRANSMISSIONMAP`, and
/// `USE_THICKNESSMAP`, plus the renderer tone mapping mode defines. Direct lighting uses the
/// Cook-Torrance GGX specular BRDF (`F_Schlick`, Smith-correlated visibility, GGX distribution)
/// with Lambertian diffuse weighted by `1 - metalness` and `1 - Fresnel`; ambient, hemisphere,
/// and light map irradiance feed indirect diffuse. Environment maps add PMREM diffuse irradiance
/// sampled at the last mip and roughness-prefiltered specular radiance sampled by roughness,
/// weighted by an analytic environment BRDF approximation (Karis mobile DFG fit) rather than
/// Three.js's DFG texture; the multi-scattering term is omitted. Direct diffuse and specular
/// terms are scaled by directional, spot, and point shadow factors for meshes with
/// `receiveShadow`.
///
/// `MeshPhysicalMaterial` enables `PHYSICAL` for the IOR-derived dielectric F0 and specular
/// color/intensity controls, plus a Burley clearcoat layer (direct GGX specular with optional
/// clearcoat strength, roughness, and normal maps) and a basic transmission path that blends
/// toward Beer-Lambert attenuation by `thickness` and `attenuationColor`/`attenuationDistance`.
/// DFG lookup, multiple-scattering energy compensation, screen-space refraction sampling,
/// dispersion, sheen, iridescence, anisotropy, retroreflection, diffuse roughness, specular
/// color/intensity maps, and other physical extensions are not implemented yet.
enum MeshStandardShader {
    /// The MeshStandard/MeshPhysical shader templates and Three.js function names.
    static let shader = BuiltinShader(
        vertex: LitShaderSupport.vertexTemplate(functionName: "standard_vert"),
        fragment: fragmentTemplate,
        vertexFunction: "standard_vert",
        fragmentFunction: "standard_frag",
    )

    /// Assembles the Standard/Physical shader source with sorted defines injected by `ShaderAssembler`.
    static func make(defines: [String: String] = [:]) throws -> String {
        try LitShaderSupport.make(shader: shader, defines: defines)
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
        #include <three:environmentUniforms>
        #include <three:envmap_physical_pars_fragment>
        #include <three:shadowUniforms>
        #include <three:shadowmap_pars_fragment>
        #include <three:normalmap_common>

        struct ThreeStandardFragmentIn {
            float4 position [[position]];
            float3 vViewPosition;
        #include <three:lit_uv_pars_fragment>
        #include <three:normal_pars_fragment>
        #include <three:color_pars_fragment>
        #include <three:fog_pars_fragment>
        #include <three:shadow_pars_fragment>
        };

        fragment float4 standard_frag(
            ThreeStandardFragmentIn in [[stage_in]],
            constant ThreeLitUniforms &uniforms [[buffer(0)]],
            constant ThreeLightingUniforms &lights [[buffer(1)]],
            constant ThreeShadowUniforms &shadows [[buffer(2)]],
            constant ThreeMaterialExtendedUniforms &extended [[buffer(3)]],
            constant ThreeEnvironmentUniforms &env [[buffer(4)]],
            constant ThreePointShadowUniforms &pointShadows [[buffer(5)]],
            bool frontFacing [[front_facing]]
            #include <three:map_pars_fragment>
            #include <three:emissivemap_pars_fragment>
            #include <three:roughnessmap_pars_fragment>
            #include <three:metalnessmap_pars_fragment>
            #include <three:envmap_pars_fragment>
            #include <three:normalmap_pars_fragment>
            #include <three:bumpmap_pars_fragment>
            #include <three:alphamap_pars_fragment>
            #include <three:aomap_pars_fragment>
            #include <three:lightmap_pars_fragment>
            #include <three:specularmap_pars_fragment>
            #include <three:clearcoat_pars_fragment>
            #include <three:transmission_pars_fragment>
            #include <three:shadowmap_texture_pars_fragment>
        ) {
            float4 diffuseColor = float4( uniforms.color.rgb, uniforms.opacity );
            float3 totalEmissiveRadiance = uniforms.emissive.rgb;
        #include <three:map_fragment>
        #include <three:color_fragment>
        #include <three:alphamap_fragment>
        #include <three:alphatest_fragment>
        #include <three:emissivemap_fragment>

            float roughnessFactor = uniforms.material.x;
            float metalnessFactor = uniforms.material.y;
        #include <three:roughnessmap_fragment>
        #include <three:metalnessmap_fragment>
            float clampedRoughness = clamp( roughnessFactor, 0.045f, 1.0f );
            float clampedMetalness = saturate( metalnessFactor );

            float3 geometryPosition = - in.vViewPosition;
            float3 geometryViewDir = threeSafeNormalize( in.vViewPosition, float3( 0.0f, 0.0f, 1.0f ) );
        #include <three:normal_fragment_begin>
        #include <three:normal_fragment_maps>
        #include <three:clearcoat_normal_fragment_begin>
        #include <three:clearcoat_normal_fragment_maps>
        #include <three:clearcoat_fragment>

            ThreeReflectedLight reflectedLight;
            reflectedLight.directDiffuse = float3( 0.0f );
            reflectedLight.directSpecular = float3( 0.0f );
            reflectedLight.indirectDiffuse = float3( 0.0f );
            reflectedLight.indirectSpecular = float3( 0.0f );
        #ifdef USE_CLEARCOAT
            float3 clearcoatSpecularDirect = float3( 0.0f );
        #endif

            float3 diffuseContribution = diffuseColor.rgb * ( 1.0f - clampedMetalness );
            float3 specularColor;
            float specularF90;
        #ifdef PHYSICAL
            float iorRatio = ( extended.transmissionParams.y - 1.0f )
                / ( extended.transmissionParams.y + 1.0f );
            float3 dielectricF0 = min(
                float3( iorRatio * iorRatio ) * extended.specularColor.rgb,
                float3( 1.0f )
            ) * extended.specularParams.x;
            specularColor = mix( dielectricF0, diffuseColor.rgb, clampedMetalness );
            specularF90 = mix( extended.specularParams.x, 1.0f, clampedMetalness );
        #else
            specularColor = float3( 0.04f ) * ( 1.0f - clampedMetalness )
                + diffuseColor.rgb * clampedMetalness;
            specularF90 = 1.0f;
        #endif
            float3 diffuseBRDF = threeBRDFLambert( diffuseContribution );
            bool receiveShadow = uniforms.material.z > 0.5f;
            float3 irradiance = threeAmbientIrradiance( lights, normal );
        #include <three:lightmap_irradiance_fragment>
            reflectedLight.indirectDiffuse += irradiance * diffuseBRDF;
        #if defined( USE_ENVMAP )
            float3 iblIrradiance = threeIBLIrradiance( env, envMap, envMapSampler, normal );
            float3 iblRadiance = threeIBLRadiance(
                env,
                envMap,
                envMapSampler,
                geometryViewDir,
                normal,
                clampedRoughness
            );
            float dotNV = saturate( dot( normal, geometryViewDir ) );
            float3 envSpecular = threeEnvironmentBRDF( specularColor, clampedRoughness, dotNV );
            float3 dielectricScatter = threeEnvironmentBRDF( float3( 0.04f ), clampedRoughness, dotNV );
            float3 diffuseEnergy = saturate( float3( 1.0f ) - dielectricScatter );
            reflectedLight.indirectDiffuse += iblIrradiance * diffuseBRDF * diffuseEnergy;
            reflectedLight.indirectSpecular += iblRadiance * envSpecular;
        #endif

        #if NUM_DIR_LIGHTS > 0
            uint directionalCount = lights.counts.x;
            for ( uint i = 0u; i < directionalCount; i++ ) {
                float3 lightDirection = lights.directionalLights[ i ].direction.xyz;
                float3 lightColor = lights.directionalLights[ i ].color.rgb;
                float dotNL = saturate( dot( normal, lightDirection ) );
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
                float3 lightIrradiance = shadowFactor * dotNL * lightColor;
                float3 specularBRDF = threeBRDFGGX(
                    lightDirection,
                    geometryViewDir,
                    normal,
                    specularColor,
                    specularF90,
                    clampedRoughness
                );
                reflectedLight.directSpecular += lightIrradiance * specularBRDF;
                float3 halfDir = threeSafeNormalize( lightDirection + geometryViewDir, normal );
                float dotVH = saturate( dot( geometryViewDir, halfDir ) );
                float3 F = threeFSchlick( specularColor, specularF90, dotVH );
                reflectedLight.directDiffuse += lightIrradiance * diffuseBRDF * ( 1.0f - F );
            #ifdef USE_CLEARCOAT
                float dotNLcc = saturate( dot( clearcoatNormal, lightDirection ) );
                float3 clearcoatIrradiance = shadowFactor * dotNLcc * lightColor;
                clearcoatSpecularDirect += clearcoatIrradiance * threeBRDFGGX(
                    lightDirection,
                    geometryViewDir,
                    clearcoatNormal,
                    float3( 0.04f ),
                    1.0f,
                    clearcoatRoughnessFactor
                );
            #endif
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
                float3 lightColor = light.colorDecay.rgb * attenuation;
                float dotNL = saturate( dot( normal, lightDirection ) );
                float shadowFactor = 1.0f;
            #if defined( USE_SHADOWMAP ) && NUM_POINT_LIGHT_SHADOWS > 0
                if ( receiveShadow ) {
                    shadowFactor = threePointShadowFactor(
                        i,
                        pointShadows.point[ i ],
                        in.vShadowWorldPosition,
                        in.vShadowWorldNormal,
                        pointShadowMap0, threeShadowSampler,
                        pointShadowMap1, threeShadowSampler,
                        pointShadowMap2, threeShadowSampler,
                        pointShadowMap3, threeShadowSampler
                    );
                }
            #endif
                float3 lightIrradiance = shadowFactor * dotNL * lightColor;
                float3 specularBRDF = threeBRDFGGX(
                    lightDirection,
                    geometryViewDir,
                    normal,
                    specularColor,
                    specularF90,
                    clampedRoughness
                );
                reflectedLight.directSpecular += lightIrradiance * specularBRDF;
                float3 halfDir = threeSafeNormalize( lightDirection + geometryViewDir, normal );
                float dotVH = saturate( dot( geometryViewDir, halfDir ) );
                float3 F = threeFSchlick( specularColor, specularF90, dotVH );
                reflectedLight.directDiffuse += lightIrradiance * diffuseBRDF * ( 1.0f - F );
            #ifdef USE_CLEARCOAT
                float dotNLcc = saturate( dot( clearcoatNormal, lightDirection ) );
                float3 clearcoatIrradiance = dotNLcc * lightColor;
                clearcoatSpecularDirect += clearcoatIrradiance * threeBRDFGGX(
                    lightDirection,
                    geometryViewDir,
                    clearcoatNormal,
                    float3( 0.04f ),
                    1.0f,
                    clearcoatRoughnessFactor
                );
            #endif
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
                float3 lightColor = light.colorDecay.rgb * attenuation;
                float dotNL = saturate( dot( normal, lightDirection ) );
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
                float3 lightIrradiance = shadowFactor * dotNL * lightColor;
                float3 specularBRDF = threeBRDFGGX(
                    lightDirection,
                    geometryViewDir,
                    normal,
                    specularColor,
                    specularF90,
                    clampedRoughness
                );
                reflectedLight.directSpecular += lightIrradiance * specularBRDF;
                float3 halfDir = threeSafeNormalize( lightDirection + geometryViewDir, normal );
                float dotVH = saturate( dot( geometryViewDir, halfDir ) );
                float3 F = threeFSchlick( specularColor, specularF90, dotVH );
                reflectedLight.directDiffuse += lightIrradiance * diffuseBRDF * ( 1.0f - F );
            #ifdef USE_CLEARCOAT
                float dotNLcc = saturate( dot( clearcoatNormal, lightDirection ) );
                float3 clearcoatIrradiance = shadowFactor * dotNLcc * lightColor;
                clearcoatSpecularDirect += clearcoatIrradiance * threeBRDFGGX(
                    lightDirection,
                    geometryViewDir,
                    clearcoatNormal,
                    float3( 0.04f ),
                    1.0f,
                    clearcoatRoughnessFactor
                );
            #endif
            }
        #endif

        #include <three:aomap_fragment>

            float3 totalDiffuse = reflectedLight.directDiffuse + reflectedLight.indirectDiffuse;
            float3 totalSpecular = reflectedLight.directSpecular + reflectedLight.indirectSpecular;
            float transmissionAlpha = 1.0f;
        #include <three:transmission_fragment>
            float3 outgoingLight = totalDiffuse + totalSpecular + totalEmissiveRadiance;
        #ifdef USE_CLEARCOAT
            float dotNVcc = saturate( dot( clearcoatNormal, geometryViewDir ) );
            float3 Fcc = threeFSchlick( float3( 0.04f ), 1.0f, dotNVcc );
            outgoingLight = outgoingLight * ( 1.0f - clearcoatFactor * Fcc )
                + clearcoatSpecularDirect * clearcoatFactor;
        #endif
            diffuseColor.a *= transmissionAlpha;
            float4 fragColor;
        #include <three:opaque_fragment>
        #include <three:tonemapping_fragment>
        #include <three:colorspace_fragment>
        #include <three:fog_fragment>
            return fragColor;
        }
        """
}
