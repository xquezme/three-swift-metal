import CoreGraphics
import Foundation
import Testing
import ThreeMath
import ThreeNodes

/// Tests TSL BSDF lighting and geometry-term calculations on the Swift TSL backends.
@MainActor
@Suite("TSLBSDFLighting")
struct TSLBSDFLightingTests {
    // MARK: - Vector helpers

    private func dot3(_ a: SIMD3<Double>, _ b: SIMD3<Double>) -> CGFloat {
        a.x * b.x + a.y * b.y + a.z * b.z
    }

    private func cross3(_ a: SIMD3<Double>, _ b: SIMD3<Double>) -> SIMD3<Double> {
        SIMD3<Double>(
            a.y * b.z - a.z * b.y,
            a.z * b.x - a.x * b.z,
            a.x * b.y - a.y * b.x,
        )
    }

    private func sub3(_ a: SIMD3<Double>, _ b: SIMD3<Double>) -> SIMD3<Double> {
        SIMD3<Double>(a.x - b.x, a.y - b.y, a.z - b.z)
    }

    private func length3(_ value: SIMD3<Double>) -> CGFloat {
        sqrt(dot3(value, value))
    }

    private func normalize3(_ value: SIMD3<Double>) -> SIMD3<Double> {
        value / length3(value)
    }

    private func edgeVectorFormFactor(
        _ v1: SIMD3<Double>,
        _ v2: SIMD3<Double>,
    ) -> SIMD3<Double> {
        let x = dot3(v1, v2)
        let y = abs(x)
        let a = (y * 0.0145206 + 0.4965155) * y + 0.8543985
        let b = (y + 4.1616724) * y + 3.4175940
        let v = a / b
        let thetaSinTheta = x > 0 ? v : 0.5 / sqrt(max(1 - x * x, 1e-7)) - v
        let c = cross3(v1, v2)
        return SIMD3<Double>(c.x * thetaSinTheta, c.y * thetaSinTheta, c.z * thetaSinTheta)
    }

    private func clippedSphereFormFactor(_ f: SIMD3<Double>) -> CGFloat {
        let l = length3(f)
        return max((l * l + f.z) / (l + 1), 0)
    }

    private func vectorFormFactorSum(_ coords: [SIMD3<Double>]) -> SIMD3<Double> {
        var sum = SIMD3<Double>(0, 0, 0)
        for index in 0..<4 {
            let edge = edgeVectorFormFactor(coords[index], coords[(index + 1) % 4])
            sum = SIMD3<Double>(sum.x + edge.x, sum.y + edge.y, sum.z + edge.z)
        }
        return sum
    }

    private func vector3(_ v: (CGFloat, CGFloat, CGFloat)) -> Node {
        vec3(v.0, v.1, v.2)
    }

    private func simd3(_ v: (CGFloat, CGFloat, CGFloat)) -> SIMD3<Double> {
        SIMD3<Double>(v.0, v.1, v.2)
    }

    private func attenuation(
        lightDistance: CGFloat,
        cutoffDistance: CGFloat,
        decayExponent: CGFloat,
    ) -> CGFloat {
        let falloff = 1 / max(pow(lightDistance, decayExponent), 0.01)
        if cutoffDistance <= 0 { return falloff }
        let window = min(max(1 - pow(lightDistance / cutoffDistance, 4), 0), 1)
        return falloff * window * window
    }

    // MARK: - directPointLight

    @Test("directPointLight combines normalized light vector and attenuated color")
    func directPointLightGeneral() throws {
        let color: (CGFloat, CGFloat, CGFloat) = (1, 0.5, 0.25)
        let lightVector: (CGFloat, CGFloat, CGFloat) = (3, 4, 0)
        let lightDistance: CGFloat = sqrt(3 * 3 + 4 * 4)
        let cutoffDistance: CGFloat = 10
        let decayExponent: CGFloat = 2
        let atten = attenuation(
            lightDistance: lightDistance,
            cutoffDistance: cutoffDistance,
            decayExponent: decayExponent,
        )

        let result = directPointLight(
            color: vector3(color),
            lightVector: vector3(lightVector),
            cutoffDistance: float(cutoffDistance),
            decayExponent: float(decayExponent),
        )

        expectClose(
            try TSLTestGPU.vector3(result.lightDirection),
            SIMD3<Double>(0.6, 0.8, 0),
            1e-5,
        )
        expectClose(
            try TSLTestGPU.vector3(result.lightColor),
            SIMD3<Double>(color.0 * atten, color.1 * atten, color.2 * atten),
            1e-4,
        )
    }

