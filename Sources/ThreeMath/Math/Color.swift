import CoreGraphics
import Foundation
import ThreeMacros

private let colorKeywords: [String: Int] = [
    "aliceblue": 0xF0F8FF, "antiquewhite": 0xFAEBD7, "aqua": 0x00FFFF, "aquamarine": 0x7FFFD4, "azure": 0xF0FFFF,
    "beige": 0xF5F5DC, "bisque": 0xFFE4C4, "black": 0x000000, "blanchedalmond": 0xFFEBCD, "blue": 0x0000FF,
    "blueviolet": 0x8A2BE2,
    "brown": 0xA52A2A, "burlywood": 0xDEB887, "cadetblue": 0x5F9EA0, "chartreuse": 0x7FFF00, "chocolate": 0xD2691E,
    "coral": 0xFF7F50,
    "cornflowerblue": 0x6495ED, "cornsilk": 0xFFF8DC, "crimson": 0xDC143C, "cyan": 0x00FFFF, "darkblue": 0x00008B,
    "darkcyan": 0x008B8B,
    "darkgoldenrod": 0xB8860B, "darkgray": 0xA9A9A9, "darkgreen": 0x006400, "darkgrey": 0xA9A9A9, "darkkhaki": 0xBDB76B,
    "darkmagenta": 0x8B008B,
    "darkolivegreen": 0x556B2F, "darkorange": 0xFF8C00, "darkorchid": 0x9932CC, "darkred": 0x8B0000,
    "darksalmon": 0xE9967A, "darkseagreen": 0x8FBC8F,
    "darkslateblue": 0x483D8B, "darkslategray": 0x2F4F4F, "darkslategrey": 0x2F4F4F, "darkturquoise": 0x00CED1,
    "darkviolet": 0x9400D3,
    "deeppink": 0xFF1493, "deepskyblue": 0x00BFFF, "dimgray": 0x696969, "dimgrey": 0x696969, "dodgerblue": 0x1E90FF,
    "firebrick": 0xB22222,
    "floralwhite": 0xFFFAF0, "forestgreen": 0x228B22, "fuchsia": 0xFF00FF, "gainsboro": 0xDCDCDC,
    "ghostwhite": 0xF8F8FF, "gold": 0xFFD700,
    "goldenrod": 0xDAA520, "gray": 0x808080, "green": 0x008000, "greenyellow": 0xADFF2F, "grey": 0x808080,
    "honeydew": 0xF0FFF0, "hotpink": 0xFF69B4,
    "indianred": 0xCD5C5C, "indigo": 0x4B0082, "ivory": 0xFFFFF0, "khaki": 0xF0E68C, "lavender": 0xE6E6FA,
    "lavenderblush": 0xFFF0F5, "lawngreen": 0x7CFC00,
    "lemonchiffon": 0xFFFACD, "lightblue": 0xADD8E6, "lightcoral": 0xF08080, "lightcyan": 0xE0FFFF,
    "lightgoldenrodyellow": 0xFAFAD2, "lightgray": 0xD3D3D3,
    "lightgreen": 0x90EE90, "lightgrey": 0xD3D3D3, "lightpink": 0xFFB6C1, "lightsalmon": 0xFFA07A,
    "lightseagreen": 0x20B2AA, "lightskyblue": 0x87CEFA,
    "lightslategray": 0x778899, "lightslategrey": 0x778899, "lightsteelblue": 0xB0C4DE, "lightyellow": 0xFFFFE0,
    "lime": 0x00FF00, "limegreen": 0x32CD32,
    "linen": 0xFAF0E6, "magenta": 0xFF00FF, "maroon": 0x800000, "mediumaquamarine": 0x66CDAA, "mediumblue": 0x0000CD,
    "mediumorchid": 0xBA55D3,
    "mediumpurple": 0x9370DB, "mediumseagreen": 0x3CB371, "mediumslateblue": 0x7B68EE, "mediumspringgreen": 0x00FA9A,
    "mediumturquoise": 0x48D1CC,
    "mediumvioletred": 0xC71585, "midnightblue": 0x191970, "mintcream": 0xF5FFFA, "mistyrose": 0xFFE4E1,
    "moccasin": 0xFFE4B5, "navajowhite": 0xFFDEAD,
    "navy": 0x000080, "oldlace": 0xFDF5E6, "olive": 0x808000, "olivedrab": 0x6B8E23, "orange": 0xFFA500,
    "orangered": 0xFF4500, "orchid": 0xDA70D6,
    "palegoldenrod": 0xEEE8AA, "palegreen": 0x98FB98, "paleturquoise": 0xAFEEEE, "palevioletred": 0xDB7093,
    "papayawhip": 0xFFEFD5, "peachpuff": 0xFFDAB9,
    "peru": 0xCD853F, "pink": 0xFFC0CB, "plum": 0xDDA0DD, "powderblue": 0xB0E0E6, "purple": 0x800080,
    "rebeccapurple": 0x663399, "red": 0xFF0000, "rosybrown": 0xBC8F8F,
    "royalblue": 0x4169E1, "saddlebrown": 0x8B4513, "salmon": 0xFA8072, "sandybrown": 0xF4A460, "seagreen": 0x2E8B57,
    "seashell": 0xFFF5EE,
    "sienna": 0xA0522D, "silver": 0xC0C0C0, "skyblue": 0x87CEEB, "slateblue": 0x6A5ACD, "slategray": 0x708090,
    "slategrey": 0x708090, "snow": 0xFFFAFA,
    "springgreen": 0x00FF7F, "steelblue": 0x4682B4, "tan": 0xD2B48C, "teal": 0x008080, "thistle": 0xD8BFD8,
    "tomato": 0xFF6347, "turquoise": 0x40E0D0,
    "violet": 0xEE82EE, "wheat": 0xF5DEB3, "white": 0xFFFFFF, "whitesmoke": 0xF5F5F5, "yellow": 0xFFFF00,
    "yellowgreen": 0x9ACD32,
]

