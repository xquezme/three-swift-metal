/// The tone mapping operator applied to rendered output.
///
/// Raw values match the Three.js `ToneMapping` constants. Assign a value to
/// `MetalRenderer.toneMapping` and set `MetalRenderer.toneMappingExposure` to
/// scale scene radiance before tone mapping. Materials with `toneMapped = false`
/// bypass the operator.
///
/// ```js
/// renderer.toneMapping = THREE.ACESFilmicToneMapping;
/// renderer.toneMappingExposure = 1.0;
/// ```
///
/// ```swift
/// renderer.toneMapping = ACESFilmicToneMapping
/// renderer.toneMappingExposure = 1.0
/// ```
public enum ToneMapping: Int, Sendable, Hashable, CaseIterable {
    /// No tone mapping; linear radiance is written directly.
    case noToneMapping = 0
    /// Exposure-only tone mapping that saturates linear radiance to `0...1`.
    case linear = 1
    /// The Reinhard operator, `color / (1 + color)`, after exposure.
    case reinhard = 2
    /// The Hejl and Burgess-Dawson filmic operator.
    case cineon = 3
    /// The ACES Filmic fit with the Three.js exposure scale.
    case acesFilmic = 4
    /// Custom operator identity; returns exposed color unchanged.
    case custom = 5
    /// The AgX display transform with the Three.js look.
    case agx = 6
    /// The Khronos PBR Neutral operator.
    case neutral = 7
}

/// Disables tone mapping.
public let NoToneMapping: ToneMapping = .noToneMapping

/// Applies exposure-only linear tone mapping.
public let LinearToneMapping: ToneMapping = .linear

/// Applies the Reinhard tone mapping operator.
public let ReinhardToneMapping: ToneMapping = .reinhard

/// Applies the Cineon filmic tone mapping operator.
public let CineonToneMapping: ToneMapping = .cineon

/// Applies the ACES Filmic tone mapping operator.
public let ACESFilmicToneMapping: ToneMapping = .acesFilmic

/// Applies the custom identity tone mapping operator.
public let CustomToneMapping: ToneMapping = .custom

/// Applies the AgX tone mapping operator.
public let AgXToneMapping: ToneMapping = .agx

/// Applies the Khronos PBR Neutral tone mapping operator.
public let NeutralToneMapping: ToneMapping = .neutral
