import CoreGraphics
import Foundation
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeTextures

/// Available procedural wood genera.
public let WoodGenuses: [String] = [
    "teak", "walnut", "white_oak", "pine", "poplar",
    "maple", "red_oak", "cherry", "cedar", "mahogany",
]

/// Available procedural wood finishes.
public let Finishes: [String] = ["raw", "matte", "semigloss", "gloss"]

/// Typed parameters returned by `GetWoodPreset`.
public struct WoodPreset: Sendable {
    public var transformationMatrix: Matrix4
    public var centerSize: CGFloat
    public var largeWarpScale: CGFloat
    public var largeGrainStretch: CGFloat
    public var smallWarpStrength: CGFloat
    public var smallWarpScale: CGFloat
    public var fineWarpStrength: CGFloat
    public var fineWarpScale: CGFloat
    public var ringThickness: CGFloat
    public var ringBias: CGFloat
    public var ringSizeVariance: CGFloat
    public var ringVarianceScale: CGFloat
    public var barkThickness: CGFloat
    public var splotchScale: CGFloat
    public var splotchIntensity: CGFloat
    public var cellScale: CGFloat
    public var cellSize: CGFloat
    public var darkGrainColor: Color
    public var lightGrainColor: Color
    public var genus: String
    public var finish: String
    public var clearcoat: CGFloat
    public var clearcoatRoughness: CGFloat
    public var clearcoatDarken: CGFloat
}

/// Returns a wood preset for a genus and finish.
///
/// ```js
/// const preset = GetWoodPreset( 'teak', 'gloss' );
/// ```
///
/// ```swift
/// let preset = GetWoodPreset("teak", "gloss")
/// ```
public func GetWoodPreset(_ genus: String = "teak", _ finish: String = "raw") -> WoodPreset {
    let base = woodBasePreset(genus)
    let clearcoat: CGFloat
    let roughness: CGFloat
    let darken: CGFloat
    switch finish {
    case "gloss":
        clearcoat = 1
        roughness = 0.1
        darken = 0.2
    case "semigloss":
        clearcoat = 1
        roughness = 0.4
        darken = 0.4
    case "matte":
        clearcoat = 1
        roughness = 1
        darken = 0.6
    default:
        clearcoat = 0
        roughness = 0
        darken = 1
    }
    var preset = base
    preset.transformationMatrix = base.transformationMatrix.clone()
    preset.genus = genus
    preset.finish = finish
    preset.clearcoat = clearcoat
    preset.clearcoatRoughness = roughness
    preset.clearcoatDarken = darken
    return preset
}