private func hue2rgb(_ p: CGFloat, _ q: CGFloat, _ t: CGFloat) -> CGFloat {
    var t = t
    if t < 0 { t += 1 }
    if t > 1 { t -= 1 }
    let boundary: CGFloat = 1e-6
    if t < 1 / 6 - boundary { return p + (q - p) * 6 * t }
    if t < 1 / 2 { return q }
    if t < 2 / 3 - boundary { return p + (q - p) * 6 * (2 / 3 - t) }
    return p
}

/// A Color instance is represented by RGB components in the linear working color space, which defaults to `LinearSRGBColorSpace`.
///
/// ```js
/// const color = new THREE.Color();
/// color.setHex( 0x112233 );
/// const style = color.getStyle();
/// ```
///
/// ```swift
/// var color = Color()
/// color.setHex(0x112233)
/// let style = color.getStyle()
/// ```
public struct Color: Sendable, Equatable, Hashable, Sequence {
    /// A hue, saturation and lightness triple.
    ///
    /// ```js
    /// const hsl = { h: 0, s: 0, l: 0 };
    /// color.getHSL( hsl );
    /// ```
    ///
    /// ```swift
    /// var hsl = Color.HSL()
    /// color.getHSL(&hsl)
    /// ```
    @ThreeMemberwiseInit
    public struct HSL: Sendable, Equatable, Hashable {
        @ThreeInit(default: 0)
        public var h: CGFloat
        @ThreeInit(default: 0)
        public var s: CGFloat
        @ThreeInit(default: 0)
        public var l: CGFloat
    }

    /// A dictionary with X11 color names.
    public static let NAMES: [String: Int] = colorKeywords

    /// The red component.
    public var r: CGFloat
    /// The green component.
    public var g: CGFloat
    /// The blue component.
    public var b: CGFloat

    /// The type flag corresponding to Three.js `isColor`.
    public var isColor: Bool { true }

    public init() {
        r = 1
        g = 1
        b = 1
    }

    public init(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat) {
        self.r = 1
        self.g = 1
        self.b = 1
        setRGB(r, g, b)
    }

    public init(_ hex: Int) {
        r = 1
        g = 1
        b = 1
        setHex(hex)
    }

    public init(_ style: String) {
        r = 1
        g = 1
        b = 1
        setStyle(style)
    }

    public init(_ color: Color) {
        r = color.r
        g = color.g
        b = color.b
    }

    /// Sets the color components from another color, a hexadecimal value, a CSS-style string, or RGB values.
    @discardableResult
    public mutating func set() -> Self {
        self
    }

    @discardableResult
    public mutating func set(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat) -> Self {
        setRGB(r, g, b)
    }

    @discardableResult
    public mutating func set(_ color: Color) -> Self {
        copy(color)
    }

    @discardableResult
    public mutating func set(_ hex: Int) -> Self {
        setHex(hex)
    }

    @discardableResult
    public mutating func set(_ style: String) -> Self {
        setStyle(style)
    }

    @discardableResult
    public mutating func setScalar(_ scalar: CGFloat) -> Self {
        r = scalar
        g = scalar
        b = scalar
        return self
    }

