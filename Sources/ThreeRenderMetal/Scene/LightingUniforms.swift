import CoreGraphics
import ThreeMacros
import simd

/// Fixed light limits shared by the renderer and the MSL lighting structs.
enum LightLimits {
    static let directional = 4
    static let point = 4
    static let spot = 4
    static let hemisphere = 4
}

/// Swift mirror of one directional light entry in `ThreeLightingUniforms`.
@ThreeMemberwiseInit
struct ThreeDirectionalLightUniform: Sendable {
    /// View-space direction from the scene toward the light, in `xyz`.
    @ThreeInit(default: SIMD4<Double>.zero)
    var direction: SIMD4<Double>
    /// Linear light color premultiplied by intensity, in `xyz`.
    @ThreeInit(default: SIMD4<Double>.zero)
    var color: SIMD4<Double>
}

/// Swift mirror of one point light entry in `ThreeLightingUniforms`.
@ThreeMemberwiseInit
struct ThreePointLightUniform: Sendable {
    /// View-space position in `xyz`; cutoff distance in `w`.
    @ThreeInit(default: SIMD4<Double>.zero)
    var positionDistance: SIMD4<Double>
    /// Linear light color premultiplied by intensity in `xyz`; decay exponent in `w`.
    @ThreeInit(default: SIMD4<Double>.zero)
    var colorDecay: SIMD4<Double>
}

/// Swift mirror of one spot light entry in `ThreeLightingUniforms`.
@ThreeMemberwiseInit
struct ThreeSpotLightUniform: Sendable {
    /// View-space position in `xyz`; cutoff distance in `w`.
    @ThreeInit(default: SIMD4<Double>.zero)
    var positionDistance: SIMD4<Double>
    /// Linear light color premultiplied by intensity in `xyz`; decay exponent in `w`.
    @ThreeInit(default: SIMD4<Double>.zero)
    var colorDecay: SIMD4<Double>
    /// View-space direction from the target toward the light in `xyz`; cone cosine in `w`.
    @ThreeInit(default: SIMD4<Double>.zero)
    var directionConeCos: SIMD4<Double>
    /// Penumbra cosine in `x`.
    @ThreeInit(default: SIMD4<Double>.zero)
    var penumbraCos: SIMD4<Double>
}

/// Swift mirror of one hemisphere light entry in `ThreeLightingUniforms`.
@ThreeMemberwiseInit
struct ThreeHemisphereLightUniform: Sendable {
    /// View-space direction of the sky hemisphere, in `xyz`.
    @ThreeInit(default: SIMD4<Double>.zero)
    var direction: SIMD4<Double>
    /// Linear sky color premultiplied by intensity, in `xyz`.
    @ThreeInit(default: SIMD4<Double>.zero)
    var skyColor: SIMD4<Double>
    /// Linear ground color premultiplied by intensity, in `xyz`.
    @ThreeInit(default: SIMD4<Double>.zero)
    var groundColor: SIMD4<Double>
}

/// Swift mirror of the `ThreeLightingUniforms` MSL struct, ordered to match its buffer layout.
///
/// Layout offsets in bytes: ambient 0, counts 16, directionalLights 32, pointLights 160,
/// spotLights 288, hemisphereLights 544; size 736.
struct ThreeLightingUniforms: Sendable {
    /// Summed linear ambient light color in `xyz`.
    var ambient: SIMD4<Double>
    /// Active light counts in `(directional, point, spot, hemisphere)`.
    var counts: SIMD4<UInt32>
    var directionalLights:
        (
            ThreeDirectionalLightUniform,
            ThreeDirectionalLightUniform,
            ThreeDirectionalLightUniform,
            ThreeDirectionalLightUniform
        )
    var pointLights:
        (
            ThreePointLightUniform,
            ThreePointLightUniform,
            ThreePointLightUniform,
            ThreePointLightUniform
        )
    var spotLights:
        (
            ThreeSpotLightUniform,
            ThreeSpotLightUniform,
            ThreeSpotLightUniform,
            ThreeSpotLightUniform
        )
    var hemisphereLights:
        (
            ThreeHemisphereLightUniform,
            ThreeHemisphereLightUniform,
            ThreeHemisphereLightUniform,
            ThreeHemisphereLightUniform
        )

