import CoreGraphics
import Foundation
import Testing
import ThreeMath
import ThreeNodes

/// Tests TSL BRDF terms and edge cases on the Swift TSL backends.
@MainActor
@Suite("TSLBRDF")
struct TSLBRDFTests {
    // MARK: - Reference formulas

    private func ggxD(alpha: CGFloat, dotNH: CGFloat) -> CGFloat {
        let a2 = alpha * alpha
        let denom = 1 - dotNH * dotNH * (1 - a2)
        return a2 / (denom * denom) / CGFloat.pi
    }

    private func epicFresnel(f0: CGFloat, f90: CGFloat, dotVH: CGFloat) -> CGFloat {
        let fresnel = CGFloat(pow(2.0, Double(dotVH * (-5.55473 * dotVH - 6.98316))))
        return f0 * (1 - fresnel) + f90 * fresnel
    }

    private func eon(
        rho: CGFloat,
        roughness: CGFloat,
        dotNV: CGFloat,
        dotNL: CGFloat,
        dotVL: CGFloat,
    ) -> CGFloat {
        let a = 1 / (1 + (0.5 - 2 / (3 * CGFloat.pi)) * roughness)
        let s = dotVL - dotNV * dotNL
        let sOverT = s > 0 ? s / max(dotNV, dotNL, 1e-7) : s
        let singleScatter = rho / CGFloat.pi * a * (1 + roughness * sOverT)

        func directionalAlbedo(_ mu: CGFloat) -> CGFloat {
            let muComp = 1 - mu
            let gOverPi =
                muComp * (0.0571085289 + muComp * (0.491881867 + muComp * (-0.332181442 + muComp * 0.0714429953)))
            return a * (1 + roughness * gOverPi)
        }

        let averageAlbedo = a * (1 + (2.0 / 3.0 - 28.0 / (15.0 * CGFloat.pi)) * roughness)
        let rhoMultiScatter = rho * rho * averageAlbedo / max(1e-7, 1 - rho * (1 - averageAlbedo))
        let multiScatter =
            rhoMultiScatter / CGFloat.pi
            * max(1e-7, 1 - directionalAlbedo(dotNV))
            * max(1e-7, 1 - directionalAlbedo(dotNL))
            / max(1e-7, 1 - averageAlbedo)

        return singleScatter + multiScatter
    }

    private func eonDirectionalAlbedo(
        rho: CGFloat,
        roughness: CGFloat,
        dotNV: CGFloat,
    ) -> CGFloat {
        let a = 1 / (1 + (0.5 - 2 / (3 * CGFloat.pi)) * roughness)
        let muComp = 1 - dotNV
        let gOverPi = muComp * (0.0571085289 + muComp * (0.491881867 + muComp * (-0.332181442 + muComp * 0.0714429953)))
        let fonAlbedo = a * (1 + roughness * gOverPi)
        let averageAlbedo = a * (1 + (2.0 / 3.0 - 28.0 / (15.0 * CGFloat.pi)) * roughness)
        let rhoMultiScatter = rho * rho * averageAlbedo / max(1e-7, 1 - rho * (1 - averageAlbedo))
        return rho * fonAlbedo + rhoMultiScatter * (1 - fonAlbedo)
    }

    // MARK: - Normal distribution and Fresnel

    @Test("D_GGX matches the normal distribution function formula")
    func dGGX() throws {
        expectClose(
            try TSLTestGPU.float(D_GGX(alpha: float(0.5), dotNH: float(0.9))),
            ggxD(alpha: 0.5, dotNH: 0.9),
            1e-4,
        )
        expectClose(
            try TSLTestGPU.float(D_GGX(alpha: float(0.2), dotNH: float(0.3))),
            ggxD(alpha: 0.2, dotNH: 0.3),
            1e-4,
        )
        expectClose(
            try TSLTestGPU.float(D_GGX(alpha: float(0.5), dotNH: float(1))),
            1 / (CGFloat.pi * 0.25),
            1e-4,
        )
    }