private func woodBasePreset(_ genus: String) -> WoodPreset {
    func preset(
        _ centerSize: CGFloat,
        _ largeWarpScale: CGFloat,
        _ largeGrainStretch: CGFloat,
        _ smallWarpStrength: CGFloat,
        _ smallWarpScale: CGFloat,
        _ fineWarpStrength: CGFloat,
        _ fineWarpScale: CGFloat,
        _ ringThickness: CGFloat,
        _ ringBias: CGFloat,
        _ ringSizeVariance: CGFloat,
        _ ringVarianceScale: CGFloat,
        _ barkThickness: CGFloat,
        _ splotchScale: CGFloat,
        _ splotchIntensity: CGFloat,
        _ cellScale: CGFloat,
        _ cellSize: CGFloat,
        _ dark: Int,
        _ light: Int,
    ) -> WoodPreset {
        WoodPreset(
            transformationMatrix: Matrix4(),
            centerSize: centerSize,
            largeWarpScale: largeWarpScale,
            largeGrainStretch: largeGrainStretch,
            smallWarpStrength: smallWarpStrength,
            smallWarpScale: smallWarpScale,
            fineWarpStrength: fineWarpStrength,
            fineWarpScale: fineWarpScale,
            ringThickness: ringThickness,
            ringBias: ringBias,
            ringSizeVariance: ringSizeVariance,
            ringVarianceScale: ringVarianceScale,
            barkThickness: barkThickness,
            splotchScale: splotchScale,
            splotchIntensity: splotchIntensity,
            cellScale: cellScale,
            cellSize: cellSize,
            darkGrainColor: Color(dark),
            lightGrainColor: Color(light),
            genus: genus,
            finish: "raw",
            clearcoat: 0,
            clearcoatRoughness: 0,
            clearcoatDarken: 1,
        )
    }
    switch genus {
    case "walnut":
        return preset(
            1.07,
            0.42,
            0.34,
            0.016,
            10.3,
            0.028,
            12.7,
            1.0 / 32.0,
            0.08,
            0.03,
            5.5,
            0.98,
            1.84,
            0.97,
            710,
            0.31,
            0x311e13,
            0x523424,
        )
    case "white_oak":
        return preset(
            1.23,
            0.21,
            0.21,
            0.034,
            2.44,
            0.01,
            14.3,
            1.0 / 34.0,
            0.82,
            0.16,
            1.4,
            0.7,
            0.2,
            0.541,
            800,
            0.28,
            0x8b4c21,
            0xc57e43,
        )
    case "pine":
        return preset(
            1.23,
            0.21,
            0.18,
            0.041,
            2.44,
            0.006,
            23.2,
            1.0 / 24.0,
            0.1,
            0.07,
            5.0,
            0.35,
            0.51,
            3.32,
            1480,
            0.07,
            0xc58355,
            0xd19d61,
        )
    case "poplar":
        return preset(
            1.43,
            0.33,
            0.18,
            0.04,
            4.3,
            0.004,
            33.6,
            1.0 / 37.0,
            0.07,
            0.03,
            3.8,
            0.3,
            1.92,
            0.71,
            830,
            0.04,
            0x716347,
            0x998966,
        )
    case "maple":
        return preset(
            1.4,
            0.38,
            0.25,
            0.067,
            2.5,
            0.005,
            33.6,
            1.0 / 35.0,
            0.1,
            0.07,
            4.6,
            0.61,
            0.46,
            1.49,
            800,
            0.03,
            0xb08969,
            0xbc9d7d,
        )
    case "red_oak":
        return preset(
            1.21,
            0.24,
            0.25,
            0.044,
            2.54,
            0.01,
            14.5,
            1.0 / 34.0,
            0.92,
            0.03,
            5.6,
            1.01,
            0.28,
            3.48,
            800,
            0.25,
            0xaf613b,
            0xe0a27a,
        )
    case "cherry":
        return preset(
            1.33,
            0.11,
            0.33,
            0.024,
            2.48,
            0.01,
            15.3,
            1.0 / 36.0,
            0.02,
            0.04,
            6.5,
            0.09,
            1.27,
            1.24,
            1530,
            0.15,
            0x913f27,
            0xb45837,
        )
    case "cedar":
        return preset(
            1.11,
            0.39,
            0.12,
            0.061,
            1.9,
            0.006,
            4.8,
            1.0 / 25.0,
            0.01,
            0.07,
            6.7,
            0.1,
            0.61,
            2.54,
            630,
            0.19,
            0x9a5b49,
            0xae745e,
        )
    case "mahogany":
        return preset(
            1.25,
            0.26,
            0.29,
            0.044,
            2.54,
            0.01,
            15.3,
            1.0 / 38.0,
            0.01,
            0.33,
            1.2,
            0.07,
            0.77,
            1.39,
            1400,
            0.23,
            0x501d12,
            0x6d3722,
        )
    default:
        return preset(
            1.11,
            0.32,
            0.24,
            0.059,
            2.0,
            0.006,
            32.8,
            1.0 / 34.0,
            0.03,
            0.03,
            4.4,
            0.3,
            0.2,
            0.541,
            910,
            0.1,
            0x0c0504,
            0x926c50,
        )
    }
}

