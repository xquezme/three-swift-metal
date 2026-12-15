import CoreGraphics
import Foundation
import ThreeMacros

/// Utility helpers for converting colors between HSV and linear working color space.
///
/// ```js
/// import { ColorConverter } from 'three/addons/math/ColorConverter.js';
/// ColorConverter.setHSV( color, 0.5, 1, 1 );
/// ```
///
/// ```swift
/// ColorConverter.setHSV(&color, 0.5, 1, 1)
/// ```
public enum ColorConverter: Sendable {
    /// A hue, saturation and value triple.
    @ThreeMemberwiseInit
    public struct HSV: Sendable, Equatable, Hashable {
        /// The hue in the range `0...1`.
        @ThreeInit(default: 0)
        public var h: CGFloat
        /// The saturation in the range `0...1`.
        @ThreeInit(default: 0)
        public var s: CGFloat
        /// The value in the range `0...1`.
        @ThreeInit(default: 0)
        public var v: CGFloat
    }

    /// Sets a color from hue, saturation, and value components.
    @discardableResult
    public static func setHSV(
        _ color: inout Color,
        _ h: CGFloat,
        _ s: CGFloat,
        _ v: CGFloat,
    ) -> Color {
        let hue = MathUtils.euclideanModulo(h, 1)
        let saturation = MathUtils.clamp(s, 0, 1)
        let value = MathUtils.clamp(v, 0, 1)
        let lightness = (2 - saturation) * value
        let hslSaturation: CGFloat
        if lightness == 0 || lightness == 2 {
            hslSaturation = 0
        } else {
            hslSaturation = (saturation * value) / (lightness < 1 ? lightness : (2 - lightness))
        }
        return color.setHSL(hue, hslSaturation, lightness * 0.5)
    }

    /// Reads hue, saturation, and value components from a color.
    @discardableResult
    public static func getHSV(_ color: Color, _ target: inout HSV) -> HSV {
        var hsl = Color.HSL()
        color.getHSL(&hsl)
        let scaledSaturation = hsl.s * (hsl.l < 0.5 ? hsl.l : (1 - hsl.l))
        let value = hsl.l + scaledSaturation
        target.h = hsl.h
        target.s = value == 0 ? 0 : 2 * scaledSaturation / value
        target.v = value
        return target
    }
}