    @discardableResult
    public mutating func setHex(_ hex: Int, _ colorSpace: ColorSpace = SRGBColorSpace) -> Self {
        r = CGFloat((hex >> 16) & 255) / 255
        g = CGFloat((hex >> 8) & 255) / 255
        b = CGFloat(hex & 255) / 255

        ColorManagement.colorSpaceToWorking(&self, colorSpace)
        return self
    }

    @discardableResult
    public mutating func setRGB(
        _ r: CGFloat,
        _ g: CGFloat,
        _ b: CGFloat,
        _ colorSpace: ColorSpace = ColorManagement.workingColorSpace,
    ) -> Self {
        self.r = r
        self.g = g
        self.b = b

        ColorManagement.colorSpaceToWorking(&self, colorSpace)
        return self
    }

    @discardableResult
    public mutating func setHSL(
        _ h: CGFloat,
        _ s: CGFloat,
        _ l: CGFloat,
        _ colorSpace: ColorSpace = ColorManagement.workingColorSpace,
    ) -> Self {
        let h = MathUtils.euclideanModulo(h, 1)
        let s = MathUtils.clamp(s, 0, 1)
        let l = MathUtils.clamp(l, 0, 1)

        if s == 0 {
            r = l
            g = l
            b = l
        } else {
            let p = l <= 0.5 ? l * (1 + s) : l + s - (l * s)
            let q = (2 * l) - p

            r = hue2rgb(q, p, h + 1 / 3)
            g = hue2rgb(q, p, h)
            b = hue2rgb(q, p, h - 1 / 3)
        }

        ColorManagement.colorSpaceToWorking(&self, colorSpace)
        return self
    }

    @discardableResult
    public mutating func setStyle(_ style: String, _ colorSpace: ColorSpace = SRGBColorSpace) -> Self {
        if let modelMatch = regexMatch(#"^(\w+)\(([^\)]*)\)"#, style) {
            let name = modelMatch[1]
            let components = modelMatch[2]

            switch name {
            case "rgb", "rgba":
                if let color = regexMatch(
                    #"^\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*(?:,\s*(\d+(?:\.\d+)?|\.\d+)\s*)?$"#,
                    components,
                ) {
                    let red = Swift.min(255, Int(color[1]) ?? 0)
                    let green = Swift.min(255, Int(color[2]) ?? 0)
                    let blue = Swift.min(255, Int(color[3]) ?? 0)
                    return setRGB(CGFloat(red) / 255, CGFloat(green) / 255, CGFloat(blue) / 255, colorSpace)
                }

                if let color = regexMatch(
                    #"^\s*(\d+(?:\.\d+)?|\.\d+)\%\s*,\s*(\d+(?:\.\d+)?|\.\d+)\%\s*,\s*(\d+(?:\.\d+)?|\.\d+)\%\s*(?:,\s*(\d+(?:\.\d+)?|\.\d+)\s*)?$"#,
                    components,
                ) {
                    let red = Swift.min(100, CGFloat(Double(color[1]) ?? 0)) / 100
                    let green = Swift.min(100, CGFloat(Double(color[2]) ?? 0)) / 100
                    let blue = Swift.min(100, CGFloat(Double(color[3]) ?? 0)) / 100
                    return setRGB(red, green, blue, colorSpace)
                }

            case "hsl", "hsla":
                if let color = regexMatch(
                    #"^\s*([+-]?(?:\d+(?:\.\d+)?|\.\d+))\s*,\s*(\d+(?:\.\d+)?|\.\d+)\%\s*,\s*(\d+(?:\.\d+)?|\.\d+)\%\s*(?:,\s*(\d+(?:\.\d+)?|\.\d+)\s*)?$"#,
                    components,
                ) {
                    return setHSL(
                        (CGFloat(Double(color[1]) ?? 0)) / 360,
                        (CGFloat(Double(color[2]) ?? 0)) / 100,
                        (CGFloat(Double(color[3]) ?? 0)) / 100,
                        colorSpace,
                    )
                }

            default:
                break
            }
        } else if let hexMatch = regexMatch("^\\#([A-Fa-f\\d]+)$", style) {
            let hex = hexMatch[1]
            let size = hex.count

            if size == 3 {
                let red = CGFloat(hexDigit(hex, 0)) / 15
                let green = CGFloat(hexDigit(hex, 1)) / 15
                let blue = CGFloat(hexDigit(hex, 2)) / 15
                return setRGB(red, green, blue, colorSpace)
            } else if size == 6 {
                return setHex(Int(hex, radix: 16) ?? 0, colorSpace)
            }
        } else if !style.isEmpty {
            return setColorName(style, colorSpace)
        }

        return self
    }

