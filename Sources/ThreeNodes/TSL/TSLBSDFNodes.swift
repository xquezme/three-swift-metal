import CoreGraphics
import Foundation

// MARK: - Point light

/// Computes the direction and attenuated color of a point light.
///
/// ```js
/// const { lightDirection, lightColor } = directPointLight( { color, lightVector, cutoffDistance, decayExponent } );
/// ```
///
/// ```swift
/// let light = directPointLight(color: color, lightVector: lightVector, cutoffDistance: cutoffDistance, decayExponent: decayExponent)
/// ```
@MainActor
public func directPointLight(
    color: Node,
    lightVector: Node,
    cutoffDistance: Node,
    decayExponent: Node,
) -> (lightDirection: Node, lightColor: Node) {
    let lightDirection = normalize(lightVector)
    let lightDistance = length(lightVector)
    let attenuation = getDistanceAttenuation(
        lightDistance: lightDistance,
        cutoffDistance: cutoffDistance,
        decayExponent: decayExponent,
    )
    return (lightDirection, color.mul(attenuation))
}

// MARK: - Linearly transformed cosines

/// Computes the LUT coordinates for a linearly transformed cosine lookup.
///
/// ```js
/// const uv = LTC_Uv( { N, V, roughness: float( 0.3 ) } );
/// ```
///
/// ```swift
/// let uv = LTC_Uv(N: N, V: V, roughness: float(0.3))
/// ```
@MainActor
public func LTC_Uv(N: Node, V: Node, roughness: Node) -> Node {
    let lutSize: CGFloat = 64
    let lutScale = (lutSize - 1) / lutSize
    let lutBias: CGFloat = 0.5 / lutSize
    let dotNV = clamp(dot(N, V), 0, 1)
    let uv = vec2(roughness, sqrt(oneMinus(dotNV)))
    return uv.mul(lutScale).add(lutBias)
}

/// Evaluates a polygonal area light with linearly transformed cosines.
///
/// ```js
/// const radiance = LTC_Evaluate( { N, V, P, mInv, p0, p1, p2, p3 } );
/// ```
///
/// ```swift
/// let radiance = LTC_Evaluate(N: N, V: V, P: P, mInv: mInv, p0: p0, p1: p1, p2: p2, p3: p3)
/// ```
@MainActor
public func LTC_Evaluate(
    N: Node,
    V: Node,
    P: Node,
    mInv: Node,
    p0: Node,
    p1: Node,
    p2: Node,
    p3: Node,
) -> Node {
    ltcEvaluateFunction.call([N, V, P, mInv, p0, p1, p2, p3])
}

/// Evaluates a polygonal area light for volumetric lighting.
///
/// ```js
/// const radiance = LTC_Evaluate_Volume( { P, p0, p1, p2, p3 } );
/// ```
///
/// ```swift
/// let radiance = LTC_Evaluate_Volume(P: P, p0: p0, p1: p1, p2: p2, p3: p3)
/// ```
@MainActor
public func LTC_Evaluate_Volume(
    P: Node,
    p0: Node,
    p1: Node,
    p2: Node,
    p3: Node,
) -> Node {
    ltcEvaluateVolumeFunction.call([P, p0, p1, p2, p3])
}

// MARK: - Native MSL LTC functions