/// A procedural node material with selectable wood genus and finish.
///
/// ```js
/// const material = WoodNodeMaterial.fromPreset( 'cherry', 'gloss' );
/// ```
///
/// ```swift
/// let material = WoodNodeMaterial.fromPreset("cherry", "gloss")
/// ```
@MainActor
public final class WoodNodeMaterial: NodeMaterial {
    public let isWoodNodeMaterial = true
    public var genus: String
    public var finish: String
    public var transformationMatrix: Matrix4
    public var centerSize: CGFloat
    public var largeWarpScale: CGFloat
    public var largeGrainStretch: CGFloat
    public var smallWarpStrength: CGFloat
    public var smallWarpScale: CGFloat
    public var fineWarpStrength: CGFloat
    public var fineWarpScale: CGFloat
    public var ringThickness: CGFloat
    public var ringBias: CGFloat
    public var ringSizeVariance: CGFloat
    public var ringVarianceScale: CGFloat
    public var barkThickness: CGFloat
    public var splotchScale: CGFloat
    public var splotchIntensity: CGFloat
    public var cellScale: CGFloat
    public var cellSize: CGFloat
    public var darkGrainColor: Color
    public var lightGrainColor: Color
    public var clearcoat: CGFloat
    public var clearcoatRoughness: CGFloat
    public var clearcoatDarken: CGFloat

    public required init() {
        let preset = GetWoodPreset("teak", "raw")
        genus = preset.genus
        finish = preset.finish
        transformationMatrix = preset.transformationMatrix.clone()
        centerSize = preset.centerSize
        largeWarpScale = preset.largeWarpScale
        largeGrainStretch = preset.largeGrainStretch
        smallWarpStrength = preset.smallWarpStrength
        smallWarpScale = preset.smallWarpScale
        fineWarpStrength = preset.fineWarpStrength
        fineWarpScale = preset.fineWarpScale
        ringThickness = preset.ringThickness
        ringBias = preset.ringBias
        ringSizeVariance = preset.ringSizeVariance
        ringVarianceScale = preset.ringVarianceScale
        barkThickness = preset.barkThickness
        splotchScale = preset.splotchScale
        splotchIntensity = preset.splotchIntensity
        cellScale = preset.cellScale
        cellSize = preset.cellSize
        darkGrainColor = preset.darkGrainColor
        lightGrainColor = preset.lightGrainColor
        clearcoat = preset.clearcoat
        clearcoatRoughness = preset.clearcoatRoughness
        clearcoatDarken = preset.clearcoatDarken
        super.init()
        buildColorNode()
    }

    public convenience init(genus: String = "teak", finish: String = "raw") {
        self.init(preset: GetWoodPreset(genus, finish))
    }

    public convenience init(preset: WoodPreset) {
        self.init()
        apply(preset)
        buildColorNode()
    }

    public static func fromPreset(_ genus: String = "teak", _ finish: String = "raw") -> WoodNodeMaterial {
        WoodNodeMaterial(preset: GetWoodPreset(genus, finish))
    }

    private func apply(_ preset: WoodPreset) {
        type = "WoodNodeMaterial"
        genus = preset.genus
        finish = preset.finish
        transformationMatrix = preset.transformationMatrix.clone()
        centerSize = preset.centerSize
        largeWarpScale = preset.largeWarpScale
        largeGrainStretch = preset.largeGrainStretch
        smallWarpStrength = preset.smallWarpStrength
        smallWarpScale = preset.smallWarpScale
        fineWarpStrength = preset.fineWarpStrength
        fineWarpScale = preset.fineWarpScale
        ringThickness = preset.ringThickness
        ringBias = preset.ringBias
        ringSizeVariance = preset.ringSizeVariance
        ringVarianceScale = preset.ringVarianceScale
        barkThickness = preset.barkThickness
        splotchScale = preset.splotchScale
        splotchIntensity = preset.splotchIntensity
        cellScale = preset.cellScale
        cellSize = preset.cellSize
        darkGrainColor = preset.darkGrainColor
        lightGrainColor = preset.lightGrainColor
        clearcoat = preset.clearcoat
        clearcoatRoughness = preset.clearcoatRoughness
        clearcoatDarken = preset.clearcoatDarken
    }

    private func f(_ v: CGFloat) -> String {
        String(format: "%.9g", v)
    }