    @discardableResult
    public mutating func setColorName(_ style: String, _ colorSpace: ColorSpace = SRGBColorSpace) -> Self {
        if let hex = colorKeywords[style.lowercased()] {
            setHex(hex, colorSpace)
        }
        return self
    }

    public func clone() -> Color {
        Color(r, g, b)
    }

    @discardableResult
    public mutating func copy(_ color: Color) -> Self {
        r = color.r
        g = color.g
        b = color.b
        return self
    }

    @discardableResult
    public mutating func copySRGBToLinear(_ color: Color) -> Self {
        r = SRGBToLinear(color.r)
        g = SRGBToLinear(color.g)
        b = SRGBToLinear(color.b)
        return self
    }

    @discardableResult
    public mutating func copyLinearToSRGB(_ color: Color) -> Self {
        r = LinearToSRGB(color.r)
        g = LinearToSRGB(color.g)
        b = LinearToSRGB(color.b)
        return self
    }

    @discardableResult
    public mutating func convertSRGBToLinear() -> Self {
        let color = self
        return copySRGBToLinear(color)
    }

    @discardableResult
    public mutating func convertLinearToSRGB() -> Self {
        let color = self
        return copyLinearToSRGB(color)
    }

    public func getHex(_ colorSpace: ColorSpace = SRGBColorSpace) -> Int {
        var color = self
        ColorManagement.workingToColorSpace(&color, colorSpace)

        return Int(jsRound(MathUtils.clamp(color.r * 255, 0, 255))) * 65536
            + Int(jsRound(MathUtils.clamp(color.g * 255, 0, 255))) * 256
            + Int(jsRound(MathUtils.clamp(color.b * 255, 0, 255)))
    }

    public func getHexString(_ colorSpace: ColorSpace = SRGBColorSpace) -> String {
        let hex = getHex(colorSpace)
        let string = String(hex, radix: 16, uppercase: false)
        return String(repeating: "0", count: Swift.max(0, 6 - string.count)) + string
    }

    @discardableResult
    public func getHSL(_ target: inout HSL, _ colorSpace: ColorSpace = ColorManagement.workingColorSpace) -> HSL {
        var color = self
        ColorManagement.workingToColorSpace(&color, colorSpace)

        let r = color.r
        let g = color.g
        let b = color.b
        let max = Swift.max(r, g, b)
        let min = Swift.min(r, g, b)

        let hue: CGFloat
        let saturation: CGFloat
        let lightness = (min + max) / 2.0

        if min == max {
            hue = 0
            saturation = 0
        } else {
            let delta = max - min
            saturation = lightness <= 0.5 ? delta / (max + min) : delta / (2 - max - min)

            if max == r {
                hue = ((g - b) / delta + (g < b ? 6 : 0)) / 6
            } else if max == g {
                hue = ((b - r) / delta + 2) / 6
            } else {
                hue = ((r - g) / delta + 4) / 6
            }
        }

        target.h = hue
        target.s = saturation
        target.l = lightness
        return target
    }

    @discardableResult
    public func getRGB(_ target: inout Color, _ colorSpace: ColorSpace = ColorManagement.workingColorSpace) -> Color {
        var color = self
        ColorManagement.workingToColorSpace(&color, colorSpace)

        target.r = color.r
        target.g = color.g
        target.b = color.b
        return target
    }

    public func getStyle(_ colorSpace: ColorSpace = SRGBColorSpace) -> String {
        var color = self
        ColorManagement.workingToColorSpace(&color, colorSpace)

        let r = color.r
        let g = color.g
        let b = color.b

        if colorSpace != SRGBColorSpace {
            return "color(\(colorSpace.rawValue) \(formatFixed3(r)) \(formatFixed3(g)) \(formatFixed3(b)))"
        }

        return "rgb(\(Int(jsRound(r * 255))),\(Int(jsRound(g * 255))),\(Int(jsRound(b * 255))))"
    }

    @discardableResult
    public mutating func offsetHSL(_ h: CGFloat, _ s: CGFloat, _ l: CGFloat) -> Self {
        var hsl = HSL()
        getHSL(&hsl)
        return setHSL(hsl.h + h, hsl.s + s, hsl.l + l)
    }

    @discardableResult
    public mutating func add(_ color: Color) -> Self {
        r += color.r
        g += color.g
        b += color.b
        return self
    }