@MainActor
private let ltcEvaluateFunction: FunctionNode = FunctionNode.native(
    "LTC_Evaluate",
    inputs: [
        ("N", "vec3"),
        ("V", "vec3"),
        ("P", "vec3"),
        ("mInv", "mat3"),
        ("p0", "vec3"),
        ("p1", "vec3"),
        ("p2", "vec3"),
        ("p3", "vec3"),
    ],
    returnType: "vec3",
    code: """
        float3 {name}_edgeVectorFormFactor(float3 v1, float3 v2) {
            float x = dot(v1, v2);
            float y = abs(x);
            float a = (y * 0.0145206 + 0.4965155) * y + 0.8543985;
            float b = (y + 4.1616724) * y + 3.417594;
            float v = a / b;
            float theta_sintheta = x > 0.0 ? v : 0.5 * rsqrt(max(1.0 - x * x, 1e-7)) - v;
            return cross(v1, v2) * theta_sintheta;
        }

        float {name}_clippedSphereFormFactor(float3 f) {
            float l = length(f);
            return max((l * l + f.z) / (l + 1.0), 0.0);
        }

        float3 {name}(float3 N, float3 V, float3 P, float3x3 mInv, float3 p0, float3 p1, float3 p2, float3 p3) {
            float3 v1 = p1 - p0;
            float3 v2 = p3 - p0;
            float3 lightNormal = cross(v1, v2);
            float3 result = float3(0.0);

            if (dot(lightNormal, P - p0) >= 0.0) {
                float3 T1 = normalize(V - N * dot(V, N));
                float3 T2 = -cross(N, T1);
                float3x3 mat = mInv * transpose(float3x3(T1, T2, N));

                float3 coords0 = normalize(mat * (p0 - P));
                float3 coords1 = normalize(mat * (p1 - P));
                float3 coords2 = normalize(mat * (p2 - P));
                float3 coords3 = normalize(mat * (p3 - P));

                float3 vectorFormFactor = float3(0.0);
                vectorFormFactor += {name}_edgeVectorFormFactor(coords0, coords1);
                vectorFormFactor += {name}_edgeVectorFormFactor(coords1, coords2);
                vectorFormFactor += {name}_edgeVectorFormFactor(coords2, coords3);
                vectorFormFactor += {name}_edgeVectorFormFactor(coords3, coords0);

                result = float3({name}_clippedSphereFormFactor(vectorFormFactor));
            }

            return result;
        }
        """,
)

@MainActor
private let ltcEvaluateVolumeFunction: FunctionNode = FunctionNode.native(
    "LTC_Evaluate_Volume",
    inputs: [
        ("P", "vec3"),
        ("p0", "vec3"),
        ("p1", "vec3"),
        ("p2", "vec3"),
        ("p3", "vec3"),
    ],
    returnType: "vec3",
    code: """
        float3 {name}_edgeVectorFormFactor(float3 v1, float3 v2) {
            float x = dot(v1, v2);
            float y = abs(x);
            float a = (y * 0.0145206 + 0.4965155) * y + 0.8543985;
            float b = (y + 4.1616724) * y + 3.417594;
            float v = a / b;
            float theta_sintheta = x > 0.0 ? v : 0.5 * rsqrt(max(1.0 - x * x, 1e-7)) - v;
            return cross(v1, v2) * theta_sintheta;
        }

        float {name}_clippedSphereFormFactor(float3 f) {
            float l = length(f);
            return max((l * l + f.z) / (l + 1.0), 0.0);
        }

        float3 {name}(float3 P, float3 p0, float3 p1, float3 p2, float3 p3) {
            float3 v1 = p1 - p0;
            float3 v2 = p3 - p0;
            float3 lightNormal = cross(v1, v2);
            float3 result = float3(0.0);

            if (dot(lightNormal, P - p0) >= 0.0) {
                float3 coords0 = normalize(p0 - P);
                float3 coords1 = normalize(p1 - P);
                float3 coords2 = normalize(p2 - P);
                float3 coords3 = normalize(p3 - P);

                float3 vectorFormFactor = float3(0.0);
                vectorFormFactor += {name}_edgeVectorFormFactor(coords0, coords1);
                vectorFormFactor += {name}_edgeVectorFormFactor(coords1, coords2);
                vectorFormFactor += {name}_edgeVectorFormFactor(coords2, coords3);
                vectorFormFactor += {name}_edgeVectorFormFactor(coords3, coords0);

                result = float3({name}_clippedSphereFormFactor(abs(vectorFormFactor)));
            }

            return result;
        }
        """,
)
