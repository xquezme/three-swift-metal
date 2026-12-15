import Foundation
import ThreeCore
import ThreeTextures

/// Initializes shared LTC textures for rect area light materials.
///
/// ```js
/// RectAreaLightUniformsLib.init();
/// ```
///
/// ```swift
/// RectAreaLightUniformsLib.initialize()
/// ```
@MainActor
public enum RectAreaLightUniformsLib {
    public static var LTC_FLOAT_1: DataTexture?
    public static var LTC_FLOAT_2: DataTexture?
    public static var LTC_HALF_1: DataTexture?
    public static var LTC_HALF_2: DataTexture?

    /// Creates and caches the LTC texture set.
    public static func initialize() {
        let lib = RectAreaLightTexturesLib.initialize()
        LTC_FLOAT_1 = lib.LTC_FLOAT_1
        LTC_FLOAT_2 = lib.LTC_FLOAT_2
        LTC_HALF_1 = lib.LTC_HALF_1
        LTC_HALF_2 = lib.LTC_HALF_2
    }
}