    init() {
        ambient = .zero
        counts = .zero
        let directional = ThreeDirectionalLightUniform()
        directionalLights = (directional, directional, directional, directional)
        let point = ThreePointLightUniform()
        pointLights = (point, point, point, point)
        let spot = ThreeSpotLightUniform()
        spotLights = (spot, spot, spot, spot)
        let hemisphere = ThreeHemisphereLightUniform()
        hemisphereLights = (hemisphere, hemisphere, hemisphere, hemisphere)
    }

    mutating func setDirectional(_ lights: [ThreeDirectionalLightUniform]) {
        var padded = lights
        while padded.count < LightLimits.directional {
            padded.append(ThreeDirectionalLightUniform())
        }
        directionalLights = (padded[0], padded[1], padded[2], padded[3])
    }

    mutating func setPoint(_ lights: [ThreePointLightUniform]) {
        var padded = lights
        while padded.count < LightLimits.point {
            padded.append(ThreePointLightUniform())
        }
        pointLights = (padded[0], padded[1], padded[2], padded[3])
    }

    mutating func setSpot(_ lights: [ThreeSpotLightUniform]) {
        var padded = lights
        while padded.count < LightLimits.spot {
            padded.append(ThreeSpotLightUniform())
        }
        spotLights = (padded[0], padded[1], padded[2], padded[3])
    }

    mutating func setHemisphere(_ lights: [ThreeHemisphereLightUniform]) {
        var padded = lights
        while padded.count < LightLimits.hemisphere {
            padded.append(ThreeHemisphereLightUniform())
        }
        hemisphereLights = (padded[0], padded[1], padded[2], padded[3])
    }
}

/// Swift mirror of the `ThreeLitUniforms` MSL struct used by Lambert, Phong, and Standard shaders.
///
/// Layout offsets in bytes: modelViewMatrix 0, projectionMatrix 64, normalMatrix 128,
/// mapTransform 176, emissiveMapTransform 224, roughnessMapTransform 272,
/// metalnessMapTransform 320, color 368, emissive 384, specular 400, material 416,
/// fogColor 432, cameraPosition 448, opacity 464, alphaTest 468, fogNear 472, fogFar 476,
/// fogDensity 480, toneMappingExposure 484, modelMatrix 496; size 560, stride 560.
struct ThreeLitUniforms: Sendable {
    var modelViewMatrix: simd_double4x4
    var projectionMatrix: simd_double4x4
    var normalMatrix: simd_double3x3
    var mapTransform: simd_double3x3
    var emissiveMapTransform: simd_double3x3
    var roughnessMapTransform: simd_double3x3
    var metalnessMapTransform: simd_double3x3
    /// Diffuse color in `rgb`; alpha channel is unused.
    var color: SIMD4<Double>
    /// Emissive radiance in `rgb`, already scaled by `emissiveIntensity`.
    var emissive: SIMD4<Double>
    /// Phong specular color in `rgb`; shininess in `w`.
    var specular: SIMD4<Double>
    /// `roughness` in `x`, `metalness` in `y`, `receiveShadow` flag in `z`.
    var material: SIMD4<Double>
    var fogColor: SIMD3<Double>
    var cameraPosition: SIMD3<Double>
    var opacity: CGFloat
    var alphaTest: CGFloat
    var fogNear: CGFloat
    var fogFar: CGFloat
    var fogDensity: CGFloat
    var toneMappingExposure: CGFloat
    var modelMatrix: simd_double4x4
}

/// Swift mirror of the `ThreeEnvironmentUniforms` MSL struct used by the Standard shader.
///
/// Layout offsets in bytes: viewToWorld 0, envMapRotation 48, envMapIntensity 96,
/// envMapMaxLod 100, size 104, stride 112.
struct ThreeEnvironmentUniforms: Sendable {
    /// Transforms view-space directions and normals into world space.
    var viewToWorld: simd_double3x3
    /// Rotation applied to environment lookup directions.
    var envMapRotation: simd_double3x3
    /// Multiplier applied to irradiance and reflected radiance.
    var envMapIntensity: CGFloat
    /// Last mip level of the PMREM cube texture.
    var envMapMaxLod: CGFloat
}
