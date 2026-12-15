/// Built-in MSL shader for `MeshPhongMaterial`, mirroring Three.js `ShaderLib.phong`.
///
/// Supported defines match `MeshLambertShader` plus `USE_SPECULARMAP` scaling the Phong specular
/// color by the texture's red channel. The specular model matches the Three.js Blinn-Phong
/// approximation: implicit geometry term `0.25`, normalized Blinn-Phong distribution
/// `RECIPROCAL_PI * (shininess * 0.5 + 1) * NdotH^shininess`, and Schlick Fresnel. Direct diffuse
/// and specular terms are scaled by directional, spot, and point shadow factors for meshes with
/// `receiveShadow`. Environment maps, light probes, and tangent vertex attributes are not implemented
/// yet; tangent-space normal maps use screen-space derivative TBN frames.
enum MeshPhongShader {
    /// The MeshPhong shader templates and Three.js function names.
    static let shader = BuiltinShader(
        vertex: LitShaderSupport.vertexTemplate(functionName: "phong_vert"),
        fragment: fragmentTemplate,
        vertexFunction: "phong_vert",
        fragmentFunction: "phong_frag",
    )

    /// Assembles the MeshPhong shader source with sorted defines injected by `ShaderAssembler`.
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
        #include <three:shadowUniforms>
        #include <three:shadowmap_pars_fragment>
        #include <three:normalmap_common>

        struct ThreePhongFragmentIn {
            float4 position [[position]];
            float3 vViewPosition;
        #include <three:lit_uv_pars_fragment>
        #include <three:normal_pars_fragment>
        #include <three:color_pars_fragment>
        #include <three:fog_pars_fragment>
        #include <three:shadow_pars_fragment>
        };

        fragment float4 phong_frag(
            ThreePhongFragmentIn in [[stage_in]],
            constant ThreeLitUniforms &uniforms [[buffer(0)]],
            constant ThreeLightingUniforms &lights [[buffer(1)]],
            constant ThreeShadowUniforms &shadows [[buffer(2)]],
            constant ThreeMaterialExtendedUniforms &extended [[buffer(3)]],
            constant ThreePointShadowUniforms &pointShadows [[buffer(5)]],
            bool frontFacing [[front_facing]]
            #include <three:map_pars_fragment>
            #include <three:emissivemap_pars_fragment>
            #include <three:normalmap_pars_fragment>
            #include <three:bumpmap_pars_fragment>
            #include <three:alphamap_pars_fragment>
            #include <three:aomap_pars_fragment>
            #include <three:lightmap_pars_fragment>
            #include <three:specularmap_pars_fragment>
            #include <three:shadowmap_texture_pars_fragment>
        ) {
            float4 diffuseColor = float4( uniforms.color.rgb, uniforms.opacity );
            float3 totalEmissiveRadiance = uniforms.emissive.rgb;
        #include <three:map_fragment>
        #include <three:color_fragment>
        #include <three:alphamap_fragment>
        #include <three:alphatest_fragment>
        #include <three:specularmap_fragment>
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
            float3 specularColor = uniforms.specular.rgb * specularStrength;
            float specularShininess = uniforms.specular.w;
            bool receiveShadow = uniforms.material.z > 0.5f;
            float3 irradiance = threeAmbientIrradiance( lights, normal );
        #include <three:lightmap_irradiance_fragment>
            reflectedLight.indirectDiffuse += irradiance * diffuseBRDF;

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
                reflectedLight.directDiffuse += lightIrradiance * diffuseBRDF;
                reflectedLight.directSpecular += lightIrradiance * threeBRDFBlinnPhong(
                    lightDirection,
                    geometryViewDir,
                    normal,
                    specularColor,
                    specularShininess
                );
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
                reflectedLight.directDiffuse += lightIrradiance * diffuseBRDF;
                reflectedLight.directSpecular += lightIrradiance * threeBRDFBlinnPhong(
                    lightDirection,
                    geometryViewDir,
                    normal,
                    specularColor,
                    specularShininess
                );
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
                reflectedLight.directDiffuse += lightIrradiance * diffuseBRDF;
                reflectedLight.directSpecular += lightIrradiance * threeBRDFBlinnPhong(
                    lightDirection,
                    geometryViewDir,
                    normal,
                    specularColor,
                    specularShininess
                );
            }
        #endif

        #include <three:aomap_fragment>

            float3 outgoingLight = reflectedLight.directDiffuse
                + reflectedLight.indirectDiffuse
                + reflectedLight.directSpecular
                + reflectedLight.indirectSpecular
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
