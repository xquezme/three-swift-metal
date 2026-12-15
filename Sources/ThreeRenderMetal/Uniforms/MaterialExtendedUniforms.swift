import CoreGraphics
import simd

/// Bitmask of Three.js material feature flags carried by pipeline cache keys.
enum ShaderFeatureFlags {
    static let color: UInt64 = 1 << 0
    static let colorAlpha: UInt64 = 1 << 1
    static let alphaTest: UInt64 = 1 << 2
    static let fog: UInt64 = 1 << 3
    static let fogExp2: UInt64 = 1 << 4
    static let map: UInt64 = 1 << 5
    static let emissiveMap: UInt64 = 1 << 6
    static let roughnessMap: UInt64 = 1 << 7
    static let metalnessMap: UInt64 = 1 << 8
    static let normalMap: UInt64 = 1 << 9
    static let bumpMap: UInt64 = 1 << 10
    static let displacementMap: UInt64 = 1 << 11
    static let alphaMap: UInt64 = 1 << 12
    static let aoMap: UInt64 = 1 << 13
    static let lightMap: UInt64 = 1 << 14
    static let specularMap: UInt64 = 1 << 15
    static let flatShading: UInt64 = 1 << 16
    static let doubleSided: UInt64 = 1 << 17
    static let flipSided: UInt64 = 1 << 18
    static let shadows: UInt64 = 1 << 19
    static let physical: UInt64 = 1 << 20
    static let clearcoat: UInt64 = 1 << 21
    static let clearcoatMap: UInt64 = 1 << 22
    static let clearcoatRoughnessMap: UInt64 = 1 << 23
    static let clearcoatNormalMap: UInt64 = 1 << 24
    static let transmission: UInt64 = 1 << 25
    static let transmissionMap: UInt64 = 1 << 26
    static let thicknessMap: UInt64 = 1 << 27
    static let matcap: UInt64 = 1 << 28
    static let gradientMap: UInt64 = 1 << 29
    static let wireframe: UInt64 = 1 << 30
    static let srgbTransfer: UInt64 = 1 << 31
    static let uvChannel1: UInt64 = 1 << 32
    static let uvChannel2: UInt64 = 1 << 33
    static let normalMapObjectSpace: UInt64 = 1 << 34
    static let normalMapTangentSpace: UInt64 = 1 << 35
    static let receiveShadow: UInt64 = 1 << 36
    static let rawSrgbOutput: UInt64 = 1 << 37

    private static let defineBits: [(String, UInt64)] = [
        ("USE_COLOR", color),
        ("USE_COLOR_ALPHA", colorAlpha),
        ("USE_ALPHATEST", alphaTest),
        ("USE_FOG", fog),
        ("FOG_EXP2", fogExp2),
        ("USE_MAP", map),
        ("USE_EMISSIVEMAP", emissiveMap),
        ("USE_ROUGHNESSMAP", roughnessMap),
        ("USE_METALNESSMAP", metalnessMap),
        ("USE_NORMALMAP", normalMap),
        ("USE_BUMPMAP", bumpMap),
        ("USE_DISPLACEMENTMAP", displacementMap),
        ("USE_ALPHAMAP", alphaMap),
        ("USE_AOMAP", aoMap),
        ("USE_LIGHTMAP", lightMap),
        ("USE_SPECULARMAP", specularMap),
        ("FLAT_SHADED", flatShading),
        ("DOUBLE_SIDED", doubleSided),
        ("FLIP_SIDED", flipSided),
        ("USE_SHADOWMAP", shadows),
        ("PHYSICAL", physical),
        ("USE_CLEARCOAT", clearcoat),
        ("USE_CLEARCOATMAP", clearcoatMap),
        ("USE_CLEARCOAT_ROUGHNESSMAP", clearcoatRoughnessMap),
        ("USE_CLEARCOAT_NORMALMAP", clearcoatNormalMap),
        ("USE_TRANSMISSION", transmission),
        ("USE_TRANSMISSIONMAP", transmissionMap),
        ("USE_THICKNESSMAP", thicknessMap),
        ("USE_MATCAP", matcap),
        ("USE_GRADIENTMAP", gradientMap),
        ("SRGB_TRANSFER", srgbTransfer),
        ("USE_NORMALMAP_OBJECTSPACE", normalMapObjectSpace),
        ("USE_NORMALMAP_TANGENTSPACE", normalMapTangentSpace),
        ("RECEIVE_SHADOW", receiveShadow),
        ("RAW_SRGB_OUTPUT", rawSrgbOutput),
        ("USE_UV1", uvChannel1),
        ("USE_UV2", uvChannel2),
    ]

    /// Returns the feature bits implied by the supplied shader defines.
    static func flags(for defines: [String: String]) -> UInt64 {
        var flags: UInt64 = 0
        for (define, bit) in defineBits where defines[define] != nil {
            flags |= bit
        }
        return flags
    }

    /// Returns the feature bits for an optional wireframe material.
    static func flags(for defines: [String: String], wireframe: Bool) -> UInt64 {
        var result = flags(for: defines)
        if wireframe {
            result |= Self.wireframe
        }
        return result
    }
}