    @Test("directPointLight without cutoff uses inverse-power falloff")
    func directPointLightNoCutoff() throws {
        let lightVector: (CGFloat, CGFloat, CGFloat) = (0, 0, 5)
        let atten = 1 / max(pow(CGFloat(5), CGFloat(2)), 0.01)

        let result = directPointLight(
            color: vec3(1, 1, 1),
            lightVector: vector3(lightVector),
            cutoffDistance: float(0).toVar(),
            decayExponent: float(2),
        )

        expectClose(
            try TSLTestGPU.vector3(result.lightDirection),
            SIMD3<Double>(0, 0, 1),
            1e-5,
        )
        expectClose(
            try TSLTestGPU.vector3(result.lightColor),
            SIMD3<Double>(repeating: atten),
            1e-4,
        )
    }

    @Test("directPointLight beyond cutoff zeroes color and keeps normalized direction")
    func directPointLightBeyondCutoff() throws {
        let lightVector: (CGFloat, CGFloat, CGFloat) = (0, 20, 0)

        let result = directPointLight(
            color: vec3(1, 1, 1),
            lightVector: vector3(lightVector),
            cutoffDistance: float(10),
            decayExponent: float(2),
        )

        expectClose(
            try TSLTestGPU.vector3(result.lightDirection),
            SIMD3<Double>(0, 1, 0),
            1e-5,
        )
        expectClose(
            try TSLTestGPU.vector3(result.lightColor),
            SIMD3<Double>(0, 0, 0),
            1e-5,
        )
    }

    @Test("directPointLight matches getDistanceAttenuation directly")
    func directPointLightCrossCheck() throws {
        let lightVector: (CGFloat, CGFloat, CGFloat) = (6, 8, 0)
        let cutoffDistance: CGFloat = 15
        let decayExponent: CGFloat = 1.5

        let result = directPointLight(
            color: vec3(1, 1, 1),
            lightVector: vector3(lightVector),
            cutoffDistance: float(cutoffDistance),
            decayExponent: float(decayExponent),
        )

        let atten = try TSLTestGPU.float(
            getDistanceAttenuation(
                lightDistance: float(10),
                cutoffDistance: float(cutoffDistance),
                decayExponent: float(decayExponent),
            )
        )
        expectClose(
            try TSLTestGPU.vector3(result.lightColor),
            SIMD3<Double>(repeating: atten),
            1e-5,
        )
    }

    // MARK: - LTC

    @Test("LTC_Uv matches the roughness and dotNV parameterization")
    func ltcUv() throws {
        let lutSize: CGFloat = 64
        let lutScale = (lutSize - 1) / lutSize
        let lutBias = 0.5 / lutSize

        func expectedUv(dotNV: CGFloat, roughness: CGFloat) -> SIMD2<Double> {
            let clamped = min(max(dotNV, 0), 1)
            let u = roughness * lutScale + lutBias
            let v = sqrt(1 - clamped) * lutScale + lutBias
            return SIMD2(u, v)
        }

        let roughness: CGFloat = 0.3
        expectClose(
            try TSLTestGPU.vector2(
                LTC_Uv(
                    N: vec3(0, 0, 1),
                    V: vec3(0, 0.6, 0.8),
                    roughness: float(roughness),
                )
            ),
            expectedUv(dotNV: 0.8, roughness: roughness),
            1e-4,
        )

        expectClose(
            try TSLTestGPU.vector2(
                LTC_Uv(
                    N: vec3(0, 0, 1),
                    V: vec3(0, 0, -1),
                    roughness: float(roughness),
                )
            ),
            expectedUv(dotNV: -1, roughness: roughness),
            1e-5,
        )
    }

    @Test("LTC_Evaluate_Volume matches the horizon-clipped form factor")
    func ltcEvaluateVolume() throws {
        let P: (CGFloat, CGFloat, CGFloat) = (0, 0, 0)
        let p0: (CGFloat, CGFloat, CGFloat) = (-1, -1, 1)
        let p1: (CGFloat, CGFloat, CGFloat) = (-1, 1, 1)
        let p2: (CGFloat, CGFloat, CGFloat) = (1, 1, 1)
        let p3: (CGFloat, CGFloat, CGFloat) = (1, -1, 1)

        let lightNormal = cross3(sub3(simd3(p1), simd3(p0)), sub3(simd3(p3), simd3(p0)))
        #expect(dot3(lightNormal, sub3(simd3(P), simd3(p0))) >= 0)

        let coords = [p0, p1, p2, p3].map {
            normalize3(sub3(simd3($0), simd3(P)))
        }
        let vff = vectorFormFactorSum(coords)
        let absVff = SIMD3<Double>(abs(vff.x), abs(vff.y), abs(vff.z))
        let expected = clippedSphereFormFactor(absVff)

        let result = LTC_Evaluate_Volume(
            P: vector3(P),
            p0: vector3(p0),
            p1: vector3(p1),
            p2: vector3(p2),
            p3: vector3(p3),
        )
        expectClose(
            try TSLTestGPU.vector3(result),
            SIMD3<Double>(repeating: expected),
            1e-4,
        )
    }

