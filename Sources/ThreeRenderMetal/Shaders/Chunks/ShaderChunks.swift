/// Registry of hand-written Metal Shading Language chunks named after Three.js `ShaderChunk` entries.
///
/// Chunks are assembled at runtime by `ShaderAssembler`, which prepends the standard MSL prelude.
/// Uniform declarations live in `ThreeBasicUniforms`; varyings live in the vertex and fragment
/// interface structs declared by each shader template.
///
/// Three.js has no `uv_fragment` chunk; `map_fragment` samples `vMapUv` directly, so no
/// counterpart is registered here. Normal-dependent chunks used only by environment maps and
/// skinning (`beginnormal_vertex`, `defaultnormal_vertex`) are not implemented yet. The projection,
/// normal, color, and world-position chunks include the instancing and batching hooks of the GLSL
/// chunks.
enum ShaderChunks {
    static let chunks: [String: String] = MSLPrelude.chunks.merging(
        libraryChunks,
        uniquingKeysWith: { _, new in new },
    )

    private static let libraryChunks: [String: String] = [
        "basicUniforms": """
        #ifndef THREE_BASIC_UNIFORMS
        #define THREE_BASIC_UNIFORMS

        // Layout offsets in bytes: modelMatrix 0, modelViewMatrix 64, projectionMatrix 128,
        // normalMatrix 192, mapTransform 240, color 288, fogColor 304, cameraPosition 320,
        // opacity 336, alphaTest 340, fogNear 344, fogFar 348, fogDensity 352,
        // toneMappingExposure 356; stride 368.
        struct ThreeBasicUniforms {
            float4x4 modelMatrix;
            float4x4 modelViewMatrix;
            float4x4 projectionMatrix;
            float3x3 normalMatrix;
            float3x3 mapTransform;
            // rgb is the material diffuse color; opacity is applied separately.
            float4 color;
            float3 fogColor;
            float3 cameraPosition;
            float opacity;
            float alphaTest;
            float fogNear;
            float fogFar;
            float fogDensity;
            float toneMappingExposure;
        };

        #endif
        """,
        "packing": """
        inline float3 packNormalToRGB(float3 normal) {
            return normalize(normal) * 0.5f + 0.5f;
        }

        inline float3 unpackRGBToNormal(float3 rgb) {
            return 2.0f * rgb - 1.0f;
        }

        constant float PackUpscale = 256.0f / 255.0f;
        constant float UnpackDownscale = 255.0f / 256.0f;
        constant float ShiftRight8 = 1.0f / 256.0f;
        constant float Inv255 = 1.0f / 255.0f;
        constant float4 PackFactors = float4(1.0f, 256.0f, 256.0f * 256.0f, 256.0f * 256.0f * 256.0f);
        constant float2 UnpackFactors2 = float2(UnpackDownscale, 1.0f / PackFactors.z);
        constant float3 UnpackFactors3 = float3(
            UnpackDownscale / PackFactors.xy,
            1.0f / PackFactors.z
        );
        constant float4 UnpackFactors4 = float4(
            UnpackDownscale / PackFactors.xyz,
            1.0f / PackFactors.w
        );

        inline float4 packDepthToRGBA(float v) {
            if (v <= 0.0f) {
                return float4(0.0f);
            }
            if (v >= 1.0f) {
                return float4(1.0f);
            }
            float scaled = v * PackFactors.w;
            float af = fract(scaled);
            float vuf = floor(scaled);
            float shifted = vuf * ShiftRight8;
            float bf = fract(shifted);
            vuf = floor(shifted);
            shifted = vuf * ShiftRight8;
            float gf = fract(shifted);
            vuf = floor(shifted);
            return float4(vuf * Inv255, gf * PackUpscale, bf * PackUpscale, af);
        }

        inline float3 packDepthToRGB(float v) {
            if (v <= 0.0f) {
                return float3(0.0f);
            }
            if (v >= 1.0f) {
                return float3(1.0f);
            }
            float scaled = v * PackFactors.z;
            float bf = fract(scaled);
            float vuf = floor(scaled);
            float shifted = vuf * ShiftRight8;
            float gf = fract(shifted);
            vuf = floor(shifted);
            return float3(vuf * Inv255, gf * PackUpscale, bf);
        }

        inline float2 packDepthToRG(float v) {
            if (v <= 0.0f) {
                return float2(0.0f);
            }
            if (v >= 1.0f) {
                return float2(1.0f);
            }
            float scaled = v * 256.0f;
            float gf = fract(scaled);
            float vuf = floor(scaled);
            return float2(vuf * Inv255, gf);
        }

        inline float unpackRGBAToDepth(float4 v) {
            return dot(v, UnpackFactors4);
        }

        inline float unpackRGBToDepth(float3 v) {
            return dot(v, UnpackFactors3);
        }

        inline float unpackRGToDepth(float2 v) {
            return v.x * UnpackFactors2.x + v.y * UnpackFactors2.y;
        }

        inline float4 pack2HalfToRGBA(float2 v) {
            float4 r = float4(v.x, fract(v.x * 255.0f), v.y, fract(v.y * 255.0f));
            return float4(r.x - r.y / 255.0f, r.y, r.z - r.w / 255.0f, r.w);
        }

        inline float2 unpackRGBATo2Half(float4 v) {
            return float2(v.x + (v.y / 255.0f), v.z + (v.w / 255.0f));
        }

        inline float viewZToOrthographicDepth(float viewZ, float nearPlane, float farPlane) {
            return (viewZ + nearPlane) / (nearPlane - farPlane);
        }

        inline float orthographicDepthToViewZ(float depth, float nearPlane, float farPlane) {
        #ifdef USE_REVERSED_DEPTH_BUFFER
            return depth * (farPlane - nearPlane) - farPlane;
        #else
            return depth * (nearPlane - farPlane) - nearPlane;
        #endif
        }

        inline float viewZToPerspectiveDepth(float viewZ, float nearPlane, float farPlane) {
            return ((nearPlane + viewZ) * farPlane) / ((farPlane - nearPlane) * viewZ);
        }

        inline float perspectiveDepthToViewZ(float depth, float nearPlane, float farPlane) {
        #ifdef USE_REVERSED_DEPTH_BUFFER
            return (nearPlane * farPlane) / ((nearPlane - farPlane) * depth - nearPlane);
        #else
            return (nearPlane * farPlane) / ((farPlane - nearPlane) * depth - farPlane);
        #endif
        }
        """,
        "color_pars_vertex": """
        #if defined( USE_COLOR ) || defined( USE_COLOR_ALPHA ) || defined( USE_INSTANCING_COLOR ) || defined( USE_BATCHING_COLOR )
            float4 vColor;
        #endif
        """,
        "color_vertex": """
        #if defined( USE_COLOR ) || defined( USE_COLOR_ALPHA ) || defined( USE_INSTANCING_COLOR ) || defined( USE_BATCHING_COLOR )
            out.vColor = float4(1.0f);
        #endif

        #if defined( USE_COLOR_ALPHA )
            out.vColor *= color;
        #elif defined( USE_COLOR )
            out.vColor.rgb *= color;
        #endif

        #ifdef USE_INSTANCING_COLOR
            out.vColor.rgb *= instanceColor.rgb;
        #endif

        #ifdef USE_BATCHING_COLOR
            out.vColor *= batchingColor;
        #endif
        """,
        "color_pars_fragment": """
        #if defined( USE_COLOR ) || defined( USE_COLOR_ALPHA ) || defined( USE_INSTANCING_COLOR ) || defined( USE_BATCHING_COLOR )
            float4 vColor;
        #endif
        """,
        "color_fragment": """
        #if defined( USE_COLOR ) || defined( USE_COLOR_ALPHA ) || defined( USE_INSTANCING_COLOR ) || defined( USE_BATCHING_COLOR )
            diffuseColor *= in.vColor;
        #endif
        """,
        "uv_pars_vertex": """
        #if defined( USE_UV ) || defined( USE_ANISOTROPY )
            float2 vUv;
        #endif
        #ifdef USE_MAP
            // mapTransform is a member of the uniform block.
            float2 vMapUv;
        #endif
        #ifdef USE_EMISSIVEMAP
            float2 vEmissiveMapUv;
        #endif
        #ifdef USE_ROUGHNESSMAP
            float2 vRoughnessMapUv;
        #endif
        #ifdef USE_METALNESSMAP
            float2 vMetalnessMapUv;
        #endif
        """,
        "uv_vertex": """
        #if defined( USE_UV ) || defined( USE_ANISOTROPY )
            out.vUv = uv;
        #endif
        #ifdef USE_MAP
        #ifndef MAP_UV
        #define MAP_UV uv
        #endif
            out.vMapUv = ( uniforms.mapTransform * float3( MAP_UV, 1.0f ) ).xy;
        #endif
        #ifdef USE_EMISSIVEMAP
            out.vEmissiveMapUv = ( uniforms.emissiveMapTransform * float3( uv, 1.0f ) ).xy;
        #endif
        #ifdef USE_ROUGHNESSMAP
            out.vRoughnessMapUv = ( uniforms.roughnessMapTransform * float3( uv, 1.0f ) ).xy;
        #endif
        #ifdef USE_METALNESSMAP
            out.vMetalnessMapUv = ( uniforms.metalnessMapTransform * float3( uv, 1.0f ) ).xy;
        #endif
        """,
        "uv_pars_fragment": """
        #if defined( USE_UV ) || defined( USE_ANISOTROPY )
            float2 vUv;
        #endif
        #ifdef USE_MAP
            float2 vMapUv;
        #endif
        #ifdef USE_EMISSIVEMAP
            float2 vEmissiveMapUv;
        #endif
        #ifdef USE_ROUGHNESSMAP
            float2 vRoughnessMapUv;
        #endif
        #ifdef USE_METALNESSMAP
            float2 vMetalnessMapUv;
        #endif
        """,
        "map_pars_fragment": """
        #ifdef USE_MAP
            , texture2d<float> map [[texture(0)]]
            , sampler mapSampler [[sampler(0)]]
        #endif
        """,
        "map_fragment": """
        #ifdef USE_MAP
            float4 sampledDiffuseColor = map.sample( mapSampler, in.vMapUv );
        #ifdef DECODE_VIDEO_TEXTURE
            sampledDiffuseColor = sRGBTransferEOTF( sampledDiffuseColor );
        #endif
            diffuseColor *= sampledDiffuseColor;
        #endif
        """,
        "map_particle_pars_fragment": """
        #ifdef USE_MAP
            , texture2d<float> map [[texture(0)]]
            , sampler mapSampler [[sampler(0)]]
        #endif
        """,
        "map_particle_fragment": """
        #ifdef USE_MAP
            float2 particleUv = ( uniforms.mapTransform * float3( pointCoord.x, 1.0f - pointCoord.y, 1.0f ) ).xy;
            float4 sampledDiffuseColor = map.sample( mapSampler, particleUv );
        #ifdef DECODE_VIDEO_TEXTURE
            sampledDiffuseColor = sRGBTransferEOTF( sampledDiffuseColor );
        #endif
            diffuseColor *= sampledDiffuseColor;
        #endif
        """,
        "alphatest_pars_fragment": """
        // alphaTest is a member of the material uniform block, so MSL needs no separate declaration.
        """,
        "alphatest_fragment": """
        #ifdef USE_ALPHATEST
        #ifdef ALPHA_TO_COVERAGE
            diffuseColor.a = smoothstep(
                uniforms.alphaTest,
                uniforms.alphaTest + fwidth( diffuseColor.a ),
                diffuseColor.a
            );
            if ( diffuseColor.a == 0.0f ) {
                discard_fragment();
            }
        #else
            if ( diffuseColor.a < uniforms.alphaTest ) {
                discard_fragment();
            }
        #endif
        #endif
        """,
        "fog_pars_vertex": """
        #ifdef USE_FOG
            float vFogDepth;
        #endif
        """,
        "fog_vertex": """
        #ifdef USE_FOG
            out.vFogDepth = - mvPosition.z;
        #endif
        """,
        "fog_pars_fragment": """
        #ifdef USE_FOG
            // fogColor, fogNear, fogFar, and fogDensity are members of ThreeBasicUniforms.
            float vFogDepth;
        #endif
        """,
        "fog_fragment": """
        #ifdef USE_FOG
        #ifdef FOG_EXP2
            float fogFactor = 1.0f - exp(
                - uniforms.fogDensity * uniforms.fogDensity * in.vFogDepth * in.vFogDepth
            );
        #else
            float fogFactor = smoothstep( uniforms.fogNear, uniforms.fogFar, in.vFogDepth );
        #endif
            fragColor.rgb = mix( fragColor.rgb, uniforms.fogColor, fogFactor );
        #endif
        """,
        "tonemapping_pars_fragment": """
        #ifdef TONE_MAPPING

        inline float3 linearToneMapping(float3 color, float exposure) {
            return threeSaturate(color * exposure);
        }

        inline float3 reinhardToneMapping(float3 color, float exposure) {
            color *= exposure;
            return threeSaturate(color / (float3(1.0f) + color));
        }

        inline float3 cineonToneMapping(float3 color, float exposure) {
            color *= exposure;
            color = max(float3(0.0f), color - 0.004f);
            float3 numerator = color * (6.2f * color + 0.5f);
            float3 denominator = color * (6.2f * color + 1.7f) + 0.06f;
            float3 ratio = numerator / denominator;
            return float3(
                pow(ratio.x, 2.2f),
                pow(ratio.y, 2.2f),
                pow(ratio.z, 2.2f)
            );
        }

        inline float3 RRTAndODTFit(float3 v) {
            float3 a = v * (v + 0.0245786f) - 0.000090537f;
            float3 b = v * (0.983729f * v + 0.4329510f) + 0.238081f;
            return a / b;
        }

        inline float3 acesFilmicToneMapping(float3 color, float exposure) {
            const float3x3 ACESInputMat = float3x3(
                float3(0.59719f, 0.07600f, 0.02840f),
                float3(0.35458f, 0.90834f, 0.13383f),
                float3(0.04823f, 0.01566f, 0.83777f)
            );
            const float3x3 ACESOutputMat = float3x3(
                float3( 1.60475f, -0.10208f, -0.00327f),
                float3(-0.53108f,  1.10813f, -0.07276f),
                float3(-0.07367f, -0.00605f,  1.07602f)
            );
            color *= exposure / 0.6f;
            color = ACESInputMat * color;
            color = RRTAndODTFit(color);
            color = ACESOutputMat * color;
            return threeSaturate(color);
        }

        inline float3 agxDefaultContrastApprox(float3 x) {
            float3 x2 = x * x;
            float3 x4 = x2 * x2;
            return 15.5f * x4 * x2
                - 40.14f * x4 * x
                + 31.96f * x4
                - 6.868f * x2 * x
                + 0.4298f * x2
                + 0.1191f * x
                - 0.00232f;
        }

        inline float3 agxToneMapping(float3 color, float exposure) {
            const float3x3 LINEAR_REC2020_TO_LINEAR_SRGB = float3x3(
                float3(1.6605f, -0.1246f, -0.0182f),
                float3(-0.5876f, 1.1329f, -0.1006f),
                float3(-0.0728f, -0.0083f, 1.1187f)
            );
            const float3x3 LINEAR_SRGB_TO_LINEAR_REC2020 = float3x3(
                float3(0.6274f, 0.0691f, 0.0164f),
                float3(0.3293f, 0.9195f, 0.0880f),
                float3(0.0433f, 0.0113f, 0.8956f)
            );
            const float3x3 AgXInsetMatrix = float3x3(
                float3(0.856627153315983f, 0.137318972929847f, 0.11189821299995f),
                float3(0.0951212405381588f, 0.761241990602591f, 0.0767994186031903f),
                float3(0.0482516061458583f, 0.101439036467562f, 0.811302368396859f)
            );
            const float3x3 AgXOutsetMatrix = float3x3(
                float3(1.1271005818144368f, -0.1413297634984383f, -0.14132976349843826f),
                float3(-0.11060664309660323f, 1.157823702216272f, -0.11060664309660294f),
                float3(-0.016493938717834573f, -0.016493938717834257f, 1.2519364065950405f)
            );
            const float AgxMinEv = -12.47393f;
            const float AgxMaxEv = 4.026069f;

            color *= exposure;
            color = LINEAR_SRGB_TO_LINEAR_REC2020 * color;
            color = AgXInsetMatrix * color;
            color = max(color, float3(1e-10f));
            color = float3(log2(color.x), log2(color.y), log2(color.z));
            color = (color - float3(AgxMinEv)) / (AgxMaxEv - AgxMinEv);
            color = clamp(color, 0.0f, 1.0f);
            color = agxDefaultContrastApprox(color);
            color = AgXOutsetMatrix * color;
            color = max(float3(0.0f), color);
            color = float3(
                pow(color.x, 2.2f),
                pow(color.y, 2.2f),
                pow(color.z, 2.2f)
            );
            color = LINEAR_REC2020_TO_LINEAR_SRGB * color;
            return clamp(color, 0.0f, 1.0f);
        }

        inline float3 neutralToneMapping(float3 color, float exposure) {
            const float StartCompression = 0.8f - 0.04f;
            const float Desaturation = 0.15f;

            color *= exposure;

            float x = min(color.x, min(color.y, color.z));
            float offset = x < 0.08f ? x - 6.25f * x * x : 0.04f;
            color -= float3(offset);
            float peak = max(color.x, max(color.y, color.z));
            if (peak < StartCompression) {
                return color;
            }

            float d = 1.0f - StartCompression;
            float newPeak = 1.0f - d * d / (peak + d - StartCompression);
            color *= newPeak / peak;
            float g = 1.0f - 1.0f / (Desaturation * (peak - newPeak) + 1.0f);
            return mix(color, float3(newPeak), g);
        }

        inline float3 customToneMapping(float3 color, float exposure) {
            return color;
        }

        #if defined( TONE_MAPPING_ACES )
        #define THREE_TONE_MAPPING(color, exposure) acesFilmicToneMapping(color, exposure)
        #elif defined( TONE_MAPPING_AGX )
        #define THREE_TONE_MAPPING(color, exposure) agxToneMapping(color, exposure)
        #elif defined( TONE_MAPPING_NEUTRAL )
        #define THREE_TONE_MAPPING(color, exposure) neutralToneMapping(color, exposure)
        #elif defined( TONE_MAPPING_CINEON )
        #define THREE_TONE_MAPPING(color, exposure) cineonToneMapping(color, exposure)
        #elif defined( TONE_MAPPING_REINHARD )
        #define THREE_TONE_MAPPING(color, exposure) reinhardToneMapping(color, exposure)
        #elif defined( TONE_MAPPING_CUSTOM )
        #define THREE_TONE_MAPPING(color, exposure) customToneMapping(color, exposure)
        #else
        #define THREE_TONE_MAPPING(color, exposure) linearToneMapping(color, exposure)
        #endif

        #endif
        """,
        "tonemapping_fragment": """
        #ifdef TONE_MAPPING
            fragColor.rgb = THREE_TONE_MAPPING( fragColor.rgb, uniforms.toneMappingExposure );
        #endif
        """,
        "colorspace_pars_fragment": """
        #include <three:color>

        inline float4 linearTransferOETF(float4 value) {
            return value;
        }

        inline float4 sRGBTransferEOTF(float4 value) {
            return float4(threeSRGBToLinear(value.rgb), value.a);
        }

        inline float4 sRGBTransferOETF(float4 value) {
            return float4(threeLinearToSRGB(value.rgb), value.a);
        }

        #ifdef SRGB_TRANSFER
        inline float4 linearToOutputTexel(float4 value) {
            return sRGBTransferOETF(value);
        }
        #else
        inline float4 linearToOutputTexel(float4 value) {
            return linearTransferOETF(value);
        }
        #endif
        """,
        "colorspace_fragment": """
        fragColor = linearToOutputTexel( fragColor );
        """,
        "opaque_fragment": """
        fragColor = float4( outgoingLight, diffuseColor.a );
        """,
        "worldpos_vertex": """
        #if defined( USE_ENVMAP ) || defined( DISTANCE ) || defined( USE_SHADOWMAP ) || defined( USE_TRANSMISSION )
            float4 worldPosition = float4( transformed, 1.0f );
        #ifdef USE_BATCHING
            worldPosition = batchingMatrix * worldPosition;
        #endif
        #ifdef USE_INSTANCING
            worldPosition = instanceMatrix * worldPosition;
        #endif
            worldPosition = uniforms.modelMatrix * worldPosition;
        #endif
        """,
        "begin_vertex": """
        float3 transformed = float3( position );
        """,
        "instancing_pars_vertex": """
        #ifdef USE_INSTANCING
            float4x4 instanceMatrix = float4x4(
                in.instanceMatrix0,
                in.instanceMatrix1,
                in.instanceMatrix2,
                in.instanceMatrix3
            );
        #endif
        #ifdef USE_INSTANCING_COLOR
            float3 instanceColor = in.instanceColor;
        #endif
        """,
        "batching_pars_vertex": """
        #ifdef USE_BATCHING
            float4x4 batchingMatrix = float4x4(
                in.batchingMatrix0,
                in.batchingMatrix1,
                in.batchingMatrix2,
                in.batchingMatrix3
            );
        #endif
        #ifdef USE_BATCHING_COLOR
            float4 batchingColor = in.batchingColor;
        #endif
        """,
        "project_vertex": """
        float4 mvPosition = float4( transformed, 1.0f );
        #ifdef USE_BATCHING
            mvPosition = batchingMatrix * mvPosition;
        #endif
        #ifdef USE_INSTANCING
            mvPosition = instanceMatrix * mvPosition;
        #endif
        mvPosition = uniforms.modelViewMatrix * mvPosition;
        out.position = uniforms.projectionMatrix * mvPosition;
        """,
        "litUniforms": """
        #ifndef THREE_LIT_UNIFORMS
        #define THREE_LIT_UNIFORMS

        // Layout offsets in bytes: modelViewMatrix 0, projectionMatrix 64, normalMatrix 128,
        // mapTransform 176, emissiveMapTransform 224, roughnessMapTransform 272,
        // metalnessMapTransform 320, color 368, emissive 384, specular 400, material 416,
        // fogColor 432, cameraPosition 448, opacity 464, alphaTest 468, fogNear 472, fogFar 476,
        // fogDensity 480, toneMappingExposure 484, modelMatrix 496; stride 560.
        struct ThreeLitUniforms {
            float4x4 modelViewMatrix;
            float4x4 projectionMatrix;
            float3x3 normalMatrix;
            float3x3 mapTransform;
            float3x3 emissiveMapTransform;
            float3x3 roughnessMapTransform;
            float3x3 metalnessMapTransform;
            // rgb is the material diffuse color; opacity is applied separately.
            float4 color;
            // rgb is emissive radiance already scaled by emissiveIntensity.
            float4 emissive;
            // rgb is the Phong specular color; w is shininess.
            float4 specular;
            // x is roughness; y is metalness; z is the receiveShadow flag.
            float4 material;
            float3 fogColor;
            float3 cameraPosition;
            float opacity;
            float alphaTest;
            float fogNear;
            float fogFar;
            float fogDensity;
            float toneMappingExposure;
            float4x4 modelMatrix;
        };

        #endif
        """,
        "pointsUniforms": """
        #ifndef THREE_POINTS_UNIFORMS
        #define THREE_POINTS_UNIFORMS

        // Layout offsets in bytes: modelViewMatrix 0, projectionMatrix 64, mapTransform 128,
        // color 176, fogColor 192, opacity 208, alphaTest 212, size 216, scale 220, fogNear 224,
        // fogFar 228, fogDensity 232, toneMappingExposure 236; stride 240.
        struct ThreePointsUniforms {
            float4x4 modelViewMatrix;
            float4x4 projectionMatrix;
            float3x3 mapTransform;
            // rgb is the material diffuse color; opacity is applied separately.
            float4 color;
            float3 fogColor;
            float opacity;
            float alphaTest;
            float size;
            float scale;
            float fogNear;
            float fogFar;
            float fogDensity;
            float toneMappingExposure;
        };

        #endif
        """,
        "spriteUniforms": """
        #ifndef THREE_SPRITE_UNIFORMS
        #define THREE_SPRITE_UNIFORMS

        // Layout offsets in bytes: modelViewMatrix 0, modelMatrix 64, projectionMatrix 128,
        // mapTransform 192, color 240, fogColor 256, center 272, rotation 280, opacity 284,
        // alphaTest 288, fogNear 292, fogFar 296, fogDensity 300, toneMappingExposure 304;
        // size 308, stride 320.
        struct ThreeSpriteUniforms {
            float4x4 modelViewMatrix;
            float4x4 modelMatrix;
            float4x4 projectionMatrix;
            float3x3 mapTransform;
            // rgb is the material diffuse color; opacity is applied separately.
            float4 color;
            float3 fogColor;
            float2 center;
            float rotation;
            float opacity;
            float alphaTest;
            float fogNear;
            float fogFar;
            float fogDensity;
            float toneMappingExposure;
        };

        #endif
        """,
        "lightingUniforms": """
        #ifndef THREE_LIGHTING_UNIFORMS
        #define THREE_LIGHTING_UNIFORMS

        struct ThreeDirectionalLight {
            float4 direction;
            float4 color;
        };

        struct ThreePointLight {
            float4 positionDistance;
            float4 colorDecay;
        };

        struct ThreeSpotLight {
            float4 positionDistance;
            float4 colorDecay;
            float4 directionConeCos;
            float4 penumbraCos;
        };

        struct ThreeHemisphereLight {
            float4 direction;
            float4 skyColor;
            float4 groundColor;
        };

        // Layout offsets in bytes: ambient 0, counts 16, directionalLights 32, pointLights 160,
        // spotLights 288, hemisphereLights 544; size 736.
        struct ThreeLightingUniforms {
            float4 ambient;
            uint4 counts;
            ThreeDirectionalLight directionalLights[4];
            ThreePointLight pointLights[4];
            ThreeSpotLight spotLights[4];
            ThreeHemisphereLight hemisphereLights[4];
        };

        #endif
        """,
        "shadowUniforms": """
        #ifndef THREE_SHADOW_UNIFORMS
        #define THREE_SHADOW_UNIFORMS

        // Layout offsets in bytes: matrix 0, params 64, texelSize 80; stride 96.
        struct ThreeShadowSlot {
            float4x4 matrix;
            // x is bias, y is normalBias, z is radius, w is shadow intensity (0 disables).
            float4 params;
            // xy is the inverse shadow map size in texels.
            float4 texelSize;
        };

        // Layout offsets in bytes: directional 0, spot 384; stride 768.
        struct ThreeShadowUniforms {
            ThreeShadowSlot directional[ 4 ];
            ThreeShadowSlot spot[ 4 ];
        };

        // Layout offsets in bytes: lightPosition 0, params 16, texelSize 32; stride 48.
        struct ThreePointShadowSlot {
            // xyz is the world-space light position.
            float4 lightPosition;
            // x is bias, y is normalBias, z is radius, w is shadow intensity (0 disables).
            float4 params;
            // xy is the inverse cube face size in texels; z and w are near and far planes.
            float4 texelSize;
        };

        // Layout offsets in bytes: point 0; stride 192.
        struct ThreePointShadowUniforms {
            ThreePointShadowSlot point[ 4 ];
        };

        #endif
        """,
        "shadow_pars_fragment": """
        #if defined( USE_SHADOWMAP )
            float3 vShadowWorldPosition;
            float3 vShadowWorldNormal;
        #endif
        """,
        "shadowmap_pars_fragment": """
        #if defined( USE_SHADOWMAP )

        #define dirShadowSampler0 threeShadowSampler
        #define dirShadowSampler1 threeShadowSampler
        #define dirShadowSampler2 threeShadowSampler
        #define dirShadowSampler3 threeShadowSampler
        #define spotShadowSampler0 threeShadowSampler
        #define spotShadowSampler1 threeShadowSampler
        #define spotShadowSampler2 threeShadowSampler
        #define spotShadowSampler3 threeShadowSampler

        inline float threeShadowCompare(
            texture2d<float> shadowMap,
            sampler shadowSampler,
            float2 uv,
            float referenceDepth
        ) {
            float storedDepth = shadowMap.sample( shadowSampler, uv ).r;
            return referenceDepth <= storedDepth ? 1.0f : 0.0f;
        }

        inline float threeSampleShadowMap(
            texture2d<float> shadowMap,
            sampler shadowSampler,
            constant ThreeShadowSlot &slot,
            float2 uv,
            float referenceDepth
        ) {
        #if defined( SHADOWMAP_TYPE_BASIC )
            return threeShadowCompare( shadowMap, shadowSampler, uv, referenceDepth );
        #else
            float radius = max( slot.params.z, 0.0f );
            float2 radiusTexels = slot.texelSize.xy * radius;
            float sum = 0.0f;
            float totalWeight = 0.0f;
            for ( int dy = -1; dy <= 1; dy ++ ) {
                for ( int dx = -1; dx <= 1; dx ++ ) {
                    float2 offset = float2( float( dx ), float( dy ) ) * radiusTexels;
                    float weight = 1.0f;
        #if defined( SHADOWMAP_TYPE_PCF_SOFT )
                    weight = ( dx == 0 ? 2.0f : 1.0f ) * ( dy == 0 ? 2.0f : 1.0f );
        #endif
                    sum += weight * threeShadowCompare(
                        shadowMap,
                        shadowSampler,
                        uv + offset,
                        referenceDepth
                    );
                    totalWeight += weight;
                }
            }
            return sum / totalWeight;
        #endif
        }

        inline float threeEvaluateShadow(
            texture2d<float> shadowMap,
            sampler shadowSampler,
            constant ThreeShadowSlot &slot,
            float4 shadowCoord
        ) {
            if ( slot.params.w <= 0.0f ) {
                return 1.0f;
            }
            if ( shadowCoord.w <= 0.0f ) {
                return 1.0f;
            }
            float3 coord = shadowCoord.xyz / shadowCoord.w;
            float referenceDepth = coord.z + slot.params.x;
            if (
                coord.x < 0.0f || coord.x > 1.0f ||
                coord.y < 0.0f || coord.y > 1.0f ||
                coord.z < 0.0f || referenceDepth > 1.0f
            ) {
                return 1.0f;
            }
            float shadow = threeSampleShadowMap(
                shadowMap,
                shadowSampler,
                slot,
                coord.xy,
                referenceDepth
            );
            return 1.0f - slot.params.w * ( 1.0f - shadow );
        }

        inline float threeComputeShadowFactor(
            texture2d<float> shadowMap,
            sampler shadowSampler,
            constant ThreeShadowSlot &slot,
            float4 shadowCoord
        ) {
            return threeEvaluateShadow( shadowMap, shadowSampler, slot, shadowCoord );
        }

        inline float threeDirectionalShadowFactor(
            uint index,
            constant ThreeShadowSlot &slot,
            float3 worldPosition,
            float3 worldNormal,
            texture2d<float> map0,
            sampler s0,
            texture2d<float> map1,
            sampler s1,
            texture2d<float> map2,
            sampler s2,
            texture2d<float> map3,
            sampler s3
        ) {
            if ( slot.params.w <= 0.0f ) {
                return 1.0f;
            }
            float4 shadowCoord = slot.matrix
                * float4( worldPosition + worldNormal * slot.params.y, 1.0f );
            if ( index == 0u ) {
                return threeComputeShadowFactor( map0, s0, slot, shadowCoord );
            } else if ( index == 1u ) {
                return threeComputeShadowFactor( map1, s1, slot, shadowCoord );
            } else if ( index == 2u ) {
                return threeComputeShadowFactor( map2, s2, slot, shadowCoord );
            } else if ( index == 3u ) {
                return threeComputeShadowFactor( map3, s3, slot, shadowCoord );
            }
            return 1.0f;
        }

        inline float threeSpotShadowFactor(
            uint index,
            constant ThreeShadowSlot &slot,
            float3 worldPosition,
            float3 worldNormal,
            texture2d<float> map0,
            sampler s0,
            texture2d<float> map1,
            sampler s1,
            texture2d<float> map2,
            sampler s2,
            texture2d<float> map3,
            sampler s3
        ) {
            if ( slot.params.w <= 0.0f ) {
                return 1.0f;
            }
            float4 shadowCoord = slot.matrix
                * float4( worldPosition + worldNormal * slot.params.y, 1.0f );
            if ( index == 0u ) {
                return threeComputeShadowFactor( map0, s0, slot, shadowCoord );
            } else if ( index == 1u ) {
                return threeComputeShadowFactor( map1, s1, slot, shadowCoord );
            } else if ( index == 2u ) {
                return threeComputeShadowFactor( map2, s2, slot, shadowCoord );
            } else if ( index == 3u ) {
                return threeComputeShadowFactor( map3, s3, slot, shadowCoord );
            }
            return 1.0f;
        }

        inline float threePointShadowCompare(
            texture2d_array<float> shadowMap,
            sampler shadowSampler,
            float2 uv,
            uint slice,
            float referenceDepth
        ) {
            float storedDepth = shadowMap.sample( shadowSampler, uv, slice ).r;
            return referenceDepth <= storedDepth ? 1.0f : 0.0f;
        }

        inline float threeSamplePointShadowMap(
            texture2d_array<float> shadowMap,
            sampler shadowSampler,
            constant ThreePointShadowSlot &slot,
            float2 uv,
            uint slice,
            float referenceDepth
        ) {
        #if defined( SHADOWMAP_TYPE_BASIC )
            return threePointShadowCompare( shadowMap, shadowSampler, uv, slice, referenceDepth );
        #else
            float radius = max( slot.params.z, 0.0f );
            float2 radiusTexels = slot.texelSize.xy * radius;
            float sum = 0.0f;
            float totalWeight = 0.0f;
            for ( int dy = -1; dy <= 1; dy ++ ) {
                for ( int dx = -1; dx <= 1; dx ++ ) {
                    float2 offset = float2( float( dx ), float( dy ) ) * radiusTexels;
                    float weight = 1.0f;
        #if defined( SHADOWMAP_TYPE_PCF_SOFT )
                    weight = ( dx == 0 ? 2.0f : 1.0f ) * ( dy == 0 ? 2.0f : 1.0f );
        #endif
                    sum += weight * threePointShadowCompare(
                        shadowMap,
                        shadowSampler,
                        uv + offset,
                        slice,
                        referenceDepth
                    );
                    totalWeight += weight;
                }
            }
            return sum / totalWeight;
        #endif
        }

        inline float threePointShadowFactor(
            uint index,
            constant ThreePointShadowSlot &slot,
            float3 worldPosition,
            float3 worldNormal,
            texture2d_array<float> map0,
            sampler s0,
            texture2d_array<float> map1,
            sampler s1,
            texture2d_array<float> map2,
            sampler s2,
            texture2d_array<float> map3,
            sampler s3
        ) {
            if ( slot.params.w <= 0.0f ) {
                return 1.0f;
            }
            float nearPlane = slot.texelSize.z;
            float farPlane = slot.texelSize.w;
            float depthRange = farPlane - nearPlane;
            if ( depthRange <= 0.0f ) {
                return 1.0f;
            }
            float3 lightToPosition = worldPosition + worldNormal * slot.params.y - slot.lightPosition.xyz;
            float3 absPosition = abs( lightToPosition );
            float faceDepth = max( max( absPosition.x, absPosition.y ), absPosition.z );
            if ( faceDepth < nearPlane || faceDepth > farPlane || faceDepth <= 0.0f ) {
                return 1.0f;
            }
            uint slice;
            float2 uv;
            if ( absPosition.x >= absPosition.y && absPosition.x >= absPosition.z ) {
                if ( lightToPosition.x >= 0.0f ) {
                    slice = 0u;
                    uv = float2(
                        0.5f - 0.5f * lightToPosition.z / faceDepth,
                        0.5f + 0.5f * lightToPosition.y / faceDepth
                    );
                } else {
                    slice = 1u;
                    uv = float2(
                        0.5f + 0.5f * lightToPosition.z / faceDepth,
                        0.5f + 0.5f * lightToPosition.y / faceDepth
                    );
                }
            } else if ( absPosition.y >= absPosition.z ) {
                if ( lightToPosition.y >= 0.0f ) {
                    slice = 2u;
                    uv = float2(
                        0.5f + 0.5f * lightToPosition.x / faceDepth,
                        0.5f - 0.5f * lightToPosition.z / faceDepth
                    );
                } else {
                    slice = 3u;
                    uv = float2(
                        0.5f + 0.5f * lightToPosition.x / faceDepth,
                        0.5f + 0.5f * lightToPosition.z / faceDepth
                    );
                }
            } else {
                if ( lightToPosition.z >= 0.0f ) {
                    slice = 4u;
                    uv = float2(
                        0.5f + 0.5f * lightToPosition.x / faceDepth,
                        0.5f + 0.5f * lightToPosition.y / faceDepth
                    );
                } else {
                    slice = 5u;
                    uv = float2(
                        0.5f - 0.5f * lightToPosition.x / faceDepth,
                        0.5f + 0.5f * lightToPosition.y / faceDepth
                    );
                }
            }
            float referenceDepth = ( farPlane * ( faceDepth - nearPlane ) )
                / ( faceDepth * depthRange )
                + slot.params.x;
            float shadow;
            if ( index == 0u ) {
                shadow = threeSamplePointShadowMap( map0, s0, slot, uv, slice, referenceDepth );
            } else if ( index == 1u ) {
                shadow = threeSamplePointShadowMap( map1, s1, slot, uv, slice, referenceDepth );
            } else if ( index == 2u ) {
                shadow = threeSamplePointShadowMap( map2, s2, slot, uv, slice, referenceDepth );
            } else if ( index == 3u ) {
                shadow = threeSamplePointShadowMap( map3, s3, slot, uv, slice, referenceDepth );
            } else {
                return 1.0f;
            }
            return 1.0f - slot.params.w * ( 1.0f - shadow );
        }

        #endif
        """,
        "shadowmap_texture_pars_fragment": """
        #if defined( USE_SHADOWMAP )
            , texture2d<float> dirShadowMap0 [[texture(8)]]
            , texture2d<float> dirShadowMap1 [[texture(9)]]
            , texture2d<float> dirShadowMap2 [[texture(10)]]
            , texture2d<float> dirShadowMap3 [[texture(11)]]
            , texture2d<float> spotShadowMap0 [[texture(12)]]
            , texture2d<float> spotShadowMap1 [[texture(13)]]
            , texture2d<float> spotShadowMap2 [[texture(14)]]
            , texture2d<float> spotShadowMap3 [[texture(15)]]
            , sampler threeShadowSampler [[sampler(15)]]
        #endif
        #if defined( USE_SHADOWMAP ) && defined( NUM_POINT_LIGHT_SHADOWS ) && NUM_POINT_LIGHT_SHADOWS > 0
            , texture2d_array<float> pointShadowMap0 [[texture(25)]]
            , texture2d_array<float> pointShadowMap1 [[texture(26)]]
            , texture2d_array<float> pointShadowMap2 [[texture(27)]]
            , texture2d_array<float> pointShadowMap3 [[texture(28)]]
        #endif
        """,
        "normal_pars_vertex": """
        float3 vNormal;
        """,
        "normal_vertex": """
        float3 transformedNormal = normal;
        #ifdef USE_BATCHING
            float3x3 batchingNormalMatrix = float3x3(
                batchingMatrix[ 0 ].xyz,
                batchingMatrix[ 1 ].xyz,
                batchingMatrix[ 2 ].xyz
            );
            transformedNormal /= float3(
                dot( batchingNormalMatrix[ 0 ], batchingNormalMatrix[ 0 ] ),
                dot( batchingNormalMatrix[ 1 ], batchingNormalMatrix[ 1 ] ),
                dot( batchingNormalMatrix[ 2 ], batchingNormalMatrix[ 2 ] )
            );
            transformedNormal = batchingNormalMatrix * transformedNormal;
        #endif
        #ifdef USE_INSTANCING
            float3x3 instancingNormalMatrix = float3x3(
                instanceMatrix[ 0 ].xyz,
                instanceMatrix[ 1 ].xyz,
                instanceMatrix[ 2 ].xyz
            );
            transformedNormal /= float3(
                dot( instancingNormalMatrix[ 0 ], instancingNormalMatrix[ 0 ] ),
                dot( instancingNormalMatrix[ 1 ], instancingNormalMatrix[ 1 ] ),
                dot( instancingNormalMatrix[ 2 ], instancingNormalMatrix[ 2 ] )
            );
            transformedNormal = instancingNormalMatrix * transformedNormal;
        #endif
        transformedNormal = uniforms.normalMatrix * transformedNormal;
        #ifdef FLIP_SIDED
            transformedNormal = - transformedNormal;
        #endif
        float transformedNormalLength = length( transformedNormal );
        out.vNormal = transformedNormalLength > 1e-6f
            ? transformedNormal / transformedNormalLength
            : float3( 0.0f, 0.0f, 1.0f );
        """,
        "normal_pars_fragment": """
        float3 vNormal;
        """,
        "normal_fragment_begin": """
        float faceDirection = frontFacing ? 1.0f : -1.0f;
        #ifdef FLAT_SHADED
            float3 flatNormalFdx = dfdx( in.vViewPosition );
            float3 flatNormalFdy = dfdy( in.vViewPosition );
            float3 flatNormal = cross( flatNormalFdx, flatNormalFdy );
            float flatNormalLength = length( flatNormal );
            float3 normal = flatNormalLength > 1e-6f
                ? flatNormal / flatNormalLength
                : float3( 0.0f, 0.0f, 1.0f );
        #else
            float3 normal = in.vNormal;
            float normalLength = length( normal );
            normal = normalLength > 1e-6f ? normal / normalLength : float3( 0.0f, 0.0f, 1.0f );
        #ifdef DOUBLE_SIDED
            normal *= faceDirection;
        #endif
        #endif
        #if defined( USE_NORMALMAP_TANGENTSPACE ) || defined( USE_CLEARCOAT_NORMALMAP )
        #if defined( USE_NORMALMAP )
            float2 tbnFrameUv = in.vNormalMapUv;
        #elif defined( USE_CLEARCOAT_NORMALMAP )
            float2 tbnFrameUv = in.vClearcoatNormalMapUv;
        #else
            float2 tbnFrameUv = in.vUv;
        #endif
            float3x3 tbn = threeTangentFrame( - in.vViewPosition, normal, tbnFrameUv );
        #ifdef DOUBLE_SIDED
            tbn[ 0 ] *= faceDirection;
            tbn[ 1 ] *= faceDirection;
        #endif
        #ifdef USE_CLEARCOAT_NORMALMAP
            float3x3 tbn2 = threeTangentFrame( - in.vViewPosition, normal, in.vClearcoatNormalMapUv );
        #ifdef DOUBLE_SIDED
            tbn2[ 0 ] *= faceDirection;
            tbn2[ 1 ] *= faceDirection;
        #endif
        #endif
        #endif
        float3 nonPerturbedNormal = normal;
        """,
        "lights_pars_begin": """
        #ifndef THREE_LIGHTS_PARS_BEGIN
        #define THREE_LIGHTS_PARS_BEGIN

        struct ThreeReflectedLight {
            float3 directDiffuse;
            float3 directSpecular;
            float3 indirectDiffuse;
            float3 indirectSpecular;
        };

        inline float3 threeSafeNormalize(float3 vector, float3 fallback) {
            float vectorLength = length( vector );
            return vectorLength > 1e-6f ? vector / vectorLength : fallback;
        }

        inline float threeDistanceAttenuation(float lightDistance, float cutoffDistance, float decayExponent) {
            float distanceFalloff = 1.0f / max( pow( lightDistance, decayExponent ), 0.01f );
            if ( cutoffDistance > 0.0f ) {
                float ratio = saturate( lightDistance / cutoffDistance );
                float ratio2 = ratio * ratio;
                float window = saturate( 1.0f - ratio2 * ratio2 );
                distanceFalloff *= window * window;
            }
            return distanceFalloff;
        }

        inline float threeSpotAttenuation(float coneCos, float penumbraCos, float angleCos) {
            float width = max( penumbraCos - coneCos, 1e-5f );
            float t = saturate( ( angleCos - coneCos ) / width );
            return t * t * ( 3.0f - 2.0f * t );
        }

        inline float3 threeAmbientIrradiance(constant ThreeLightingUniforms &lights, float3 normal) {
            float3 irradiance = lights.ambient.rgb;
            uint count = lights.counts.w;
            for ( uint i = 0u; i < count; i++ ) {
                ThreeHemisphereLight hemi = lights.hemisphereLights[ i ];
                float dotNL = dot( normal, hemi.direction.xyz );
                float hemiWeight = 0.5f * dotNL + 0.5f;
                irradiance += hemi.groundColor.rgb + ( hemi.skyColor.rgb - hemi.groundColor.rgb ) * hemiWeight;
            }
            return irradiance;
        }

        #endif
        """,
        "bsdfs": """
        #ifndef THREE_BSDFS
        #define THREE_BSDFS

        inline float3 threeBRDFLambert(float3 diffuseColor) {
            return diffuseColor * THREE_INV_PI;
        }

        inline float3 threeFSchlick(float3 f0, float f90, float dotVH) {
            float fresnel = exp2( ( - 5.55473f * dotVH - 6.98316f ) * dotVH );
            return f0 * ( 1.0f - fresnel ) + float3( f90 * fresnel );
        }

        inline float threeDBlinnPhong(float shininess, float dotNH) {
            return THREE_INV_PI * ( shininess * 0.5f + 1.0f ) * pow( dotNH, shininess );
        }

        inline float3 threeBRDFBlinnPhong(
            float3 lightDir,
            float3 viewDir,
            float3 normal,
            float3 specularColor,
            float shininess
        ) {
            float3 halfDir = threeSafeNormalize( lightDir + viewDir, normal );
            float dotNH = saturate( dot( normal, halfDir ) );
            float dotVH = saturate( dot( viewDir, halfDir ) );
            float3 F = threeFSchlick( specularColor, 1.0f, dotVH );
            float G = 0.25f;
            float D = threeDBlinnPhong( shininess, dotNH );
            return F * ( G * D );
        }

        inline float threeDGGX(float alpha, float dotNH) {
            float a2 = alpha * alpha;
            float denominator = dotNH * dotNH * ( a2 - 1.0f ) + 1.0f;
            return THREE_INV_PI * a2 / max( denominator * denominator, 1e-7f );
        }

        inline float threeVGGXSmithCorrelated(float alpha, float dotNL, float dotNV) {
            float a2 = alpha * alpha;
            float gv = dotNL * sqrt( a2 + ( 1.0f - a2 ) * dotNV * dotNV );
            float gl = dotNV * sqrt( a2 + ( 1.0f - a2 ) * dotNL * dotNL );
            return 0.5f / max( gv + gl, 1e-6f );
        }

        inline float3 threeBRDFGGX(
            float3 lightDir,
            float3 viewDir,
            float3 normal,
            float3 f0,
            float f90,
            float roughness
        ) {
            float clampedRoughness = max( roughness, 0.045f );
            float alpha = clampedRoughness * clampedRoughness;
            float3 halfDir = threeSafeNormalize( lightDir + viewDir, normal );
            float dotNL = saturate( dot( normal, lightDir ) );
            float dotNV = saturate( dot( normal, viewDir ) );
            float dotNH = saturate( dot( normal, halfDir ) );
            float dotVH = saturate( dot( viewDir, halfDir ) );
            float3 F = threeFSchlick( f0, f90, dotVH );
            float V = threeVGGXSmithCorrelated( alpha, dotNL, dotNV );
            float D = threeDGGX( alpha, dotNH );
            return F * ( V * D );
        }

        #endif
        """,
        "backgroundUniforms": """
        #ifndef THREE_BACKGROUND_UNIFORMS
        #define THREE_BACKGROUND_UNIFORMS

        struct ThreeBackgroundUniforms {
            float4x4 inverseViewProjection;
            float3x3 rotation;
            float3x3 uvTransform;
            float backgroundIntensity;
            float backgroundBlurriness;
            float envMapMaxLod;
            float reversedDepth;
            float toneMappingExposure;
        };

        #endif
        """,
        "environmentUniforms": """
        #ifndef THREE_ENVIRONMENT_UNIFORMS
        #define THREE_ENVIRONMENT_UNIFORMS

        struct ThreeEnvironmentUniforms {
            float3x3 viewToWorld;
            float3x3 envMapRotation;
            float envMapIntensity;
            float envMapMaxLod;
        };

        #endif
        """,
        "envmap_pars_fragment": """
        #ifdef USE_ENVMAP
            , texturecube<float> envMap [[texture(24)]]
            , sampler envMapSampler [[sampler(9)]]
        #endif
        """,
        "envmap_physical_pars_fragment": """
        #ifdef USE_ENVMAP

        inline float threeRoughnessToMip(float roughness, float maxLod) {
            float r = clamp(roughness, 0.0f, 1.0f);
            return maxLod * r * (2.0f - r);
        }

        inline float3 threeIBLIrradiance(
            constant ThreeEnvironmentUniforms &env,
            texturecube<float> envMap,
            sampler envMapSampler,
            float3 viewNormal
        ) {
            float3 worldNormal = normalize(env.viewToWorld * viewNormal);
            float3 rotated = normalize(env.envMapRotation * worldNormal);
            float3 color = envMap.sample(
                envMapSampler,
                rotated,
                level(env.envMapMaxLod)
            ).rgb;
            return THREE_PI * color * env.envMapIntensity;
        }

        inline float3 threeIBLRadiance(
            constant ThreeEnvironmentUniforms &env,
            texturecube<float> envMap,
            sampler envMapSampler,
            float3 viewDir,
            float3 normal,
            float roughness
        ) {
            float3 reflectView = reflect(-viewDir, normal);
            float roughness2 = roughness * roughness;
            float roughness4 = roughness2 * roughness2;
            reflectView = normalize(mix(reflectView, normal, roughness4));
            float3 worldReflect = normalize(env.viewToWorld * reflectView);
            float3 rotated = normalize(env.envMapRotation * worldReflect);
            float lod = threeRoughnessToMip(roughness, env.envMapMaxLod);
            float3 color = envMap.sample(envMapSampler, rotated, level(lod)).rgb;
            return color * env.envMapIntensity;
        }

        inline float3 threeEnvironmentBRDF(float3 f0, float roughness, float dotNV) {
            const float4 c0 = float4(-1.0f, -0.0275f, -0.572f, 0.022f);
            const float4 c1 = float4(1.0f, 0.0425f, 1.04f, -0.04f);
            float4 r = roughness * c0 + c1;
            float a004 = min(r.x * r.x, exp2(-9.28f * dotNV)) * r.x + r.y;
            float2 AB = float2(-1.04f, 1.04f) * a004 + r.zw;
            return f0 * AB.x + float3(AB.y);
        }

        #endif
        """,
        "emissivemap_pars_fragment": """
        #ifdef USE_EMISSIVEMAP
            , texture2d<float> emissiveMap [[texture(1)]]
            , sampler emissiveMapSampler [[sampler(1)]]
        #endif
        """,
        "emissivemap_fragment": """
        #ifdef USE_EMISSIVEMAP
            float4 emissiveColor = emissiveMap.sample( emissiveMapSampler, in.vEmissiveMapUv );
            totalEmissiveRadiance *= emissiveColor.rgb;
        #endif
        """,
        "roughnessmap_pars_fragment": """
        #ifdef USE_ROUGHNESSMAP
            , texture2d<float> roughnessMap [[texture(2)]]
            , sampler roughnessMapSampler [[sampler(2)]]
        #endif
        """,
        "roughnessmap_fragment": """
        #ifdef USE_ROUGHNESSMAP
            float4 texelRoughness = roughnessMap.sample( roughnessMapSampler, in.vRoughnessMapUv );
            roughnessFactor *= texelRoughness.g;
        #endif
        """,
        "metalnessmap_pars_fragment": """
        #ifdef USE_METALNESSMAP
            , texture2d<float> metalnessMap [[texture(3)]]
            , sampler metalnessMapSampler [[sampler(3)]]
        #endif
        """,
        "metalnessmap_fragment": """
        #ifdef USE_METALNESSMAP
            float4 texelMetalness = metalnessMap.sample( metalnessMapSampler, in.vMetalnessMapUv );
            metalnessFactor *= texelMetalness.b;
        #endif
        """,
        "materialExtendedUniforms": """
        #ifndef THREE_MATERIAL_EXTENDED_UNIFORMS
        #define THREE_MATERIAL_EXTENDED_UNIFORMS

        // Layout offsets in bytes: transforms 0-768 (16 float3x3 matrices, 48 bytes each),
        // mapParams 768, mapParams2 784, clearcoatParams 800, transmissionParams 816,
        // attenuationColor 832, specularParams 848, specularColor 864; stride 880.
        struct ThreeMaterialExtendedUniforms {
            float3x3 mapTransform;
            float3x3 emissiveMapTransform;
            float3x3 roughnessMapTransform;
            float3x3 metalnessMapTransform;
            float3x3 normalMapTransform;
            float3x3 bumpMapTransform;
            float3x3 displacementMapTransform;
            float3x3 alphaMapTransform;
            float3x3 aoMapTransform;
            float3x3 lightMapTransform;
            float3x3 specularMapTransform;
            float3x3 clearcoatMapTransform;
            float3x3 clearcoatRoughnessMapTransform;
            float3x3 clearcoatNormalMapTransform;
            float3x3 transmissionMapTransform;
            float3x3 thicknessMapTransform;
            // xy is normalScale; z is bumpScale; w is displacementScale.
            float4 mapParams;
            // x is displacementBias; y is aoMapIntensity; z is lightMapIntensity.
            float4 mapParams2;
            // x is clearcoat; y is clearcoatRoughness; zw is clearcoatNormalScale.
            float4 clearcoatParams;
            // x is transmission; y is ior; z is thickness; w is attenuationDistance.
            float4 transmissionParams;
            // rgb is attenuationColor.
            float4 attenuationColor;
            // x is specularIntensity.
            float4 specularParams;
            // rgb is the physical specular color.
            float4 specularColor;
        };

        #endif
        """,
        "surfaceUniforms": """
        #ifndef THREE_SURFACE_UNIFORMS
        #define THREE_SURFACE_UNIFORMS

        // Layout offsets in bytes: modelMatrix 0, modelViewMatrix 64, projectionMatrix 128,
        // normalMatrix 192, color 240, emissive 256, fogColor 272, cameraPosition 288,
        // opacity 304, alphaTest 308, fogNear 312, fogFar 316, fogDensity 320,
        // toneMappingExposure 324, reference 336, params 352; stride 368.
        struct ThreeSurfaceUniforms {
            float4x4 modelMatrix;
            float4x4 modelViewMatrix;
            float4x4 projectionMatrix;
            float3x3 normalMatrix;
            // rgb is the material diffuse color; opacity is applied separately.
            float4 color;
            // rgb is emissive radiance already scaled by emissiveIntensity.
            float4 emissive;
            float3 fogColor;
            float3 cameraPosition;
            float opacity;
            float alphaTest;
            float fogNear;
            float fogFar;
            float fogDensity;
            float toneMappingExposure;
            // xyz is the distance material reference position.
            float4 reference;
            // x is nearDistance; y is farDistance.
            float4 params;
        };

        #endif
        """,
        "dashedParams": """
        #ifndef THREE_DASHED_PARAMS
        #define THREE_DASHED_PARAMS

        struct ThreeDashedParams {
            float scale;
            float dashSize;
            float totalSize;
            float padding;
        };

        #endif
        """,
        "lit_uv_pars_vertex": """
        #if defined( USE_UV ) || defined( USE_ANISOTROPY )
            float2 vUv;
        #endif
        #ifdef USE_MAP
            float2 vMapUv;
        #endif
        #ifdef USE_ALPHAMAP
            float2 vAlphaMapUv;
        #endif
        #ifdef USE_AOMAP
            float2 vAoMapUv;
        #endif
        #ifdef USE_LIGHTMAP
            float2 vLightMapUv;
        #endif
        #ifdef USE_BUMPMAP
            float2 vBumpMapUv;
        #endif
        #ifdef USE_NORMALMAP
            float2 vNormalMapUv;
        #endif
        #ifdef USE_DISPLACEMENTMAP
            float2 vDisplacementMapUv;
        #endif
        #ifdef USE_EMISSIVEMAP
            float2 vEmissiveMapUv;
        #endif
        #ifdef USE_ROUGHNESSMAP
            float2 vRoughnessMapUv;
        #endif
        #ifdef USE_METALNESSMAP
            float2 vMetalnessMapUv;
        #endif
        #ifdef USE_SPECULARMAP
            float2 vSpecularMapUv;
        #endif
        #ifdef USE_CLEARCOATMAP
            float2 vClearcoatMapUv;
        #endif
        #ifdef USE_CLEARCOAT_ROUGHNESSMAP
            float2 vClearcoatRoughnessMapUv;
        #endif
        #ifdef USE_CLEARCOAT_NORMALMAP
            float2 vClearcoatNormalMapUv;
        #endif
        #ifdef USE_TRANSMISSIONMAP
            float2 vTransmissionMapUv;
        #endif
        #ifdef USE_THICKNESSMAP
            float2 vThicknessMapUv;
        #endif
        """,
        "lit_uv_vertex": """
        #if defined( USE_UV ) || defined( USE_ANISOTROPY )
            out.vUv = uv;
        #endif
        #ifdef USE_MAP
        #ifndef MAP_UV
        #define MAP_UV uv
        #endif
            out.vMapUv = ( extended.mapTransform * float3( MAP_UV, 1.0f ) ).xy;
        #endif
        #ifdef USE_ALPHAMAP
        #ifndef ALPHAMAP_UV
        #define ALPHAMAP_UV uv
        #endif
            out.vAlphaMapUv = ( extended.alphaMapTransform * float3( ALPHAMAP_UV, 1.0f ) ).xy;
        #endif
        #ifdef USE_AOMAP
        #ifndef AOMAP_UV
        #define AOMAP_UV uv
        #endif
            out.vAoMapUv = ( extended.aoMapTransform * float3( AOMAP_UV, 1.0f ) ).xy;
        #endif
        #ifdef USE_LIGHTMAP
        #ifndef LIGHTMAP_UV
        #define LIGHTMAP_UV uv
        #endif
            out.vLightMapUv = ( extended.lightMapTransform * float3( LIGHTMAP_UV, 1.0f ) ).xy;
        #endif
        #ifdef USE_BUMPMAP
        #ifndef BUMPMAP_UV
        #define BUMPMAP_UV uv
        #endif
            out.vBumpMapUv = ( extended.bumpMapTransform * float3( BUMPMAP_UV, 1.0f ) ).xy;
        #endif
        #ifdef USE_NORMALMAP
        #ifndef NORMALMAP_UV
        #define NORMALMAP_UV uv
        #endif
            out.vNormalMapUv = ( extended.normalMapTransform * float3( NORMALMAP_UV, 1.0f ) ).xy;
        #endif
        #ifdef USE_DISPLACEMENTMAP
        #ifndef DISPLACEMENTMAP_UV
        #define DISPLACEMENTMAP_UV uv
        #endif
            out.vDisplacementMapUv = ( extended.displacementMapTransform * float3( DISPLACEMENTMAP_UV, 1.0f ) ).xy;
        #endif
        #ifdef USE_EMISSIVEMAP
        #ifndef EMISSIVEMAP_UV
        #define EMISSIVEMAP_UV uv
        #endif
            out.vEmissiveMapUv = ( extended.emissiveMapTransform * float3( EMISSIVEMAP_UV, 1.0f ) ).xy;
        #endif
        #ifdef USE_ROUGHNESSMAP
        #ifndef ROUGHNESSMAP_UV
        #define ROUGHNESSMAP_UV uv
        #endif
            out.vRoughnessMapUv = ( extended.roughnessMapTransform * float3( ROUGHNESSMAP_UV, 1.0f ) ).xy;
        #endif
        #ifdef USE_METALNESSMAP
        #ifndef METALNESSMAP_UV
        #define METALNESSMAP_UV uv
        #endif
            out.vMetalnessMapUv = ( extended.metalnessMapTransform * float3( METALNESSMAP_UV, 1.0f ) ).xy;
        #endif
        #ifdef USE_SPECULARMAP
        #ifndef SPECULARMAP_UV
        #define SPECULARMAP_UV uv
        #endif
            out.vSpecularMapUv = ( extended.specularMapTransform * float3( SPECULARMAP_UV, 1.0f ) ).xy;
        #endif
        #ifdef USE_CLEARCOATMAP
        #ifndef CLEARCOATMAP_UV
        #define CLEARCOATMAP_UV uv
        #endif
            out.vClearcoatMapUv = ( extended.clearcoatMapTransform * float3( CLEARCOATMAP_UV, 1.0f ) ).xy;
        #endif
        #ifdef USE_CLEARCOAT_ROUGHNESSMAP
        #ifndef CLEARCOAT_ROUGHNESSMAP_UV
        #define CLEARCOAT_ROUGHNESSMAP_UV uv
        #endif
            out.vClearcoatRoughnessMapUv = ( extended.clearcoatRoughnessMapTransform * float3( CLEARCOAT_ROUGHNESSMAP_UV, 1.0f ) ).xy;
        #endif
        #ifdef USE_CLEARCOAT_NORMALMAP
        #ifndef CLEARCOAT_NORMALMAP_UV
        #define CLEARCOAT_NORMALMAP_UV uv
        #endif
            out.vClearcoatNormalMapUv = ( extended.clearcoatNormalMapTransform * float3( CLEARCOAT_NORMALMAP_UV, 1.0f ) ).xy;
        #endif
        #ifdef USE_TRANSMISSIONMAP
        #ifndef TRANSMISSIONMAP_UV
        #define TRANSMISSIONMAP_UV uv
        #endif
            out.vTransmissionMapUv = ( extended.transmissionMapTransform * float3( TRANSMISSIONMAP_UV, 1.0f ) ).xy;
        #endif
        #ifdef USE_THICKNESSMAP
        #ifndef THICKNESSMAP_UV
        #define THICKNESSMAP_UV uv
        #endif
            out.vThicknessMapUv = ( extended.thicknessMapTransform * float3( THICKNESSMAP_UV, 1.0f ) ).xy;
        #endif
        """,
        "lit_uv_pars_fragment": """
        #if defined( USE_UV ) || defined( USE_ANISOTROPY )
            float2 vUv;
        #endif
        #ifdef USE_MAP
            float2 vMapUv;
        #endif
        #ifdef USE_ALPHAMAP
            float2 vAlphaMapUv;
        #endif
        #ifdef USE_AOMAP
            float2 vAoMapUv;
        #endif
        #ifdef USE_LIGHTMAP
            float2 vLightMapUv;
        #endif
        #ifdef USE_BUMPMAP
            float2 vBumpMapUv;
        #endif
        #ifdef USE_NORMALMAP
            float2 vNormalMapUv;
        #endif
        #ifdef USE_DISPLACEMENTMAP
            float2 vDisplacementMapUv;
        #endif
        #ifdef USE_EMISSIVEMAP
            float2 vEmissiveMapUv;
        #endif
        #ifdef USE_ROUGHNESSMAP
            float2 vRoughnessMapUv;
        #endif
        #ifdef USE_METALNESSMAP
            float2 vMetalnessMapUv;
        #endif
        #ifdef USE_SPECULARMAP
            float2 vSpecularMapUv;
        #endif
        #ifdef USE_CLEARCOATMAP
            float2 vClearcoatMapUv;
        #endif
        #ifdef USE_CLEARCOAT_ROUGHNESSMAP
            float2 vClearcoatRoughnessMapUv;
        #endif
        #ifdef USE_CLEARCOAT_NORMALMAP
            float2 vClearcoatNormalMapUv;
        #endif
        #ifdef USE_TRANSMISSIONMAP
            float2 vTransmissionMapUv;
        #endif
        #ifdef USE_THICKNESSMAP
            float2 vThicknessMapUv;
        #endif
        """,
        "beginnormal_vertex": """
        float3 objectNormal = float3( normal );
        """,
        "displacementmap_pars_vertex": """
        #ifdef USE_DISPLACEMENTMAP
            , texture2d<float> displacementMap [[texture(0)]]
            , sampler displacementMapSampler [[sampler(0)]]
        #endif
        """,
        "displacementmap_vertex": """
        #ifdef USE_DISPLACEMENTMAP
            float displacementNormalLength = length( objectNormal );
            float3 displacementDirection = displacementNormalLength > 1e-6f
                ? objectNormal / displacementNormalLength
                : float3( 0.0f, 0.0f, 1.0f );
            float displacementValue = displacementMap.sample(
                displacementMapSampler,
                out.vDisplacementMapUv
            ).x;
            transformed += displacementDirection * (
                displacementValue * extended.mapParams.w + extended.mapParams2.x
            );
        #endif
        """,
        "alphamap_pars_fragment": """
        #ifdef USE_ALPHAMAP
            , texture2d<float> alphaMap [[texture(6)]]
            , sampler alphaMapSampler [[sampler(6)]]
        #endif
        """,
        "alphamap_fragment": """
        #ifdef USE_ALPHAMAP
            diffuseColor.a *= alphaMap.sample( alphaMapSampler, in.vAlphaMapUv ).g;
        #endif
        """,
        "aomap_pars_fragment": """
        #ifdef USE_AOMAP
            , texture2d<float> aoMap [[texture(7)]]
            , sampler aoMapSampler [[sampler(7)]]
        #endif
        """,
        "aomap_fragment": """
        #ifdef USE_AOMAP
            float ambientOcclusion = ( aoMap.sample( aoMapSampler, in.vAoMapUv ).r - 1.0f )
                * extended.mapParams2.y + 1.0f;
            reflectedLight.indirectDiffuse *= ambientOcclusion;
        #endif
        """,
        "lightmap_pars_fragment": """
        #ifdef USE_LIGHTMAP
            , texture2d<float> lightMap [[texture(16)]]
            , sampler lightMapSampler [[sampler(8)]]
        #endif
        """,
        "lightmap_irradiance_fragment": """
        #ifdef USE_LIGHTMAP
            irradiance += lightMap.sample( lightMapSampler, in.vLightMapUv ).rgb
                * extended.mapParams2.z;
        #endif
        """,
        "specularmap_pars_fragment": """
        #ifdef USE_SPECULARMAP
            , texture2d<float> specularMap [[texture(17)]]
            , sampler specularMapSampler [[sampler(9)]]
        #endif
        """,
        "specularmap_fragment": """
        float specularStrength = 1.0f;
        #ifdef USE_SPECULARMAP
            specularStrength = specularMap.sample( specularMapSampler, in.vSpecularMapUv ).r;
        #endif
        """,
        "normalmap_common": """
        #ifndef THREE_NORMALMAP_COMMON
        #define THREE_NORMALMAP_COMMON

        inline float3x3 threeTangentFrame(float3 eyePosition, float3 surfaceNormal, float2 uv) {
            float3 q0 = dfdx( eyePosition );
            float3 q1 = dfdy( eyePosition );
            float2 st0 = dfdx( uv );
            float2 st1 = dfdy( uv );
            float3 q1perp = cross( q1, surfaceNormal );
            float3 q0perp = cross( surfaceNormal, q0 );
            float3 T = q1perp * st0.x + q0perp * st1.x;
            float3 B = q1perp * st0.y + q0perp * st1.y;
            float det = max( dot( T, T ), dot( B, B ) );
            float scale = det > 1e-12f ? rsqrt( det ) : 0.0f;
            return float3x3( T * scale, B * scale, surfaceNormal );
        }

        inline float3 threePerturbNormalArb(
            float3 surfacePosition,
            float3 surfaceNormal,
            float2 dHdxy,
            float faceDirection
        ) {
            float3 sigmaX = dfdx( surfacePosition );
            float3 sigmaY = dfdy( surfacePosition );
            float sigmaXLength = length( sigmaX );
            float sigmaYLength = length( sigmaY );
            sigmaX = sigmaXLength > 1e-6f ? sigmaX / sigmaXLength : float3( 1.0f, 0.0f, 0.0f );
            sigmaY = sigmaYLength > 1e-6f ? sigmaY / sigmaYLength : float3( 0.0f, 1.0f, 0.0f );
            float3 vN = surfaceNormal;
            float3 R1 = cross( sigmaY, vN );
            float3 R2 = cross( vN, sigmaX );
            float fDet = dot( sigmaX, R1 ) * faceDirection;
            float3 vGrad = sign( fDet ) * ( dHdxy.x * R1 + dHdxy.y * R2 );
            float3 result = abs( fDet ) * surfaceNormal - vGrad;
            float resultLength = length( result );
            return resultLength > 1e-6f ? result / resultLength : surfaceNormal;
        }

        inline float2 threeBumpDhdxy(
            texture2d<float> bumpMap,
            sampler bumpMapSampler,
            float2 uv,
            float bumpScale
        ) {
            float2 dSTdx = dfdx( uv );
            float2 dSTdy = dfdy( uv );
            float Hll = bumpScale * bumpMap.sample( bumpMapSampler, uv ).x;
            float dBx = bumpScale * bumpMap.sample( bumpMapSampler, uv + dSTdx ).x - Hll;
            float dBy = bumpScale * bumpMap.sample( bumpMapSampler, uv + dSTdy ).x - Hll;
            return float2( dBx, dBy );
        }

        #endif
        """,
        "normalmap_pars_fragment": """
        #ifdef USE_NORMALMAP
            , texture2d<float> normalMap [[texture(4)]]
            , sampler normalMapSampler [[sampler(4)]]
        #endif
        """,
        "bumpmap_pars_fragment": """
        #ifdef USE_BUMPMAP
            , texture2d<float> bumpMap [[texture(5)]]
            , sampler bumpMapSampler [[sampler(5)]]
        #endif
        """,
        "normal_fragment_maps": """
        #ifdef USE_NORMALMAP_OBJECTSPACE
            float3 mapNormalObject = normalMap.sample( normalMapSampler, in.vNormalMapUv ).xyz * 2.0f - 1.0f;
        #ifdef FLIP_SIDED
            mapNormalObject = - mapNormalObject;
        #endif
        #ifdef DOUBLE_SIDED
            mapNormalObject *= faceDirection;
        #endif
            normal = normalize( uniforms.normalMatrix * mapNormalObject );
        #elif defined( USE_NORMALMAP_TANGENTSPACE )
            float3 mapNormal = normalMap.sample( normalMapSampler, in.vNormalMapUv ).xyz * 2.0f - 1.0f;
            mapNormal.xy *= extended.mapParams.xy;
            normal = normalize( tbn * mapNormal );
        #elif defined( USE_BUMPMAP )
            float2 bumpGradient = threeBumpDhdxy(
                bumpMap,
                bumpMapSampler,
                in.vBumpMapUv,
                extended.mapParams.z
            );
            normal = threePerturbNormalArb( - in.vViewPosition, normal, bumpGradient, faceDirection );
        #endif
        """,
        "clearcoat_pars_fragment": """
        #ifdef USE_CLEARCOATMAP
            , texture2d<float> clearcoatMap [[texture(19)]]
            , sampler clearcoatMapSampler [[sampler(10)]]
        #endif
        #ifdef USE_CLEARCOAT_ROUGHNESSMAP
            , texture2d<float> clearcoatRoughnessMap [[texture(20)]]
            , sampler clearcoatRoughnessMapSampler [[sampler(11)]]
        #endif
        #ifdef USE_CLEARCOAT_NORMALMAP
            , texture2d<float> clearcoatNormalMap [[texture(21)]]
            , sampler clearcoatNormalMapSampler [[sampler(12)]]
        #endif
        """,
        "clearcoat_normal_fragment_begin": """
        #ifdef USE_CLEARCOAT
            float3 clearcoatNormal = nonPerturbedNormal;
        #endif
        """,
        "clearcoat_normal_fragment_maps": """
        #ifdef USE_CLEARCOAT_NORMALMAP
            float3 clearcoatMapN = clearcoatNormalMap.sample(
                clearcoatNormalMapSampler,
                in.vClearcoatNormalMapUv
            ).xyz * 2.0f - 1.0f;
            clearcoatMapN.xy *= extended.clearcoatParams.zw;
            clearcoatNormal = normalize( tbn2 * clearcoatMapN );
        #endif
        """,
        "clearcoat_fragment": """
        #ifdef USE_CLEARCOAT
            float clearcoatFactor = extended.clearcoatParams.x;
        #ifdef USE_CLEARCOATMAP
            clearcoatFactor *= clearcoatMap.sample( clearcoatMapSampler, in.vClearcoatMapUv ).x;
        #endif
            clearcoatFactor = saturate( clearcoatFactor );
            float clearcoatRoughnessFactor = extended.clearcoatParams.y;
        #ifdef USE_CLEARCOAT_ROUGHNESSMAP
            clearcoatRoughnessFactor *= clearcoatRoughnessMap.sample(
                clearcoatRoughnessMapSampler,
                in.vClearcoatRoughnessMapUv
            ).y;
        #endif
            clearcoatRoughnessFactor = clamp( clearcoatRoughnessFactor, 0.045f, 1.0f );
        #endif
        """,
        "transmission_pars_fragment": """
        #ifdef USE_TRANSMISSIONMAP
            , texture2d<float> transmissionMap [[texture(22)]]
            , sampler transmissionMapSampler [[sampler(13)]]
        #endif
        #ifdef USE_THICKNESSMAP
            , texture2d<float> thicknessMap [[texture(23)]]
            , sampler thicknessMapSampler [[sampler(14)]]
        #endif
        """,
        "transmission_fragment": """
        #ifdef USE_TRANSMISSION
            float transmissionFactor = saturate( extended.transmissionParams.x );
        #ifdef USE_TRANSMISSIONMAP
            transmissionFactor *= transmissionMap.sample(
                transmissionMapSampler,
                in.vTransmissionMapUv
            ).r;
        #endif
            float transmissionThickness = max( extended.transmissionParams.z, 0.0f );
        #ifdef USE_THICKNESSMAP
            transmissionThickness *= thicknessMap.sample(
                thicknessMapSampler,
                in.vThicknessMapUv
            ).g;
        #endif
            float attenuationDistance = extended.transmissionParams.w;
            float3 transmissionTransmittance = float3( 1.0f );
            if ( attenuationDistance > 0.0f && attenuationDistance < 1e30f ) {
                float3 attenuationCoefficient = - log(
                    max( extended.attenuationColor.rgb, float3( 1e-4f ) )
                ) / attenuationDistance;
                transmissionTransmittance = exp( - attenuationCoefficient * transmissionThickness );
            }
            float transmissionLuma = dot(
                transmissionTransmittance,
                float3( 1.0f / 3.0f )
            );
            float transmissionWeight = saturate( transmissionFactor );
            transmissionAlpha = mix( 1.0f, 1.0f - transmissionLuma, transmissionWeight );
            totalDiffuse = mix(
                totalDiffuse,
                diffuseColor.rgb * transmissionTransmittance,
                transmissionWeight
            );
        #endif
        """,
        "matcap_pars_fragment": """
        #ifdef USE_MATCAP
            , texture2d<float> matcap [[texture(18)]]
            , sampler matcapSampler [[sampler(7)]]
        #endif
        """,
        "gradientmap_pars_fragment": """
        #ifdef USE_GRADIENTMAP
            , texture2d<float> gradientMap [[texture(24)]]
            , sampler gradientMapSampler [[sampler(9)]]
        #endif
        """,
        "gradientmap_common": """
        #ifndef THREE_GRADIENTMAP_COMMON
        #define THREE_GRADIENTMAP_COMMON

        #ifdef USE_GRADIENTMAP
        inline float3 threeGradientMapSample(
            texture2d<float> gradientMap,
            sampler gradientMapSampler,
            float dotNL
        ) {
            float2 coord = float2( dotNL * 0.5f + 0.5f, 0.0f );
            return float3( gradientMap.sample( gradientMapSampler, coord ).r );
        }
        #define THREE_GRADIENT_IRRADIANCE( dotNL ) threeGradientMapSample( gradientMap, gradientMapSampler, dotNL )
        #else
        inline float3 threeDefaultGradientSample(float dotNL) {
            float coord = dotNL * 0.5f + 0.5f;
            float fw = fwidth( coord ) * 0.5f;
            return float3( mix( 0.7f, 1.0f, smoothstep( 0.7f - fw, 0.7f + fw, coord ) ) );
        }
        #define THREE_GRADIENT_IRRADIANCE( dotNL ) threeDefaultGradientSample( dotNL )
        #endif

        #endif
        """,
        "shadowmask_pars_fragment": """
        #ifndef THREE_SHADOWMASK_PARS
        #define THREE_SHADOWMASK_PARS

        #ifdef USE_SHADOWMAP

        inline float threeGetShadowMask(
            bool receiveShadow,
            float3 worldPosition,
            float3 worldNormal,
            constant ThreeShadowUniforms &shadows,
            texture2d<float> dirMap0,
            texture2d<float> dirMap1,
            texture2d<float> dirMap2,
            texture2d<float> dirMap3,
            texture2d<float> spotMap0,
            texture2d<float> spotMap1,
            texture2d<float> spotMap2,
            texture2d<float> spotMap3,
            sampler shadowSampler
        ) {
            float shadow = 1.0f;
        #if NUM_DIR_LIGHT_SHADOWS > 0
            if ( receiveShadow ) {
                for ( uint i = 0u; i < uint( NUM_DIR_LIGHT_SHADOWS ); i++ ) {
                    shadow *= threeDirectionalShadowFactor(
                        i,
                        shadows.directional[ i ],
                        worldPosition,
                        worldNormal,
                        dirMap0, shadowSampler,
                        dirMap1, shadowSampler,
                        dirMap2, shadowSampler,
                        dirMap3, shadowSampler
                    );
                }
            }
        #endif
        #if NUM_SPOT_LIGHT_SHADOWS > 0
            if ( receiveShadow ) {
                for ( uint i = 0u; i < uint( NUM_SPOT_LIGHT_SHADOWS ); i++ ) {
                    shadow *= threeSpotShadowFactor(
                        i,
                        shadows.spot[ i ],
                        worldPosition,
                        worldNormal,
                        spotMap0, shadowSampler,
                        spotMap1, shadowSampler,
                        spotMap2, shadowSampler,
                        spotMap3, shadowSampler
                    );
                }
            }
        #endif
            return shadow;
        }

        #define THREE_SHADOW_MASK( receiveShadow, worldPosition, worldNormal, shadows ) \\
            threeGetShadowMask( \\
                receiveShadow, worldPosition, worldNormal, shadows, \\
                dirShadowMap0, \\
                dirShadowMap1, \\
                dirShadowMap2, \\
                dirShadowMap3, \\
                spotShadowMap0, \\
                spotShadowMap1, \\
                spotShadowMap2, \\
                spotShadowMap3, \\
                threeShadowSampler \\
            )

        #else

        inline float threeNoShadowMask() {
            return 1.0f;
        }

        #define THREE_SHADOW_MASK( receiveShadow, worldPosition, worldNormal, shadows ) \\
            threeNoShadowMask()

        #endif

        #endif
        """,
    ]
}