    @discardableResult
    public mutating func addColors(_ color1: Color, _ color2: Color) -> Self {
        r = color1.r + color2.r
        g = color1.g + color2.g
        b = color1.b + color2.b
        return self
    }

    @discardableResult
    public mutating func addScalar(_ s: CGFloat) -> Self {
        r += s
        g += s
        b += s
        return self
    }

    @discardableResult
    public mutating func sub(_ color: Color) -> Self {
        r = Swift.max(0, r - color.r)
        g = Swift.max(0, g - color.g)
        b = Swift.max(0, b - color.b)
        return self
    }

    @discardableResult
    public mutating func multiply(_ color: Color) -> Self {
        r *= color.r
        g *= color.g
        b *= color.b
        return self
    }

    @discardableResult
    public mutating func multiplyScalar(_ s: CGFloat) -> Self {
        r *= s
        g *= s
        b *= s
        return self
    }

    @discardableResult
    public mutating func lerp(_ color: Color, _ alpha: CGFloat) -> Self {
        r += (color.r - r) * alpha
        g += (color.g - g) * alpha
        b += (color.b - b) * alpha
        return self
    }

    @discardableResult
    public mutating func lerpColors(_ color1: Color, _ color2: Color, _ alpha: CGFloat) -> Self {
        r = color1.r + (color2.r - color1.r) * alpha
        g = color1.g + (color2.g - color1.g) * alpha
        b = color1.b + (color2.b - color1.b) * alpha
        return self
    }

    @discardableResult
    public mutating func lerpHSL(_ color: Color, _ alpha: CGFloat) -> Self {
        var hslA = HSL()
        var hslB = HSL()
        getHSL(&hslA)
        color.getHSL(&hslB)

        let h = MathUtils.lerp(hslA.h, hslB.h, alpha)
        let s = MathUtils.lerp(hslA.s, hslB.s, alpha)
        let l = MathUtils.lerp(hslA.l, hslB.l, alpha)

        return setHSL(h, s, l)
    }

    @discardableResult
    public mutating func setFromVector3(_ v: Vector3) -> Self {
        r = v.x
        g = v.y
        b = v.z
        return self
    }

    @discardableResult
    public mutating func applyMatrix3(_ m: Matrix3) -> Self {
        let r = self.r
        let g = self.g
        let b = self.b
        let e = m.elements

        self.r = e[0] * r + e[3] * g + e[6] * b
        self.g = e[1] * r + e[4] * g + e[7] * b
        self.b = e[2] * r + e[5] * g + e[8] * b
        return self
    }

    public func equals(_ c: Color) -> Bool {
        c.r == r && c.g == g && c.b == b
    }

    @discardableResult
    public mutating func fromArray(_ array: [CGFloat], _ offset: Int = 0) -> Self {
        r = array[offset]
        g = array[offset + 1]
        b = array[offset + 2]
        return self
    }

    @discardableResult
    public func toArray(_ array: inout [CGFloat], _ offset: Int = 0) -> [CGFloat] {
        array.ensureSize(offset + 3)
        array[offset] = r
        array[offset + 1] = g
        array[offset + 2] = b
        return array
    }

    public func toArray() -> [CGFloat] {
        var array: [CGFloat] = []
        return toArray(&array)
    }

    @discardableResult
    public mutating func fromBufferAttribute(_ attribute: BufferAttributeReadable, _ index: Int) -> Self {
        r = attribute.getX(index)
        g = attribute.getY(index)
        b = attribute.getZ(index)
        return self
    }

    public func toJSON() -> Int {
        getHex()
    }

    public func makeIterator() -> IndexingIterator<[CGFloat]> {
        [r, g, b].makeIterator()
    }
}

private func regexMatch(_ pattern: String, _ string: String) -> [String]? {
    guard let regex = try? NSRegularExpression(pattern: pattern) else { return nil }
    let nsRange = NSRange(string.startIndex..., in: string)
    guard let result = regex.firstMatch(in: string, options: [], range: nsRange) else { return nil }
    return (0..<result.numberOfRanges).map { index in
        let range = result.range(at: index)
        guard range.location != NSNotFound, let swiftRange = Range(range, in: string) else { return "" }
        return String(string[swiftRange])
    }
}

private func hexDigit(_ string: String, _ index: Int) -> Int {
    let charIndex = string.index(string.startIndex, offsetBy: index)
    return Int(String(string[charIndex]), radix: 16) ?? 0
}

private func formatFixed3(_ value: CGFloat) -> String {
    String(format: "%.3f", locale: Locale(identifier: "en_US_POSIX"), Double(value))
}
