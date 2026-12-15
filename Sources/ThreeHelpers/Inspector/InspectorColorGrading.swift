import CoreGraphics
import Foundation
import ThreeMacros
import ThreeRenderMetal

// MARK: - Color and parameter value types

/// A point on a color curve.
public typealias CurvePoint = CGPoint

/// A linear red, green, and blue color value.
@ThreeMemberwiseInit
public struct RGBColor: Sendable, Equatable, Codable {
    /// The red channel.
    public var r: Double = 0
    /// The green channel.
    public var g: Double = 0
    /// The blue channel.
    public var b: Double = 0
}

/// A hue, saturation, and value color value.
@ThreeMemberwiseInit
public struct HSVColor: Sendable, Equatable, Codable {
    /// The hue in the range 0 to 1.
    public var h: Double = 0
    /// The saturation in the range 0 to 1.
    public var s: Double = 0
    /// The value in the range 0 to 1.
    public var v: Double = 0
}

/// The master and per-channel tone curves.
@ThreeMemberwiseInit
public struct CurveSet: Sendable, Equatable, Codable {
    /// The master RGB curve.
    public var rgb: [CGPoint] = [CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 1)]
    /// The red curve.
    public var red: [CGPoint] = [CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 1)]
    /// The green curve.
    public var green: [CGPoint] = [CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 1)]
    /// The blue curve.
    public var blue: [CGPoint] = [CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 1)]

    /// A linear identity curve.
    public static let identity = CurveSet()

    /// Returns the point list for a channel name.
    public subscript(channel: String) -> [CGPoint] {
        get {
            switch channel {
            case "red": return red
            case "green": return green
            case "blue": return blue
            default: return rgb
            }
        }
        set {
            switch channel {
            case "red": red = newValue
            case "green": green = newValue
            case "blue": blue = newValue
            default: rgb = newValue
            }
        }
    }
}

/// A four-component color balance value for a grading wheel.
@ThreeMemberwiseInit
public struct ColorWheelValues: Sendable, Equatable, Codable {
    /// The red offset.
    public var r: Double = 0
    /// The green offset.
    public var g: Double = 0
    /// The blue offset.
    public var b: Double = 0
    /// The shared luminance offset.
    public var y: Double = 0
}

/// A channel mixer matrix with one row per output channel.
@ThreeMemberwiseInit
public struct ChannelMixer: Sendable, Equatable, Codable {
    /// The red output row.
    public var red: RGBColor = RGBColor(r: 1, g: 0, b: 0)
    /// The green output row.
    public var green: RGBColor = RGBColor(r: 0, g: 1, b: 0)
    /// The blue output row.
    public var blue: RGBColor = RGBColor(r: 0, g: 0, b: 1)

    /// The identity channel mixer.
    public static let identity = ChannelMixer()
}

/// An imported 3D LUT cube definition.
public struct ImportedCubeInfo: Sendable, Equatable, Codable {
    /// The cube title.
    public var title: String
    /// The cube grid size.
    public var size: Int
    /// The RGB samples in blue-major, green, red order.
    public var dataLines: [[Double]]
    /// The mix weight in the range 0 to 1.
    public var weight: Double

    /// Creates an imported cube. The default values match the extension defaults.
    public init(
        title: String = "Imported LUT",
        size: Int = 32,
        dataLines: [[Double]] = [],
        weight: Double = 1.0,
    ) {
        self.title = title
        self.size = size
        self.dataLines = dataLines
        self.weight = weight
    }

    private enum CodingKeys: String, CodingKey {
        case title, size, dataLines, data, weight
    }

    /// Decodes a cube definition and accepts the legacy `data` key.
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        title = try container.decodeIfPresent(String.self, forKey: .title) ?? "Imported LUT"
        size = try container.decodeIfPresent(Int.self, forKey: .size) ?? 32
        if let lines = try container.decodeIfPresent([[Double]].self, forKey: .dataLines) {
            dataLines = lines
        } else if let lines = try container.decodeIfPresent([[Double]].self, forKey: .data) {
            dataLines = lines
        } else {
            dataLines = []
        }
        weight = try container.decodeIfPresent(Double.self, forKey: .weight) ?? 1.0
    }

    /// Encodes the cube definition.
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(title, forKey: .title)
        try container.encode(size, forKey: .size)
        try container.encode(dataLines, forKey: .dataLines)
        try container.encode(weight, forKey: .weight)
    }
}

/// The full color grading parameter set used by the LUT math functions.
@ThreeMemberwiseInit
public struct ColorGradingParams: Sendable, Equatable, Codable {
    /// The exposure in stops.
    public var exposure: Double = 0
    /// The brightness offset.
    public var brightness: Double = 0
    /// The contrast scale.
    public var contrast: Double = 1.0
    /// The contrast pivot.
    public var contrastPivot: Double = 0.5
    /// The display gamma.
    public var gamma: Double = 1.0
    /// The saturation scale.
    public var saturation: Double = 1.0
    /// The vibrance amount.
    public var vibrance: Double = 0
    /// The white balance temperature.
    public var temperature: Double = 0
    /// The white balance tint.
    public var tint: Double = 0
    /// The hue shift in degrees.
    public var hueShift: Double = 0
    /// The shadow lift wheel.
    public var lift: ColorWheelValues = ColorWheelValues()
    /// The midtone gamma balance wheel.
    public var gammaBal: ColorWheelValues = ColorWheelValues()
    /// The highlight gain wheel.
    public var gain: ColorWheelValues = ColorWheelValues()
    /// The offset wheel.
    public var offset: ColorWheelValues = ColorWheelValues()
    /// The channel mixer matrix.
    public var channelMixer: ChannelMixer = ChannelMixer.identity
    /// The tone curves.
    public var curves: CurveSet = CurveSet.identity
    /// The imported cubes keyed by pipeline step name.
    public var importedCubes: [String: ImportedCubeInfo]? = nil
    /// An optional renderer tone mapping raw value used by saved presets.
    public var rendererToneMapping: Int? = nil
    /// An optional renderer exposure used by saved presets.
    public var rendererExposure: Double? = nil
}

/// A type alias for the grading parameter set.
public typealias LUTParameters = ColorGradingParams
/// A type alias for the grading parameter set.
public typealias ColorGradingParameters = ColorGradingParams

/// The result of parsing an Adobe .CUBE file.
public struct ParsedCube: Sendable, Equatable {
    /// The cube title.
    public var title: String
    /// The cube grid size.
    public var size: Int
    /// The RGB samples.
    public var data: [[Double]]
    /// The RGB samples. This alias matches the Three.js format.
    public var dataLines: [[Double]]

    /// Creates a parsed cube.
    public init(title: String = "Imported LUT", size: Int = 0, data: [[Double]] = []) {
        self.title = title
        self.size = size
        self.data = data
        self.dataLines = data
    }
}

// MARK: - LUT math

/// Evaluates a monotone cubic Hermite spline at a normalized input value.
///
/// ```js
/// const value = evaluateSpline( 0.5, [ { x: 0, y: 0 }, { x: 1, y: 1 } ] );
/// ```
///
/// ```swift
/// let value = evaluateSpline(0.5, [CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 1)])
/// ```
public func evaluateSpline(_ t: Double, _ points: [CGPoint]) -> Double {
    if points.isEmpty { return t }
    if points.count == 1 { return points[0].y }

    if t <= points[0].x { return points[0].y }
    if t >= points[points.count - 1].x { return points[points.count - 1].y }

    var i = 0
    while i < points.count - 1 && points[i + 1].x < t {
        i += 1
    }

    let p0 = points[i]
    let p1 = points[i + 1]
    let h = p1.x - p0.x
    if h <= 0.00001 { return p0.y }

    let d = (p1.y - p0.y) / h
    var m0 = d
    var m1 = d

    if i > 0 {
        let prevD = (p0.y - points[i - 1].y) / (p0.x - points[i - 1].x)
        m0 = 0.5 * (prevD + d)
    }

    if i < points.count - 2 {
        let nextD = (points[i + 2].y - p1.y) / (points[i + 2].x - p1.x)
        m1 = 0.5 * (d + nextD)
    }

    let localT = (t - p0.x) / h
    let t2 = localT * localT
    let t3 = t2 * localT

    let h00 = 2 * t3 - 3 * t2 + 1
    let h10 = t3 - 2 * t2 + localT
    let h01 = -2 * t3 + 3 * t2
    let h11 = t3 - t2

    let val = h00 * p0.y + h10 * h * m0 + h01 * p1.y + h11 * h * m1
    return max(0, min(1, val))
}

/// Converts RGB values to HSV.
///
/// ```js
/// const [ h, s, v ] = rgbToHsv( 1, 0, 0 );
/// ```
///
/// ```swift
/// let hsv = rgbToHsv(1, 0, 0)
/// ```
public func rgbToHsv(_ r: Double, _ g: Double, _ b: Double) -> HSVColor {
    let maxValue = max(r, max(g, b))
    let minValue = min(r, min(g, b))
    let d = maxValue - minValue
    var h = 0.0
    let s = maxValue == 0 ? 0 : d / maxValue
    let v = maxValue

    if maxValue != minValue {
        if maxValue == r {
            h = (g - b) / d + (g < b ? 6 : 0)
        } else if maxValue == g {
            h = (b - r) / d + 2
        } else {
            h = (r - g) / d + 4
        }
        h /= 6
    }

    return HSVColor(h: h, s: s, v: v)
}

/// Converts an RGB color value to HSV.
public func rgbToHsv(_ color: RGBColor) -> HSVColor {
    rgbToHsv(color.r, color.g, color.b)
}

/// Converts HSV values to RGB.
///
/// ```js
/// const [ r, g, b ] = hsvToRgb( 0, 1, 1 );
/// ```
///
/// ```swift
/// let rgb = hsvToRgb(0, 1, 1)
/// ```
public func hsvToRgb(_ h: Double, _ s: Double, _ v: Double) -> RGBColor {
    var r = 0.0
    var g = 0.0
    var b = 0.0

    let i = floor(h * 6)
    let f = h * 6 - i
    let p = v * (1 - s)
    let q = v * (1 - f * s)
    let t = v * (1 - (1 - f) * s)

    switch Int(i) % 6 {
    case 0:
        r = v
        g = t
        b = p
    case 1:
        r = q
        g = v
        b = p
    case 2:
        r = p
        g = v
        b = t
    case 3:
        r = p
        g = q
        b = v
    case 4:
        r = t
        g = p
        b = v
    case 5:
        r = v
        g = p
        b = q
    default:
        break
    }

    return RGBColor(r: r, g: g, b: b)
}

/// Converts an HSV color value to RGB.
public func hsvToRgb(_ color: HSVColor) -> RGBColor {
    hsvToRgb(color.h, color.s, color.v)
}

/// Samples an imported 3D LUT with trilinear interpolation.
///
/// ```js
/// const [ r, g, b ] = sample3DLUT( 0.5, 0.5, 0.5, size, dataLines );
/// ```
///
/// ```swift
/// let color = sample3DLUT(0.5, 0.5, 0.5, 17, dataLines)
/// ```
public func sample3DLUT(_ r: Double, _ g: Double, _ b: Double, _ size: Int, _ dataLines: [[Double]]) -> RGBColor {
    let nr = max(0, min(1, r))
    let ng = max(0, min(1, g))
    let nb = max(0, min(1, b))

    let rx = nr * Double(size - 1)
    let gy = ng * Double(size - 1)
    let bz = nb * Double(size - 1)

    let x0 = Int(floor(rx))
    let x1 = min(size - 1, x0 + 1)
    let y0 = Int(floor(gy))
    let y1 = min(size - 1, y0 + 1)
    let z0 = Int(floor(bz))
    let z1 = min(size - 1, z0 + 1)

    let fx = rx - Double(x0)
    let fy = gy - Double(y0)
    let fz = bz - Double(z0)

    func getVal(_ x: Int, _ y: Int, _ z: Int) -> RGBColor {
        let index = z * size * size + y * size + x
        if index >= 0 && index < dataLines.count {
            let line = dataLines[index]
            if line.count >= 3 {
                return RGBColor(r: line[0], g: line[1], b: line[2])
            }
        }
        let denom = Double(size - 1)
        if denom == 0 {
            return RGBColor(r: 0, g: 0, b: 0)
        }
        return RGBColor(r: Double(x) / denom, g: Double(y) / denom, b: Double(z) / denom)
    }

    let c000 = getVal(x0, y0, z0)
    let c100 = getVal(x1, y0, z0)
    let c010 = getVal(x0, y1, z0)
    let c110 = getVal(x1, y0, z0)
    let c001 = getVal(x0, y0, z1)
    let c101 = getVal(x1, y0, z1)
    let c011 = getVal(x0, y1, z1)
    let c111 = getVal(x1, y1, z1)

    func trilinear(_ channel: (RGBColor) -> Double) -> Double {
        let c00 = channel(c000) * (1 - fx) + channel(c100) * fx
        let c01 = channel(c001) * (1 - fx) + channel(c101) * fx
        let c10 = channel(c010) * (1 - fx) + channel(c110) * fx
        let c11 = channel(c011) * (1 - fx) + channel(c111) * fx

        let c0 = c00 * (1 - fy) + c10 * fy
        let c1 = c01 * (1 - fy) + c11 * fy

        return c0 * (1 - fz) + c1 * fz
    }

    return RGBColor(
        r: trilinear { $0.r },
        g: trilinear { $0.g },
        b: trilinear { $0.b },
    )
}

/// Applies the parameter pipeline to one RGB color.
///
/// ```js
/// const [ r, g, b ] = applyColorTransform( 0.5, 0.5, 0.5, params );
/// ```
///
/// ```swift
/// let color = applyColorTransform(0.5, 0.5, 0.5, params)
/// ```
public func applyColorTransform(
    _ r: Double,
    _ g: Double,
    _ b: Double,
    _ params: ColorGradingParams,
    pipelineOrder: [String]? = nil,
) -> RGBColor {
    var cr = r
    var cg = g
    var cb = b

    let order =
        pipelineOrder ?? [
            "whiteBalance",
            "exposureHue",
            "lift",
            "gammaBal",
            "gain",
            "offset",
            "contrast",
            "satVibrance",
        ]

    for step in order {
        if step.hasPrefix("importedCube_"),
            let cubeInfo = params.importedCubes?[step]
        {
            let cubeData = cubeInfo.dataLines
            if !cubeData.isEmpty {
                let sampled = sample3DLUT(cr, cg, cb, cubeInfo.size, cubeData)
                let weight = cubeInfo.weight
                cr = cr * (1 - weight) + sampled.r * weight
                cg = cg * (1 - weight) + sampled.g * weight
                cb = cb * (1 - weight) + sampled.b * weight
            }
            continue
        }

        switch step {
        case "whiteBalance":
            if params.temperature != 0 || params.tint != 0 {
                let temp = params.temperature / 100
                let tint = params.tint / 100
                cr += temp * 0.1
                cb -= temp * 0.1
                cg -= tint * 0.1
            }

        case "exposureHue":
            if params.exposure != 0 {
                let factor = pow(2, params.exposure)
                cr *= factor
                cg *= factor
                cb *= factor
            }
            if params.brightness != 0 {
                cr += params.brightness
                cg += params.brightness
                cb += params.brightness
            }
            if params.hueShift != 0 {
                let hsv = rgbToHsv(max(0, cr), max(0, cg), max(0, cb))
                var h = (hsv.h + params.hueShift / 360).truncatingRemainder(dividingBy: 1)
                if h < 0 { h += 1 }
                let shifted = hsvToRgb(h, hsv.s, hsv.v)
                cr = shifted.r
                cg = shifted.g
                cb = shifted.b
            }

        case "lift":
            let ly = params.lift.y
            let lr = params.lift.r + ly
            let lg = params.lift.g + ly
            let lb = params.lift.b + ly
            cr += lr * (1 - max(0, min(1, cr)))
            cg += lg * (1 - max(0, min(1, cg)))
            cb += lb * (1 - max(0, min(1, cb)))

        case "gammaBal":
            let gy = params.gammaBal.y
            let gr = pow(2.0, -(params.gammaBal.r + gy))
            let gg = pow(2.0, -(params.gammaBal.g + gy))
            let gb = pow(2.0, -(params.gammaBal.b + gy))
            cr = cr > 0 ? pow(cr, gr) : cr
            cg = cg > 0 ? pow(cg, gg) : cg
            cb = cb > 0 ? pow(cb, gb) : cb

        case "gain":
            let gy = params.gain.y
            let sr = max(0, 1.0 + (params.gain.r + gy))
            let sg = max(0, 1.0 + (params.gain.g + gy))
            let sb = max(0, 1.0 + (params.gain.b + gy))
            cr *= sr
            cg *= sg
            cb *= sb

        case "offset":
            let oy = params.offset.y
            cr += params.offset.r + oy
            cg += params.offset.g + oy
            cb += params.offset.b + oy

        case "contrast":
            if params.contrast != 1 {
                let pivot = params.contrastPivot
                let c = params.contrast
                cr = pivot + (cr - pivot) * c
                cg = pivot + (cg - pivot) * c
                cb = pivot + (cb - pivot) * c
            }

        case "satVibrance":
            if params.saturation != 1 || params.vibrance != 0 {
                let hsv = rgbToHsv(max(0, cr), max(0, cg), max(0, cb))
                var s = hsv.s
                if params.saturation != 1 {
                    s *= params.saturation
                }
                if params.vibrance != 0 {
                    let vib = params.vibrance
                    if vib > 0 {
                        s += (1 - s) * vib * 0.5
                    } else {
                        s += s * vib * 0.5
                    }
                }
                s = max(0, min(1, s))
                let v = max(0, min(1, hsv.v))
                let adjusted = hsvToRgb(hsv.h, s, v)
                cr = adjusted.r
                cg = adjusted.g
                cb = adjusted.b
            }

        default:
            break
        }
    }

    if params.gamma != 1 && params.gamma > 0 {
        let invGamma = 1 / params.gamma
        cr = pow(max(0, cr), invGamma)
        cg = pow(max(0, cg), invGamma)
        cb = pow(max(0, cb), invGamma)
    }

    cr = max(0, cr)
    cg = max(0, cg)
    cb = max(0, cb)

    let mixer = params.channelMixer
    let nr = cr * mixer.red.r + cg * mixer.red.g + cb * mixer.red.b
    let ng = cr * mixer.green.r + cg * mixer.green.g + cb * mixer.green.b
    let nb = cr * mixer.blue.r + cg * mixer.blue.g + cb * mixer.blue.b
    cr = nr
    cg = ng
    cb = nb

    cr = max(0, min(1, cr))
    cg = max(0, min(1, cg))
    cb = max(0, min(1, cb))

    let curves = params.curves
    if !curves.rgb.isEmpty {
        cr = evaluateSpline(cr, curves.rgb)
        cg = evaluateSpline(cg, curves.rgb)
        cb = evaluateSpline(cb, curves.rgb)
    }
    if !curves.red.isEmpty {
        cr = evaluateSpline(cr, curves.red)
    }
    if !curves.green.isEmpty {
        cg = evaluateSpline(cg, curves.green)
    }
    if !curves.blue.isEmpty {
        cb = evaluateSpline(cb, curves.blue)
    }

    return RGBColor(
        r: max(0, min(1, cr)),
        g: max(0, min(1, cg)),
        b: max(0, min(1, cb)),
    )
}

