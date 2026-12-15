import ThreeMacros
import simd

/// Swift mirror of one per-light shadow slot in `ThreeShadowUniforms`.
///
/// Layout offsets in bytes: matrix 0, params 64, texelSize 80; size 96, stride 96.
@ThreeMemberwiseInit
struct ThreeShadowSlot: Sendable {
    /// World-space to shadow-map `[0, 1]` texture coordinates and depth.
    @ThreeInit(default: matrix_identity_double4x4)
    var matrix: simd_double4x4
    /// `bias` in `x`, `normalBias` in `y`, `radius` in `z`, shadow intensity in `w` (`0` disables).
    @ThreeInit(default: SIMD4<Double>.zero)
    var params: SIMD4<Double>
    /// Inverse shadow map dimensions in `xy`.
    @ThreeInit(default: SIMD4<Double>.zero)
    var texelSize: SIMD4<Double>
}

/// Swift mirror of the `ThreeShadowUniforms` MSL struct, ordered to match its buffer layout.
///
/// Layout offsets in bytes: directional 0, spot 384; size 768, stride 768.
struct ThreeShadowUniforms: Sendable {
    /// Shadow slots matching the four directional light slots.
    var directional:
        (
            ThreeShadowSlot,
            ThreeShadowSlot,
            ThreeShadowSlot,
            ThreeShadowSlot
        )
    /// Shadow slots matching the four spot light slots.
    var spot:
        (
            ThreeShadowSlot,
            ThreeShadowSlot,
            ThreeShadowSlot,
            ThreeShadowSlot
        )

    init() {
        let slot = ThreeShadowSlot()
        directional = (slot, slot, slot, slot)
        spot = (slot, slot, slot, slot)
    }

    mutating func setDirectional(_ slots: [ThreeShadowSlot]) {
        var padded = slots
        while padded.count < LightLimits.directional {
            padded.append(ThreeShadowSlot())
        }
        directional = (padded[0], padded[1], padded[2], padded[3])
    }

    mutating func setSpot(_ slots: [ThreeShadowSlot]) {
        var padded = slots
        while padded.count < LightLimits.spot {
            padded.append(ThreeShadowSlot())
        }
        spot = (padded[0], padded[1], padded[2], padded[3])
    }
}

/// Two-cascade sun shadow uniforms: matrices, view-depth ranges, and filter params.
@ThreeMemberwiseInit
struct ThreeSunShadowUniforms: Sendable {
    @ThreeInit(default: matrix_identity_double4x4)
    var matrix0: simd_double4x4
    @ThreeInit(default: matrix_identity_double4x4)
    var matrix1: simd_double4x4
    @ThreeInit(default: SIMD4<Double>.zero)
    var cascade0: SIMD4<Double>
    @ThreeInit(default: SIMD4<Double>.zero)
    var cascade1: SIMD4<Double>
    /// `x` intensity, `y` normalBias, `z` bias, `w` radius.
    @ThreeInit(default: SIMD4<Double>.zero)
    var params: SIMD4<Double>
}

/// Swift mirror of one point light cube shadow slot in `ThreePointShadowUniforms`.
///
/// Layout offsets in bytes: lightPosition 0, params 16, texelSize 32; size 48, stride 48.
@ThreeMemberwiseInit
struct ThreePointShadowSlot: Sendable {
    /// World-space light position in `xyz`.
    @ThreeInit(default: SIMD4<Double>.zero)
    var lightPosition: SIMD4<Double>
    /// `bias` in `x`, `normalBias` in `y`, `radius` in `z`, shadow intensity in `w` (`0` disables).
    @ThreeInit(default: SIMD4<Double>.zero)
    var params: SIMD4<Double>
    /// Inverse cube face dimensions in `xy`; shadow camera near and far planes in `zw`.
    @ThreeInit(default: SIMD4<Double>.zero)
    var texelSize: SIMD4<Double>
}

/// Swift mirror of the `ThreePointShadowUniforms` MSL struct, ordered to match its buffer layout.
///
/// Layout offsets in bytes: point 0; size 192, stride 192.
struct ThreePointShadowUniforms: Sendable {
    /// Cube shadow slots matching the four point light slots.
    var point:
        (
            ThreePointShadowSlot,
            ThreePointShadowSlot,
            ThreePointShadowSlot,
            ThreePointShadowSlot
        )

    init() {
        let slot = ThreePointShadowSlot()
        point = (slot, slot, slot, slot)
    }

    mutating func setPoint(_ slots: [ThreePointShadowSlot]) {
        var padded = slots
        while padded.count < LightLimits.point {
            padded.append(ThreePointShadowSlot())
        }
        point = (padded[0], padded[1], padded[2], padded[3])
    }
}
