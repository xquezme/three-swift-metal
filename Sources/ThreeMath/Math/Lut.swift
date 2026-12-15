import CoreGraphics
import Foundation
import Synchronization
import ThreeMacros

/// One stop of a color map: a normalized position and an sRGB hex color.
@ThreeMemberwiseInit
public struct ColorMapStop: Sendable, Equatable, Hashable {
    /// The normalized color-map position.
    @ThreeInit(label: "_")
    public var value: CGFloat
    /// The sRGB hex color value.
    @ThreeInit(label: "_")
    public var color: Int
}

/// Built-in color maps used by ``Lut``.
///
/// ```js
/// const stops = ColorMapKeywords.blackbody;
/// ```
///
/// ```swift
/// let stops = ColorMapKeywords.blackbody
/// ```
public enum ColorMapKeywords: Sendable {
    public static let rainbow: [ColorMapStop] = [
        ColorMapStop(0.0, 0x0000FF),
        ColorMapStop(0.2, 0x00FFFF),
        ColorMapStop(0.5, 0x00FF00),
        ColorMapStop(0.8, 0xFFFF00),
        ColorMapStop(1.0, 0xFF0000),
    ]

    public static let cooltowarm: [ColorMapStop] = [
        ColorMapStop(0.0, 0x3C4EC2),
        ColorMapStop(0.2, 0x9BBCFF),
        ColorMapStop(0.5, 0xDCDCDC),
        ColorMapStop(0.8, 0xF6A385),
        ColorMapStop(1.0, 0xB40426),
    ]

    public static let blackbody: [ColorMapStop] = [
        ColorMapStop(0.0, 0x000000),
        ColorMapStop(0.2, 0x780000),
        ColorMapStop(0.5, 0xE63200),
        ColorMapStop(0.8, 0xFFFF00),
        ColorMapStop(1.0, 0xFFFFFF),
    ]

    public static let grayscale: [ColorMapStop] = [
        ColorMapStop(0.0, 0x000000),
        ColorMapStop(0.2, 0x404040),
        ColorMapStop(0.5, 0x7F7F80),
        ColorMapStop(0.8, 0xBFBFBF),
        ColorMapStop(1.0, 0xFFFFFF),
    ]

    private static let registry = Mutex<[String: [ColorMapStop]]>([
        "rainbow": rainbow,
        "cooltowarm": cooltowarm,
        "blackbody": blackbody,
        "grayscale": grayscale,
    ])

    static func stops(named name: String) -> [ColorMapStop] {
        registry.withLock { $0[name] ?? rainbow }
    }

    static func register(_ name: String, _ stops: [ColorMapStop]) {
        registry.withLock { $0[name] = stops }
    }
}

/// A color lookup table converting scalar values to interpolated colors.
///
/// ```js
/// const lut = new Lut( 'blackbody', 32 );
/// const color = lut.getColor( 0.5 );
/// ```
///
/// ```swift
/// var lut = Lut("blackbody", 32)
/// let color = lut.getColor(0.5)
/// ```
public struct Lut: Sendable {
    /// Whether this value is a lookup table.
    public let isLut = true
    /// The generated color table.
    public var lut: [Color]
    /// The stops of the active color map.
    public var map: [ColorMapStop]
    /// The number of color samples.
    public var n: Int
    /// The minimum input value.
    public var minV: CGFloat
    /// The maximum input value.
    public var maxV: CGFloat

    public init(_ colormap: String = "rainbow", _ count: Int = 32) {
        lut = []
        map = []
        n = 0
        minV = 0
        maxV = 1
        setColorMap(colormap, count)
    }

    /// Copies another lookup table when passed a `Lut`-converted value.
    @discardableResult
    public mutating func set(_ value: Lut) -> Self {
        copy(value)
    }

    @discardableResult
    public mutating func setMin(_ min: CGFloat) -> Self {
        minV = min
        return self
    }

    @discardableResult
    public mutating func setMax(_ max: CGFloat) -> Self {
        maxV = max
        return self
    }

    @discardableResult
    public mutating func setColorMap(_ colormap: String, _ count: Int = 32) -> Self {
        map = ColorMapKeywords.stops(named: colormap)
        n = count
        let step = 1.0 / CGFloat(n)
        var minColor = Color()
        var maxColor = Color()
        lut = []
        var first = Color()
        first.setHex(map[0].color, LinearSRGBColorSpace)
        lut.append(first)
        if count > 1 {
            for i in 1..<count {
                let alpha = CGFloat(i) * step
                for j in 0..<(map.count - 1) {
                    if alpha > map[j].value && alpha <= map[j + 1].value {
                        let min = map[j].value
                        let max = map[j + 1].value
                        minColor.setHex(map[j].color, LinearSRGBColorSpace)
                        maxColor.setHex(map[j + 1].color, LinearSRGBColorSpace)
                        var color = Color()
                        color.lerpColors(minColor, maxColor, (alpha - min) / (max - min))
                        lut.append(color)
                    }
                }
            }
        }
        var last = Color()
        last.setHex(map[map.count - 1].color, LinearSRGBColorSpace)
        lut.append(last)
        return self
    }

    @discardableResult
    public mutating func copy(_ lut: Lut) -> Self {
        self.lut = lut.lut
        map = lut.map
        n = lut.n
        minV = lut.minV
        maxV = lut.maxV
        return self
    }

    /// Returns the color for the given scalar value.
    public func getColor(_ alpha: CGFloat) -> Color {
        let clamped = MathUtils.clamp(alpha, minV, maxV)
        let normalized = (clamped - minV) / (maxV - minV)
        let colorPosition = Int((normalized * CGFloat(n)).rounded())
        return lut[max(0, min(lut.count - 1, colorPosition))]
    }

    /// Registers a named color map for subsequent `setColorMap` calls.
    @discardableResult
    public mutating func addColorMap(_ name: String, _ arrayOfColors: [ColorMapStop]) -> Self {
        ColorMapKeywords.register(name, arrayOfColors)
        return self
    }
}