/// Swift mirror of the `ThreeSurfaceUniforms` MSL struct used by surface-only materials.
///
/// Layout offsets in bytes: modelMatrix 0, modelViewMatrix 64, projectionMatrix 128,
/// normalMatrix 192, color 240, emissive 256, fogColor 272, cameraPosition 288, opacity 304,
/// alphaTest 308, fogNear 312, fogFar 316, fogDensity 320, toneMappingExposure 324,
/// reference 336, params 352; size 368, stride 368.
struct ThreeSurfaceUniforms: Sendable {
    var modelMatrix: simd_double4x4
    var modelViewMatrix: simd_double4x4
    var projectionMatrix: simd_double4x4
    var normalMatrix: simd_double3x3
    /// Diffuse color in `rgb`; opacity is applied separately.
    var color: SIMD4<Double>
    /// Emissive radiance in `rgb`, already scaled by `emissiveIntensity`.
    var emissive: SIMD4<Double>
    var fogColor: SIMD3<Double>
    var cameraPosition: SIMD3<Double>
    var opacity: CGFloat
    var alphaTest: CGFloat
    var fogNear: CGFloat
    var fogFar: CGFloat
    var fogDensity: CGFloat
    var toneMappingExposure: CGFloat
    /// Distance material reference position in `xyz`; `w` is unused.
    var reference: SIMD4<Double>
    /// `x` is nearDistance, `y` is farDistance; other channels are unused.
    var params: SIMD4<Double>

    init() {
        modelMatrix = matrix_identity_double4x4
        modelViewMatrix = matrix_identity_double4x4
        projectionMatrix = matrix_identity_double4x4
        normalMatrix = matrix_identity_double3x3
        color = SIMD4<Double>(repeating: 1)
        emissive = .zero
        fogColor = .zero
        cameraPosition = .zero
        opacity = 1
        alphaTest = 0
        fogNear = 0
        fogFar = 0
        fogDensity = 0
        toneMappingExposure = 1
        reference = .zero
        params = .zero
    }
}

/// Swift mirror of the `ThreeMaterialExtendedUniforms` MSL struct carrying per-map transforms
/// and material parameters for normal, bump, displacement, ambient-occlusion, light, alpha,
/// specular, clearcoat, and transmission maps.
///
/// Layout offsets in bytes: transforms 0-768 (16 float3x3 matrices, 48 bytes each), mapParams 768,
/// mapParams2 784, clearcoatParams 800, transmissionParams 816, attenuationColor 832,
/// specularParams 848, specularColor 864; size 880, stride 880.
struct ThreeMaterialExtendedUniforms: Sendable {
    var mapTransform: simd_double3x3
    var emissiveMapTransform: simd_double3x3
    var roughnessMapTransform: simd_double3x3
    var metalnessMapTransform: simd_double3x3
    var normalMapTransform: simd_double3x3
    var bumpMapTransform: simd_double3x3
    var displacementMapTransform: simd_double3x3
    var alphaMapTransform: simd_double3x3
    var aoMapTransform: simd_double3x3
    var lightMapTransform: simd_double3x3
    var specularMapTransform: simd_double3x3
    var clearcoatMapTransform: simd_double3x3
    var clearcoatRoughnessMapTransform: simd_double3x3
    var clearcoatNormalMapTransform: simd_double3x3
    var transmissionMapTransform: simd_double3x3
    var thicknessMapTransform: simd_double3x3
    /// `xy` is normalScale; `z` is bumpScale; `w` is displacementScale.
    var mapParams: SIMD4<Double>
    /// `x` is displacementBias; `y` is aoMapIntensity; `z` is lightMapIntensity.
    var mapParams2: SIMD4<Double>
    /// `x` is clearcoat; `y` is clearcoatRoughness; `zw` is clearcoatNormalScale.
    var clearcoatParams: SIMD4<Double>
    /// `x` is transmission; `y` is ior; `z` is thickness; `w` is attenuationDistance.
    var transmissionParams: SIMD4<Double>
    /// Attenuation color in `rgb`.
    var attenuationColor: SIMD4<Double>
    /// `x` is specularIntensity.
    var specularParams: SIMD4<Double>
    /// Physical specular color in `rgb`.
    var specularColor: SIMD4<Double>

    init() {
        let identity = matrix_identity_double3x3
        mapTransform = identity
        emissiveMapTransform = identity
        roughnessMapTransform = identity
        metalnessMapTransform = identity
        normalMapTransform = identity
        bumpMapTransform = identity
        displacementMapTransform = identity
        alphaMapTransform = identity
        aoMapTransform = identity
        lightMapTransform = identity
        specularMapTransform = identity
        clearcoatMapTransform = identity
        clearcoatRoughnessMapTransform = identity
        clearcoatNormalMapTransform = identity
        transmissionMapTransform = identity
        thicknessMapTransform = identity
        mapParams = SIMD4<Double>(1, 1, 1, 1)
        mapParams2 = SIMD4<Double>(0, 1, 1, 0)
        clearcoatParams = .zero
        transmissionParams = SIMD4<Double>(0, 1.5, 0, .infinity)
        attenuationColor = SIMD4<Double>(1, 1, 1, 0)
        specularParams = SIMD4<Double>(1, 0, 0, 0)
        specularColor = SIMD4<Double>(1, 1, 1, 0)
    }
}

/// Swift mirror of the `ThreeDashedParams` MSL struct used by dashed lines.
///
/// Layout offsets in bytes: scale 0, dashSize 4, totalSize 8, padding 12; size 16, stride 16.
struct ThreeDashedParams: Sendable {
    var scale: CGFloat
    var dashSize: CGFloat
    var totalSize: CGFloat
    var padding: CGFloat = 0

    init(scale: CGFloat = 1, dashSize: CGFloat = 3, gapSize: CGFloat = 1) {
        self.scale = scale
        self.dashSize = dashSize
        self.totalSize = max(dashSize + gapSize, 0.00001)
    }
}
