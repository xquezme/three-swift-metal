import Foundation

/// Generates a pseudo-random vec2 from a vec2 coordinate.
@MainActor
public let hash2d: FunctionNode = FunctionNode.native(
    "hash2d",
    inputs: [("p", "vec2")],
    returnType: "vec2",
    code: """
        float2 {name}(float2 p) {
            return fract(sin(float2(dot(p, float2(127.1, 311.7)), dot(p, float2(269.5, 183.3)))) * 18.5453);
        }
        """,
)

/// Generates a pseudo-random vec3 from a vec3 coordinate.
@MainActor
public let hash3d: FunctionNode = FunctionNode.native(
    "hash3d",
    inputs: [("p", "vec3")],
    returnType: "vec3",
    code: """
        float3 {name}(float3 p) {
            return fract(sin(float3(dot(p, float3(127.1, 311.7, 74.7)), dot(p, float3(269.5, 183.3, 246.1)), dot(p, float3(113.5, 271.9, 124.6)))) * 18.5453);
        }
        """,
)

/// Animated 2D Voronoi noise returning the squared distance to the closest feature point.
@MainActor
public let voronoi2d: FunctionNode = FunctionNode.native(
    "voronoi2d",
    inputs: [("p", "vec2"), ("time", "float")],
    returnType: "float",
    code: """
        float2 v2d_(float2 p) {
            return fract(sin(float2(dot(p, float2(127.1, 311.7)), dot(p, float2(269.5, 183.3)))) * 18.5453);
        }
        float {name}(float2 p, float time) {
            float2 n = floor(p);
            float2 f = fract(p);
            float minDist = 8.0;
            for (int x = -1; x <= 1; x++) {
                for (int y = -1; y <= 1; y++) {
                    float2 g = float2(float(x), float(y));
                    float2 o = v2d_(n + g);
                    float2 r = g - f + sin(time + o * 6.283185307179586) * 0.5 + 0.5;
                    minDist = min(minDist, dot(r, r));
                }
            }
            return minDist;
        }
        """,
)

/// Animated 3D Voronoi noise returning the squared distance to the closest feature point.
@MainActor
public let voronoi3d: FunctionNode = FunctionNode.native(
    "voronoi3d",
    inputs: [("p", "vec3"), ("time", "float")],
    returnType: "float",
    code: """
        float3 v3d_(float3 p) {
            return fract(sin(float3(dot(p, float3(127.1, 311.7, 74.7)), dot(p, float3(269.5, 183.3, 246.1)), dot(p, float3(113.5, 271.9, 124.6)))) * 18.5453);
        }
        float {name}(float3 p, float time) {
            float3 n = floor(p);
            float3 f = fract(p);
            float minDist = 8.0;
            for (int x = -1; x <= 1; x++) {
                for (int y = -1; y <= 1; y++) {
                    for (int z = -1; z <= 1; z++) {
                        float3 g = float3(float(x), float(y), float(z));
                        float3 o = v3d_(n + g);
                        float3 r = g - f + sin(time + o * 6.283185307179586) * 0.5 + 0.5;
                        minDist = min(minDist, dot(r, r));
                    }
                }
            }
            return minDist;
        }
        """,
)

/// Permutation polynomial used by simplex noise.
@MainActor
public let permute: FunctionNode = FunctionNode.native(
    "permute",
    inputs: [("x", "vec4")],
    returnType: "vec4",
    code: """
        float4 {name}(float4 x) {
            return ((x * x * 34.0 + x) % float4(289.0));
        }
        """,
)

