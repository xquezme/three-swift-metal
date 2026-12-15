/// Internal Metal Shading Language sources for `PMREMGenerator` convolution passes.
enum PMREMShaders {
    static let vertexFunction = "threePMREMVertex"
    static let equirectFragmentFunction = "threePMREMEquirectFragment"
    static let cubemapFragmentFunction = "threePMREMCubemapFragment"
    static let ggxFragmentFunction = "threePMREMGGXFragment"
    static let integrationFragmentFunction = "threePMREMIntegrationFragment"
    static let blurFragmentFunction = "threePMREMBlurFragment"

    static let source = """
        #include <three:common>

        struct ThreePMREMOut {
            float4 position [[position]];
        };

        vertex ThreePMREMOut threePMREMVertex(uint vertexID [[vertex_id]]) {
            float2 position = float2(
                vertexID == 2u ? 3.0f : -1.0f,
                vertexID == 1u ? 3.0f : -1.0f
            );
            ThreePMREMOut out;
            out.position = float4(position, 0.0f, 1.0f);
            return out;
        }

        inline float3 threePMREMCubeDirection(uint face, float2 uv) {
            float2 st = uv * 2.0f - 1.0f;
            float3 direction;
            switch (face) {
            case 0u: direction = float3(1.0f, -st.y, -st.x); break;
            case 1u: direction = float3(-1.0f, -st.y, st.x); break;
            case 2u: direction = float3(st.x, 1.0f, st.y); break;
            case 3u: direction = float3(st.x, -1.0f, -st.y); break;
            case 4u: direction = float3(st.x, -st.y, 1.0f); break;
            default: direction = float3(-st.x, -st.y, -1.0f); break;
            }
            return normalize(direction);
        }

        struct ThreePMREMFaceUniforms {
            float4 params;
        };

        struct ThreePMREMGGXUniforms {
            float4 params;
        };

        fragment float4 threePMREMEquirectFragment(
            ThreePMREMOut in [[stage_in]],
            constant ThreePMREMFaceUniforms &uniforms [[buffer(0)]],
            texture2d<float> envMap [[texture(0)]],
            sampler envSampler [[sampler(0)]]
        ) {
            float2 uv = in.position.xy * uniforms.params.x;
            uint face = uint(uniforms.params.y + 0.5f);
            float3 direction = threePMREMCubeDirection(face, uv);
            float3 dx = dfdx(direction) * 0.25f;
            float3 dy = dfdy(direction) * 0.25f;
            float3 color = envMap.sample(
                envSampler,
                threeEquirectUv(normalize(direction - dx - dy))
            ).rgb;
            color += envMap.sample(
                envSampler,
                threeEquirectUv(normalize(direction + dx - dy))
            ).rgb;
            color += envMap.sample(
                envSampler,
                threeEquirectUv(normalize(direction - dx + dy))
            ).rgb;
            color += envMap.sample(
                envSampler,
                threeEquirectUv(normalize(direction + dx + dy))
            ).rgb;
            return float4(color * 0.25f, 1.0f);
        }

        fragment float4 threePMREMCubemapFragment(
            ThreePMREMOut in [[stage_in]],
            constant ThreePMREMFaceUniforms &uniforms [[buffer(0)]],
            texturecube<float> envMap [[texture(0)]],
            sampler envSampler [[sampler(0)]]
        ) {
            float2 uv = in.position.xy * uniforms.params.x;
            uint face = uint(uniforms.params.y + 0.5f);
            float3 direction = threePMREMCubeDirection(face, uv);
            return float4(envMap.sample(envSampler, direction).rgb, 1.0f);
        }

        inline float threeRadicalInverseVDC(uint bits) {
            bits = (bits << 16u) | (bits >> 16u);
            bits = ((bits & 0x55555555u) << 1u) | ((bits & 0xAAAAAAAAu) >> 1u);
            bits = ((bits & 0x33333333u) << 2u) | ((bits & 0xCCCCCCCCu) >> 2u);
            bits = ((bits & 0x0F0F0F0Fu) << 4u) | ((bits & 0xF0F0F0F0u) >> 4u);
            bits = ((bits & 0x00FF00FFu) << 8u) | ((bits & 0xFF00FF00u) >> 8u);
            return float(bits) * 2.3283064365386963e-10f;
        }

        inline float2 threeHammersley(uint i, uint n) {
            return float2(float(i) / float(n), threeRadicalInverseVDC(i));
        }

        fragment float4 threePMREMGGXFragment(
            ThreePMREMOut in [[stage_in]],
            constant ThreePMREMGGXUniforms &uniforms [[buffer(0)]],
            texturecube<float> envMap [[texture(0)]],
            sampler envSampler [[sampler(0)]]
        ) {
            float2 uv = in.position.xy * uniforms.params.x;
            uint face = uint(uniforms.params.y + 0.5f);
            float roughness = uniforms.params.z;
            float lodBias = uniforms.params.w;
            float3 N = threePMREMCubeDirection(face, uv);

            if (roughness < 0.001f) {
                return float4(envMap.sample(envSampler, N, level(0.0f)).rgb, 1.0f);
            }

            float alpha = roughness * roughness;
            float alpha2 = alpha * alpha;
            float3 up = abs(N.z) < 0.999f ? float3(0.0f, 0.0f, 1.0f) : float3(1.0f, 0.0f, 0.0f);
            float3 tangent = normalize(cross(up, N));
            float3 bitangent = cross(N, tangent);
            float3 prefilteredColor = float3(0.0f);
            float totalWeight = 0.0f;

            const uint sampleCount = 256u;
            for (uint i = 0u; i < sampleCount; i++) {
                float2 Xi = threeHammersley(i, sampleCount);
                float invQ = 1.0f / (1.0f - Xi.x + alpha2 * Xi.x);
                float NdotL = (1.0f - Xi.x - alpha2 * Xi.x) * invQ;
                if (NdotL > 0.0f) {
                    float phi = THREE_TWO_PI * Xi.y;
                    float sinTheta = 2.0f * alpha * sqrt(Xi.x * (1.0f - Xi.x)) * invQ;
                    float3 L = N * NdotL
                        + (tangent * cos(phi) + bitangent * sin(phi)) * sinTheta;
                    float d = alpha2 * invQ;
                    float lod = max(log2(d) + lodBias, 0.0f);
                    prefilteredColor += envMap.sample(envSampler, L, level(lod)).rgb * NdotL;
                    totalWeight += NdotL;
                }
            }

            return float4(prefilteredColor / max(totalWeight, 1e-6f), 1.0f);
        }

        fragment float4 threePMREMIntegrationFragment(
            ThreePMREMOut in [[stage_in]],
            constant ThreePMREMGGXUniforms &uniforms [[buffer(0)]],
            texturecube<float> envMap [[texture(0)]],
            sampler envSampler [[sampler(0)]]
        ) {
            float2 pixelUv = in.position.xy * uniforms.params.x;
            uint face = uint(uniforms.params.y + 0.5f);
            float roughness = uniforms.params.z;
            float sourceLod = uniforms.params.w;
            float3 N = threePMREMCubeDirection(face, pixelUv);

            float alpha = roughness * roughness;
            float alpha2 = alpha * alpha;
            const uint sourceSize = 16u;
            float texelSize = 2.0f / float(sourceSize);
            float3 prefilteredColor = float3(0.0f);
            float totalWeight = 0.0f;

            for (uint plane = 0u; plane < 3u; plane++) {
                for (uint y = 0u; y < sourceSize; y++) {
                    for (uint x = 0u; x < sourceSize; x++) {
                        float2 uv = (float2(float(x), float(y)) + 0.5f) * texelSize - 1.0f;
                        float3 texelDirection = plane == 0u
                            ? float3(1.0f, uv.x, uv.y)
                            : (plane == 1u
                                ? float3(uv.x, 1.0f, uv.y)
                                : float3(uv.x, uv.y, 1.0f));
                        float invDistance = rsqrt(1.0f + dot(uv, uv));
                        float NdotL = dot(N, texelDirection);
                        texelDirection *= NdotL < 0.0f ? -1.0f : 1.0f;
                        NdotL = fabs(NdotL) * invDistance;
                        float d = 1.0f + alpha2 + (alpha2 - 1.0f) * NdotL;
                        float weight = NdotL * invDistance * invDistance * invDistance / (d * d);
                        prefilteredColor += envMap.sample(
                            envSampler,
                            texelDirection,
                            level(sourceLod)
                        ).rgb * weight;
                        totalWeight += weight;
                    }
                }
            }

            return float4(prefilteredColor / max(totalWeight, 1e-6f), 1.0f);
        }

        fragment float4 threePMREMBlurFragment(
            ThreePMREMOut in [[stage_in]],
            constant ThreePMREMFaceUniforms &uniforms [[buffer(0)]],
            texturecube<float> envMap [[texture(0)]],
            sampler envSampler [[sampler(0)]]
        ) {
            float2 uv = in.position.xy * uniforms.params.x;
            uint face = uint(uniforms.params.y + 0.5f);
            float sigma = uniforms.params.z;
            float3 outputDirection = threePMREMCubeDirection(face, uv);
            float3 up = abs(outputDirection.z) < 0.999f
                ? float3(0.0f, 0.0f, 1.0f)
                : float3(1.0f, 0.0f, 0.0f);
            float3 tangent = normalize(cross(up, outputDirection));
            float3 bitangent = cross(outputDirection, tangent);

            float thetaMax = min(3.0f * sigma, THREE_PI);
            float truncation = 1.0f - exp(-0.5f * thetaMax * thetaMax / (sigma * sigma));
            float3 accumColor = float3(0.0f);
            float accumWeight = 0.0f;

            const uint sampleCount = 20u;
            for (uint i = 0u; i < sampleCount; i++) {
                float stratum = (float(i) + 0.5f) / float(sampleCount);
                float theta = sigma * sqrt(-2.0f * log(1.0f - stratum * truncation));
                float phi = float(i) * 2.39996322973f;
                float3 offset = cos(phi) * tangent + sin(phi) * bitangent;
                float3 sampleDirection = cos(theta) * outputDirection + sin(theta) * offset;
                float weight = sin(theta) / max(theta, 1e-6f);
                accumColor += weight * envMap.sample(
                    envSampler,
                    sampleDirection,
                    level(0.0f)
                ).rgb;
                accumWeight += weight;
            }

            return float4(accumColor / max(accumWeight, 1e-6f), 1.0f);
        }
        """
}