/// Applies the parameter pipeline to an RGB color value.
public func applyColorTransform(
    _ color: RGBColor,
    _ params: ColorGradingParams,
    pipelineOrder: [String]? = nil,
) -> RGBColor {
    applyColorTransform(color.r, color.g, color.b, params, pipelineOrder: pipelineOrder)
}

/// Generates an RGBA Float32 3D LUT buffer.
///
/// ```js
/// const buffer = generate3DLUTData( params, 32 );
/// ```
///
/// ```swift
/// let buffer = generate3DLUTData(params, size: 32)
/// ```
public func generate3DLUTData(
    _ params: ColorGradingParams,
    size: Int = 32,
    buffer: [CGFloat]? = nil,
    pipelineOrder: [String]? = nil,
) -> [CGFloat] {
    let expected = size * size * size * 4
    var data: [CGFloat]
    if let buffer, buffer.count == expected {
        data = buffer
    } else {
        data = [CGFloat](repeating: 0, count: expected)
    }

    let denom = Double(size - 1)
    var idx = 0
    for b in 0..<size {
        for g in 0..<size {
            for r in 0..<size {
                let nr = Double(r) / denom
                let ng = Double(g) / denom
                let nb = Double(b) / denom
                let transformed = applyColorTransform(nr, ng, nb, params, pipelineOrder: pipelineOrder)
                data[idx] = CGFloat(transformed.r)
                data[idx + 1] = CGFloat(transformed.g)
                data[idx + 2] = CGFloat(transformed.b)
                data[idx + 3] = 1.0
                idx += 4
            }
        }
    }

    return data
}

private func fixed6(_ value: Double) -> String {
    String(format: "%.6f", locale: Locale(identifier: "en_US_POSIX"), value)
}

/// Exports an RGBA Float32 LUT buffer in Adobe .CUBE format.
///
/// ```js
/// const text = exportCubeFormat( buffer, 32, 'My LUT' );
/// ```
///
/// ```swift
/// let text = exportCubeFormat(buffer, size: 32, title: "My LUT")
/// ```
public func exportCubeFormat(
    _ buffer: [CGFloat],
    size: Int = 32,
    title: String = "LUT 3D Generator",
    pipelineOrder: [String]? = nil,
) -> String {
    var output = "#Created by: Three.js 187 - Color Grading\n"
    output += "TITLE \"\(title)\"\n"
    output += "LUT_3D_SIZE \(size)\n\n"

    var i = 0
    while i + 2 < buffer.count {
        output += "\(fixed6(Double(buffer[i]))) \(fixed6(Double(buffer[i + 1]))) \(fixed6(Double(buffer[i + 2])))\n"
        i += 4
    }
    return output
}

/// Exports grading parameters in Adobe .CUBE format.
public func exportCubeFormat(
    _ params: ColorGradingParams,
    size: Int = 32,
    title: String = "LUT 3D Generator",
    pipelineOrder: [String]? = nil,
) -> String {
    var output = "#Created by: Three.js 187 - Color Grading\n"
    output += "TITLE \"\(title)\"\n"
    output += "LUT_3D_SIZE \(size)\n\n"

    let denom = Double(size - 1)
    for b in 0..<size {
        for g in 0..<size {
            for r in 0..<size {
                let nr = Double(r) / denom
                let ng = Double(g) / denom
                let nb = Double(b) / denom
                let transformed = applyColorTransform(nr, ng, nb, params, pipelineOrder: pipelineOrder)
                output += "\(fixed6(transformed.r)) \(fixed6(transformed.g)) \(fixed6(transformed.b))\n"
            }
        }
    }
    return output
}

/// Parses an Adobe .CUBE file into a sample grid.
///
/// ```js
/// const parsed = parseCubeFormat( text );
/// ```
///
/// ```swift
/// let parsed = parseCubeFormat(text)
/// ```
public func parseCubeFormat(_ text: String) -> ParsedCube {
    let normalized = text.replacingOccurrences(of: "\r\n", with: "\n")
    let lines = normalized.components(separatedBy: "\n")
    var size = 0
    var title = "Imported LUT"
    var dataLines: [[Double]] = []

    for line in lines {
        let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty || trimmed.hasPrefix("#") { continue }

        let upper = trimmed.uppercased()
        if upper.hasPrefix("TITLE") {
            var rest = String(trimmed.dropFirst(5)).trimmingCharacters(in: .whitespaces)
            if rest.hasPrefix("\"") {
                rest.removeFirst()
                if let quote = rest.firstIndex(of: "\"") {
                    rest = String(rest[..<quote])
                }
            }
            if !rest.isEmpty {
                title = rest
            }
        } else if upper.hasPrefix("LUT_3D_SIZE") {
            let parts = trimmed.split(whereSeparator: { $0 == " " || $0 == "\t" })
            if parts.count > 1, let value = Int(parts[1]) {
                size = value
            }
        } else if upper.hasPrefix("LUT_1D_SIZE") || upper.hasPrefix("DOMAIN_MIN") || upper.hasPrefix("DOMAIN_MAX") {
            continue
        } else {
            let parts = trimmed.split(whereSeparator: { $0 == " " || $0 == "\t" })
            if parts.count >= 3,
                let r = Double(parts[0]),
                let g = Double(parts[1]),
                let b = Double(parts[2]),
                r.isFinite, g.isFinite, b.isFinite
            {
                dataLines.append([r, g, b])
            }
        }
    }

    if size == 0 && !dataLines.isEmpty {
        size = Int(cbrt(Double(dataLines.count)).rounded())
    }

    return ParsedCube(title: title, size: size, data: dataLines)
}

private func makeImage(pixels: [UInt8], width: Int, height: Int) -> CGImage? {
    guard width > 0, height > 0 else { return nil }
    let data = Data(pixels)
    guard let provider = CGDataProvider(data: data as CFData) else { return nil }
    return CGImage(
        width: width,
        height: height,
        bitsPerComponent: 8,
        bitsPerPixel: 32,
        bytesPerRow: width * 4,
        space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue),
        provider: provider,
        decode: nil,
        shouldInterpolate: false,
        intent: .defaultIntent,
    )
}

private func clampByte(_ value: Double) -> UInt8 {
    let scaled = max(0, min(1, value)) * 255
    return UInt8(max(0, min(255, Int(scaled.rounded()))))
}

/// Exports an RGBA Float32 LUT buffer as a 2D LUT image.
///
/// ```js
/// const canvas = exportLUTCanvas( buffer, 32 );
/// ```
///
/// ```swift
/// let image = exportLUTCanvas(buffer, size: 32)
/// ```
public func exportLUTCanvas(
    _ buffer: [CGFloat],
    size: Int = 32,
    pipelineOrder: [String]? = nil,
) -> CGImage? {
    let width = size * size
    let height = size
    var pixels = [UInt8](repeating: 255, count: width * height * 4)

    var idx = 0
    for b in 0..<size {
        for g in 0..<size {
            for r in 0..<size {
                let tr = Double(buffer[idx])
                let tg = Double(buffer[idx + 1])
                let tb = Double(buffer[idx + 2])
                idx += 4
                let x = b * size + r
                let y = g
                let px = (y * width + x) * 4
                pixels[px] = clampByte(tr)
                pixels[px + 1] = clampByte(tg)
                pixels[px + 2] = clampByte(tb)
                pixels[px + 3] = 255
            }
        }
    }

    return makeImage(pixels: pixels, width: width, height: height)
}

/// Exports grading parameters as a 2D LUT image.
public func exportLUTCanvas(
    _ params: ColorGradingParams,
    size: Int = 32,
    pipelineOrder: [String]? = nil,
) -> CGImage? {
    let width = size * size
    let height = size
    var pixels = [UInt8](repeating: 255, count: width * height * 4)

    let denom = Double(size - 1)
    for b in 0..<size {
        for g in 0..<size {
            for r in 0..<size {
                let nr = Double(r) / denom
                let ng = Double(g) / denom
                let nb = Double(b) / denom
                let transformed = applyColorTransform(nr, ng, nb, params, pipelineOrder: pipelineOrder)
                let x = b * size + r
                let y = g
                let px = (y * width + x) * 4
                pixels[px] = clampByte(transformed.r)
                pixels[px + 1] = clampByte(transformed.g)
                pixels[px + 2] = clampByte(transformed.b)
                pixels[px + 3] = 255
            }
        }
    }

    return makeImage(pixels: pixels, width: width, height: height)
}

/// Returns neutral grading parameters.
///
/// ```js
/// const params = createDefaultParams();
/// ```
///
/// ```swift
/// let params = createDefaultParams()
/// ```
public func createDefaultParams() -> ColorGradingParams {
    ColorGradingParams()
}

/// The built-in color grading presets keyed by display name.
///
/// ```js
/// const params = LUT_PRESETS[ 'Cinematic Teal & Orange' ];
/// ```
///
/// ```swift
/// let params = LUT_PRESETS["Cinematic Teal & Orange"]
/// ```
public let LUT_PRESETS: [String: ColorGradingParams] = {
    var presets: [String: ColorGradingParams] = [:]

    presets["Neutral (Default)"] = createDefaultParams()

    var cinematic = createDefaultParams()
    cinematic.contrast = 1.15
    cinematic.temperature = 15
    cinematic.lift = ColorWheelValues(r: -0.05, g: 0.02, b: 0.08)
    cinematic.gain = ColorWheelValues(r: 0.08, g: 0.03, b: -0.05)
    cinematic.curves = CurveSet(
        rgb: [CGPoint(x: 0, y: 0), CGPoint(x: 0.25, y: 0.2), CGPoint(x: 0.75, y: 0.82), CGPoint(x: 1, y: 1)],
        red: [CGPoint(x: 0, y: 0), CGPoint(x: 0.5, y: 0.48), CGPoint(x: 1, y: 1)],
        green: [CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 1)],
        blue: [CGPoint(x: 0, y: 0), CGPoint(x: 0.5, y: 0.54), CGPoint(x: 1, y: 1)],
    )
    presets["Cinematic Teal & Orange"] = cinematic

    var vintage = createDefaultParams()
    vintage.exposure = 0.1
    vintage.contrast = 0.92
    vintage.saturation = 0.85
    vintage.temperature = 25
    vintage.tint = 5
    vintage.lift = ColorWheelValues(r: 0.04, g: 0.02, b: -0.02)
    vintage.gain = ColorWheelValues(r: 0.06, g: 0.04, b: -0.04)
    vintage.curves = CurveSet(
        rgb: [CGPoint(x: 0, y: 0.05), CGPoint(x: 0.5, y: 0.5), CGPoint(x: 1, y: 0.95)],
        red: [CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 1)],
        green: [CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 1)],
        blue: [CGPoint(x: 0, y: 0.06), CGPoint(x: 1, y: 0.9)],
    )
    presets["Vintage Warm Film"] = vintage

    var cold = createDefaultParams()
    cold.contrast = 1.2
    cold.temperature = -35
    cold.tint = -10
    cold.lift = ColorWheelValues(r: -0.04, g: -0.01, b: 0.06)
    cold.gain = ColorWheelValues(r: -0.06, g: 0.02, b: 0.1)
    cold.curves = CurveSet(
        rgb: [CGPoint(x: 0, y: 0), CGPoint(x: 0.3, y: 0.22), CGPoint(x: 0.7, y: 0.78), CGPoint(x: 1, y: 1)],
        red: [CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 1)],
        green: [CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 1)],
        blue: [CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 1)],
    )
    presets["Cold Sci-Fi Blue"] = cold

    var cyberpunk = createDefaultParams()
    cyberpunk.contrast = 1.25
    cyberpunk.saturation = 1.3
    cyberpunk.vibrance = 0.4
    cyberpunk.lift = ColorWheelValues(r: 0.06, g: -0.04, b: 0.12)
    cyberpunk.gain = ColorWheelValues(r: 0.1, g: -0.02, b: 0.08)
    cyberpunk.curves = CurveSet(
        rgb: [CGPoint(x: 0, y: 0), CGPoint(x: 0.2, y: 0.15), CGPoint(x: 0.8, y: 0.88), CGPoint(x: 1, y: 1)],
        red: [CGPoint(x: 0, y: 0), CGPoint(x: 0.5, y: 0.55), CGPoint(x: 1, y: 1)],
        green: [CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 1)],
        blue: [CGPoint(x: 0, y: 0.05), CGPoint(x: 0.5, y: 0.6), CGPoint(x: 1, y: 1)],
    )
    presets["Cyberpunk Neon"] = cyberpunk

    var blackAndWhite = createDefaultParams()
    blackAndWhite.contrast = 1.35
    blackAndWhite.saturation = 0.0
    blackAndWhite.curves = CurveSet(
        rgb: [CGPoint(x: 0, y: 0), CGPoint(x: 0.25, y: 0.15), CGPoint(x: 0.75, y: 0.88), CGPoint(x: 1, y: 1)],
        red: [CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 1)],
        green: [CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 1)],
        blue: [CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 1)],
    )
    presets["High Contrast B&W"] = blackAndWhite

    return presets
}()

// MARK: - JSON dictionary helpers

private func numberValue(_ value: Any?) -> Double? {
    if let value = value as? Double { return value }
    if let value = value as? CGFloat { return Double(value) }
    if let value = value as? Int { return Double(value) }
    if let value = value as? NSNumber { return value.doubleValue }
    if let value = value as? String { return Double(value) }
    return nil
}

private func intValue(_ value: Any?) -> Int? {
    if let value = value as? Int { return value }
    if let value = value as? Double { return Int(value) }
    if let value = value as? NSNumber { return value.intValue }
    if let value = value as? String { return Int(value) }
    return nil
}

private func boolValue(_ value: Any?) -> Bool? {
    if let value = value as? Bool { return value }
    if let value = value as? NSNumber { return value.boolValue }
    return nil
}

private func stringValue(_ value: Any?) -> String? {
    value as? String
}

private func wheelValues(_ raw: [String: Any], defaults: ColorWheelValues = ColorWheelValues()) -> ColorWheelValues {
    ColorWheelValues(
        r: numberValue(raw["r"]) ?? defaults.r,
        g: numberValue(raw["g"]) ?? defaults.g,
        b: numberValue(raw["b"]) ?? defaults.b,
        y: numberValue(raw["y"]) ?? defaults.y,
    )
}

private func wheelDictionary(_ values: ColorWheelValues) -> [String: Any] {
    ["r": values.r, "g": values.g, "b": values.b, "y": values.y]
}

private func curvePoints(_ value: Any?) -> [CGPoint]? {
    guard let rawPoints = value as? [[String: Any]] else { return nil }
    return rawPoints.map { point in
        CGPoint(x: numberValue(point["x"]) ?? 0, y: numberValue(point["y"]) ?? 0)
    }
}

private func curveSet(_ raw: [String: Any]) -> CurveSet {
    var set = CurveSet.identity
    if let points = curvePoints(raw["rgb"]) { set.rgb = points }
    if let points = curvePoints(raw["red"]) { set.red = points }
    if let points = curvePoints(raw["green"]) { set.green = points }
    if let points = curvePoints(raw["blue"]) { set.blue = points }
    return set
}

private func curveSetDictionary(_ curves: CurveSet) -> [String: Any] {
    func points(_ list: [CGPoint]) -> [[String: Any]] {
        list.map { ["x": $0.x, "y": $0.y] }
    }
    return [
        "rgb": points(curves.rgb),
        "red": points(curves.red),
        "green": points(curves.green),
        "blue": points(curves.blue),
    ]
}

private func cubeInfo(_ raw: [String: Any]) -> ImportedCubeInfo {
    let title = stringValue(raw["title"]) ?? "Imported LUT"
    let size = intValue(raw["size"]) ?? 32
    let weight = numberValue(raw["weight"]) ?? 1.0
    let lines: [[Double]]
    if let rawLines = raw["dataLines"] as? [[Any]] {
        lines = rawLines.compactMap { line in
            guard line.count >= 3,
                let r = numberValue(line[0]),
                let g = numberValue(line[1]),
                let b = numberValue(line[2])
            else { return nil }
            return [r, g, b]
        }
    } else if let rawLines = raw["data"] as? [[Any]] {
        lines = rawLines.compactMap { line in
            guard line.count >= 3,
                let r = numberValue(line[0]),
                let g = numberValue(line[1]),
                let b = numberValue(line[2])
            else { return nil }
            return [r, g, b]
        }
    } else {
        lines = []
    }
    return ImportedCubeInfo(title: title, size: size, dataLines: lines, weight: weight)
}

private func cubeDictionary(_ cube: ImportedCubeInfo) -> [String: Any] {
    [
        "title": cube.title,
        "size": cube.size,
        "dataLines": cube.dataLines,
        "weight": cube.weight,
    ]
}

private func parseParamsDictionary(_ raw: [String: Any]) -> ColorGradingParams {
    var params = createDefaultParams()
    params.exposure = numberValue(raw["exposure"]) ?? params.exposure
    params.brightness = numberValue(raw["brightness"]) ?? params.brightness
    params.contrast = numberValue(raw["contrast"]) ?? params.contrast
    params.contrastPivot = numberValue(raw["contrastPivot"]) ?? params.contrastPivot
    params.gamma = numberValue(raw["gamma"]) ?? params.gamma
    params.saturation = numberValue(raw["saturation"]) ?? params.saturation
    params.vibrance = numberValue(raw["vibrance"]) ?? params.vibrance
    params.temperature = numberValue(raw["temperature"]) ?? params.temperature
    params.tint = numberValue(raw["tint"]) ?? params.tint
    params.hueShift = numberValue(raw["hueShift"]) ?? params.hueShift
    if let lift = raw["lift"] as? [String: Any] { params.lift = wheelValues(lift) }
    if let gammaBal = raw["gammaBal"] as? [String: Any] { params.gammaBal = wheelValues(gammaBal) }
    if let gain = raw["gain"] as? [String: Any] { params.gain = wheelValues(gain) }
    if let offset = raw["offset"] as? [String: Any] { params.offset = wheelValues(offset) }
    if let mixer = raw["channelMixer"] as? [String: Any] {
        var value = ChannelMixer.identity
        if let red = mixer["red"] as? [String: Any] {
            value.red = RGBColor(
                r: numberValue(red["r"]) ?? 1,
                g: numberValue(red["g"]) ?? 0,
                b: numberValue(red["b"]) ?? 0,
            )
        }
        if let green = mixer["green"] as? [String: Any] {
            value.green = RGBColor(
                r: numberValue(green["r"]) ?? 0,
                g: numberValue(green["g"]) ?? 1,
                b: numberValue(green["b"]) ?? 0,
            )
        }
        if let blue = mixer["blue"] as? [String: Any] {
            value.blue = RGBColor(
                r: numberValue(blue["r"]) ?? 0,
                g: numberValue(blue["g"]) ?? 0,
                b: numberValue(blue["b"]) ?? 1,
            )
        }
        params.channelMixer = value
    }
    if let curves = raw["curves"] as? [String: Any] {
        params.curves = curveSet(curves)
    }
    if let cubes = raw["importedCubes"] as? [String: Any] {
        var parsed: [String: ImportedCubeInfo] = [:]
        for (key, value) in cubes {
            if let dict = value as? [String: Any] {
                parsed[key] = cubeInfo(dict)
            }
        }
        if !parsed.isEmpty {
            params.importedCubes = parsed
        }
    }
    params.rendererToneMapping = intValue(raw["rendererToneMapping"])
    params.rendererExposure = numberValue(raw["rendererExposure"])
    return params
}

// MARK: - LUT3DStyle