    @Test("LTC_Evaluate_Volume is zero behind the light plane")
    func ltcEvaluateVolumeBackside() throws {
        let P: (CGFloat, CGFloat, CGFloat) = (0, 0, 10)
        let p0: (CGFloat, CGFloat, CGFloat) = (-1, -1, 1)
        let p1: (CGFloat, CGFloat, CGFloat) = (-1, 1, 1)
        let p2: (CGFloat, CGFloat, CGFloat) = (1, 1, 1)
        let p3: (CGFloat, CGFloat, CGFloat) = (1, -1, 1)

        let lightNormal = cross3(sub3(simd3(p1), simd3(p0)), sub3(simd3(p3), simd3(p0)))
        #expect(dot3(lightNormal, sub3(simd3(P), simd3(p0))) < 0)

        let result = LTC_Evaluate_Volume(
            P: vector3(P),
            p0: vector3(p0),
            p1: vector3(p1),
            p2: vector3(p2),
            p3: vector3(p3),
        )
        expectClose(
            try TSLTestGPU.vector3(result),
            SIMD3<Double>(0, 0, 0),
            1e-6,
        )
    }

    @Test("LTC_Evaluate with identity mInv matches the T1/T2/N-frame form factor")
    func ltcEvaluateIdentity() throws {
        let N: (CGFloat, CGFloat, CGFloat) = (0, 0, 1)
        let inverseSqrtTwo: CGFloat = 1 / sqrt(2)
        let V: (CGFloat, CGFloat, CGFloat) = (0, inverseSqrtTwo, inverseSqrtTwo)

        let dotVN = dot3(simd3(V), simd3(N))
        let nDotV = SIMD3<Double>(simd3(N).x * dotVN, simd3(N).y * dotVN, simd3(N).z * dotVN)
        let T1 = normalize3(sub3(simd3(V), nDotV))
        let T2raw = cross3(simd3(N), T1)
        let T2 = SIMD3<Double>(-T2raw.x, -T2raw.y, -T2raw.z)

        expectClose(T1.x, 0, 1e-6)
        expectClose(T1.y, 1, 1e-6)
        expectClose(T1.z, 0, 1e-6)
        expectClose(T2.x, 1, 1e-6)
        expectClose(T2.y, 0, 1e-6)
        expectClose(T2.z, 0, 1e-6)

        func toLocal(_ v: SIMD3<Double>) -> SIMD3<Double> {
            SIMD3<Double>(dot3(T1, v), dot3(T2, v), dot3(simd3(N), v))
        }

        let P: (CGFloat, CGFloat, CGFloat) = (0, 0, 0)
        let p0: (CGFloat, CGFloat, CGFloat) = (-1, -1, 2)
        let p1: (CGFloat, CGFloat, CGFloat) = (-1, 1, 2)
        let p2: (CGFloat, CGFloat, CGFloat) = (1, 1, 2)
        let p3: (CGFloat, CGFloat, CGFloat) = (1, -1, 2)

        let lightNormal = cross3(sub3(simd3(p1), simd3(p0)), sub3(simd3(p3), simd3(p0)))
        #expect(dot3(lightNormal, sub3(simd3(P), simd3(p0))) >= 0)

        let coords = [p0, p1, p2, p3].map {
            normalize3(toLocal(sub3(simd3($0), simd3(P))))
        }
        let expected = clippedSphereFormFactor(vectorFormFactorSum(coords))

        let result = LTC_Evaluate(
            N: vector3(N),
            V: vector3(V),
            P: vector3(P),
            mInv: mat3(Matrix3()),
            p0: vector3(p0),
            p1: vector3(p1),
            p2: vector3(p2),
            p3: vector3(p3),
        )
        expectClose(
            try TSLTestGPU.vector3(result),
            SIMD3<Double>(repeating: expected),
            1e-4,
        )
    }

