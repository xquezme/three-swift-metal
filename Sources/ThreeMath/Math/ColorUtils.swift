import CoreGraphics
import Foundation

/// Color utilities for physically based lighting color temperatures.
///
/// ```js
/// import * as ColorUtils from 'three/addons/utils/ColorUtils.js';
/// ColorUtils.setKelvin( color, 3200 );
/// ```
///
/// ```swift
/// ColorUtils.setKelvin(&color, 3200)
/// ```
public enum ColorUtils: Sendable {
    /// Sets a color from a correlated color temperature in Kelvin.
    ///
    /// Uses Tanner Helland's approximate sRGB color-temperature algorithm and clamps
    /// values to the range `1000...40000` K.
    @discardableResult
    public static func setKelvin(_ color: inout Color, _ kelvin: CGFloat) -> Color {
        let temperature = MathUtils.clamp(kelvin, 1000, 40000) / 100

        let red: CGFloat
        let green: CGFloat
        let blue: CGFloat

        if temperature <= 66 {
            red = 255
        } else {
            red = 329.698727446 * pow(temperature - 60, -0.1332047592)
        }

        if temperature <= 66 {
            green = 99.4708025861 * log(temperature) - 161.1195681661
        } else {
            green = 288.1221695283 * pow(temperature - 60, -0.0755148492)
        }

        if temperature >= 66 {
            blue = 255
        } else if temperature <= 19 {
            blue = 0
        } else {
            blue = 138.5177312231 * log(temperature - 10) - 305.0447927307
        }

        return color.setRGB(
            MathUtils.clamp(red, 0, 255) / 255,
            MathUtils.clamp(green, 0, 255) / 255,
            MathUtils.clamp(blue, 0, 255) / 255,
            SRGBColorSpace,
        )
    }
}