    private func buildColorNode() {
        let d = darkGrainColor
        let l = lightGrainColor
        var hash: UInt64 = 1_469_598_103_934_665_603
        for byte in (genus + ":" + finish).utf8 { hash = (hash ^ UInt64(byte)) &* 1_099_511_628_211 }
        let name = "woodColor_\(hash)"
        let pf = "wood_\(hash)_"
        let code = """
            float \(pf)noise1(float3 q) {
                float3 i = floor(q);
                float3 fr = fract(q);
                fr = fr * fr * (3.0 - 2.0 * fr);
                float h000 = fract(sin(dot(i, float3(127.1, 311.7, 74.7))) * 43758.5453);
                float h100 = fract(sin(dot(i + float3(1.0, 0.0, 0.0), float3(127.1, 311.7, 74.7))) * 43758.5453);
                float h010 = fract(sin(dot(i + float3(0.0, 1.0, 0.0), float3(127.1, 311.7, 74.7))) * 43758.5453);
                float h110 = fract(sin(dot(i + float3(1.0, 1.0, 0.0), float3(127.1, 311.7, 74.7))) * 43758.5453);
                float h001 = fract(sin(dot(i + float3(0.0, 0.0, 1.0), float3(127.1, 311.7, 74.7))) * 43758.5453);
                float h101 = fract(sin(dot(i + float3(1.0, 0.0, 1.0), float3(127.1, 311.7, 74.7))) * 43758.5453);
                float h011 = fract(sin(dot(i + float3(0.0, 1.0, 1.0), float3(127.1, 311.7, 74.7))) * 43758.5453);
                float h111 = fract(sin(dot(i + float3(1.0, 1.0, 1.0), float3(127.1, 311.7, 74.7))) * 43758.5453);
                float x00 = mix(h000, h100, fr.x);
                float x10 = mix(h010, h110, fr.x);
                float x01 = mix(h001, h101, fr.x);
                float x11 = mix(h011, h111, fr.x);
                return mix(mix(x00, x10, fr.y), mix(x01, x11, fr.y), fr.z) * 2.0 - 1.0;
            }
            float3 \(pf)noise3(float3 q) {
                return float3(\(pf)noise1(q), \(pf)noise1(q + float3(19.19, 7.31, 3.17)), \(pf)noise1(q + float3(47.47, 23.11, 11.73)));
            }
            float \(pf)mapRange(float x, float fromMin, float fromMax, float toMin, float toMax) {
                float factor = (x - fromMin) / (fromMax - fromMin);
                return clamp(toMin + factor * (toMax - toMin), min(toMin, toMax), max(toMin, toMax));
            }
            float3 \(pf)spaceWarp(float3 q, float3 warpStrength, float xyScale, float zScale) {
                float3 combined = q * float3(xyScale, xyScale, zScale);
                float3 nz = (\(pf)noise3(combined * 2.4) - float3(0.5)) * warpStrength;
                float3 pXy = q * float3(1.0, 1.0, 0.0);
                float len = length(pXy);
                float3 normalizedXy = len > 0.0 ? pXy / len : float3(0.0, 0.0, 0.0);
                return nz * normalizedXy + pXy;
            }
            float3 \(pf)soft(float t, float3 col1, float3 col2) {
                float tm = 1.0 - t;
                float3 one = float3(1.0);
                float3 scr = one - (one - col2) * (one - col1);
                return tm * col1 + t * ((one - col1) * col2 * col1 + col1 * scr);
            }
            float3 {name}(float3 p, float3 viewPos) {
                float3 dark = float3(\(f(d.r)), \(f(d.g)), \(f(d.b)));
                float3 light = float3(\(f(l.r)), \(f(l.g)), \(f(l.b)));
                float centerSize = \(f(centerSize));
                float largeWarpScale = \(f(largeWarpScale));
                float largeGrainStretch = \(f(largeGrainStretch));
                float smallWarpStrength = \(f(smallWarpStrength));
                float smallWarpScale = \(f(smallWarpScale));
                float fineWarpStrength = \(f(fineWarpStrength));
                float fineWarpScale = \(f(fineWarpScale));
                float ringThickness = \(f(ringThickness));
                float ringBias = \(f(ringBias));
                float ringSizeVariance = \(f(ringSizeVariance));
                float ringVarianceScale = \(f(ringVarianceScale));
                float barkThickness = \(f(barkThickness));
                float splotchScale = \(f(splotchScale));
                float splotchIntensity = \(f(splotchIntensity));
                float cellScale = \(f(cellScale));
                float cellSize = \(f(cellSize));
                float viewLength = length(viewPos);
                float pxyCenter = length(p * float3(1.0, 1.0, 0.0));
                float3 center = float3(\(pf)mapRange(pxyCenter, 0.0, 1.0, 0.0, centerSize));
                float3 mainWarp = \(pf)spaceWarp(\(pf)spaceWarp(p, center, largeWarpScale, largeGrainStretch), float3(smallWarpStrength), smallWarpScale, 0.17);
                float3 detailWarp = \(pf)spaceWarp(mainWarp, float3(fineWarpStrength), fineWarpScale, 0.17);
                float w = length(detailWarp);
                float ringsNoise = \(pf)noise1(float3(w * ringVarianceScale)) * 0.5 + 0.5;
                float rings = fract((ringsNoise * ringSizeVariance + w) * ringThickness) * barkThickness;
                float sharpRings = min(\(pf)mapRange(rings, 0.0, ringBias, 0.0, 1.0), \(pf)mapRange(rings, ringBias, 1.0, 1.0, 0.0));
                float blurAmount = max(viewLength / 10.0, 1.0);
                float blurredRings = smoothstep(-blurAmount, blurAmount, sharpRings - 0.5) * 0.5 + 0.5;
                float radialCoords = clamp(atan2(detailWarp.y, detailWarp.x) / 6.283185307179586 + 0.5, 0.0, 1.0) * 18.84955592153876;
                float3 combinedDetail = float3(sin(radialCoords), w, cos(radialCoords) * p.z);
                float detail = (\(pf)noise1(combinedDetail * float3(0.1, 1.19, 0.05) * splotchScale) * 0.5 + 0.5);
                float3 cellWarp = \(pf)spaceWarp(p * (cellScale / 50.0), float3(cellScale / 1000.0), 0.1, 1.77);
                float2 cellP = cellWarp.xy * 75.0;
                float3 ci = floor(float3(cellP.x, cellP.y, 0.0));
                float3 cf = fract(float3(cellP.x, cellP.y, 0.0));
                float cellRes = 0.0, totalWeight = 0.0;
                for (int k = -1; k <= 1; k++) {
                    for (int j = -1; j <= 1; j++) {
                        for (int i = -1; i <= 1; i++) {
                            float3 b = float3(float(i), float(j), float(k));
                            float3 h = fract(sin(float3(dot(ci + b, float3(127.1, 311.7, 74.7)), dot(ci + b, float3(269.5, 183.3, 246.1)), dot(ci + b, float3(113.5, 271.9, 124.6)))) * 43758.5453);
                            float3 r = b - cf + h;
                            float dist = length(r);
                            float weight = exp(-dist * dist / 0.25);
                            cellRes += dist * weight;
                            totalWeight += weight;
                        }
                    }
                }
                cellRes = totalWeight > 0.0 ? cellRes / totalWeight : 0.0;
                float cells = smoothstep(0.17, 1.0, cellRes);
                cells = \(pf)mapRange(cells, cellSize, cellSize + 0.21, 0.0, 1.0);
                float3 baseColor = mix(dark, light, float3(blurredRings));
                return \(pf)soft(splotchIntensity, \(pf)soft(0.407, baseColor, float3(cells)), float3(detail));
            }
            """
        let fn = FunctionNode.native(
            name,
            inputs: [("p", "vec3"), ("viewPos", "vec3")],
            returnType: "vec3",
            code: code,
        )
        colorNode = fn.call(positionLocal(), positionView())
    }
}