    @Test("D_GGX_Anisotropic reduces to D_GGX in the isotropic on-axis case")
    func dGGXAnisotropic() throws {
        let alpha: CGFloat = 0.4
        expectClose(
            try TSLTestGPU.float(
                D_GGX_Anisotropic(
                    alphaT: float(alpha),
                    alphaB: float(alpha),
                    dotNH: float(1),
                    dotTH: float(0),
                    dotBH: float(0),
                )
            ),
            1 / (CGFloat.pi * alpha * alpha),
            1e-4,
        )

        let alphaT: CGFloat = 0.3
        let alphaB: CGFloat = 0.6
        let dotNH: CGFloat = 0.8
        let dotTH: CGFloat = 0.2
        let dotBH: CGFloat = 0.1
        let a2 = alphaT * alphaB
        let v = SIMD3<Double>(alphaB * dotTH, alphaT * dotBH, a2 * dotNH)
        let v2 = v.x * v.x + v.y * v.y + v.z * v.z
        let w2 = a2 / v2
        let expected = (1 / CGFloat.pi) * a2 * w2 * w2

        expectClose(
            try TSLTestGPU.float(
                D_GGX_Anisotropic(
                    alphaT: float(alphaT),
                    alphaB: float(alphaB),
                    dotNH: float(dotNH),
                    dotTH: float(dotTH),
                    dotBH: float(dotBH),
                )
            ),
            expected,
            1e-4,
        )
    }

    @Test("F_Schlick reduces to f0 at normal incidence and f90 at grazing incidence")
    func fSchlick() throws {
        expectClose(
            try TSLTestGPU.float(F_Schlick(f0: float(0.04), f90: float(1), dotVH: float(0))),
            1,
            1e-5,
        )
        expectClose(
            try TSLTestGPU.float(F_Schlick(f0: float(0.04), f90: float(1), dotVH: float(1))),
            0.04,
            1e-3,
        )
        expectClose(
            try TSLTestGPU.float(F_Schlick(f0: float(0.04), f90: float(1), dotVH: float(0.6))),
            epicFresnel(f0: 0.04, f90: 1, dotVH: 0.6),
            1e-4,
        )
    }

    @Test("Schlick_to_F0 matches the classic Schlick inversion formula")
    func schlickToF0() throws {
        let dotVH: CGFloat = 0.7
        let f90: CGFloat = 1
        let x = min(max(1 - dotVH, 0), 1)
        let x5 = min(max(pow(x, 5), 0), 0.9999)
        let f: CGFloat = 0.5
        let expected = (f - f90 * x5) / (1 - x5)

        expectClose(
            try TSLTestGPU.vector3(
                Schlick_to_F0(f: vec3(f, f, f), f90: float(f90), dotVH: float(dotVH))
            ),
            SIMD3<Double>(repeating: expected),
            1e-4,
        )

        let f0: CGFloat = 0.08
        let fFromSchlick = f0 * (1 - x5) + f90 * x5
        expectClose(
            try TSLTestGPU.vector3(
                Schlick_to_F0(
                    f: vec3(fFromSchlick, fFromSchlick, fFromSchlick),
                    f90: float(f90),
                    dotVH: float(dotVH),
                )
            ),
            SIMD3<Double>(repeating: f0),
            1e-4,
        )
    }

    // MARK: - Visibility

    @Test("V_GGX_SmithCorrelated matches the Smith-correlated visibility formula")
    func vGGXSmithCorrelated() throws {
        let alpha: CGFloat = 0.5
        let dotNL: CGFloat = 0.8
        let dotNV: CGFloat = 0.6
        let a2 = alpha * alpha
        let gv = dotNL * sqrt(a2 + (1 - a2) * dotNV * dotNV)
        let gl = dotNV * sqrt(a2 + (1 - a2) * dotNL * dotNL)
        let expected = 0.5 / max(gv + gl, 1e-6)

        expectClose(
            try TSLTestGPU.float(
                V_GGX_SmithCorrelated(alpha: float(alpha), dotNL: float(dotNL), dotNV: float(dotNV))
            ),
            expected,
            1e-4,
        )
    }