/// The style definitions for the color grading interface.
///
/// ```js
/// LUT3DStyle.init( nonce );
/// ```
///
/// ```swift
/// LUT3DStyle.initialize(nonce: nonce)
/// ```
@MainActor
public enum LUT3DStyle {
    /// Whether the style was initialized.
    public private(set) static var isInitialized = false
    /// The content security policy nonce passed on first initialization.
    public private(set) static var nonce: String?
    /// The stylesheet text for the color grading interface.
    public static let cssText: String = #"""
        @scope (.lut-container) {

        	:scope {
        		position: relative !important;
        		flex-grow: 1;
        		height: 100%;
        		overflow-y: auto;
        		overflow-x: hidden;
        		padding: 8px;
        		display: flex;
        		flex-direction: column;
        		gap: 8px;
        		box-sizing: border-box;
        		color-scheme: dark;

        		/* Ultra-Subtle Transparent Blueprint / Checkerboard Grid Background */
        		background-color: transparent;
        		background-image:
        			linear-gradient(45deg, rgba(255, 255, 255, 0.008) 25%, transparent 25%),
        			linear-gradient(-45deg, rgba(255, 255, 255, 0.008) 25%, transparent 25%),
        			linear-gradient(45deg, transparent 75%, rgba(255, 255, 255, 0.008) 75%),
        			linear-gradient(-45deg, transparent 75%, rgba(255, 255, 255, 0.008) 75%),
        			linear-gradient(rgba(0, 170, 255, 0.015) 1px, transparent 1px),
        			linear-gradient(90deg, rgba(0, 170, 255, 0.015) 1px, transparent 1px);
        		background-size: 24px 24px, 24px 24px, 24px 24px, 24px 24px, 12px 12px, 12px 12px;
        		background-position: 0 0, 0 12px, 12px -12px, -12px 0px, -1px -1px, -1px -1px;
        	}

        	.lut-toolbar {
        		display: none !important;
        	}

        	/* Ultra-Premium Floating Glass Control Dock inside lut-container */
        	.lut-dock-container {
        		position: absolute !important;
        		top: 12px !important;
        		left: 50% !important;
        		transform: translateX(-50%) !important;
        		display: flex !important;
        		align-items: center !important;
        		justify-content: space-between !important;
        		padding: 6px 14px !important;
        		background: rgba(22, 22, 28, 0.85) !important;
        		backdrop-filter: blur(12px) !important;
        		border: 1px solid rgba(74, 74, 90, 0.4) !important;
        		border-radius: 8px !important;
        		box-shadow: 0 4px 20px rgba(0, 0, 0, 0.4) !important;
        		z-index: 100 !important;
        		gap: 12px !important;
        		user-select: none !important;
        		box-sizing: border-box !important;
        		width: calc(100% - 32px) !important;
        		max-width: 960px !important;
        	}

        	.lut-dock-container.is-compact .lut-dock-label,
        	.lut-dock-container.is-compact .lut-dock-text {
        		display: none !important;
        	}

        	.lut-dock-group {
        		display: flex !important;
        		align-items: center !important;
        		gap: 6px !important;
        		flex-wrap: wrap !important;
        	}

        	.lut-dock-label {
        		font-family: var(--font-family, sans-serif);
        		font-size: 11px;
        		font-weight: 500;
        		color: var(--text-secondary, #9a9aab);
        		white-space: nowrap;
        	}

        	.lut-dock-select {
        		height: 24px;
        		padding: 0 4px;
        		font-family: var(--font-family, sans-serif);
        		font-size: 11px;
        		font-weight: 600;
        		color: var(--text-primary, #e0e0e0);
        		background: transparent !important;
        		border: none !important;
        		outline: none;
        		cursor: pointer;
        		color-scheme: dark;
        		transition: color 0.15s;
        	}

        	.lut-dock-select option,
        	.lut-select option,
        	select option,
        	option {
        		background-color: #1e1e24 !important;
        		color: var(--text-primary, #e0e0e0) !important;
        	}

        	.lut-dock-select:hover {
        		color: var(--color-accent, #00aaff);
        	}

        	.lut-dock-btn {
        		height: 24px;
        		padding: 0 6px;
        		font-family: var(--font-family, sans-serif);
        		font-size: 11px;
        		font-weight: 600;
        		color: var(--text-primary, #e0e0e0);
        		background: transparent !important;
        		border: none !important;
        		outline: none;
        		cursor: pointer;
        		transition: color 0.15s ease, opacity 0.15s ease;
        		display: flex;
        		align-items: center;
        		justify-content: center;
        		gap: 4px;
        		white-space: nowrap;
        	}

        	.lut-dock-btn.lut-dock-icon-btn {
        		width: 20px !important;
        		padding: 0 !important;
        	}

        	.lut-dock-btn:hover {
        		color: var(--color-accent, #00aaff) !important;
        	}

        	.lut-dock-btn:active:not(:has(.lut-context-menu)) {
        		transform: scale(0.95);
        	}

        	.lut-dock-btn.active {
        		color: var(--color-accent, #00aaff) !important;
        		text-shadow: 0 0 8px rgba(0, 170, 255, 0.6);
        	}

        	/* Glass Context Menu Popover */
        	.lut-context-menu {
        		position: absolute;
        		top: calc(100% + 4px);
        		right: 0;
        		background: rgba(22, 22, 28, 0.95);
        		border: 1px solid rgba(74, 74, 90, 0.5);
        		border-radius: 6px;
        		box-shadow: 0 6px 20px rgba(0, 0, 0, 0.5), 0 0 10px rgba(0, 170, 255, 0.2);
        		padding: 4px;
        		display: flex;
        		flex-direction: column;
        		gap: 2px;
        		z-index: 100;
        		min-width: 165px;
        		backdrop-filter: blur(12px);
        		animation: lutMenuFadeIn 0.15s ease-out;
        		text-align: left !important;
        	}

        	.lut-submenu {
        		top: -4px !important;
        		left: calc(100% + 4px) !important;
        		right: auto !important;
        		min-width: 155px !important;
        	}

        	@keyframes lutMenuFadeIn {
        		from { opacity: 0; transform: translateY(-4px); }
        		to { opacity: 1; transform: translateY(0); }
        	}

        	.lut-menu-item {
        		display: flex !important;
        		align-items: center !important;
        		justify-content: flex-start !important;
        		text-align: left !important;
        		gap: 8px;
        		padding: 6px 10px;
        		font-family: var(--font-family, sans-serif);
        		font-size: 11px;
        		font-weight: 500;
        		color: var(--text-primary, #e0e0e0);
        		border-radius: 4px;
        		cursor: pointer;
        		transition: background 0.12s, color 0.12s;
        		white-space: nowrap;
        	}

        	.lut-menu-item span {
        		text-align: left !important;
        	}

        	.lut-menu-item:hover {
        		background: rgba(0, 170, 255, 0.15);
        		color: var(--color-accent, #00aaff);
        	}

        	.lut-menu-item:active:not(:has(.lut-context-menu)) {
        		transform: scale(0.98);
        	}

        	.lut-menu-item svg {
        		color: var(--text-secondary, #9a9aab);
        		transition: color 0.12s;
        		flex-shrink: 0;
        	}

        	.lut-menu-item:hover svg {
        		color: var(--color-accent, #00aaff);
        	}

        	.lut-menu-divider {
        		height: 1px;
        		background: rgba(74, 74, 90, 0.4);
        		margin: 2px 0;
        	}

        	.lut-toolbar-group {
        		display: flex;
        		align-items: center;
        		gap: 6px;
        	}

        	.lut-toolbar-center {
        		position: absolute;
        		left: 50%;
        		top: 50%;
        		transform: translate(-50%, -50%);
        		display: flex;
        		gap: 2px;
        		background: rgba(30, 30, 36, 0.6);
        		padding: 2px;
        		border-radius: 6px;
        		border: 1px solid var(--profiler-border, rgba(74, 74, 90, 0.4));
        	}

        	.lut-toolbar-label {
        		font-size: 11px;
        		color: var(--text-secondary, #9a9aab);
        	}

        	.lut-panel {
        		display: flex;
        		flex-direction: column;
        		justify-content: stretch;
        		align-items: stretch;
        		width: 100%;
        		height: 100%;
        		min-height: 100%;
        		flex-grow: 1;
        		box-sizing: border-box;
        		position: relative;
        	}

        	.lut-container, .lut-cards-row {
        		cursor: grab;
        	}

        	.lut-container.is-panning, .lut-cards-row.is-panning {
        		cursor: grabbing !important;
        		user-select: none !important;
        	}

        	.lut-cards-row {
        		display: flex !important;
        		flex-direction: row !important;
        		justify-content: center !important;
        		align-items: center !important;
        		align-content: center !important;
        		gap: 12px !important;
        		flex-wrap: nowrap !important;
        		overflow-x: auto !important;
        		overflow-y: hidden !important;
        		padding: 50px 32px 10px 32px !important;
        		background: transparent !important;
        		border: none !important;
        		width: 100% !important;
        		height: 100% !important;
        		flex-grow: 1 !important;
        		box-sizing: border-box !important;
        		margin: 0 !important;
        		touch-action: pan-x pan-y !important;
        		-webkit-overflow-scrolling: touch;
        		scrollbar-width: thin;
        		scrollbar-color: var(--profiler-border, rgba(74, 74, 90, 0.6)) transparent;
        	}

        	.lut-cards-row > .lut-card:first-child {
        		margin-left: 24px !important;
        	}

        	.lut-cards-row > .lut-card:last-child {
        		margin-right: 24px !important;
        	}

        	.lut-cards-row::-webkit-scrollbar,
        	.lut-wheels-row::-webkit-scrollbar,
        	.lut-modules-row::-webkit-scrollbar,
        	.lut-container::-webkit-scrollbar {
        		width: 5px;
        		height: 5px;
        	}

        	.lut-cards-row::-webkit-scrollbar-track,
        	.lut-wheels-row::-webkit-scrollbar-track,
        	.lut-modules-row::-webkit-scrollbar-track,
        	.lut-container::-webkit-scrollbar-track {
        		background: rgba(0, 0, 0, 0.2);
        		border-radius: 3px;
        	}

        	.lut-cards-row::-webkit-scrollbar-thumb,
        	.lut-wheels-row::-webkit-scrollbar-thumb,
        	.lut-modules-row::-webkit-scrollbar-thumb,
        	.lut-container::-webkit-scrollbar-thumb {
        		background: var(--profiler-border, rgba(74, 74, 90, 0.6));
        		border-radius: 3px;
        	}

        	.lut-cards-row::-webkit-scrollbar-thumb:hover,
        	.lut-wheels-row::-webkit-scrollbar-thumb:hover,
        	.lut-modules-row::-webkit-scrollbar-thumb:hover,
        	.lut-container::-webkit-scrollbar-thumb:hover {
        		background: var(--color-accent, #00aaff);
        	}

        	.lut-wheels-row, .lut-modules-row {
        		display: flex !important;
        		flex-direction: row !important;
        		justify-content: flex-start !important;
        		align-items: stretch !important;
        		gap: 12px !important;
        		flex-wrap: nowrap !important;
        		overflow-x: auto !important;
        		overflow-y: hidden !important;
        		padding: 6px 4px !important;
        		background: transparent !important;
        		border: none !important;
        		width: 100% !important;
        		box-sizing: border-box !important;
        	}

        	/* Modular Cards - Standard Unified Card Specification */
        	.lut-card, .mini-module-card {
        		display: flex !important;
        		flex-direction: column !important;
        		justify-content: space-between !important;
        		align-items: center !important;
        		background: rgba(30, 30, 36, 0.85) !important;
        		border: 1px solid rgba(74, 74, 90, 0.4) !important;
        		border-radius: 8px !important;
        		padding: 1px 10px 8px 10px !important;
        		width: 175px !important;
        		min-width: 175px !important;
        		max-width: 175px !important;
        		flex-shrink: 0 !important;
        		flex-grow: 0 !important;
        		user-select: none !important;
        		box-sizing: border-box !important;
        		gap: 6px !important;
        		backdrop-filter: blur(8px) !important;
        		transition: opacity 0.2s, border-color 0.25s ease, box-shadow 0.25s ease !important;
        	}

        	/* Subtle Blue Glow when Hovered, Focused or Edited */
        	.lut-card:hover,
        	.lut-card:focus-within,
        	.lut-card.lut-card-active {
        		border-color: rgba(0, 170, 255, 0.6) !important;
        		box-shadow: 0 0 14px rgba(0, 170, 255, 0.3), 0 0 2px rgba(0, 170, 255, 0.6) !important;
        	}

        	.lut-card.curves-card,
        	.lut-card.preview-card {
        		width: 225px !important;
        		min-width: 225px !important;
        		max-width: 225px !important;
        	}

        	/* Renderer (Start Node) & Output (End Node) Cards Glowing Highlights */
        	.lut-card.renderer-card {
        		border: 1px solid rgba(0, 170, 255, 0.6) !important;
        		box-shadow: 0 0 12px rgba(0, 170, 255, 0.25), inset 0 0 8px rgba(0, 170, 255, 0.1) !important;
        	}

        	.lut-card.output-card {
        		border: 1px solid rgba(0, 220, 180, 0.6) !important;
        		box-shadow: 0 0 12px rgba(0, 220, 180, 0.25), inset 0 0 8px rgba(0, 220, 180, 0.1) !important;
        	}

        	.lut-card.renderer-card .lut-card-title {
        		color: #00aaff !important;
        	}

        	.lut-card.output-card .lut-card-title {
        		color: #00dcb4 !important;
        	}

        	.lut-output-info {
        		display: flex;
        		flex-direction: column;
        		gap: 8px;
        		padding: 6px 4px;
        		width: 100%;
        		box-sizing: border-box;
        	}

        	.lut-output-line {
        		display: flex;
        		align-items: center;
        		justify-content: space-between;
        		font-size: 11px;
        		line-height: 16px;
        	}

        	.lut-output-label {
        		color: var(--text-secondary, #9a9aab);
        		font-weight: 500;
        	}

        	.lut-output-val {
        		color: var(--text-primary, #e0e0e0);
        		font-weight: 600;
        	}

        	.lut-output-badge {
        		background: rgba(0, 220, 180, 0.2);
        		border: 1px solid rgba(0, 220, 180, 0.5);
        		color: #00dcb4;
        		padding: 1px 6px;
        		border-radius: 4px;
        		font-size: 10px;
        	}

        	.lut-card-header {
        		display: flex !important;
        		align-items: center !important;
        		justify-content: center !important;
        		position: relative !important;
        		width: calc(100% + 16px) !important;
        		min-height: 28px !important;
        		margin-bottom: 6px !important;
        		padding: 0 20px !important;
        		border-bottom: 1px solid rgba(74, 74, 90, 0.3) !important;
        		box-sizing: border-box !important;
        	}

        	.lut-card-drag-handle {
        		position: absolute !important;
        		left: 4px !important;
        		top: 0px !important;
        		bottom: 0px !important;
        		margin: 0 !important;
        		height: 100% !important;
        		display: flex !important;
        		align-items: center !important;
        		z-index: 5 !important;
        	}

        	.lut-card-remove-btn {
        		position: absolute !important;
        		right: 4px !important;
        		top: 0px !important;
        		bottom: 0px !important;
        		margin: 0 !important;
        		height: 100% !important;
        		display: flex !important;
        		align-items: center !important;
        		justify-content: center !important;
        		background: transparent !important;
        		border: none !important;
        		color: var(--text-secondary, #9a9aab) !important;
        		cursor: pointer !important;
        		padding: 0 !important;
        		width: 18px !important;
        		opacity: 0.6;
        		z-index: 5 !important;
        		transition: color 0.15s, opacity 0.15s !important;
        	}

        	.lut-card-remove-btn:hover {
        		color: var(--color-accent, #00aaff) !important;
        		opacity: 1 !important;
        	}

        	.lut-card-title {
        		display: flex !important;
        		align-items: center !important;
        		justify-content: center !important;
        		width: 100% !important;
        		height: 100% !important;
        		text-align: center !important;
        		font-family: var(--font-family, sans-serif) !important;
        		font-size: 11px !important;
        		font-weight: 600 !important;
        		color: var(--text-primary, #e0e0e0) !important;
        		letter-spacing: 0.3px !important;
        		margin: 0 !important;
        		padding: 0 !important;
        		white-space: nowrap !important;
        		overflow: hidden !important;
        		text-overflow: ellipsis !important;
        	}

        	.lut-card-reset-btn, .lut-container .card-reset-btn {
        		background: transparent !important;
        		border: none !important;
        		color: var(--text-secondary, #9a9aab) !important;
        		cursor: pointer !important;
        		padding: 0 !important;
        		margin: 0 !important;
        		width: 20px !important;
        		height: 100% !important;
        		display: flex !important;
        		align-items: center !important;
        		justify-content: center !important;
        		opacity: 0.6;
        		transition: color 0.15s, opacity 0.15s, transform 0.15s !important;
        	}

        	.lut-card-reset-btn:hover, .lut-container .card-reset-btn:hover {
        		color: var(--color-accent, #00aaff) !important;
        		opacity: 1 !important;
        		transform: scale(1.1);
        	}

        	/* Flow Connector Nodes between Cards */
        	.lut-flow-connector {
        		display: flex;
        		align-items: center;
        		justify-content: center;
        		width: 12px;
        		min-width: 12px;
        		height: 100%;
        		position: relative;
        		flex-shrink: 0;
        		user-select: none;
        		pointer-events: none;
        	}

        	.lut-flow-connector::before {
        		content: '';
        		position: absolute;
        		top: 50%;
        		left: -6px;
        		right: -6px;
        		height: 2px;
        		background: repeating-linear-gradient(90deg, rgba(74, 74, 90, 0.4) 0px, rgba(74, 74, 90, 0.4) 3px, transparent 3px, transparent 6px);
        		transform: translateY(-50%);
        	}

        	@keyframes lutDashMarch {
        		0% { background-position: 0 0; }
        		100% { background-position: 12px 0; }
        	}

        	:scope.is-live-active .lut-flow-connector::before {
        		background: repeating-linear-gradient(90deg, #00aaff 0px, #00aaff 4px, transparent 4px, transparent 8px);
        		background-size: 12px 100%;
        		animation: lutDashMarch 0.5s linear infinite;
        		box-shadow: 0 0 8px rgba(0, 170, 255, 0.6);
        	}

        	/* Drag & Drop Moving Card State */
        	.lut-card {
        		cursor: default;
        		transition: transform 0.15s ease, opacity 0.15s ease;
        	}

        	.lut-card-header {
        		cursor: grab !important;
        	}

        	.lut-card-header:active {
        		cursor: grabbing !important;
        	}

        	.lut-card-nodrag .lut-card-header {
        		cursor: default !important;
        	}

        	.lut-card.lut-card-moving {
        		opacity: 0.2 !important;
        		border: 1px solid var(--color-accent, #00aaff) !important;
        		box-shadow: 0 4px 16px rgba(0, 170, 255, 0.3) !important;
        		z-index: 10;
        	}

        	/* Controls, Inputs & Sliders */
        	.lut-param-box {
        		display: flex;
        		flex-direction: column;
        		gap: 3px;
        		width: 100%;
        	}

        	.lut-param-top {
        		display: flex;
        		justify-content: space-between;
        		align-items: center;
        		width: 100%;
        		gap: 6px;
        	}

        	.lut-param-label {
        		font-family: var(--font-family, sans-serif);
        		font-size: 11px;
        		color: var(--text-secondary, #9a9aab);
        		font-weight: 500;
        		white-space: nowrap;
        		flex-shrink: 0;
        	}

        	.lut-select, .lut-container select, .lut-toolbar select, select {
        		height: 22px;
        		font-family: var(--font-family, sans-serif);
        		font-size: 11px;
        		background: transparent !important;
        		border: none !important;
        		color: var(--text-primary, #e0e0e0);
        		padding: 0 4px;
        		outline: none;
        		cursor: pointer;
        		color-scheme: dark;
        		flex-shrink: 1;
        		min-width: 40px;
        	}

        	.lut-select option,
        	select option {
        		background-color: #1e1e24 !important;
        		color: var(--text-primary, #e0e0e0) !important;
        	}

        	.lut-select-compact {
        		height: 20px;
        		font-size: 10.5px;
        		max-width: 92px;
        		min-width: 40px;
        		padding: 0 2px;
        		flex-shrink: 1;
        	}

        	/* Slider Controls inside Cards */
        	.lut-card input[type="range"].inspector-slider,
        	.lut-container input[type="range"].inspector-slider {
        		-webkit-appearance: none;
        		appearance: none;
        		width: 100%;
        		height: 6px !important;
        		background: rgba(0, 0, 0, 0.4) !important;
        		border-radius: 3px !important;
        		border: 1px solid rgba(74, 74, 90, 0.5) !important;
        		outline: none !important;
        		margin: 6px 0 !important;
        		padding: 0 !important;
        	}

        	.lut-card input[type="range"].inspector-slider::-webkit-slider-thumb,
        	.lut-container input[type="range"].inspector-slider::-webkit-slider-thumb {
        		-webkit-appearance: none;
        		appearance: none;
        		width: 13px !important;
        		height: 13px !important;
        		background: var(--profiler-background, #1e1e24) !important;
        		border: 1.5px solid var(--color-accent, #00aaff) !important;
        		border-radius: 3px !important;
        		cursor: pointer !important;
        		margin-top: -0.5px !important;
        	}

        	.lut-card input[type="range"].inspector-slider::-moz-range-thumb,
        	.lut-container input[type="range"].inspector-slider::-moz-range-thumb {
        		width: 13px !important;
        		height: 13px !important;
        		background: var(--profiler-background, #1e1e24) !important;
        		border: 1.5px solid var(--color-accent, #00aaff) !important;
        		border-radius: 3px !important;
        		cursor: pointer !important;
        	}

        	.lut-card input[type="range"].inspector-slider::-moz-range-track,
        	.lut-container input[type="range"].inspector-slider::-moz-range-track {
        		width: 100%;
        		height: 6px !important;
        		background: rgba(0, 0, 0, 0.4) !important;
        		border-radius: 3px !important;
        		border: 1px solid rgba(74, 74, 90, 0.5) !important;
        	}

        	.lut-num-input {
        		width: 52px;
        		min-width: 36px;
        		flex-shrink: 1;
        		background: transparent;
        		border: none !important;
        		color: var(--text-primary, #e0e0e0);
        		font-family: var(--font-mono, monospace);
        		font-size: 11px;
        		font-weight: 600;
        		text-align: right !important;
        		outline: none;
        		padding: 0 2px;
        		transition: color 0.15s;
        	}

        	.lut-num-input:focus {
        		color: var(--color-accent, #00aaff);
        	}

        	.lut-rgb-input {
        		width: 100%;
        		background: transparent;
        		border: none;
        		color: var(--text-primary, #e0e0e0);
        		font-family: var(--font-mono, monospace);
        		font-size: 10px;
        		font-weight: 600;
        		text-align: center !important;
        		border-radius: 0 !important;
        		outline: none;
        		padding: 2px 2px 2px 0;
        		transition: border-color 0.15s;
        	}

        	.lut-rgb-input:focus {
        		border-bottom-color: var(--color-accent, #00aaff) !important;
        	}

        	.lut-rgb-input-y { border-bottom: 1px solid #aaaaaa; }
        	.lut-rgb-input-r { border-bottom: 1px solid #ff4d4d; }
        	.lut-rgb-input-g { border-bottom: 1px solid #4dff4d; }
        	.lut-rgb-input-b { border-bottom: 1px solid #4d88ff; }

        	.lut-wheel-canvas {
        		width: 110px;
        		height: 110px;
        		cursor: crosshair;
        		touch-action: none;
        		border-radius: 50%;
        		margin-bottom: 5px;
        	}

        	.lut-wheel-inputs-row {
        		display: flex;
        		gap: 3px;
        		width: 100%;
        		margin-top: 4px;
        		justify-content: space-between;
        	}

        	.lut-wheel-input-box {
        		display: flex;
        		flex-direction: column;
        		align-items: center;
        		flex: 1;
        		min-width: 0;
        	}

        	/* Preview Tab UI */
        	.lut-preview-box {
        		background: rgba(30, 30, 36, 0.85);
        		padding: 10px;
        		border-radius: 8px;
        		border: 1px solid rgba(74, 74, 90, 0.4);
        		display: flex;
        		flex-direction: column;
        		gap: 8px;
        		backdrop-filter: blur(8px);
        	}

        	.lut-preview-title {
        		font-size: 11px;
        		font-weight: 700;
        		color: #e0e0e0;
        		border-bottom: 1px solid #2a2a36;
        		padding-bottom: 4px;
        	}

        	.lut-preview-canvas {
        		width: 100%;
        		height: 56px;
        		min-height: 56px;
        		border-radius: 4px;
        		border: 1px solid #2a2a36;
        		background: #000;
        		image-rendering: pixelated;
        	}

        	.lut-btn-group {
        		display: flex;
        		gap: 8px;
        	}

        	/* Vertical Mode Layout */
        	.profiler-panel.position-left .lut-container,
        	.profiler-panel.position-right .lut-container,
        	.lut-container.is-vertical {
        		overflow-y: auto !important;
        		overflow-x: hidden !important;
        	}

        	.profiler-panel.position-left .lut-panel,
        	.profiler-panel.position-right .lut-panel,
        	.lut-panel.is-vertical {
        		height: auto !important;
        		min-height: 100% !important;
        	}

        	.profiler-panel.position-left .lut-cards-row,
        	.profiler-panel.position-right .lut-cards-row,
        	.lut-container.is-vertical .lut-cards-row,
        	.lut-cards-row.is-vertical {
        		flex-direction: column !important;
        		justify-content: flex-start !important;
        		align-items: center !important;
        		overflow-x: hidden !important;
        		overflow-y: auto !important;
        		padding: 56px 12px 24px 12px !important;
        		gap: 12px !important;
        		width: 100% !important;
        		height: 100% !important;
        	}

        	.profiler-panel.position-left .lut-cards-row > .lut-card,
        	.profiler-panel.position-right .lut-cards-row > .lut-card,
        	.lut-container.is-vertical .lut-cards-row > .lut-card,
        	.lut-cards-row.is-vertical > .lut-card {
        		flex-shrink: 0 !important;
        	}

        	.profiler-panel.position-left .lut-cards-row > .lut-card:first-child,
        	.profiler-panel.position-right .lut-cards-row > .lut-card:first-child,
        	.lut-container.is-vertical .lut-cards-row > .lut-card:first-child,
        	.lut-cards-row.is-vertical > .lut-card:first-child {
        		margin-left: 0 !important;
        		margin-top: 0 !important;
        	}

        	.profiler-panel.position-left .lut-cards-row > .lut-card:last-child,
        	.profiler-panel.position-right .lut-cards-row > .lut-card:last-child,
        	.lut-container.is-vertical .lut-cards-row > .lut-card:last-child,
        	.lut-cards-row.is-vertical > .lut-card:last-child {
        		margin-right: 0 !important;
        		margin-bottom: 24px !important;
        	}



        	@keyframes lutDashMarchVertical {
        		0% { background-position: 0 0; }
        		100% { background-position: 0 12px; }
        	}

        	.profiler-panel.position-left .lut-flow-connector,
        	.profiler-panel.position-right .lut-flow-connector,
        	.lut-container.is-vertical .lut-flow-connector,
        	.lut-cards-row.is-vertical .lut-flow-connector {
        		width: 100% !important;
        		min-width: 0 !important;
        		height: 16px !important;
        		min-height: 16px !important;
        		margin: 2px 0 !important;
        	}

        	.profiler-panel.position-left .lut-flow-connector::before,
        	.profiler-panel.position-right .lut-flow-connector::before,
        	.lut-container.is-vertical .lut-flow-connector::before,
        	.lut-cards-row.is-vertical .lut-flow-connector::before {
        		top: -6px !important;
        		bottom: -6px !important;
        		left: 50% !important;
        		right: auto !important;
        		width: 2px !important;
        		height: auto !important;
        		background-image: repeating-linear-gradient(180deg, rgba(74, 74, 90, 0.4) 0px, rgba(74, 74, 90, 0.4) 3px, transparent 3px, transparent 6px) !important;
        		transform: translateX(-50%) !important;
        	}

        	:scope.is-live-active.is-vertical .lut-flow-connector::before,
        	:scope.is-live-active .lut-cards-row.is-vertical .lut-flow-connector::before {
        		background-image: repeating-linear-gradient(180deg, #00aaff 0px, #00aaff 4px, transparent 4px, transparent 8px) !important;
        		background-size: 100% 12px !important;
        		animation: lutDashMarchVertical 0.5s linear infinite !important;
        		box-shadow: 0 0 8px rgba(0, 170, 255, 0.6) !important;
        	}

        	/* Interactive Add Card Connector [+] Button */
        	.lut-flow-connector {
        		pointer-events: auto !important;
        		width: 24px !important;
        		min-width: 24px !important;
        		z-index: 5;
        	}

        	.lut-connector-add-btn {
        		width: 20px;
        		height: 20px;
        		border-radius: 6px;
        		background: rgba(22, 22, 28, 0.95);
        		border: 1px solid rgba(74, 74, 90, 0.7);
        		color: var(--text-secondary, #9a9aab);
        		display: flex;
        		align-items: center;
        		justify-content: center;
        		cursor: pointer;
        		z-index: 6;
        		transition: transform 0.2s cubic-bezier(0.175, 0.885, 0.32, 1.275), background 0.2s, border-color 0.2s, color 0.2s, box-shadow 0.2s;
        		padding: 0;
        		outline: none;
        		user-select: none;
        	}

        	:scope.is-live-active .lut-connector-add-btn {
        		border-color: var(--color-accent, #00aaff);
        		color: var(--color-accent, #00aaff);
        	}

        	.lut-connector-add-btn svg {
        		width: 12px;
        		height: 12px;
        		display: block;
        	}

        	.lut-connector-add-btn:hover {
        		transform: scale(1.15);
        		background: #00aaff !important;
        		border-color: #00aaff !important;
        		color: #ffffff !important;
        		box-shadow: 0 0 6px rgba(0, 170, 255, 0.4);
        	}

        	.lut-connector-add-btn:active {
        		transform: scale(1.05);
        	}

        	/* Header Card Close Button at top-right (where reset button was) */
        	.lut-card-remove-btn {
        		position: absolute !important;
        		right: 4px !important;
        		top: 0px !important;
        		bottom: 0px !important;
        		margin: auto 0 !important;
        		width: 20px !important;
        		height: 100% !important;
        		font-size: 11px !important;
        		line-height: 23px !important;
        		display: flex !important;
        		align-items: center !important;
        		justify-content: center !important;
        		background: transparent !important;
        		border: none !important;
        		color: var(--text-secondary, #9a9aab) !important;
        		cursor: pointer !important;
        		padding: 0 !important;
        		z-index: 5;
        		opacity: 0.6;
        		transition: color 0.15s, opacity 0.15s, transform 0.15s !important;
        	}

        	.lut-card-remove-btn:hover {
        		color: var(--color-accent, #00aaff) !important;
        		opacity: 1 !important;
        		transform: scale(1.1);
        	}

        	/* Add Card Modal Window Overlay */
        	.lut-modal-overlay {
        		position: absolute;
        		top: 0;
        		left: 0;
        		right: 0;
        		bottom: 0;
        		background: rgba(10, 10, 14, 0.75);
        		backdrop-filter: blur(8px);
        		z-index: 1000;
        		display: flex;
        		align-items: center;
        		justify-content: center;
        		animation: lutModalFadeIn 0.2s ease-out;
        		padding: 16px;
        		box-sizing: border-box;
        	}

        	@keyframes lutModalFadeIn {
        		from { opacity: 0; transform: scale(0.97); }
        		to { opacity: 1; transform: scale(1); }
        	}

        	.lut-modal-content {
        		background: rgba(22, 22, 28, 0.95);
        		border: 1px solid rgba(74, 74, 90, 0.6);
        		border-radius: 12px;
        		box-shadow: 0 12px 30px rgba(0, 0, 0, 0.5);
        		width: 480px;
        		max-width: 92%;
        		height: 70% !important;
        		max-height: 70% !important;
        		display: flex;
        		flex-direction: column;
        		gap: 12px;
        		padding: 16px 20px;
        		box-sizing: border-box;
        		backdrop-filter: blur(16px);
        		user-select: none;
        	}

        	.lut-modal-header {
        		display: flex;
        		align-items: center;
        		justify-content: space-between;
        		border-bottom: 1px solid rgba(74, 74, 90, 0.4);
        		padding-bottom: 10px;
        		flex-shrink: 0;
        	}

        	.lut-modal-title {
        		font-family: var(--font-family, sans-serif);
        		font-size: 14px;
        		font-weight: 700;
        		color: var(--text-primary, #ffffff);
        		display: flex;
        		align-items: center;
        		gap: 6px;
        	}

        	.lut-modal-close-btn {
        		background: transparent;
        		border: none;
        		color: var(--text-secondary, #9a9aab);
        		font-size: 16px;
        		cursor: pointer;
        		padding: 4px;
        		border-radius: 4px;
        		transition: color 0.15s, background 0.15s;
        	}

        	.lut-modal-close-btn:hover {
        		color: #ffffff;
        	}

        	.lut-modal-filter-box {
        		display: flex;
        		align-items: center;
        		gap: 8px;
        		background: rgba(30, 30, 38, 0.9);
        		border: 1px solid rgba(74, 74, 90, 0.5);
        		border-radius: 8px;
        		padding: 7px 12px;
        		transition: border-color 0.15s, box-shadow 0.15s;
        		flex-shrink: 0;
        	}

        	.lut-modal-filter-box:focus-within {
        		border-color: #00aaff;
        		box-shadow: 0 0 6px rgba(0, 170, 255, 0.25);
        	}

        	.lut-modal-filter-icon {
        		color: var(--text-secondary, #9a9aab);
        		font-size: 13px;
        		display: flex;
        		align-items: center;
        		justify-content: center;
        		flex-shrink: 0;
        	}

        	.lut-modal-filter-input {
        		background: transparent !important;
        		border: none !important;
        		outline: none !important;
        		color: var(--text-primary, #ffffff) !important;
        		font-family: var(--font-family, sans-serif) !important;
        		font-size: 12px !important;
        		width: 100% !important;
        		padding: 0 !important;
        		margin: 0 !important;
        	}

        	.lut-modal-filter-input::placeholder {
        		color: var(--text-secondary, #6c6c7d) !important;
        	}

        	.lut-modal-grid {
        		display: grid;
        		grid-template-columns: repeat(auto-fill, minmax(120px, 1fr));
        		gap: 10px;
        		overflow-y: auto;
        		padding-right: 4px;
        		flex: 1 !important;
        		min-height: 0 !important;
        		align-content: start;
        		scrollbar-width: thin;
        		scrollbar-color: var(--profiler-border, rgba(74, 74, 90, 0.6)) transparent;
        	}

        	.lut-modal-grid::-webkit-scrollbar {
        		width: 4px;
        		height: 4px;
        	}

        	.lut-modal-grid::-webkit-scrollbar-track {
        		background: rgba(0, 0, 0, 0.2);
        		border-radius: 2px;
        	}

        	.lut-modal-grid::-webkit-scrollbar-thumb {
        		background: var(--profiler-border, rgba(74, 74, 90, 0.6));
        		border-radius: 2px;
        	}

        	.lut-modal-grid::-webkit-scrollbar-thumb:hover {
        		background: var(--color-accent, #00aaff);
        	}

        	.lut-modal-empty-msg {
        		text-align: center;
        		font-family: var(--font-family, sans-serif);
        		font-size: 12px;
        		color: var(--text-secondary, #9a9aab);
        		padding: 24px 12px;
        		grid-column: 1 / -1;
        	}

        	.lut-modal-option {
        		display: flex;
        		flex-direction: column;
        		align-items: center;
        		justify-content: center;
        		text-align: center;
        		gap: 8px;
        		background: rgba(30, 30, 38, 0.85);
        		border: 1px solid transparent;
        		border-radius: 10px;
        		padding: 14px 8px;
        		cursor: pointer;
        		box-sizing: border-box;
        		transition: background 0.15s ease, border-color 0.15s ease, box-shadow 0.15s ease;
        	}

        	.lut-modal-option:hover,
        	.lut-modal-option.is-focused {
        		border-color: var(--color-accent, #00aaff);
        		box-shadow: 0 0 10px rgba(0, 170, 255, 0.2);
        	}

        	.lut-modal-option-icon {
        		width: 28px;
        		height: 28px;
        		background: transparent !important;
        		color: #d0d0dc;
        		display: flex;
        		align-items: center;
        		justify-content: center;
        		flex-shrink: 0;
        		transition: color 0.15s;
        	}

        	.lut-modal-option:hover .lut-modal-option-icon,
        	.lut-modal-option.is-focused .lut-modal-option-icon {
        		color: var(--color-accent, #00aaff);
        	}

        	.lut-modal-option-title {
        		font-family: var(--font-family, sans-serif);
        		font-size: 11px;
        		font-weight: 600;
        		color: var(--text-primary, #e0e0e0);
        		text-align: center;
        		line-height: 1.3;
        		word-break: break-word;
        	}

        }
        """#

    /// Initializes the style once and stores the optional nonce.
    public static func initialize(nonce: String? = nil) {
        if isInitialized { return }
        isInitialized = true
        Self.nonce = nonce
    }
}

// MARK: - ColorWheel

/// A native model for the color balance wheel control.
///
/// ```js
/// const wheel = new ColorWheel( 'Shadows', { r: 0, g: 0, b: 0 }, onChange );
/// ```
///
/// ```swift
/// let wheel = ColorWheel(title: "Shadows", onChange: { values in print(values) })
/// ```
@MainActor
public final class ColorWheel {
    /// The wheel title.
    public let title: String
    /// The current wheel values.
    public var values: ColorWheelValues
    /// The change callback.
    public var onChange: ((ColorWheelValues) -> Void)?
    /// The remove callback.
    public var onRemove: (() -> Void)?

    /// Creates a color wheel model.
    public init(
        title: String,
        initialValues: ColorWheelValues = ColorWheelValues(),
        onChange: ((ColorWheelValues) -> Void)? = nil,
        onRemove: (() -> Void)? = nil,
    ) {
        self.title = title
        self.values = ColorWheelValues(
            r: initialValues.r,
            g: initialValues.g,
            b: initialValues.b,
            y: initialValues.y,
        )
        self.onChange = onChange
        self.onRemove = onRemove
    }

    /// Sets wheel values and updates the optional luminance value.
    public func setValues(_ r: Double, _ g: Double, _ b: Double, _ y: Double? = nil) {
        values.r = r
        values.g = g
        values.b = b
        if let y {
            values.y = y
        }
    }

    /// Computes the wheel handle position from the current values.
    public func handlePosition(width: Double, height: Double? = nil) -> CGPoint {
        let w = width
        let h = height ?? width
        let cx = w / 2
        let cy = h / 2
        let outerR = w / 2 - 2
        let innerR = outerR - 12
        let maxDist = innerR - 6
        let vx = values.r - 0.5 * values.g - 0.5 * values.b
        let vy = 0.866025 * (values.g - values.b)
        let hx = cx + max(-maxDist, min(maxDist, vx * maxDist * 2))
        let hy = cy + max(-maxDist, min(maxDist, vy * maxDist * 2))
        return CGPoint(x: hx, y: hy)
    }

    /// Sets values from a pointer offset relative to the wheel center.
    @discardableResult
    public func setValuesFromPointer(dx: Double, dy: Double, innerRadius: Double) -> ColorWheelValues {
        let dist = sqrt(dx * dx + dy * dy)
        let clampedDist = min(dist, innerRadius)
        let normDist = innerRadius > 0 ? clampedDist / innerRadius : 0
        var angle = atan2(dy, dx)
        if angle < 0 { angle += Double.pi * 2 }
        let magnitude = normDist * 0.5
        let rVal = cos(angle) * magnitude
        let gVal = cos(angle - 2.094395) * magnitude
        let bVal = cos(angle - 4.18879) * magnitude
        setValues(rVal, gVal, bVal)
        onChange?(values)
        return values
    }
}

// MARK: - CurveEditor

/// Options for the curve editor model.
@ThreeMemberwiseInit
public struct CurveEditorOptions {
    /// The initial curves.
    public var curves: CurveSet = CurveSet.identity
    /// The active channel name.
    public var activeChannel: String = "rgb"
    /// The change callback.
    public var onChange: ((CurveSet) -> Void)? = nil
}

/// A native model for the tone curve editor.
///
/// ```js
/// const editor = new CurveEditor( { curves, onChange } );
/// ```
///
/// ```swift
/// let editor = CurveEditor(options: CurveEditorOptions(curves: curves))
/// ```
@MainActor
public final class CurveEditor {
    /// The edited curves.
    public var curves: CurveSet
    /// The active channel name: `rgb`, `red`, `green`, or `blue`.
    public var activeChannel: String
    /// The change callback.
    public var onChange: ((CurveSet) -> Void)?
    /// The selected point index, or -1.
    public var selectedIndex: Int = -1
    /// Whether a point drag is active.
    public var isDragging: Bool = false
    /// The point hit radius.
    public var pointRadius: Double = 4
    private var dragStartSnapshot: CurveSet?

    /// Creates a curve editor model.
    public init(options: CurveEditorOptions = CurveEditorOptions()) {
        self.curves = options.curves
        self.activeChannel = options.activeChannel
        self.onChange = options.onChange
    }

    /// Selects a channel and clears the selection.
    public func setChannel(_ channelId: String) {
        activeChannel = channelId
        selectedIndex = -1
        render()
    }

    /// Replaces curves with copies and clears the selection.
    public func setCurves(_ curves: CurveSet) {
        self.curves = curves
        selectedIndex = -1
        render()
    }

    /// Returns copies of all curves.
    public func getCurves() -> CurveSet {
        curves
    }

    /// Returns the display color for a channel.
    public func getChannelColor(_ channelId: String? = nil) -> String {
        switch channelId ?? activeChannel {
        case "red": return "#ff3344"
        case "green": return "#22dd55"
        case "blue": return "#3388ff"
        default: return "#e0e0e0"
        }
    }

    /// Adds a point to the active channel and selects it.
    @discardableResult
    public func addPoint(x: Double, y: Double) -> Int {
        dragStartSnapshot = curves
        var points = curves[activeChannel]
        points.append(CGPoint(x: max(0, min(1, x)), y: max(0, min(1, y))))
        points.sort { $0.x < $1.x }
        curves[activeChannel] = points
        selectedIndex = points.firstIndex(where: { $0.x == max(0, min(1, x)) && $0.y == max(0, min(1, y)) }) ?? -1
        isDragging = true
        render()
        notifyChange()
        return selectedIndex
    }

    /// Moves the selected point. Endpoints move on the Y axis only.
    public func moveSelectedPoint(x: Double, y: Double) {
        guard selectedIndex >= 0 else { return }
        var points = curves[activeChannel]
        guard selectedIndex < points.count else { return }
        let nx = max(0, min(1, x))
        let ny = max(0, min(1, y))
        if selectedIndex == 0 {
            points[0].y = ny
        } else if selectedIndex == points.count - 1 {
            points[points.count - 1].y = ny
        } else {
            points[selectedIndex].x = nx
            points[selectedIndex].y = ny
            let moved = points[selectedIndex]
            points.sort { $0.x < $1.x }
            selectedIndex = points.firstIndex(where: { $0.x == moved.x && $0.y == moved.y }) ?? -1
        }
        curves[activeChannel] = points
        render()
        notifyChange()
    }

    /// Ends the active drag.
    public func endDrag() {
        isDragging = false
    }

    /// Deletes the selected interior point.
    public func deleteSelectedPoint() {
        var points = curves[activeChannel]
        guard selectedIndex > 0, selectedIndex < points.count - 1 else { return }
        points.remove(at: selectedIndex)
        curves[activeChannel] = points
        selectedIndex = -1
        isDragging = false
        dragStartSnapshot = nil
        render()
        notifyChange()
    }

    /// Restores the curve snapshot captured before the drag.
    public func cancelDrag() {
        if let snapshot = dragStartSnapshot {
            curves = snapshot
            dragStartSnapshot = nil
            selectedIndex = -1
            isDragging = false
            render()
            notifyChange()
        } else if selectedIndex != -1 {
            selectedIndex = -1
            isDragging = false
            render()
        }
    }

    /// Notifies the change callback with copies of the curves.
    public func notifyChange() {
        onChange?(getCurves())
    }

    /// Updates the model render state.
    public func render() {}
}

// MARK: - Module base class

/// The base class for color grading card modules.
///
/// ```js
/// const module = new Module( 'id', 'Name', {} );
/// ```
///
/// ```swift
/// let module = Module(id: "id", name: "Name")
/// ```
@MainActor
open class Module {
    /// The module identifier.
    public let id: String
    /// The display name.
    public let name: String
    /// Whether the module is applied.
    public var enabled: Bool
    /// The change callback.
    public var onChange: ((Module) -> Void)?
    /// The remove callback.
    public var onRemove: ((String) -> Void)?
    /// Whether the card can be reordered.
    public var dragAndDrop: Bool
    /// Raw base parameters for a direct base instance.
    public var rawParams: [String: Any]

    /// Creates a module.
    public init(id: String, name: String, params: [String: Any] = [:]) {
        self.id = id
        self.name = name
        self.enabled = true
        self.dragAndDrop = true
        self.rawParams = params
    }

    /// Applies this module to every RGBA pixel in a Float32 LUT buffer and returns a new buffer.
    open func apply(_ buffer: [CGFloat]) -> [CGFloat] {
        guard enabled else { return buffer }
        var result = buffer
        var i = 0
        while i + 2 < result.count {
            let out = applyPixel(Double(result[i]), Double(result[i + 1]), Double(result[i + 2]))
            result[i] = CGFloat(out.r)
            result[i + 1] = CGFloat(out.g)
            result[i + 2] = CGFloat(out.b)
            i += 4
        }
        return result
    }

    /// Applies this module to every RGBA pixel in a Float32 LUT buffer in place.
    @discardableResult
    open func apply(_ buffer: inout [CGFloat]) -> [CGFloat] {
        guard enabled else { return buffer }
        var i = 0
        while i + 2 < buffer.count {
            let out = applyPixel(Double(buffer[i]), Double(buffer[i + 1]), Double(buffer[i + 2]))
            buffer[i] = CGFloat(out.r)
            buffer[i + 1] = CGFloat(out.g)
            buffer[i + 2] = CGFloat(out.b)
            i += 4
        }
        return buffer
    }

    /// Transforms one RGB color. Subclasses override this method.
    open func applyPixel(_ r: Double, _ g: Double, _ b: Double) -> RGBColor {
        RGBColor(r: r, g: g, b: b)
    }

    /// Transforms one RGB color into a target value.
    open func applyPixel(_ r: Double, _ g: Double, _ b: Double, target: inout RGBColor) {
        target = applyPixel(r, g, b)
    }

    /// Calls the change callback.
    open func onParamChange() {
        onChange?(self)
    }

    /// Resets module parameters. Subclasses override this method.
    open func reset() {
        onParamChange()
    }

    /// Updates the model state after a parameter change.
    open func updateUI() {}

    /// Returns the serialized module identifier and parameters.
    open func toJSON() -> [String: Any] {
        ["id": id, "params": rawParams]
    }

    /// Loads serialized module parameters.
    open func fromJSON(_ json: [String: Any]) {
        if let params = json["params"] as? [String: Any] {
            rawParams = params
            updateUI()
        }
    }
}

// MARK: - Module parameter structs

/// Parameters for ``WhiteBalanceModule``.
@ThreeMemberwiseInit
public struct WhiteBalanceParams: Sendable, Equatable, Codable {
    /// The temperature in the range -100 to 100.
    public var temperature: Double = 0
    /// The tint in the range -100 to 100.
    public var tint: Double = 0
}

/// Parameters for ``ExposureModule``.
@ThreeMemberwiseInit
public struct ExposureParams: Sendable, Equatable, Codable {
    /// The exposure in stops.
    public var exposure: Double = 0
}

/// Parameters for ``ExposureHueModule``.
@ThreeMemberwiseInit
public struct ExposureHueParams: Sendable, Equatable, Codable {
    /// The exposure in stops.
    public var exposure: Double = 0
    /// The brightness offset.
    public var brightness: Double = 0
    /// The hue shift in degrees.
    public var hueShift: Double = 0
}

/// Parameters for ``BrightnessModule``.
@ThreeMemberwiseInit
public struct BrightnessParams: Sendable, Equatable, Codable {
    /// The brightness offset.
    public var brightness: Double = 0
}

/// Parameters for ``HueModule``.
@ThreeMemberwiseInit
public struct HueParams: Sendable, Equatable, Codable {
    /// The hue shift in degrees.
    public var hueShift: Double = 0
}

/// Parameters for ``CurvesModule``.
@ThreeMemberwiseInit
public struct CurvesParams: Sendable, Equatable, Codable {
    /// The tone curves.
    public var curves: CurveSet = CurveSet.identity
}

/// Parameters for ``ContrastModule``.
@ThreeMemberwiseInit
public struct ContrastParams: Sendable, Equatable, Codable {
    /// The contrast scale.
    public var contrast: Double = 1.0
    /// The contrast pivot.
    public var contrastPivot: Double = 0.5
}

/// Parameters for ``SaturationModule``.
@ThreeMemberwiseInit
public struct SaturationParams: Sendable, Equatable, Codable {
    /// The saturation scale.
    public var saturation: Double = 1.0
}

/// Parameters for ``VibranceModule``.
@ThreeMemberwiseInit
public struct VibranceParams: Sendable, Equatable, Codable {
    /// The vibrance amount.
    public var vibrance: Double = 0
}

/// Parameters for ``SatVibranceModule``.
@ThreeMemberwiseInit
public struct SatVibranceParams: Sendable, Equatable, Codable {
    /// The saturation scale.
    public var saturation: Double = 1.0
    /// The vibrance amount.
    public var vibrance: Double = 0
}

/// Parameters for ``ImportedCubeModule``.
@ThreeMemberwiseInit
public struct ImportedCubeParams: Sendable, Equatable, Codable {
    /// The cube title.
    public var title: String = "Imported LUT"
    /// The cube grid size.
    public var size: Int = 32
    /// The RGB samples.
    public var dataLines: [[Double]] = []
    /// The mix weight.
    public var weight: Double = 1.0
}

/// Parameters for ``OutputModule``.
@ThreeMemberwiseInit
public struct OutputParams: Sendable, Equatable, Codable {
    /// The output file name base.
    public var fileName: String = "My Color Grading"
}

/// Parameters for ``RendererModule``.
@ThreeMemberwiseInit
public struct RendererParams: Sendable, Equatable {
    /// The renderer tone mapping operator.
    public var toneMapping: ToneMapping = NoToneMapping
    /// The renderer tone mapping exposure.
    public var exposure: Double = 1.0
}

// MARK: - Modules

/// A white balance module.
///
/// ```js
/// const module = new WhiteBalanceModule( { temperature: 0, tint: 0 }, onChange );
/// ```
///
/// ```swift
/// let module = WhiteBalanceModule(params: WhiteBalanceParams(temperature: 0, tint: 0))
/// ```
@MainActor
public final class WhiteBalanceModule: Module {
    /// The module parameters.
    public var params: WhiteBalanceParams

    /// Creates a white balance module.
    public init(
        params: WhiteBalanceParams = WhiteBalanceParams(),
        onChange: ((Module) -> Void)? = nil,
        onRemove: ((String) -> Void)? = nil,
        id: String = "whiteBalance",
    ) {
        self.params = params
        super.init(id: id, name: "White Balance")
        self.onChange = onChange
        self.onRemove = onRemove
    }

    /// Creates a white balance module from full grading parameters.
    public convenience init(
        params: ColorGradingParams,
        onChange: ((Module) -> Void)? = nil,
        onRemove: ((String) -> Void)? = nil,
        id: String = "whiteBalance",
    ) {
        self.init(
            params: WhiteBalanceParams(temperature: params.temperature, tint: params.tint),
            onChange: onChange,
            onRemove: onRemove,
            id: id,
        )
    }

    public override func applyPixel(_ r: Double, _ g: Double, _ b: Double) -> RGBColor {
        let temperature = params.temperature
        let tint = params.tint
        if temperature == 0 && tint == 0 {
            return RGBColor(r: r, g: g, b: b)
        }
        let temp = temperature / 100
        let t = tint / 100
        return RGBColor(r: r + temp * 0.1, g: g - t * 0.1, b: b - temp * 0.1)
    }

    public override func reset() {
        params.temperature = 0
        params.tint = 0
        updateUI()
        onParamChange()
    }

    public override func toJSON() -> [String: Any] {
        [
            "id": id,
            "params": ["temperature": params.temperature, "tint": params.tint],
        ]
    }

    public override func fromJSON(_ json: [String: Any]) {
        guard let raw = json["params"] as? [String: Any] else { return }
        params.temperature = numberValue(raw["temperature"]) ?? params.temperature
        params.tint = numberValue(raw["tint"]) ?? params.tint
        updateUI()
    }
}

/// An exposure module.
///
/// ```js
/// const module = new ExposureModule( { exposure: 0 }, onChange );
/// ```
///
/// ```swift
/// let module = ExposureModule(params: ExposureParams(exposure: 0))
/// ```
@MainActor
public final class ExposureModule: Module {
    /// The module parameters.
    public var params: ExposureParams

    /// Creates an exposure module.
    public init(
        params: ExposureParams = ExposureParams(),
        onChange: ((Module) -> Void)? = nil,
        onRemove: ((String) -> Void)? = nil,
        id: String = "exposure",
    ) {
        self.params = params
        super.init(id: id, name: "Exposure")
        self.onChange = onChange
        self.onRemove = onRemove
    }

    /// Creates an exposure module from full grading parameters.
    public convenience init(
        params: ColorGradingParams,
        onChange: ((Module) -> Void)? = nil,
        onRemove: ((String) -> Void)? = nil,
        id: String = "exposure",
    ) {
        self.init(params: ExposureParams(exposure: params.exposure), onChange: onChange, onRemove: onRemove, id: id)
    }

    public override func applyPixel(_ r: Double, _ g: Double, _ b: Double) -> RGBColor {
        let exposure = params.exposure
        if exposure == 0 {
            return RGBColor(r: r, g: g, b: b)
        }
        let factor = pow(2, exposure)
        return RGBColor(r: r * factor, g: g * factor, b: b * factor)
    }

    public override func reset() {
        params.exposure = 0
        updateUI()
        onParamChange()
    }

    public override func toJSON() -> [String: Any] {
        ["id": id, "params": ["exposure": params.exposure]]
    }

    public override func fromJSON(_ json: [String: Any]) {
        guard let raw = json["params"] as? [String: Any] else { return }
        params.exposure = numberValue(raw["exposure"]) ?? params.exposure
        updateUI()
    }
}

/// An exposure, brightness, and hue module.
///
/// ```js
/// const module = new ExposureHueModule( { exposure: 0, brightness: 0, hueShift: 0 }, onChange );
/// ```
///
/// ```swift
/// let module = ExposureHueModule(params: ExposureHueParams())
/// ```
@MainActor
public final class ExposureHueModule: Module {
    /// The module parameters.
    public var params: ExposureHueParams

    /// Creates an exposure and hue module.
    public init(
        params: ExposureHueParams = ExposureHueParams(),
        onChange: ((Module) -> Void)? = nil,
        onRemove: ((String) -> Void)? = nil,
        id: String = "exposureHue",
    ) {
        self.params = params
        super.init(id: id, name: "Exposure & Hue")
        self.onChange = onChange
        self.onRemove = onRemove
    }

    /// Creates an exposure and hue module from full grading parameters.
    public convenience init(
        params: ColorGradingParams,
        onChange: ((Module) -> Void)? = nil,
        onRemove: ((String) -> Void)? = nil,
        id: String = "exposureHue",
    ) {
        self.init(
            params: ExposureHueParams(
                exposure: params.exposure,
                brightness: params.brightness,
                hueShift: params.hueShift,
            ),
            onChange: onChange,
            onRemove: onRemove,
            id: id,
        )
    }

    public override func applyPixel(_ r: Double, _ g: Double, _ b: Double) -> RGBColor {
        var cr = r
        var cg = g
        var cb = b
        let exposure = params.exposure
        let brightness = params.brightness
        let hueShift = params.hueShift
        if exposure != 0 {
            let factor = pow(2, exposure)
            cr *= factor
            cg *= factor
            cb *= factor
        }
        if brightness != 0 {
            cr += brightness
            cg += brightness
            cb += brightness
        }
        if hueShift != 0 {
            let hsv = rgbToHsv(max(0, cr), max(0, cg), max(0, cb))
            var h = (hsv.h + hueShift / 360).truncatingRemainder(dividingBy: 1)
            if h < 0 { h += 1 }
            let shifted = hsvToRgb(h, hsv.s, hsv.v)
            cr = shifted.r
            cg = shifted.g
            cb = shifted.b
        }
        return RGBColor(r: cr, g: cg, b: cb)
    }

    public override func reset() {
        params.exposure = 0
        params.brightness = 0
        params.hueShift = 0
        updateUI()
        onParamChange()
    }

    public override func toJSON() -> [String: Any] {
        [
            "id": id,
            "params": [
                "exposure": params.exposure,
                "brightness": params.brightness,
                "hueShift": params.hueShift,
            ],
        ]
    }

    public override func fromJSON(_ json: [String: Any]) {
        guard let raw = json["params"] as? [String: Any] else { return }
        params.exposure = numberValue(raw["exposure"]) ?? params.exposure
        params.brightness = numberValue(raw["brightness"]) ?? params.brightness
        params.hueShift = numberValue(raw["hueShift"]) ?? params.hueShift
        updateUI()
    }
}

/// A brightness module.
///
/// ```js
/// const module = new BrightnessModule( { brightness: 0 }, onChange );
/// ```
///
/// ```swift
/// let module = BrightnessModule(params: BrightnessParams(brightness: 0))
/// ```
@MainActor
public final class BrightnessModule: Module {
    /// The module parameters.
    public var params: BrightnessParams

    /// Creates a brightness module.
    public init(
        params: BrightnessParams = BrightnessParams(),
        onChange: ((Module) -> Void)? = nil,
        onRemove: ((String) -> Void)? = nil,
        id: String = "brightness",
    ) {
        self.params = params
        super.init(id: id, name: "Brightness")
        self.onChange = onChange
        self.onRemove = onRemove
    }

    /// Creates a brightness module from full grading parameters.
    public convenience init(
        params: ColorGradingParams,
        onChange: ((Module) -> Void)? = nil,
        onRemove: ((String) -> Void)? = nil,
        id: String = "brightness",
    ) {
        self.init(
            params: BrightnessParams(brightness: params.brightness),
            onChange: onChange,
            onRemove: onRemove,
            id: id,
        )
    }

    public override func applyPixel(_ r: Double, _ g: Double, _ b: Double) -> RGBColor {
        let brightness = params.brightness
        if brightness == 0 {
            return RGBColor(r: r, g: g, b: b)
        }
        return RGBColor(r: r + brightness, g: g + brightness, b: b + brightness)
    }

    public override func reset() {
        params.brightness = 0
        updateUI()
        onParamChange()
    }

    public override func toJSON() -> [String: Any] {
        ["id": id, "params": ["brightness": params.brightness]]
    }

    public override func fromJSON(_ json: [String: Any]) {
        guard let raw = json["params"] as? [String: Any] else { return }
        params.brightness = numberValue(raw["brightness"]) ?? params.brightness
        updateUI()
    }
}

/// A hue shift module.
///
/// ```js
/// const module = new HueModule( { hueShift: 0 }, onChange );
/// ```
///
/// ```swift
/// let module = HueModule(params: HueParams(hueShift: 0))
/// ```
@MainActor
public final class HueModule: Module {
    /// The module parameters.
    public var params: HueParams

    /// Creates a hue shift module.
    public init(
        params: HueParams = HueParams(),
        onChange: ((Module) -> Void)? = nil,
        onRemove: ((String) -> Void)? = nil,
        id: String = "hue",
    ) {
        self.params = params
        super.init(id: id, name: "Hue Shift")
        self.onChange = onChange
        self.onRemove = onRemove
    }

    /// Creates a hue shift module from full grading parameters.
    public convenience init(
        params: ColorGradingParams,
        onChange: ((Module) -> Void)? = nil,
        onRemove: ((String) -> Void)? = nil,
        id: String = "hue",
    ) {
        self.init(params: HueParams(hueShift: params.hueShift), onChange: onChange, onRemove: onRemove, id: id)
    }

    public override func applyPixel(_ r: Double, _ g: Double, _ b: Double) -> RGBColor {
        let hueShift = params.hueShift
        if hueShift == 0 {
            return RGBColor(r: r, g: g, b: b)
        }
        let hsv = rgbToHsv(max(0, r), max(0, g), max(0, b))
        var h = (hsv.h + hueShift / 360).truncatingRemainder(dividingBy: 1)
        if h < 0 { h += 1 }
        return hsvToRgb(h, hsv.s, hsv.v)
    }

    public override func reset() {
        params.hueShift = 0
        updateUI()
        onParamChange()
    }

    public override func toJSON() -> [String: Any] {
        ["id": id, "params": ["hueShift": params.hueShift]]
    }

    public override func fromJSON(_ json: [String: Any]) {
        guard let raw = json["params"] as? [String: Any] else { return }
        params.hueShift = numberValue(raw["hueShift"]) ?? params.hueShift
        updateUI()
    }
}

/// A color wheel module for lift, gamma balance, gain, and offset.
///
/// ```js
/// const module = new ColorWheelModule( 'lift', 'Shadows', { r: 0, g: 0, b: 0, y: 0 }, onChange );
/// ```
///
/// ```swift
/// let module = ColorWheelModule(mode: "lift", title: "Shadows")
/// ```
@MainActor
public final class ColorWheelModule: Module {
    /// The module parameters.
    public var params: ColorWheelValues
    /// The grading mode: `lift`, `gammaBal`, `gain`, or `offset`.
    public let mode: String
    /// The wheel model.
    public var wheel: ColorWheel!

    /// Creates a color wheel module.
    public init(
        mode: String,
        title: String,
        initialParams: ColorWheelValues = ColorWheelValues(),
        onChange: ((Module) -> Void)? = nil,
        onRemove: ((String) -> Void)? = nil,
        id: String? = nil,
    ) {
        let resolvedId = id ?? mode
        self.params = initialParams
        self.mode = mode
        super.init(id: resolvedId, name: title)
        self.onChange = onChange
        self.onRemove = onRemove
        let wheel = ColorWheel(
            title: title,
            initialValues: initialParams,
            onChange: { [weak self] updated in
                guard let self else { return }
                self.params.r = updated.r
                self.params.g = updated.g
                self.params.b = updated.b
                self.onParamChange()
            },
            onRemove: { [weak self] in
                guard let self else { return }
                self.onRemove?(self.id)
            },
        )
        self.wheel = wheel
    }

    /// Creates a color wheel module from full grading parameters.
    public convenience init(
        mode: String,
        title: String,
        initialParams: ColorGradingParams,
        onChange: ((Module) -> Void)? = nil,
        onRemove: ((String) -> Void)? = nil,
        id: String? = nil,
    ) {
        let values: ColorWheelValues
        switch mode {
        case "lift": values = initialParams.lift
        case "gammaBal": values = initialParams.gammaBal
        case "gain": values = initialParams.gain
        case "offset": values = initialParams.offset
        default: values = ColorWheelValues()
        }
        self.init(mode: mode, title: title, initialParams: values, onChange: onChange, onRemove: onRemove, id: id)
    }

    public override func applyPixel(_ r: Double, _ g: Double, _ b: Double) -> RGBColor {
        let pr = params.r
        let pg = params.g
        let pb = params.b
        let py = params.y

        switch mode {
        case "lift":
            let lr = pr + py
            let lg = pg + py
            let lb = pb + py
            return RGBColor(
                r: r + lr * (1 - max(0, min(1, r))),
                g: g + lg * (1 - max(0, min(1, g))),
                b: b + lb * (1 - max(0, min(1, b))),
            )
        case "gammaBal":
            let gr = pow(2.0, -(pr + py))
            let gg = pow(2.0, -(pg + py))
            let gb = pow(2.0, -(pb + py))
            return RGBColor(
                r: r > 0 ? pow(r, gr) : r,
                g: g > 0 ? pow(g, gg) : g,
                b: b > 0 ? pow(b, gb) : b,
            )
        case "gain":
            let sr = max(0, 1.0 + pr + py)
            let sg = max(0, 1.0 + pg + py)
            let sb = max(0, 1.0 + pb + py)
            return RGBColor(r: r * sr, g: g * sg, b: b * sb)
        case "offset":
            return RGBColor(r: r + pr + py, g: g + pg + py, b: b + pb + py)
        default:
            return RGBColor(r: r, g: g, b: b)
        }
    }

    public override func reset() {
        params.r = 0
        params.g = 0
        params.b = 0
        params.y = 0
        wheel.setValues(0, 0, 0, 0)
        onParamChange()
    }

    public override func updateUI() {
        wheel.setValues(params.r, params.g, params.b, params.y)
    }

    public override func toJSON() -> [String: Any] {
        ["id": id, "params": wheelDictionary(params)]
    }

    public override func fromJSON(_ json: [String: Any]) {
        guard let raw = json["params"] as? [String: Any] else { return }
        params = wheelValues(raw, defaults: params)
        updateUI()
    }
}

/// A tone curves module.
///
/// ```js
/// const module = new CurvesModule( { curves: CurveDefaults }, onChange );
/// ```
///
/// ```swift
/// let module = CurvesModule(params: CurvesParams(curves: .identity))
/// ```
@MainActor
public final class CurvesModule: Module {
    /// The module parameters.
    public var params: CurvesParams
    /// The curve editor model.
    public var curveEditor: CurveEditor!

    /// Creates a curves module.
    public init(
        params: CurvesParams = CurvesParams(),
        onChange: ((Module) -> Void)? = nil,
        onRemove: ((String) -> Void)? = nil,
        id: String = "curves",
    ) {
        self.params = params
        super.init(id: id, name: "Curves")
        self.onChange = onChange
        self.onRemove = onRemove
        let editor = CurveEditor(
            options: CurveEditorOptions(
                curves: params.curves,
                onChange: { [weak self] updated in
                    guard let self else { return }
                    self.params.curves = updated
                    self.onParamChange()
                },
            )
        )
        self.curveEditor = editor
    }

    /// Creates a curves module from a curve set.
    public convenience init(
        params: CurveSet,
        onChange: ((Module) -> Void)? = nil,
        onRemove: ((String) -> Void)? = nil,
        id: String = "curves",
    ) {
        self.init(params: CurvesParams(curves: params), onChange: onChange, onRemove: onRemove, id: id)
    }

    /// Creates a curves module from full grading parameters.
    public convenience init(
        params: ColorGradingParams,
        onChange: ((Module) -> Void)? = nil,
        onRemove: ((String) -> Void)? = nil,
        id: String = "curves",
    ) {
        self.init(params: CurvesParams(curves: params.curves), onChange: onChange, onRemove: onRemove, id: id)
    }

    public override func applyPixel(_ r: Double, _ g: Double, _ b: Double) -> RGBColor {
        var cr = max(0, min(1, r))
        var cg = max(0, min(1, g))
        var cb = max(0, min(1, b))
        let curves = params.curves
        if !curves.rgb.isEmpty {
            cr = evaluateSpline(cr, curves.rgb)
            cg = evaluateSpline(cg, curves.rgb)
            cb = evaluateSpline(cb, curves.rgb)
        }
        if !curves.red.isEmpty { cr = evaluateSpline(cr, curves.red) }
        if !curves.green.isEmpty { cg = evaluateSpline(cg, curves.green) }
        if !curves.blue.isEmpty { cb = evaluateSpline(cb, curves.blue) }
        return RGBColor(r: max(0, min(1, cr)), g: max(0, min(1, cg)), b: max(0, min(1, cb)))
    }

    public override func reset() {
        let defaults = CurveSet.identity
        params.curves = defaults
        curveEditor.setCurves(defaults)
        onParamChange()
    }

    public override func updateUI() {
        curveEditor.setCurves(params.curves)
    }

    public override func toJSON() -> [String: Any] {
        ["id": id, "params": ["curves": curveSetDictionary(params.curves)]]
    }

    public override func fromJSON(_ json: [String: Any]) {
        guard let raw = json["params"] as? [String: Any] else { return }
        if let rawCurves = raw["curves"] as? [String: Any] {
            params.curves = curveSet(rawCurves)
        } else {
            params.curves = curveSet(raw)
        }
        updateUI()
    }
}

/// A contrast and pivot module.
///
/// ```js
/// const module = new ContrastModule( { contrast: 1, contrastPivot: 0.5 }, onChange );
/// ```
///
/// ```swift
/// let module = ContrastModule(params: ContrastParams(contrast: 1, contrastPivot: 0.5))
/// ```
@MainActor
public final class ContrastModule: Module {
    /// The module parameters.
    public var params: ContrastParams

    /// Creates a contrast module.
    public init(
        params: ContrastParams = ContrastParams(),
        onChange: ((Module) -> Void)? = nil,
        onRemove: ((String) -> Void)? = nil,
        id: String = "contrast",
    ) {
        self.params = params
        super.init(id: id, name: "Contrast & Pivot")
        self.onChange = onChange
        self.onRemove = onRemove
    }

    /// Creates a contrast module from full grading parameters.
    public convenience init(
        params: ColorGradingParams,
        onChange: ((Module) -> Void)? = nil,
        onRemove: ((String) -> Void)? = nil,
        id: String = "contrast",
    ) {
        self.init(
            params: ContrastParams(contrast: params.contrast, contrastPivot: params.contrastPivot),
            onChange: onChange,
            onRemove: onRemove,
            id: id,
        )
    }

    public override func applyPixel(_ r: Double, _ g: Double, _ b: Double) -> RGBColor {
        let contrast = params.contrast
        if contrast == 1.0 {
            return RGBColor(r: r, g: g, b: b)
        }
        let pivot = params.contrastPivot
        return RGBColor(
            r: pivot + (r - pivot) * contrast,
            g: pivot + (g - pivot) * contrast,
            b: pivot + (b - pivot) * contrast,
        )
    }

    public override func reset() {
        params.contrast = 1.0
        params.contrastPivot = 0.5
        updateUI()
        onParamChange()
    }

    public override func toJSON() -> [String: Any] {
        [
            "id": id,
            "params": ["contrast": params.contrast, "contrastPivot": params.contrastPivot],
        ]
    }

    public override func fromJSON(_ json: [String: Any]) {
        guard let raw = json["params"] as? [String: Any] else { return }
        params.contrast = numberValue(raw["contrast"]) ?? params.contrast
        params.contrastPivot = numberValue(raw["contrastPivot"]) ?? params.contrastPivot
        updateUI()
    }
}

/// A saturation module.
///
/// ```js
/// const module = new SaturationModule( { saturation: 1 }, onChange );
/// ```
///
/// ```swift
/// let module = SaturationModule(params: SaturationParams(saturation: 1))
/// ```
@MainActor
public final class SaturationModule: Module {
    /// The module parameters.
    public var params: SaturationParams

    /// Creates a saturation module.
    public init(
        params: SaturationParams = SaturationParams(),
        onChange: ((Module) -> Void)? = nil,
        onRemove: ((String) -> Void)? = nil,
        id: String = "saturation",
    ) {
        self.params = params
        super.init(id: id, name: "Saturation")
        self.onChange = onChange
        self.onRemove = onRemove
    }

    /// Creates a saturation module from full grading parameters.
    public convenience init(
        params: ColorGradingParams,
        onChange: ((Module) -> Void)? = nil,
        onRemove: ((String) -> Void)? = nil,
        id: String = "saturation",
    ) {
        self.init(
            params: SaturationParams(saturation: params.saturation),
            onChange: onChange,
            onRemove: onRemove,
            id: id,
        )
    }

    public override func applyPixel(_ r: Double, _ g: Double, _ b: Double) -> RGBColor {
        let saturation = params.saturation
        if saturation == 1.0 {
            return RGBColor(r: r, g: g, b: b)
        }
        let hsv = rgbToHsv(max(0, r), max(0, g), max(0, b))
        var s = hsv.s * saturation
        s = max(0, min(1, s))
        let v = max(0, min(1, hsv.v))
        return hsvToRgb(hsv.h, s, v)
    }

    public override func reset() {
        params.saturation = 1.0
        updateUI()
        onParamChange()
    }

    public override func toJSON() -> [String: Any] {
        ["id": id, "params": ["saturation": params.saturation]]
    }

    public override func fromJSON(_ json: [String: Any]) {
        guard let raw = json["params"] as? [String: Any] else { return }
        params.saturation = numberValue(raw["saturation"]) ?? params.saturation
        updateUI()
    }
}

/// A vibrance module.
///
/// ```js
/// const module = new VibranceModule( { vibrance: 0 }, onChange );
/// ```
///
/// ```swift
/// let module = VibranceModule(params: VibranceParams(vibrance: 0))
/// ```
@MainActor
public final class VibranceModule: Module {
    /// The module parameters.
    public var params: VibranceParams

    /// Creates a vibrance module.
    public init(
        params: VibranceParams = VibranceParams(),
        onChange: ((Module) -> Void)? = nil,
        onRemove: ((String) -> Void)? = nil,
        id: String = "vibrance",
    ) {
        self.params = params
        super.init(id: id, name: "Vibrance")
        self.onChange = onChange
        self.onRemove = onRemove
    }

    /// Creates a vibrance module from full grading parameters.
    public convenience init(
        params: ColorGradingParams,
        onChange: ((Module) -> Void)? = nil,
        onRemove: ((String) -> Void)? = nil,
        id: String = "vibrance",
    ) {
        self.init(params: VibranceParams(vibrance: params.vibrance), onChange: onChange, onRemove: onRemove, id: id)
    }

    public override func applyPixel(_ r: Double, _ g: Double, _ b: Double) -> RGBColor {
        let vibrance = params.vibrance
        if vibrance == 0 {
            return RGBColor(r: r, g: g, b: b)
        }
        let hsv = rgbToHsv(max(0, r), max(0, g), max(0, b))
        let origS = hsv.s
        var s = origS + (vibrance > 0 ? (1 - origS) : origS) * vibrance * 0.5
        s = max(0, min(1, s))
        let v = max(0, min(1, hsv.v))
        return hsvToRgb(hsv.h, s, v)
    }

    public override func reset() {
        params.vibrance = 0
        updateUI()
        onParamChange()
    }

    public override func toJSON() -> [String: Any] {
        ["id": id, "params": ["vibrance": params.vibrance]]
    }

    public override func fromJSON(_ json: [String: Any]) {
        guard let raw = json["params"] as? [String: Any] else { return }
        params.vibrance = numberValue(raw["vibrance"]) ?? params.vibrance
        updateUI()
    }
}

/// A combined saturation and vibrance module.
///
/// ```js
/// const module = new SatVibranceModule( { saturation: 1, vibrance: 0 }, onChange );
/// ```
///
/// ```swift
/// let module = SatVibranceModule(params: SatVibranceParams())
/// ```
@MainActor
public final class SatVibranceModule: Module {
    /// The module parameters.
    public var params: SatVibranceParams

    /// Creates a saturation and vibrance module.
    public init(
        params: SatVibranceParams = SatVibranceParams(),
        onChange: ((Module) -> Void)? = nil,
        onRemove: ((String) -> Void)? = nil,
        id: String = "satVibrance",
    ) {
        self.params = params
        super.init(id: id, name: "Sat & Vibrance")
        self.onChange = onChange
        self.onRemove = onRemove
    }

    /// Creates a saturation and vibrance module from full grading parameters.
    public convenience init(
        params: ColorGradingParams,
        onChange: ((Module) -> Void)? = nil,
        onRemove: ((String) -> Void)? = nil,
        id: String = "satVibrance",
    ) {
        self.init(
            params: SatVibranceParams(saturation: params.saturation, vibrance: params.vibrance),
            onChange: onChange,
            onRemove: onRemove,
            id: id,
        )
    }

    public override func applyPixel(_ r: Double, _ g: Double, _ b: Double) -> RGBColor {
        let saturation = params.saturation
        let vibrance = params.vibrance
        if saturation == 1.0 && vibrance == 0 {
            return RGBColor(r: r, g: g, b: b)
        }
        let hsv = rgbToHsv(max(0, r), max(0, g), max(0, b))
        var s = hsv.s
        if saturation != 1.0 {
            s *= saturation
        }
        if vibrance != 0 {
            s += (vibrance > 0 ? (1 - s) : s) * vibrance * 0.5
        }
        s = max(0, min(1, s))
        let v = max(0, min(1, hsv.v))
        return hsvToRgb(hsv.h, s, v)
    }

    public override func reset() {
        params.saturation = 1.0
        params.vibrance = 0
        updateUI()
        onParamChange()
    }

    public override func toJSON() -> [String: Any] {
        [
            "id": id,
            "params": ["saturation": params.saturation, "vibrance": params.vibrance],
        ]
    }

    public override func fromJSON(_ json: [String: Any]) {
        guard let raw = json["params"] as? [String: Any] else { return }
        params.saturation = numberValue(raw["saturation"]) ?? params.saturation
        params.vibrance = numberValue(raw["vibrance"]) ?? params.vibrance
        updateUI()
    }
}

/// An imported 3D LUT cube module.
///
/// ```js
/// const module = new ImportedCubeModule( 'importedCube_1', cubeInfo, onChange );
/// ```
///
/// ```swift
/// let module = ImportedCubeModule(id: "importedCube_1", cubeInfo: cube)
/// ```
@MainActor
public final class ImportedCubeModule: Module {
    /// The module parameters.
    public var params: ImportedCubeParams

    /// Creates an imported cube module.
    public init(
        id: String,
        cubeInfo: ImportedCubeInfo = ImportedCubeInfo(),
        onChange: ((Module) -> Void)? = nil,
        onRemove: ((String) -> Void)? = nil,
    ) {
        let resolvedTitle = cubeInfo.title.isEmpty ? "Imported LUT" : cubeInfo.title
        self.params = ImportedCubeParams(
            title: resolvedTitle,
            size: cubeInfo.size,
            dataLines: cubeInfo.dataLines,
            weight: cubeInfo.weight,
        )
        super.init(id: id, name: resolvedTitle)
        self.onChange = onChange
        self.onRemove = onRemove
    }

    public override func applyPixel(_ r: Double, _ g: Double, _ b: Double) -> RGBColor {
        if params.dataLines.isEmpty {
            return RGBColor(r: r, g: g, b: b)
        }
        let sampled = sample3DLUT(r, g, b, params.size, params.dataLines)
        let weight = params.weight
        return RGBColor(
            r: r * (1 - weight) + sampled.r * weight,
            g: g * (1 - weight) + sampled.g * weight,
            b: b * (1 - weight) + sampled.b * weight,
        )
    }

    public override func reset() {
        params.weight = 1.0
        updateUI()
        onParamChange()
    }

    public override func toJSON() -> [String: Any] {
        [
            "id": id,
            "params": [
                "title": params.title,
                "size": params.size,
                "dataLines": params.dataLines,
                "weight": params.weight,
            ],
        ]
    }

    public override func fromJSON(_ json: [String: Any]) {
        guard let raw = json["params"] as? [String: Any] else { return }
        params.title = stringValue(raw["title"]) ?? params.title
        params.size = intValue(raw["size"]) ?? params.size
        params.weight = numberValue(raw["weight"]) ?? params.weight
        if raw["dataLines"] != nil || raw["data"] != nil {
            params.dataLines = cubeInfo(raw).dataLines
        }
        updateUI()
    }
}

/// An output file name module.
///
/// ```js
/// const module = new OutputModule( { fileName: 'My Color Grading' }, onChange );
/// ```
///
/// ```swift
/// let module = OutputModule(params: OutputParams(fileName: "My Color Grading"))
/// ```
@MainActor
public final class OutputModule: Module {
    /// The module parameters.
    public var params: OutputParams

    /// Creates an output module.
    public init(
        params: OutputParams = OutputParams(),
        onChange: ((Module) -> Void)? = nil,
    ) {
        var resolved = params
        if resolved.fileName.isEmpty {
            resolved.fileName = "My Color Grading"
        }
        self.params = resolved
        super.init(id: "output", name: "Output")
        self.dragAndDrop = false
        self.onChange = onChange
    }

    /// Updates the file name and notifies the change callback.
    public func setFileName(_ fileName: String) {
        params.fileName = fileName.isEmpty ? "LUT3D" : fileName
        onParamChange()
    }

    public override func applyPixel(_ r: Double, _ g: Double, _ b: Double) -> RGBColor {
        RGBColor(r: r, g: g, b: b)
    }

    public override func reset() {
        params.fileName = "My Color Grading"
        updateUI()
        onParamChange()
    }

    public override func toJSON() -> [String: Any] {
        ["id": id, "params": ["fileName": params.fileName]]
    }

    public override func fromJSON(_ json: [String: Any]) {
        if let raw = json["params"] as? [String: Any] {
            params.fileName = stringValue(raw["fileName"]) ?? params.fileName
        }
        updateUI()
    }
}

/// A renderer tone mapping module.
///
/// ```js
/// const module = new RendererModule( { toneMapping: NoToneMapping, exposure: 1 }, onChange );
/// ```
///
/// ```swift
/// let module = RendererModule(params: RendererParams(toneMapping: NoToneMapping, exposure: 1))
/// ```
@MainActor
public final class RendererModule: Module {
    /// The module parameters.
    public var params: RendererParams
    /// The default tone mapping restored by ``reset()``.
    public var defaultToneMapping: ToneMapping
    /// The default exposure restored by ``reset()``.
    public var defaultExposure: Double
    /// The renderer change callback.
    public var onRendererChange: ((RendererModule) -> Void)?

    /// Creates a renderer module.
    public init(
        params: RendererParams = RendererParams(),
        onChange: ((Module) -> Void)? = nil,
        onRendererChange: ((RendererModule) -> Void)? = nil,
    ) {
        let initialToneMapping = params.toneMapping
        let initialExposure = params.exposure
        self.params = RendererParams(toneMapping: initialToneMapping, exposure: initialExposure)
        self.defaultToneMapping = initialToneMapping
        self.defaultExposure = initialExposure
        super.init(id: "renderer", name: "Renderer")
        self.dragAndDrop = false
        self.onChange = onChange
        self.onRendererChange = onRendererChange
    }

    public override func applyPixel(_ r: Double, _ g: Double, _ b: Double) -> RGBColor {
        RGBColor(r: r, g: g, b: b)
    }

    public override func reset() {
        params.toneMapping = defaultToneMapping
        params.exposure = defaultExposure
        updateUI()
        onRendererChange?(self)
    }

    public override func toJSON() -> [String: Any] {
        [
            "id": id,
            "params": [
                "toneMapping": params.toneMapping.rawValue,
                "exposure": params.exposure,
            ],
        ]
    }

    public override func fromJSON(_ json: [String: Any]) {
        if let raw = json["params"] as? [String: Any] {
            if let rawToneMapping = intValue(raw["toneMapping"]),
                let toneMapping = ToneMapping(rawValue: rawToneMapping)
            {
                params.toneMapping = toneMapping
            }
            params.exposure = numberValue(raw["exposure"]) ?? params.exposure
        }
        updateUI()
        onRendererChange?(self)
    }
}

// MARK: - ColorGrading

/// Options for the color grading extension model.
@ThreeMemberwiseInit
public struct ColorGradingOptions: Sendable {
    /// An optional content security policy nonce.
    public var nonce: String? = nil
    /// Whether the tab can detach.
    public var allowDetach: Bool = true
    /// Whether the tab appears in the profiler button.
    public var builtin: Bool = false
    /// An optional icon string.
    public var icon: String? = nil
}

/// The default module pipeline order.
public let DEFAULT_PIPELINE_ORDER: [String] = [
    "renderer",
    "whiteBalance",
    "lift",
    "gammaBal",
    "gain",
    "offset",
    "curves",
    "saturation",
    "vibrance",
    "output",
]

/// A native model for the color grading inspector extension.
///
/// ```js
/// const grading = new ColorGrading( { nonce } );
/// const data = grading.generate3DLUTData( 32 );
/// ```
///
/// ```swift
/// let grading = ColorGrading()
/// let data = grading.generate3DLUTData(size: 32)
/// ```
@MainActor
public final class ColorGrading {
    /// The extension name.
    public let name = "Color Grading"
    /// The extension identifier.
    public let id = "color-grading"
    /// The current grading parameters.
    public var params: ColorGradingParams
    /// The LUT grid size.
    public var lutSize: Int
    /// Whether real-time scene grading is enabled.
    public var sceneGradingEnabled: Bool
    /// The selected renderer tone mapping.
    public var selectedToneMapping: ToneMapping
    /// The active tab name.
    public var activeTab: String
    /// The modules keyed by identifier.
    public var modulesMap: [String: Module]
    /// The module pipeline order.
    public var pipelineOrder: [String]
    /// Whether the tab is active.
    public var isActive: Bool
    /// Whether the tab is visible.
    public var isVisible: Bool
    /// Whether the tab can detach.
    public var allowDetach: Bool
    /// Whether the tab appears in the profiler button.
    public var builtin: Bool
    /// An optional icon string.
    public var icon: String?
    /// The change callback.
    public var onChange: ((ColorGrading) -> Void)?
    /// The renderer change callback.
    public var onRendererChange: ((RendererModule) -> Void)?
    /// The scene grading state callback.
    public var onSceneGradingChange: ((Bool) -> Void)?
    /// The LUT update callback with the buffer and grid size.
    public var onLUTUpdate: (([CGFloat], Int) -> Void)?
    /// Whether parameter changes save state.
    public var autoSave: Bool
    /// The last generated LUT buffer.
    public var lastLUTData: [CGFloat]?
    /// Whether the LUT needs a new generation.
    public var lutNeedsUpdate: Bool
    private var isLoading = false

    /// Creates a color grading model with default modules.
    public init(options: ColorGradingOptions = ColorGradingOptions()) {
        self.params = createDefaultParams()
        self.lutSize = 32
        self.sceneGradingEnabled = false
        self.selectedToneMapping = NoToneMapping
        self.activeTab = "wheels"
        self.modulesMap = [:]
        self.pipelineOrder = DEFAULT_PIPELINE_ORDER
        self.isActive = false
        self.isVisible = true
        self.allowDetach = options.allowDetach
        self.builtin = options.builtin
        self.icon = options.icon
        self.autoSave = true
        self.lastLUTData = nil
        self.lutNeedsUpdate = true

        LUT3DStyle.initialize(nonce: options.nonce)
        buildDefaultModules()
    }

    private func buildDefaultModules() {
        let rendererComp = RendererModule(
            params: RendererParams(toneMapping: selectedToneMapping, exposure: 1.0),
            onChange: { [weak self] _ in self?.onParameterChange() },
            onRendererChange: { [weak self] comp in
                guard let self else { return }
                self.selectedToneMapping = comp.params.toneMapping
                if self.sceneGradingEnabled {
                    self.applyLiveGrading()
                }
                self.onRendererChange?(comp)
                self.save()
            },
        )
        let wbComp = WhiteBalanceModule(
            params: WhiteBalanceParams(temperature: params.temperature, tint: params.tint),
            onChange: { [weak self] _ in self?.onParameterChange() },
            onRemove: { [weak self] _ in self?.removeCard("whiteBalance") },
        )
        let liftComp = ColorWheelModule(
            mode: "lift",
            title: "Shadows",
            initialParams: params.lift,
            onChange: { [weak self] _ in self?.onParameterChange() },
            onRemove: { [weak self] _ in self?.removeCard("lift") },
        )
        let gammaComp = ColorWheelModule(
            mode: "gammaBal",
            title: "Midtones",
            initialParams: params.gammaBal,
            onChange: { [weak self] _ in self?.onParameterChange() },
            onRemove: { [weak self] _ in self?.removeCard("gammaBal") },
        )
        let gainComp = ColorWheelModule(
            mode: "gain",
            title: "Highlights",
            initialParams: params.gain,
            onChange: { [weak self] _ in self?.onParameterChange() },
            onRemove: { [weak self] _ in self?.removeCard("gain") },
        )
        let offsetComp = ColorWheelModule(
            mode: "offset",
            title: "Offset",
            initialParams: params.offset,
            onChange: { [weak self] _ in self?.onParameterChange() },
            onRemove: { [weak self] _ in self?.removeCard("offset") },
        )
        let curvesComp = CurvesModule(
            params: CurvesParams(curves: params.curves),
            onChange: { [weak self] _ in self?.onParameterChange() },
            onRemove: { [weak self] _ in self?.removeCard("curves") },
        )
        let satComp = SaturationModule(
            params: SaturationParams(saturation: params.saturation),
            onChange: { [weak self] _ in self?.onParameterChange() },
            onRemove: { [weak self] _ in self?.removeCard("saturation") },
        )
        let vibranceComp = VibranceModule(
            params: VibranceParams(vibrance: params.vibrance),
            onChange: { [weak self] _ in self?.onParameterChange() },
            onRemove: { [weak self] _ in self?.removeCard("vibrance") },
        )
        let outputComp = OutputModule(
            params: OutputParams(),
            onChange: { [weak self] _ in self?.onParameterChange() },
        )

        modulesMap = [
            "renderer": rendererComp,
            "whiteBalance": wbComp,
            "lift": liftComp,
            "gammaBal": gammaComp,
            "gain": gainComp,
            "offset": offsetComp,
            "curves": curvesComp,
            "saturation": satComp,
            "vibrance": vibranceComp,
            "output": outputComp,
        ]
        pipelineOrder = DEFAULT_PIPELINE_ORDER
    }

    private func syncParamsFromModules() {
        if let wb = modulesMap["whiteBalance"] as? WhiteBalanceModule {
            params.temperature = wb.params.temperature
            params.tint = wb.params.tint
        }
        if let lift = modulesMap["lift"] as? ColorWheelModule { params.lift = lift.params }
        if let gamma = modulesMap["gammaBal"] as? ColorWheelModule { params.gammaBal = gamma.params }
        if let gain = modulesMap["gain"] as? ColorWheelModule { params.gain = gain.params }
        if let offset = modulesMap["offset"] as? ColorWheelModule { params.offset = offset.params }
        if let exposure = modulesMap["exposure"] as? ExposureModule {
            params.exposure = exposure.params.exposure
        }
        if let exposureHue = modulesMap["exposureHue"] as? ExposureHueModule {
            params.exposure = exposureHue.params.exposure
            params.brightness = exposureHue.params.brightness
            params.hueShift = exposureHue.params.hueShift
        }
        if let brightness = modulesMap["brightness"] as? BrightnessModule {
            params.brightness = brightness.params.brightness
        }
        if let hue = modulesMap["hue"] as? HueModule {
            params.hueShift = hue.params.hueShift
        }
        if let curves = modulesMap["curves"] as? CurvesModule {
            params.curves = curves.params.curves
        }
        if let contrast = modulesMap["contrast"] as? ContrastModule {
            params.contrast = contrast.params.contrast
            params.contrastPivot = contrast.params.contrastPivot
        }
        if let saturation = modulesMap["saturation"] as? SaturationModule {
            params.saturation = saturation.params.saturation
        }
        if let vibrance = modulesMap["vibrance"] as? VibranceModule {
            params.vibrance = vibrance.params.vibrance
        }
        if let satVib = modulesMap["satVibrance"] as? SatVibranceModule {
            params.saturation = satVib.params.saturation
            params.vibrance = satVib.params.vibrance
        }
        var cubes: [String: ImportedCubeInfo] = [:]
        for (id, module) in modulesMap where id.hasPrefix("importedCube_") {
            if let cube = module as? ImportedCubeModule {
                cubes[id] = ImportedCubeInfo(
                    title: cube.params.title,
                    size: cube.params.size,
                    dataLines: cube.params.dataLines,
                    weight: cube.params.weight,
                )
            }
        }
        if !cubes.isEmpty {
            params.importedCubes = cubes
        } else {
            params.importedCubes = nil
        }
    }

    /// Marks the LUT dirty, synchronizes parameters, applies live grading, and saves state.
    public func onParameterChange() {
        lutNeedsUpdate = true
        syncParamsFromModules()
        if sceneGradingEnabled {
            applyLiveGrading()
        }
        if !isLoading {
            save()
            onChange?(self)
        }
    }

    /// Saves the serialized model with the inspector storage helpers.
    public func save() {
        guard autoSave else { return }
        setItem(name, serialize())
    }

    /// Generates the RGBA Float32 LUT buffer from the active module pipeline.
    public func generate3DLUTData(size: Int? = nil, buffer: [CGFloat]? = nil) -> [CGFloat] {
        let targetSize = size ?? lutSize
        let expected = targetSize * targetSize * targetSize * 4
        var data: [CGFloat]
        if let buffer, buffer.count == expected {
            data = buffer
        } else {
            data = [CGFloat](repeating: 0, count: expected)
        }

        let activeModules = pipelineOrder.compactMap { modulesMap[$0] }.filter { $0.enabled }
        let norm = 1.0 / Double(targetSize - 1)
        var idx = 0

        for b in 0..<targetSize {
            for g in 0..<targetSize {
                for r in 0..<targetSize {
                    var pixel = RGBColor(
                        r: Double(r) * norm,
                        g: Double(g) * norm,
                        b: Double(b) * norm,
                    )
                    for module in activeModules {
                        pixel = module.applyPixel(pixel.r, pixel.g, pixel.b)
                    }
                    data[idx] = CGFloat(max(0, min(1, pixel.r)))
                    data[idx + 1] = CGFloat(max(0, min(1, pixel.g)))
                    data[idx + 2] = CGFloat(max(0, min(1, pixel.b)))
                    data[idx + 3] = 1.0
                    idx += 4
                }
            }
        }

        return data
    }

    /// Generates the RGBA Float32 LUT buffer with a positional size.
    public func generate3DLUTData(_ size: Int, buffer: [CGFloat]? = nil) -> [CGFloat] {
        generate3DLUTData(size: size, buffer: buffer)
    }

    /// Returns the output file name base.
    public func exportFileName(defaultBase: String = "My Color Grading") -> String {
        if let output = modulesMap["output"] as? OutputModule, !output.params.fileName.isEmpty {
            return output.params.fileName
        }
        return defaultBase
    }

    /// Exports the current pipeline as Adobe .CUBE text.
    public func exportCubeString(size: Int? = nil, title: String? = nil) -> String {
        let targetSize = size ?? lutSize
        let buffer = generate3DLUTData(size: targetSize)
        return exportCubeFormat(buffer, size: targetSize, title: title ?? exportFileName())
    }

    /// Exports the current pipeline as a 2D LUT image.
    public func exportLUTImage(size: Int? = nil) -> CGImage? {
        let targetSize = size ?? lutSize
        let buffer = generate3DLUTData(size: targetSize)
        return exportLUTCanvas(buffer, size: targetSize)
    }

    private func makeModule(type: String, initialParams: [String: Any], customId: String?) -> Module? {
        let modId = customId ?? "\(type)_\(Int(Date().timeIntervalSince1970 * 1000))_\(Int.random(in: 0..<1000))"
        let onParam: (Module) -> Void = { [weak self] _ in self?.onParameterChange() }
        let onRemove: (String) -> Void = { [weak self] removeId in self?.removeCard(removeId) }

        switch type {
        case "whiteBalance":
            let p = WhiteBalanceParams(
                temperature: numberValue(initialParams["temperature"]) ?? 0,
                tint: numberValue(initialParams["tint"]) ?? 0,
            )
            return WhiteBalanceModule(params: p, onChange: onParam, onRemove: onRemove, id: modId)
        case "exposure", "exposureHue":
            let p = ExposureParams(exposure: numberValue(initialParams["exposure"]) ?? 0)
            return ExposureModule(params: p, onChange: onParam, onRemove: onRemove, id: modId)
        case "brightness":
            let p = BrightnessParams(brightness: numberValue(initialParams["brightness"]) ?? 0)
            return BrightnessModule(params: p, onChange: onParam, onRemove: onRemove, id: modId)
        case "hue":
            let p = HueParams(hueShift: numberValue(initialParams["hueShift"]) ?? 0)
            return HueModule(params: p, onChange: onParam, onRemove: onRemove, id: modId)
        case "lift":
            return ColorWheelModule(
                mode: "lift",
                title: "Shadows",
                initialParams: wheelValues(initialParams),
                onChange: onParam,
                onRemove: onRemove,
                id: modId,
            )
        case "gammaBal":
            return ColorWheelModule(
                mode: "gammaBal",
                title: "Midtones",
                initialParams: wheelValues(initialParams),
                onChange: onParam,
                onRemove: onRemove,
                id: modId,
            )
        case "gain":
            return ColorWheelModule(
                mode: "gain",
                title: "Highlights",
                initialParams: wheelValues(initialParams),
                onChange: onParam,
                onRemove: onRemove,
                id: modId,
            )
        case "offset":
            return ColorWheelModule(
                mode: "offset",
                title: "Offset",
                initialParams: wheelValues(initialParams),
                onChange: onParam,
                onRemove: onRemove,
                id: modId,
            )
        case "curves":
            let curves: CurveSet
            if let raw = initialParams["curves"] as? [String: Any] {
                curves = curveSet(raw)
            } else if initialParams["rgb"] != nil || initialParams["red"] != nil || initialParams["green"] != nil
                || initialParams["blue"] != nil
            {
                curves = curveSet(initialParams)
            } else {
                curves = .identity
            }
            return CurvesModule(
                params: CurvesParams(curves: curves),
                onChange: onParam,
                onRemove: onRemove,
                id: modId,
            )
        case "contrast":
            let p = ContrastParams(
                contrast: numberValue(initialParams["contrast"]) ?? 1.0,
                contrastPivot: numberValue(initialParams["contrastPivot"]) ?? 0.5,
            )
            return ContrastModule(params: p, onChange: onParam, onRemove: onRemove, id: modId)
        case "saturation":
            let p = SaturationParams(saturation: numberValue(initialParams["saturation"]) ?? 1.0)
            return SaturationModule(params: p, onChange: onParam, onRemove: onRemove, id: modId)
        case "vibrance", "satVibrance":
            let p = VibranceParams(vibrance: numberValue(initialParams["vibrance"]) ?? 0)
            return VibranceModule(params: p, onChange: onParam, onRemove: onRemove, id: modId)
        default:
            return nil
        }
    }

    /// Adds a card module at a pipeline index.
    @discardableResult
    public func addCard(
        type: String,
        insertIndex: Int? = nil,
        initialParams: [String: Any] = [:],
        customId: String? = nil,
    ) -> Module? {
        guard let module = makeModule(type: type, initialParams: initialParams, customId: customId) else {
            return nil
        }
        modulesMap[module.id] = module
        let targetIndex = max(0, min(pipelineOrder.count, insertIndex ?? pipelineOrder.count))
        pipelineOrder.insert(module.id, at: targetIndex)
        onParameterChange()
        return module
    }

    /// Removes a card module.
    public func removeCard(_ modId: String) {
        modulesMap.removeValue(forKey: modId)
        if let index = pipelineOrder.firstIndex(of: modId) {
            pipelineOrder.remove(at: index)
        }
        onParameterChange()
    }

    private func applyParamsToModule(_ modId: String, params raw: [String: Any]) {
        guard let comp = modulesMap[modId] else { return }
        switch modId {
        case "whiteBalance":
            comp.fromJSON([
                "params": [
                    "temperature": numberValue(raw["temperature"]) ?? 0,
                    "tint": numberValue(raw["tint"]) ?? 0,
                ]
            ])
        case "exposure":
            comp.fromJSON(["params": ["exposure": numberValue(raw["exposure"]) ?? 0]])
        case "brightness":
            comp.fromJSON(["params": ["brightness": numberValue(raw["brightness"]) ?? 0]])
        case "hue":
            comp.fromJSON(["params": ["hueShift": numberValue(raw["hueShift"]) ?? 0]])
        case "lift":
            if let value = raw["lift"] as? [String: Any] {
                comp.fromJSON(["params": value])
            } else {
                comp.reset()
            }
        case "gammaBal":
            if let value = raw["gammaBal"] as? [String: Any] {
                comp.fromJSON(["params": value])
            } else {
                comp.reset()
            }
        case "gain":
            if let value = raw["gain"] as? [String: Any] {
                comp.fromJSON(["params": value])
            } else {
                comp.reset()
            }
        case "offset":
            if let value = raw["offset"] as? [String: Any] {
                comp.fromJSON(["params": value])
            } else {
                comp.reset()
            }
        case "curves":
            if let value = raw["curves"] as? [String: Any] {
                comp.fromJSON(["params": ["curves": value]])
            } else {
                comp.reset()
            }
        case "contrast":
            comp.fromJSON([
                "params": [
                    "contrast": numberValue(raw["contrast"]) ?? 1.0,
                    "contrastPivot": numberValue(raw["contrastPivot"]) ?? 0.5,
                ]
            ])
        case "saturation":
            comp.fromJSON(["params": ["saturation": numberValue(raw["saturation"]) ?? 1.0]])
        case "vibrance":
            comp.fromJSON(["params": ["vibrance": numberValue(raw["vibrance"]) ?? 0]])
        default:
            break
        }
    }

    private func isCurvesActive(_ raw: [String: Any]) -> Bool {
        guard let curves = raw["curves"] as? [String: Any],
            let rgb = curvePoints(curves["rgb"])
        else {
            return false
        }
        if rgb.count > 2 { return true }
        if rgb.contains(where: { $0.x != $0.y }) { return true }
        if let red = curvePoints(curves["red"]), red.contains(where: { $0.x != $0.y }) { return true }
        if let blue = curvePoints(curves["blue"]), blue.contains(where: { $0.x != $0.y }) { return true }
        return false
    }

    /// Loads serialized grading data.
    public func load(_ data: [String: Any]) {
        isLoading = true
        defer {
            isLoading = false
            onParameterChange()
        }

        let paramsRaw: [String: Any]?
        if let value = data["params"] as? [String: Any] {
            paramsRaw = value
        } else if data["temperature"] != nil || data["contrast"] != nil || data["curves"] != nil {
            paramsRaw = data
        } else {
            paramsRaw = nil
        }

        if let size = intValue(data["lutSize"]) {
            lutSize = size
        }
        if let rawToneMapping = intValue(data["selectedToneMapping"]),
            let toneMapping = ToneMapping(rawValue: rawToneMapping)
        {
            selectedToneMapping = toneMapping
            if let renderer = modulesMap["renderer"] as? RendererModule {
                renderer.fromJSON(["params": ["toneMapping": rawToneMapping]])
            }
        }
        if let order = data["pipelineOrder"] as? [String], !order.isEmpty {
            pipelineOrder = order
        }

        if let modulesRaw = data["modules"] as? [String: Any] {
            let savedOrder = pipelineOrder
            let keys = Array(modulesMap.keys)
            for id in keys where id != "renderer" && id != "output" && !savedOrder.contains(id) {
                modulesMap.removeValue(forKey: id)
            }
            for (id, value) in modulesRaw {
                guard let mData = value as? [String: Any] else { continue }
                let mParams = mData["params"] as? [String: Any] ?? [:]
                if id == "renderer" {
                    if let renderer = modulesMap["renderer"] {
                        renderer.fromJSON(["params": mParams])
                    }
                } else if let existing = modulesMap[id] {
                    existing.fromJSON(["params": mParams])
                } else if (mData["type"] as? String) == "importedCube" {
                    let comp = ImportedCubeModule(
                        id: id,
                        cubeInfo: cubeInfo(mParams),
                        onChange: { [weak self] _ in self?.onParameterChange() },
                        onRemove: { [weak self] removeId in self?.removeCard(removeId) },
                    )
                    modulesMap[id] = comp
                } else {
                    let targetType = (mData["mode"] as? String) ?? (mData["type"] as? String) ?? "whiteBalance"
                    if let module = makeModule(type: targetType, initialParams: mParams, customId: id) {
                        modulesMap[id] = module
                    }
                }
                if let comp = modulesMap[id] {
                    comp.enabled = boolValue(mData["enabled"]) ?? true
                }
            }
            pipelineOrder = savedOrder
        } else if let paramsRaw {
            let isWBActive =
                ((numberValue(paramsRaw["temperature"]) ?? 0) != 0) || ((numberValue(paramsRaw["tint"]) ?? 0) != 0)
            let isExpActive = (numberValue(paramsRaw["exposure"]) ?? 0) != 0
            let isBrightActive = (numberValue(paramsRaw["brightness"]) ?? 0) != 0
            let isHueActive = (numberValue(paramsRaw["hueShift"]) ?? 0) != 0

            let lift = paramsRaw["lift"] as? [String: Any]
            let isLiftActive =
                lift != nil
                && ((numberValue(lift?["r"]) ?? 0) != 0 || (numberValue(lift?["g"]) ?? 0) != 0
                    || (numberValue(lift?["b"]) ?? 0) != 0)
            let gammaBal = paramsRaw["gammaBal"] as? [String: Any]
            let isGammaActive =
                gammaBal != nil
                && ((numberValue(gammaBal?["r"]) ?? 0) != 0 || (numberValue(gammaBal?["g"]) ?? 0) != 0
                    || (numberValue(gammaBal?["b"]) ?? 0) != 0)
            let gain = paramsRaw["gain"] as? [String: Any]
            let isGainActive =
                gain != nil
                && ((numberValue(gain?["r"]) ?? 0) != 0 || (numberValue(gain?["g"]) ?? 0) != 0
                    || (numberValue(gain?["b"]) ?? 0) != 0)
            let offset = paramsRaw["offset"] as? [String: Any]
            let isOffsetActive =
                offset != nil
                && ((numberValue(offset?["r"]) ?? 0) != 0 || (numberValue(offset?["g"]) ?? 0) != 0
                    || (numberValue(offset?["b"]) ?? 0) != 0)
            let isCurves = isCurvesActive(paramsRaw)
            let isContrastActive = (numberValue(paramsRaw["contrast"]) ?? 1.0) != 1.0
            let isSatActive = (numberValue(paramsRaw["saturation"]) ?? 1.0) != 1.0
            let isVibActive = (numberValue(paramsRaw["vibrance"]) ?? 0) != 0

            let isAllNeutral =
                !isWBActive && !isExpActive && !isBrightActive && !isHueActive && !isLiftActive && !isGammaActive
                && !isGainActive && !isOffsetActive && !isCurves && !isContrastActive && !isSatActive && !isVibActive

            var targetOrder: [String]
            if isAllNeutral {
                targetOrder = DEFAULT_PIPELINE_ORDER
            } else {
                targetOrder = ["renderer"]
                if isWBActive { targetOrder.append("whiteBalance") }
                if isExpActive { targetOrder.append("exposure") }
                if isBrightActive { targetOrder.append("brightness") }
                if isHueActive { targetOrder.append("hue") }
                if isLiftActive { targetOrder.append("lift") }
                if isGammaActive { targetOrder.append("gammaBal") }
                if isGainActive { targetOrder.append("gain") }
                if isOffsetActive { targetOrder.append("offset") }
                if isCurves { targetOrder.append("curves") }
                if isContrastActive { targetOrder.append("contrast") }
                if isSatActive { targetOrder.append("saturation") }
                if isVibActive { targetOrder.append("vibrance") }
                targetOrder.append("output")
            }

            for id in Array(modulesMap.keys) where id != "renderer" && id != "output" && !targetOrder.contains(id) {
                modulesMap.removeValue(forKey: id)
            }

            for modId in targetOrder {
                if modId == "renderer" {
                    if let rendererComp = modulesMap["renderer"] as? RendererModule,
                        paramsRaw["rendererToneMapping"] != nil || paramsRaw["rendererExposure"] != nil
                    {
                        let toneMapping =
                            intValue(paramsRaw["rendererToneMapping"]) ?? rendererComp.params.toneMapping.rawValue
                        let exposure = numberValue(paramsRaw["rendererExposure"]) ?? rendererComp.params.exposure
                        rendererComp.fromJSON(["params": ["toneMapping": toneMapping, "exposure": exposure]])
                    }
                } else if modulesMap[modId] != nil {
                    applyParamsToModule(modId, params: paramsRaw)
                } else if let module = makeModule(type: modId, initialParams: paramsRaw, customId: modId) {
                    modulesMap[modId] = module
                }
            }
            pipelineOrder = targetOrder

            if let imported = paramsRaw["importedCubes"] as? [String: Any] {
                for (modId, value) in imported {
                    guard let cubeRaw = value as? [String: Any] else { continue }
                    if let comp = modulesMap[modId] {
                        comp.fromJSON(["params": cubeRaw])
                    } else {
                        let comp = ImportedCubeModule(
                            id: modId,
                            cubeInfo: cubeInfo(cubeRaw),
                            onChange: { [weak self] _ in self?.onParameterChange() },
                            onRemove: { [weak self] removeId in self?.removeCard(removeId) },
                        )
                        modulesMap[modId] = comp
                    }
                }
            }
        }

        syncParamsFromModules()
    }

    /// Loads serialized grading data from JSON text.
    public func load(_ jsonString: String) {
        guard let data = jsonString.data(using: .utf8),
            let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else {
            return
        }
        load(json)
    }

    private func moduleParamsJSON(_ module: Module) -> [String: Any] {
        if let m = module as? WhiteBalanceModule {
            return ["temperature": m.params.temperature, "tint": m.params.tint]
        }
        if let m = module as? ExposureModule {
            return ["exposure": m.params.exposure]
        }
        if let m = module as? ExposureHueModule {
            return ["exposure": m.params.exposure, "brightness": m.params.brightness, "hueShift": m.params.hueShift]
        }
        if let m = module as? BrightnessModule {
            return ["brightness": m.params.brightness]
        }
        if let m = module as? HueModule {
            return ["hueShift": m.params.hueShift]
        }
        if let m = module as? ColorWheelModule {
            return wheelDictionary(m.params)
        }
        if let m = module as? CurvesModule {
            return ["curves": curveSetDictionary(m.params.curves)]
        }
        if let m = module as? ContrastModule {
            return ["contrast": m.params.contrast, "contrastPivot": m.params.contrastPivot]
        }
        if let m = module as? SaturationModule {
            return ["saturation": m.params.saturation]
        }
        if let m = module as? VibranceModule {
            return ["vibrance": m.params.vibrance]
        }
        if let m = module as? SatVibranceModule {
            return ["saturation": m.params.saturation, "vibrance": m.params.vibrance]
        }
        if let m = module as? ImportedCubeModule {
            return cubeDictionary(
                ImportedCubeInfo(
                    title: m.params.title,
                    size: m.params.size,
                    dataLines: m.params.dataLines,
                    weight: m.params.weight,
                )
            )
        }
        if let m = module as? OutputModule {
            return ["fileName": m.params.fileName]
        }
        if let m = module as? RendererModule {
            return ["toneMapping": m.params.toneMapping.rawValue, "exposure": m.params.exposure]
        }
        return module.rawParams
    }

    /// Serializes the model to the Three.js JSON dictionary layout.
    public func toJSON() -> [String: Any] {
        var paramsOut: [String: Any] = [:]
        var modulesData: [String: Any] = [:]

        for (id, comp) in modulesMap {
            var modType = "whiteBalance"
            var mode: String? = nil

            if let cw = comp as? ColorWheelModule {
                modType = "colorWheel"
                mode = cw.mode
            } else if id.hasPrefix("importedCube_") {
                modType = "importedCube"
            } else if id.hasPrefix("whiteBalance") {
                modType = "whiteBalance"
            } else if id.hasPrefix("exposure") {
                modType = "exposure"
            } else if id.hasPrefix("brightness") {
                modType = "brightness"
            } else if id.hasPrefix("hue") {
                modType = "hue"
            } else if id.hasPrefix("curves") {
                modType = "curves"
            } else if id.hasPrefix("contrast") {
                modType = "contrast"
            } else if id.hasPrefix("saturation") {
                modType = "saturation"
            } else if id.hasPrefix("vibrance") {
                modType = "vibrance"
            } else if id == "renderer" {
                modType = "renderer"
            } else if id == "output" {
                modType = "output"
            }

            let paramJSON = moduleParamsJSON(comp)
            modulesData[id] = [
                "type": modType,
                "mode": mode ?? NSNull(),
                "enabled": comp.enabled,
                "params": paramJSON,
            ]

            if id == "lift" || id == "gammaBal" || id == "gain" || id == "offset" {
                if let cw = comp as? ColorWheelModule {
                    paramsOut[id] = wheelDictionary(cw.params)
                }
            } else if id == "curves" {
                if let curves = comp as? CurvesModule {
                    paramsOut["curves"] = curveSetDictionary(curves.params.curves)
                }
            } else if id.hasPrefix("importedCube_") {
                var cubes = paramsOut["importedCubes"] as? [String: Any] ?? [:]
                cubes[id] = paramJSON
                paramsOut["importedCubes"] = cubes
            } else if id != "renderer" && !id.contains("_") {
                for (key, value) in paramJSON {
                    paramsOut[key] = value
                }
            }
        }

        return [
            "version": 2,
            "lutSize": lutSize,
            "selectedToneMapping": selectedToneMapping.rawValue,
            "pipelineOrder": pipelineOrder,
            "modules": modulesData,
            "params": paramsOut,
        ]
    }

    /// Returns the serialized model.
    public func serialize() -> [String: Any] {
        toJSON()
    }

    /// Loads serialized data.
    public func deserialize(_ data: [String: Any]) {
        load(data)
    }

    /// Loads serialized JSON text.
    public func deserialize(_ jsonString: String) {
        load(jsonString)
    }

    /// Resets the pipeline, modules, and parameters to neutral defaults.
    public func reset() {
        pipelineOrder = DEFAULT_PIPELINE_ORDER
        for id in Array(modulesMap.keys) where !DEFAULT_PIPELINE_ORDER.contains(id) {
            modulesMap.removeValue(forKey: id)
        }
        for module in modulesMap.values {
            module.reset()
        }
        if let neutral = LUT_PRESETS["Neutral (Default)"] {
            load([
                "params": [
                    "exposure": neutral.exposure,
                    "brightness": neutral.brightness,
                    "contrast": neutral.contrast,
                    "contrastPivot": neutral.contrastPivot,
                    "gamma": neutral.gamma,
                    "saturation": neutral.saturation,
                    "vibrance": neutral.vibrance,
                    "temperature": neutral.temperature,
                    "tint": neutral.tint,
                    "hueShift": neutral.hueShift,
                    "lift": wheelDictionary(neutral.lift),
                    "gammaBal": wheelDictionary(neutral.gammaBal),
                    "gain": wheelDictionary(neutral.gain),
                    "offset": wheelDictionary(neutral.offset),
                    "curves": curveSetDictionary(neutral.curves),
                ]
            ])
        }
    }

    /// Sets the active state of the extension.
    public func setActive(_ isActive: Bool) {
        self.isActive = isActive
    }

    /// Enables or disables real-time scene grading.
    public func setSceneGradingEnabled(_ enabled: Bool) {
        sceneGradingEnabled = enabled
        if enabled {
            lutNeedsUpdate = true
            applyLiveGrading()
        }
        onSceneGradingChange?(enabled)
        save()
    }

    /// Toggles real-time scene grading.
    public func toggleSceneGrading() {
        setSceneGradingEnabled(!sceneGradingEnabled)
    }

    /// Regenerates the LUT buffer for live grading.
    public func applyLiveGrading() {
        guard sceneGradingEnabled else { return }
        let data = generate3DLUTData(size: lutSize)
        lastLUTData = data
        lutNeedsUpdate = false
        onLUTUpdate?(data, lutSize)
    }

    /// Releases module state and callbacks.
    public func dispose() {
        if sceneGradingEnabled {
            setSceneGradingEnabled(false)
        }
        modulesMap.removeAll()
        lastLUTData = nil
        onChange = nil
        onRendererChange = nil
        onSceneGradingChange = nil
        onLUTUpdate = nil
    }
}