private let snoiseHelper = """
    float4 sn_permute_(float4 x) { return ((x * x * 34.0 + x) % float4(289.0)); }
    float sn_tinv_(float4 r) { return (1.0 / sqrt(r)); }
    float snoise_base_(float3 v) {
        float2 C = float2(0.16666666666666666, 0.3333333333333333);
        float4 D = float4(0.0, 0.5, 1.0, 2.0);
        float3 i = floor(v + dot(v, float3(C.y)));
        float3 x0 = v - i + dot(i, float3(C.x));
        float3 g = step(x0.yzx, x0.xyz);
        float3 l = 1.0 - g;
        float3 i1 = min(g.xyz, l.zxy);
        float3 i2 = max(g.xyz, l.zxy);
        float3 x1 = x0 - i1 + C.x;
        float3 x2 = x0 - i2 + C.y;
        float3 x3 = x0 - D.y;
        i = (i % float3(289.0));
        float4 p = sn_permute_(sn_permute_(sn_permute_(i.z + float4(0.0, i1.z, i2.z, 1.0)) + i.y + float4(0.0, i1.y, i2.y, 1.0)) + i.x + float4(0.0, i1.x, i2.x, 1.0));
        float4 ns = float4(0.142857142857, 0.285714285714, 0.428571428571, 0.571428571428) * D.wyz - D.xzx;
        float4 j = p - 49.0 * floor(p * ns.z * ns.z);
        float4 x_ = floor(j * ns.z);
        float4 x = x_ * ns.x + ns.y;
        float4 y = floor(j - 7.0 * x_) * ns.x + ns.y;
        float4 h = 1.0 - abs(x) - abs(y);
        float4 b0 = float4(x.xy, y.xy);
        float4 b1 = float4(x.zw, y.zw);
        float4 sh = -step(h, float4(0.0));
        float4 a0 = b0.xzyw + float4(floor(b0.xzyw * 2.0 + 1.0)) * sh.xxyy;
        float4 a1 = b1.xzyw + float4(floor(b1.xzyw * 2.0 + 1.0)) * sh.zzww;
        float3 p0 = float3(a0.xy, h.x);
        float3 p1 = float3(a0.zw, h.y);
        float3 p2 = float3(a1.xy, h.z);
        float3 p3 = float3(a1.zw, h.w);
        float4 norm = float4(1.0 / sqrt(dot(p0, p0)), 1.0 / sqrt(dot(p1, p1)), 1.0 / sqrt(dot(p2, p2)), 1.0 / sqrt(dot(p3, p3)));
        p0 *= norm.x; p1 *= norm.y; p2 *= norm.z; p3 *= norm.w;
        float4 m = max(0.6 - float4(dot(x0, x0), dot(x1, x1), dot(x2, x2), dot(x3, x3)), 0.0);
        float4 m3 = m * m * m;
        return 0.5 + 12.0 * (m3.x * dot(p0, x0) + m3.y * dot(p1, x1) + m3.z * dot(p2, x2) + m3.w * dot(p3, x3));
    }
    """

/// 3D simplex noise.
@MainActor
public let snoise: FunctionNode = FunctionNode.native(
    "snoise",
    inputs: [("v", "vec3")],
    returnType: "float",
    code: snoiseHelper + "\nfloat {name}(float3 v) { return snoise_base_(v); }\n",
)

/// 3D simplex noise vector with three independent samples.
@MainActor
public let snoiseVec3: FunctionNode = FunctionNode.native(
    "snoiseVec3",
    inputs: [("x", "vec3")],
    returnType: "vec3",
    code: snoiseHelper + """
        float3 {name}(float3 x) {
            float a = snoise_base_(x * 2.0 - 1.0);
            float b = snoise_base_(float3(x.y - 19.1, x.z + 33.4, x.x + 47.2)) * 2.0 - 1.0;
            float c = snoise_base_(float3(x.z + 74.2, x.x - 124.5, x.y + 99.4) * 2.0 - 1.0);
            return float3(a, b, c);
        }
        """,
)

/// 3D curl noise vector.
@MainActor
public let curlNoise: FunctionNode = FunctionNode.native(
    "curlNoise",
    inputs: [("p", "vec3")],
    returnType: "vec3",
    code: snoiseHelper + """
        float3 sn_vec3_(float3 x) {
            float a = snoise_base_(x * 2.0 - 1.0);
            float b = snoise_base_(float3(x.y - 19.1, x.z + 33.4, x.x + 47.2) * 2.0 - 1.0);
            float c = snoise_base_(float3(x.z + 74.2, x.x - 124.5, x.y + 99.4) * 2.0 - 1.0);
            return float3(a, b, c);
        }
        float3 {name}(float3 p) {
            float e = 0.1;
            float3 dx = float3(e, 0.0, 0.0);
            float3 dy = float3(0.0, e, 0.0);
            float3 dz = float3(0.0, 0.0, e);
            float3 p_x0 = sn_vec3_(p - dx);
            float3 p_x1 = sn_vec3_(p + dx);
            float3 p_y0 = sn_vec3_(p - dy);
            float3 p_y1 = sn_vec3_(p + dy);
            float3 p_z0 = sn_vec3_(p - dz);
            float3 p_z1 = sn_vec3_(p + dz);
            float x = p_y1.z - p_y0.z - p_z1.y + p_z0.y;
            float y = p_z1.x - p_z0.x - p_x1.z + p_x0.z;
            float z = p_x1.y - p_x0.y - p_y1.x + p_y0.x;
            return float3(x, y, z) / (2.0 * e);
        }
        """,
)