    @Test("V_GGX_SmithCorrelated_Anisotropic matches its documented formula")
    func vGGXSmithCorrelatedAnisotropic() throws {
        let alphaT: CGFloat = 0.3
        let alphaB: CGFloat = 0.6
        let dotTV: CGFloat = 0.2
        let dotBV: CGFloat = 0.4
        let dotTL: CGFloat = 0.1
        let dotBL: CGFloat = 0.3
        let dotNV: CGFloat = 0.5
        let dotNL: CGFloat = 0.7

        func length3(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> CGFloat {
            sqrt(x * x + y * y + z * z)
        }

        let gv = dotNL * length3(alphaT * dotTV, alphaB * dotBV, dotNV)
        let gl = dotNV * length3(alphaT * dotTL, alphaB * dotBL, dotNL)
        let expected = 0.5 / max(gv + gl, 1e-6)

        expectClose(
            try TSLTestGPU.float(
                V_GGX_SmithCorrelated_Anisotropic(
                    alphaT: float(alphaT),
                    alphaB: float(alphaB),
                    dotTV: float(dotTV),
                    dotBV: float(dotBV),
                    dotTL: float(dotTL),
                    dotBL: float(dotBL),
                    dotNV: float(dotNV),
                    dotNL: float(dotNL),
                )
            ),
            expected,
            1e-4,
        )
    }

    // MARK: - Diffuse BRDF

    @Test("BRDF_Lambert is diffuseColor / PI")
    func brdfLambert() throws {
        expectClose(
            try TSLTestGPU.vector3(BRDF_Lambert(diffuseColor: vec3(0.8, 0.4, 0.2))),
            SIMD3<Double>(0.8 / CGFloat.pi, 0.4 / CGFloat.pi, 0.2 / CGFloat.pi),
            1e-5,
        )
    }

    @Test("BRDF_EON matches the energy-preserving rough diffuse model")
    func brdfEON() throws {
        let normal = vec3(0, 0, 1)
        let viewDirection = vec3(0.6, 0, 0.8)
        let lightDirection = vec3(0.6, 0, 0.8)
        let diffuseColor: [CGFloat] = [0.8, 0.4, 0.2]
        let roughness: CGFloat = 0.7
        let expected = diffuseColor.map {
            eon(rho: $0, roughness: roughness, dotNV: 0.8, dotNL: 0.8, dotVL: 1.0)
        }

        expectClose(
            try TSLTestGPU.vector3(
                BRDF_EON(
                    lightDirection: lightDirection,
                    diffuseColor: vec3(diffuseColor[0], diffuseColor[1], diffuseColor[2]),
                    roughness: float(roughness),
                    normalView: normal,
                    viewDirection: viewDirection,
                )
            ),
            SIMD3<Double>(expected[0], expected[1], expected[2]),
            1e-4,
        )

        expectClose(
            try TSLTestGPU.vector3(
                BRDF_EON(
                    lightDirection: lightDirection,
                    diffuseColor: vec3(diffuseColor[0], diffuseColor[1], diffuseColor[2]),
                    roughness: float(0),
                    normalView: normal,
                    viewDirection: viewDirection,
                )
            ),
            SIMD3<Double>(diffuseColor[0] / CGFloat.pi, diffuseColor[1] / CGFloat.pi, diffuseColor[2] / CGFloat.pi),
            1e-5,
        )
    }

    @Test("EON_DirectionalAlbedo preserves energy in a white furnace")
    func eonDirectionalAlbedo() throws {
        expectClose(
            try TSLTestGPU.vector3(
                EON_DirectionalAlbedo(
                    diffuseColor: vec3(1, 1, 1),
                    roughness: float(0.9),
                    dotNV: float(0.2),
                )
            ),
            SIMD3<Double>(1, 1, 1),
            1e-5,
        )

        let diffuseColor: [CGFloat] = [0.8, 0.4, 0.2]
        let expected = diffuseColor.map {
            eonDirectionalAlbedo(rho: $0, roughness: 0.7, dotNV: 0.3)
        }
        expectClose(
            try TSLTestGPU.vector3(
                EON_DirectionalAlbedo(
                    diffuseColor: vec3(diffuseColor[0], diffuseColor[1], diffuseColor[2]),
                    roughness: float(0.7),
                    dotNV: float(0.3),
                )
            ),
            SIMD3<Double>(expected[0], expected[1], expected[2]),
            1e-5,
        )
    }

    // MARK: - Specular BRDF

    @Test("BRDF_GGX composes F_Schlick, V_GGX_SmithCorrelated, and D_GGX")
    func brdfGGX() throws {
        let normal = vec3(0, 0, 1)
        let viewDirection = vec3(0, 0, 1)
        let lightDirection = vec3(0, 0.6, 0.8)
        let roughness: CGFloat = 0.5
        let f0: CGFloat = 0.04
        let f90: CGFloat = 1

        let halfDir: SIMD3<Double> = [0, 0.6, 1.8]
        let halfLen = sqrt(halfDir.x * halfDir.x + halfDir.y * halfDir.y + halfDir.z * halfDir.z)
        let h = halfDir / halfLen

        let dotNL: CGFloat = min(max(0.8, 0), 1)
        let dotNV: CGFloat = min(max(1, 0), 1)
        let dotNH: CGFloat = min(max(h.z, 0), 1)
        let dotVH: CGFloat = min(max(h.z, 0), 1)

        let alpha = roughness * roughness
        let F = epicFresnel(f0: f0, f90: f90, dotVH: dotVH)

        let a2 = alpha * alpha
        let oneMinusA2 = 1 - a2
        let gv = dotNL * sqrt(a2 + oneMinusA2 * dotNV * dotNV)
        let gl = dotNV * sqrt(a2 + oneMinusA2 * dotNL * dotNL)
        let V: CGFloat = 0.5 / max(gv + gl, 1e-6)
        let D = ggxD(alpha: alpha, dotNH: dotNH)
        let expected = F * V * D

        let result = BRDF_GGX(
            lightDirection: lightDirection,
            f0: float(f0),
            f90: float(f90),
            roughness: float(roughness),
            normalView: normal,
            viewDirection: viewDirection,
        )
        expectClose(try TSLTestGPU.float(result), expected, 1e-3)
    }

    // MARK: - Distance attenuation

    @Test("getDistanceAttenuation without a cutoff is inverse-power falloff")
    func distanceAttenuationNoCutoff() throws {
        let lightDistance: CGFloat = 4
        let decayExponent: CGFloat = 2
        let expected = 1 / max(pow(lightDistance, decayExponent), 0.01)

        let result = getDistanceAttenuation(
            lightDistance: float(lightDistance),
            cutoffDistance: float(0).toVar(),
            decayExponent: float(decayExponent),
        )
        expectClose(try TSLTestGPU.float(result), expected, 1e-4)
    }

    @Test("getDistanceAttenuation with a cutoff applies the smooth window")
    func distanceAttenuationWithCutoff() throws {
        let lightDistance: CGFloat = 4
        let decayExponent: CGFloat = 2
        let cutoffDistance: CGFloat = 10
        let falloff = 1 / max(pow(lightDistance, decayExponent), 0.01)
        let window = min(max(1 - pow(lightDistance / cutoffDistance, 4), 0), 1)
        let expected = falloff * window * window

        expectClose(
            try TSLTestGPU.float(
                getDistanceAttenuation(
                    lightDistance: float(lightDistance),
                    cutoffDistance: float(cutoffDistance),
                    decayExponent: float(decayExponent),
                )
            ),
            expected,
            1e-4,
        )

        expectClose(
            try TSLTestGPU.float(
                getDistanceAttenuation(
                    lightDistance: float(20),
                    cutoffDistance: float(cutoffDistance),
                    decayExponent: float(decayExponent),
                )
            ),
            0,
            1e-5,
        )
    }
}
