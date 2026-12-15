/// Metal Shading Language prelude and reusable source chunks used by the runtime assembler.
enum MSLPrelude {
    static let source = """
        #include <metal_stdlib>
        using namespace metal;
        """

    static let chunks: [String: String] = [
        "common": """
        #ifndef THREE_COMMON
        #define THREE_COMMON

        #define THREE_PI 3.14159265358979323846
        #define THREE_TWO_PI 6.28318530717958647692
        #define THREE_HALF_PI 1.57079632679489661923
        #define THREE_INV_PI 0.31830988618379067154

        inline float threeSaturate(float value) {
            return clamp(value, 0.0f, 1.0f);
        }

        inline float3 threeSaturate(float3 value) {
            return clamp(value, float3(0.0f), float3(1.0f));
        }

        inline float threeLuminance(float3 color) {
            return dot(color, float3(0.2126f, 0.7152f, 0.0722f));
        }

        inline float2 threeEquirectUv(float3 direction) {
            float u = atan2(direction.z, direction.x) * (1.0f / THREE_TWO_PI) + 0.5f;
            float v = asin(clamp(direction.y, -1.0f, 1.0f)) * THREE_INV_PI + 0.5f;
            return float2(u, v);
        }

        inline bool isPerspectiveMatrix(float4x4 m) {
            return m[2][3] == -1.0f;
        }

        #endif
        """,
        "color": """
        #ifndef THREE_COLOR
        #define THREE_COLOR

        inline float threeSRGBChannelToLinear(float value) {
            return value <= 0.04045f ? value / 12.92f : pow((value + 0.055f) / 1.055f, 2.4f);
        }

        inline float threeLinearChannelToSRGB(float value) {
            return value <= 0.0031308f ? value * 12.92f : 1.055f * pow(value, 1.0f / 2.4f) - 0.055f;
        }

        inline float3 threeSRGBToLinear(float3 color) {
            return float3(
                threeSRGBChannelToLinear(color.x),
                threeSRGBChannelToLinear(color.y),
                threeSRGBChannelToLinear(color.z)
            );
        }

        inline float3 threeLinearToSRGB(float3 color) {
            return float3(
                threeLinearChannelToSRGB(color.x),
                threeLinearChannelToSRGB(color.y),
                threeLinearChannelToSRGB(color.z)
            );
        }

        inline float3 threePremultiplyAlpha(float3 color, float alpha) {
            return color * alpha;
        }

        #endif
        """,
        "frameUniforms": """
        struct ThreeFrameUniforms {
            float4x4 viewMatrix;
            float4x4 projectionMatrix;
            float4x4 viewProjectionMatrix;
            float4 viewport;
            float time;
            float deltaTime;
            uint frame;
            uint flags;
        };
        """,
        "objectUniforms": """
        struct ThreeObjectUniforms {
            float4x4 modelMatrix;
            float4x4 modelViewMatrix;
            float3x3 normalMatrix;
            float4 color;
        };
        """,
    ]
}