    @Test("LTC_Evaluate is zero behind the light plane")
    func ltcEvaluateBackside() throws {
        let N: (CGFloat, CGFloat, CGFloat) = (0, 0, 1)
        let inverseSqrtTwo: CGFloat = 1 / sqrt(2)
        let V: (CGFloat, CGFloat, CGFloat) = (0, inverseSqrtTwo, inverseSqrtTwo)
        let P: (CGFloat, CGFloat, CGFloat) = (0, 0, 10)
        let p0: (CGFloat, CGFloat, CGFloat) = (-1, -1, 2)
        let p1: (CGFloat, CGFloat, CGFloat) = (-1, 1, 2)
        let p2: (CGFloat, CGFloat, CGFloat) = (1, 1, 2)
        let p3: (CGFloat, CGFloat, CGFloat) = (1, -1, 2)

        let lightNormal = cross3(sub3(simd3(p1), simd3(p0)), sub3(simd3(p3), simd3(p0)))
        #expect(dot3(lightNormal, sub3(simd3(P), simd3(p0))) < 0)

        let result = LTC_Evaluate(
            N: vector3(N),
            V: vector3(V),
            P: vector3(P),
            mInv: mat3(Matrix3()),
            p0: vector3(p0),
            p1: vector3(p1),
            p2: vector3(p2),
            p3: vector3(p3),
        )
        expectClose(
            try TSLTestGPU.vector3(result),
            SIMD3<Double>(0, 0, 0),
            1e-6,
        )
    }

    @Test("LTC_Evaluate and LTC_Evaluate_Volume work in the same shader")
    func ltcEvaluateCombined() throws {
        let P: (CGFloat, CGFloat, CGFloat) = (0, 0, 0)
        let p0: (CGFloat, CGFloat, CGFloat) = (-1, -1, 1)
        let p1: (CGFloat, CGFloat, CGFloat) = (-1, 1, 1)
        let p2: (CGFloat, CGFloat, CGFloat) = (1, 1, 1)
        let p3: (CGFloat, CGFloat, CGFloat) = (1, -1, 1)

        let coordsVolume = [p0, p1, p2, p3].map {
            normalize3(sub3(simd3($0), simd3(P)))
        }
        let vffVolume = vectorFormFactorSum(coordsVolume)
        let expectedVolume = clippedSphereFormFactor(
            SIMD3<Double>(abs(vffVolume.x), abs(vffVolume.y), abs(vffVolume.z))
        )

        let N: (CGFloat, CGFloat, CGFloat) = (0, 0, 1)
        let inverseSqrtTwo: CGFloat = 1 / sqrt(2)
        let V: (CGFloat, CGFloat, CGFloat) = (0, inverseSqrtTwo, inverseSqrtTwo)
        let p0e: (CGFloat, CGFloat, CGFloat) = (-1, -1, 2)
        let p1e: (CGFloat, CGFloat, CGFloat) = (-1, 1, 2)
        let p2e: (CGFloat, CGFloat, CGFloat) = (1, 1, 2)
        let p3e: (CGFloat, CGFloat, CGFloat) = (1, -1, 2)

        func toLocal(_ v: SIMD3<Double>) -> SIMD3<Double> {
            SIMD3<Double>(v.y, v.x, v.z)
        }

        let coordsEvaluate = [p0e, p1e, p2e, p3e].map {
            normalize3(toLocal(sub3(simd3($0), simd3(P))))
        }
        let expectedEvaluate = clippedSphereFormFactor(vectorFormFactorSum(coordsEvaluate))

        let volumeResult = LTC_Evaluate_Volume(
            P: vector3(P),
            p0: vector3(p0),
            p1: vector3(p1),
            p2: vector3(p2),
            p3: vector3(p3),
        )
        let evaluateResult = LTC_Evaluate(
            N: vector3(N),
            V: vector3(V),
            P: vector3(P),
            mInv: mat3(Matrix3()),
            p0: vector3(p0e),
            p1: vector3(p1e),
            p2: vector3(p2e),
            p3: vector3(p3e),
        )

        let combined = vec4(
            volumeResult.x,
            evaluateResult.x,
            volumeResult.y,
            evaluateResult.y,
        )
        let evaluation = try TSLTestGPU.evaluate(combined)
        expectClose(evaluation.x, expectedVolume, 1e-4)
        expectClose(evaluation.y, expectedEvaluate, 1e-4)
        expectClose(evaluation.z, expectedVolume, 1e-4)
        expectClose(evaluation.w, expectedEvaluate, 1e-4)
    }
}
