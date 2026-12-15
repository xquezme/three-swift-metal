import CoreGraphics
import Foundation
import ThreeCore
import ThreeCurves
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath

@ThreeMemberwiseInit

/// The parsed result of an SVG document.
///
/// `paths` contains one `ShapePath` per drawable element with its color, style,
/// and transform stored in `userData`. `xml` contains the source XML text; a
/// live DOM is not exposed.
///
/// ```js
/// const loader = new SVGLoader();
/// const data = await loader.loadAsync( 'data/svgSample.svg' );
/// const paths = data.paths;
/// ```
///
/// ```swift
/// let loader = SVGLoader()
/// let data = try await loader.loadAsync("data/svgSample.svg") as? SVGResult
/// let paths = data?.paths ?? []
/// ```
@MainActor
public struct SVGResult {
    /// The shape paths extracted from drawable SVG elements.
    @ThreeInit(default: [])
    public let paths: [ShapePath]
    /// The SVG source XML text.
    @ThreeInit(default: "")
    public let xml: String
}

/// Loads SVG documents into `ShapePath` arrays, colors, and styles.
///
/// Supported elements are `path`, `rect`, `polygon`, `polyline`, `circle`,
/// `ellipse`, `line`, `g`, `defs`, `use`, and `style`. Path commands, basic
/// CSS class/id rules, presentation attributes, inline styles, and SVG
/// transforms are applied. Gradient fills, filters, and embedded images are not
/// supported.
///
/// ```js
/// const loader = new SVGLoader();
/// const data = await loader.loadAsync( 'data/svgSample.svg' );
///
/// const paths = data.paths;
/// const group = new THREE.Group();
/// for ( let i = 0; i < paths.length; i ++ ) {
///   const shapes = SVGLoader.createShapes( paths[ i ] );
///   const geometry = new THREE.ShapeGeometry( shapes );
///   group.add( new THREE.Mesh( geometry, new THREE.MeshBasicMaterial() ) );
/// }
/// scene.add( group );
/// ```
///
/// ```swift
/// let loader = SVGLoader()
/// let data = try await loader.loadAsync("data/svgSample.svg") as? SVGResult
/// let group = Group()
/// for path in data?.paths ?? [] {
///     let shapes = SVGLoader.createShapes(path)
///     let geometry = ShapeGeometry(shapes)
///     group.add(Mesh(geometry, MeshBasicMaterial()))
/// }
/// scene.add(group)
/// ```
@MainActor
open class SVGLoader: Loader {
    /// Default dots per inch used for unit conversions.
    public var defaultDPI: CGFloat = 90
    /// Default unit used when an attribute has no unit suffix.
    public var defaultUnit: String = "px"

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// A stroke style describing line width, color, joins, caps, and miter limit.
    @ThreeMemberwiseInit
    public struct StrokeStyle: Sendable, Equatable {
        @ThreeInit(default: "#000")
        public var strokeColor: String
        @ThreeInit(default: 1)
        public var strokeWidth: CGFloat
        @ThreeInit(default: "miter")
        public var strokeLineJoin: String
        @ThreeInit(default: "butt")
        public var strokeLineCap: String
        @ThreeInit(default: 4)
        public var strokeMiterLimit: CGFloat
    }

    private struct SVGStyle {
        var fill: String = "#000"
        var fillOpacity: CGFloat = 1
        var fillRule: String?
        var opacity: CGFloat?
        var stroke: String?
        var strokeOpacity: CGFloat = 1
        var strokeWidth: CGFloat = 1
        var strokeLineJoin: String = "miter"
        var strokeLineCap: String = "butt"
        var strokeMiterLimit: CGFloat = 4
        var visibility: String?

        func dictionary() -> [String: Any] {
            var result: [String: Any] = [
                "fill": fill,
                "fillOpacity": fillOpacity,
                "strokeOpacity": strokeOpacity,
                "strokeWidth": strokeWidth,
                "strokeLineJoin": strokeLineJoin,
                "strokeLineCap": strokeLineCap,
                "strokeMiterLimit": strokeMiterLimit,
            ]
            if let fillRule { result["fillRule"] = fillRule }
            if let opacity { result["opacity"] = opacity }
            if let stroke { result["stroke"] = stroke }
            if let visibility { result["visibility"] = visibility }
            return result
        }
    }

    /// Starts loading an SVG file from the given URL.
    ///
    /// ```js
    /// loader.load( 'image.svg', ( data ) => console.log( data.paths ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("image.svg") { data in
    ///     print(data.paths.count)
    /// }
    /// ```
    public func load(
        _ url: String,
        _ onLoad: ((SVGResult) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        startLoad(url, onLoad: onLoad, onProgress: onProgress, onError: onError)
    }

    open override func load(
        _ url: String,
        _ onLoad: ((Any) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        startLoad(
            url,
            onLoad: onLoad.map { callback in { data in callback(data) } },
            onProgress: onProgress,
            onError: onError,
        )
    }

    /// Loads an SVG file asynchronously.
    ///
    /// ```js
    /// const data = await loader.loadAsync( 'image.svg' );
    /// ```
    ///
    /// ```swift
    /// let data = try await loader.loadAsync("image.svg") as? SVGResult
    /// ```
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        var result: SVGResult?
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            startLoad(
                url,
                onLoad: { loaded in
                    result = loaded
                    continuation.resume()
                },
                onProgress: onProgress,
                onError: { error in continuation.resume(throwing: error) },
            )
        }
        guard let result else {
            throw LoaderError("SVGLoader: No SVG data was loaded for \"\(url)\".")
        }
        return result
    }

    /// Parses SVG text and returns the extracted shape paths.
    ///
    /// ```js
    /// const data = loader.parse( svgText );
    /// ```
    ///
    /// ```swift
    /// let data = try loader.parse(svgText)
    /// ```
    public func parse(_ text: String) throws -> SVGResult {
        let root = try parseLoaderXML(Data(text.utf8), loader: "SVGLoader")
        var paths: [ShapePath] = []
        var stylesheets: [String: [String: String]] = [:]
        var ids: [String: LoaderXMLNode] = [:]

        func indexIDs(_ node: LoaderXMLNode) {
            if let id = node.attribute("id") {
                ids[id] = node
            }
            for child in node.children {
                indexIDs(child)
            }
        }
        indexIDs(root)

        func parseCSS(_ text: String) {
            let pattern = #"([^{}]+)\{([^{}]*)\}"#
            guard let regex = try? NSRegularExpression(pattern: pattern) else { return }
            let ns = text as NSString
            let range = NSRange(location: 0, length: ns.length)
            for match in regex.matches(in: text, range: range) {
                guard match.numberOfRanges >= 3,
                    let selectorRange = Range(match.range(at: 1), in: text),
                    let bodyRange = Range(match.range(at: 2), in: text)
                else { continue }
                var definitions: [String: String] = [:]
                for declaration in String(text[bodyRange]).split(separator: ";") {
                    let parts = declaration.split(separator: ":", maxSplits: 1).map {
                        $0.trimmingCharacters(in: .whitespacesAndNewlines)
                    }
                    if parts.count == 2 {
                        definitions[parts[0]] = parts[1]
                    }
                }
                for selector in String(text[selectorRange]).split(separator: ",") {
                    let key = selector.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !key.isEmpty else { continue }
                    stylesheets[key, default: [:]].merge(definitions) { _, new in new }
                }
            }
        }

        func parseInlineStyle(_ text: String) -> [String: String] {
            var definitions: [String: String] = [:]
            for declaration in text.split(separator: ";") {
                let parts = declaration.split(separator: ":", maxSplits: 1).map {
                    $0.trimmingCharacters(in: .whitespacesAndNewlines)
                }
                if parts.count == 2 {
                    definitions[parts[0].lowercased()] = parts[1]
                }
            }
            return definitions
        }

        func parseFloatWithUnits(_ value: String?) -> CGFloat {
            guard var string = value?.trimmingCharacters(in: .whitespacesAndNewlines) else { return 0 }
            let units = ["mm", "cm", "in", "pt", "pc", "px"]
            var unit = "px"
            for candidate in units where string.hasSuffix(candidate) {
                unit = candidate
                string = String(string.dropLast(candidate.count))
                break
            }
            let number = CGFloat(string.trimmingCharacters(in: .whitespaces)) ?? 0
            let conversion: [String: [String: CGFloat]] = [
                "mm": ["mm": 1, "cm": 0.1, "in": 1 / 25.4, "pt": 72 / 25.4, "pc": 6 / 25.4, "px": -1],
                "cm": ["mm": 10, "cm": 1, "in": 1 / 2.54, "pt": 72 / 2.54, "pc": 6 / 2.54, "px": -1],
                "in": ["mm": 25.4, "cm": 2.54, "in": 1, "pt": 72, "pc": 6, "px": -1],
                "pt": ["mm": 25.4 / 72, "cm": 2.54 / 72, "in": 1 / 72, "pt": 1, "pc": 6 / 72, "px": -1],
                "pc": ["mm": 25.4 / 6, "cm": 2.54 / 6, "in": 1 / 6, "pt": 72 / 6, "pc": 1, "px": -1],
                "px": ["px": 1],
            ]
            var scale: CGFloat
            if unit == "px" && defaultUnit != "px" {
                scale = (conversion["in"]?[defaultUnit] ?? 1) / defaultDPI
            } else if let value = conversion[unit]?[defaultUnit] {
                scale = value < 0 ? (conversion[unit]?["in"] ?? 1) * defaultDPI : value
            } else {
                scale = 1
            }
            return scale * number
        }

        func parseFloats(
            _ input: String,
            flags: Set<Int> = [],
            stride: Int = 1,
        ) throws -> [CGFloat] {
            var result: [CGFloat] = []
            var index = input.startIndex
            let separators = " \t\r\n,"
            while index < input.endIndex {
                let character = input[index]
                if separators.contains(character) {
                    index = input.index(after: index)
                    continue
                }
                if !flags.isEmpty, flags.contains(result.count % stride), character == "0" || character == "1" {
                    result.append(character == "1" ? 1 : 0)
                    index = input.index(after: index)
                    continue
                }
                let start = index
                if character == "+" || character == "-" {
                    index = input.index(after: index)
                    guard index < input.endIndex else {
                        throw LoaderError("SVGLoader: Unexpected end of number.")
                    }
                }
                var hasDigit = false
                while index < input.endIndex, input[index].isNumber {
                    hasDigit = true
                    index = input.index(after: index)
                }
                if index < input.endIndex, input[index] == "." {
                    index = input.index(after: index)
                    while index < input.endIndex, input[index].isNumber {
                        hasDigit = true
                        index = input.index(after: index)
                    }
                }
                guard hasDigit else {
                    throw LoaderError("SVGLoader: Invalid number in path data.")
                }
                if index < input.endIndex, input[index] == "e" || input[index] == "E" {
                    let exponentStart = index
                    index = input.index(after: index)
                    if index < input.endIndex, input[index] == "+" || input[index] == "-" {
                        index = input.index(after: index)
                    }
                    var hasExponentDigit = false
                    while index < input.endIndex, input[index].isNumber {
                        hasExponentDigit = true
                        index = input.index(after: index)
                    }
                    if !hasExponentDigit {
                        index = exponentStart
                    }
                }
                let token = String(input[start..<index])
                guard let value = CGFloat(token) else {
                    throw LoaderError("SVGLoader: Invalid number \"\(token)\".")
                }
                result.append(value)
            }
            return result
        }

        func parseStyle(_ node: LoaderXMLNode, _ current: SVGStyle) -> SVGStyle {
            var style = current
            var stylesheetStyles: [String: String] = [:]
            if let classAttribute = node.attribute("class") {
                for className in classAttribute.split(whereSeparator: { $0.isWhitespace }) {
                    if let rules = stylesheets[".\(className)"] {
                        stylesheetStyles.merge(rules) { _, new in new }
                    }
                }
            }
            if let id = node.attribute("id"), let rules = stylesheets["#\(id)"] {
                stylesheetStyles.merge(rules) { _, new in new }
            }
            let inline = node.attribute("style").map(parseInlineStyle) ?? [:]

            func apply(_ svgName: String, _ update: (String) -> Void) {
                if let value = node.attribute(svgName) { update(value) }
                if let value = stylesheetStyles[svgName] { update(value) }
                if let value = inline[svgName], !value.isEmpty { update(value) }
            }

            apply("fill") { style.fill = $0 }
            apply("fill-opacity") { style.fillOpacity = min(1, max(0, parseFloatWithUnits($0))) }
            apply("fill-rule") { style.fillRule = $0 }
            apply("opacity") { style.opacity = min(1, max(0, parseFloatWithUnits($0))) }
            apply("stroke") { style.stroke = $0 }
            apply("stroke-opacity") { style.strokeOpacity = min(1, max(0, parseFloatWithUnits($0))) }
            apply("stroke-width") { style.strokeWidth = max(0, parseFloatWithUnits($0)) }
            apply("stroke-linejoin") { style.strokeLineJoin = $0 }
            apply("stroke-linecap") { style.strokeLineCap = $0 }
            apply("stroke-miterlimit") { style.strokeMiterLimit = max(0, parseFloatWithUnits($0)) }
            apply("visibility") { style.visibility = $0 }
            return style
        }

        func parseTransformString(_ text: String, _ transform: inout Matrix3) {
            let transforms = text.split(separator: ")")
            for raw in transforms.reversed() {
                let part = raw.trimmingCharacters(in: .whitespacesAndNewlines)
                guard let open = part.firstIndex(of: "(") else { continue }
                let name = part[..<open].trimmingCharacters(in: .whitespacesAndNewlines)
                let argsText = String(part[part.index(after: open)...])
                guard let values = try? parseFloats(argsText) else { continue }
                var current = Matrix3()
                switch name {
                case "translate":
                    if values.count >= 1 {
                        current.makeTranslation(values[0], values.count >= 2 ? values[1] : 0)
                    }
                case "rotate":
                    if values.count >= 1 {
                        let angle = values[0] * CGFloat.pi / 180
                        let cx: CGFloat = values.count >= 3 ? values[1] : 0
                        let cy: CGFloat = values.count >= 3 ? values[2] : 0
                        var toCenter = Matrix3()
                        toCenter.makeTranslation(-cx, -cy)
                        var rotation = Matrix3()
                        rotation.makeRotation(angle)
                        var combined = rotation
                        combined.multiply(toCenter)
                        var back = Matrix3()
                        back.makeTranslation(cx, cy)
                        var result = back
                        result.multiply(combined)
                        current = result
                    }
                case "scale":
                    if values.count >= 1 {
                        current.makeScale(values[0], values.count >= 2 ? values[1] : values[0])
                    }
                case "skewX":
                    if values.count == 1 {
                        current.set(1, tan(values[0] * CGFloat.pi / 180), 0, 0, 1, 0, 0, 0, 1)
                    }
                case "skewY":
                    if values.count == 1 {
                        current.set(1, 0, 0, tan(values[0] * CGFloat.pi / 180), 1, 0, 0, 0, 1)
                    }
                case "matrix":
                    if values.count == 6 {
                        current.set(values[0], values[2], values[4], values[1], values[3], values[5], 0, 0, 1)
                    }
                default:
                    break
                }
                transform.premultiply(current)
            }
        }

        func parseNodeTransform(_ node: LoaderXMLNode) -> Matrix3 {
            var transform = Matrix3()
            if node.name == "use", node.attribute("x") != nil || node.attribute("y") != nil {
                let x = parseFloatWithUnits(node.attribute("x") ?? "0")
                let y = parseFloatWithUnits(node.attribute("y") ?? "0")
                transform.makeTranslation(x, y)
            }
            if let text = node.attribute("transform") {
                parseTransformString(text, &transform)
            }
            return transform
        }

        func transformPoint(_ point: inout Vector2, _ m: Matrix3) {
            var vector = Vector3(point.x, point.y, 1)
            vector.applyMatrix3(m)
            point.set(vector.x, vector.y)
        }

        func transformPath(_ path: ShapePath, _ m: Matrix3) {
            for subPath in path.subPaths {
                for curve in subPath.curves {
                    if let line = curve as? LineCurve {
                        transformPoint(&line.v1, m)
                        transformPoint(&line.v2, m)
                    } else if let cubic = curve as? CubicBezierCurve {
                        transformPoint(&cubic.v0, m)
                        transformPoint(&cubic.v1, m)
                        transformPoint(&cubic.v2, m)
                        transformPoint(&cubic.v3, m)
                    } else if let quadratic = curve as? QuadraticBezierCurve {
                        transformPoint(&quadratic.v0, m)
                        transformPoint(&quadratic.v1, m)
                        transformPoint(&quadratic.v2, m)
                    } else if let spline = curve as? SplineCurve {
                        for index in spline.points.indices {
                            transformPoint(&spline.points[index], m)
                        }
                    } else if let ellipse = curve as? EllipseCurve {
                        var center = Vector2(ellipse.aX, ellipse.aY)
                        transformPoint(&center, m)
                        ellipse.aX = center.x
                        ellipse.aY = center.y
                        transformEllipse(ellipse, m)
                    }
                }
            }
        }

        func transformEllipse(_ curve: EllipseCurve, _ m: Matrix3) {
            let te = m.elements
            let sx = sqrt(te[0] * te[0] + te[1] * te[1])
            let sy = sqrt(te[3] * te[3] + te[4] * te[4])
            let basisDot = te[0] * te[3] + te[1] * te[4]
            let flipped = te[0] * te[4] - te[1] * te[3] < 0
            let skewed = basisDot != 0 && abs(basisDot / max(sx * sy, CGFloat.ulpOfOne)) > CGFloat.ulpOfOne

            if !skewed {
                curve.xRadius *= sx
                curve.yRadius *= sy
                let theta =
                    sx > CGFloat.ulpOfOne
                    ? atan2(te[1], te[0])
                    : atan2(-te[3], te[4])
                curve.aRotation += theta
                if flipped {
                    curve.aStartAngle *= -1
                    curve.aEndAngle *= -1
                    curve.aClockwise.toggle()
                }
                return
            }

            let a = curve.xRadius
            let b = curve.yRadius
            let cosTheta = cos(curve.aRotation)
            let sinTheta = sin(curve.aRotation)
            var v1 = Vector3(a * cosTheta, a * sinTheta, 0)
            var v2 = Vector3(-b * sinTheta, b * cosTheta, 0)
            v1.applyMatrix3(m)
            v2.applyMatrix3(m)
            var mF = Matrix3()
            mF.set(v1.x, v2.x, 0, v1.y, v2.y, 0, 0, 0, 1)
            var mFInv = mF
            mFInv.invert()
            var mFInvT = mFInv
            mFInvT.transpose()
            var mQ = mFInvT
            mQ.multiply(mFInv)
            let qe = mQ.elements
            let eigen = SVGLoader.eigenDecomposition(qe[0], qe[1], qe[4])
            let rt1sqrt = sqrt(max(eigen.rt1, 0))
            let rt2sqrt = sqrt(max(eigen.rt2, 0))
            curve.xRadius = rt1sqrt > 0 ? 1 / rt1sqrt : 0
            curve.yRadius = rt2sqrt > 0 ? 1 / rt2sqrt : 0
            curve.aRotation = atan2(eigen.sn, eigen.cs)

            let isFullEllipse =
                ((curve.aEndAngle - curve.aStartAngle).truncatingRemainder(dividingBy: CGFloat.pi * 2)).magnitude
                < CGFloat.ulpOfOne
            if !isFullEllipse {
                var mD = Matrix3()
                mD.set(rt1sqrt, 0, 0, 0, rt2sqrt, 0, 0, 0, 1)
                var mRT = Matrix3()
                mRT.set(eigen.cs, eigen.sn, 0, -eigen.sn, eigen.cs, 0, 0, 0, 1)
                var mDRF = mD
                mDRF.multiply(mRT)
                mDRF.multiply(mF)
                func transformAngle(_ phi: CGFloat) -> CGFloat {
                    var vector = Vector3(cos(phi), sin(phi), 0)
                    vector.applyMatrix3(mDRF)
                    return atan2(vector.y, vector.x)
                }
                curve.aStartAngle = transformAngle(curve.aStartAngle)
                curve.aEndAngle = transformAngle(curve.aEndAngle)
                if flipped {
                    curve.aClockwise.toggle()
                }
            }
        }

        func parseArcCommand(
            _ path: ShapePath,
            _ rxValue: CGFloat,
            _ ryValue: CGFloat,
            _ xAxisRotation: CGFloat,
            _ largeArcFlag: CGFloat,
            _ sweepFlag: CGFloat,
            _ start: Vector2,
            _ end: Vector2,
        ) {
            var rx = abs(rxValue)
            var ry = abs(ryValue)
            guard rx != 0, ry != 0 else {
                path.lineTo(end.x, end.y)
                return
            }
            let rotation = xAxisRotation * CGFloat.pi / 180
            let dx2 = (start.x - end.x) / 2
            let dy2 = (start.y - end.y) / 2
            let x1p = cos(rotation) * dx2 + sin(rotation) * dy2
            let y1p = -sin(rotation) * dx2 + cos(rotation) * dy2
            var rxs = rx * rx
            var rys = ry * ry
            let x1ps = x1p * x1p
            let y1ps = y1p * y1p
            let cr = x1ps / rxs + y1ps / rys
            if cr > 1 {
                let s = sqrt(cr)
                rx = s * rx
                ry = s * ry
                rxs = rx * rx
                rys = ry * ry
            }
            let dq = rxs * y1ps + rys * x1ps
            let pq = dq == 0 ? 0 : (rxs * rys - dq) / dq
            var q = sqrt(max(0, pq))
            if largeArcFlag == sweepFlag { q = -q }
            let cxp = q * rx * y1p / ry
            let cyp = -q * ry * x1p / rx
            let cx = cos(rotation) * cxp - sin(rotation) * cyp + (start.x + end.x) / 2
            let cy = sin(rotation) * cxp + cos(rotation) * cyp + (start.y + end.y) / 2
            func svgAngle(_ ux: CGFloat, _ uy: CGFloat, _ vx: CGFloat, _ vy: CGFloat) -> CGFloat {
                let dot = ux * vx + uy * vy
                let len = sqrt(ux * ux + uy * uy) * sqrt(vx * vx + vy * vy)
                var angle = acos(max(-1, min(1, dot / len)))
                if ux * vy - uy * vx < 0 { angle = -angle }
                return angle
            }
            let theta = svgAngle(1, 0, (x1p - cxp) / rx, (y1p - cyp) / ry)
            let delta = svgAngle(
                (x1p - cxp) / rx,
                (y1p - cyp) / ry,
                (-x1p - cxp) / rx,
                (-y1p - cyp) / ry,
            ).truncatingRemainder(dividingBy: CGFloat.pi * 2)
            if let current = path.currentPath {
                _ = current.absellipse(cx, cy, rx, ry, theta, theta + delta, sweepFlag == 0, rotation)
            }
        }

        func parsePathNode(_ node: LoaderXMLNode) throws -> ShapePath? {
            let path = ShapePath()
            var point = Vector2()
            var control = Vector2()
            var firstPoint = Vector2()
            var isPathClosed = false
            guard let d = node.attribute("d"), !d.isEmpty, d != "none" else { return nil }

            var commands: [String] = []
            var currentCommand = ""
            for character in d {
                if character.isLetter, character != "e", character != "E" {
                    if !currentCommand.isEmpty { commands.append(currentCommand) }
                    currentCommand = String(character)
                } else {
                    currentCommand.append(character)
                }
            }
            if !currentCommand.isEmpty { commands.append(currentCommand) }

            func reflection(_ first: CGFloat, _ second: CGFloat) -> CGFloat {
                first - (second - first)
            }

            for command in commands {
                let type = String(command.first ?? " ")
                let data = String(command.dropFirst()).trimmingCharacters(in: .whitespacesAndNewlines)
                if isPathClosed, type != "M", type != "m", type != "Z", type != "z" {
                    path.moveTo(firstPoint.x, firstPoint.y)
                    isPathClosed = false
                }

                switch type {
                case "M":
                    let numbers = try parseFloats(data)
                    var index = 0
                    while index + 1 < numbers.count {
                        point.set(numbers[index], numbers[index + 1])
                        control.copy(point)
                        if index == 0 {
                            path.moveTo(point.x, point.y)
                            firstPoint.copy(point)
                        } else {
                            path.lineTo(point.x, point.y)
                        }
                        index += 2
                    }
                case "L":
                    let numbers = try parseFloats(data)
                    var index = 0
                    while index + 1 < numbers.count {
                        point.set(numbers[index], numbers[index + 1])
                        control.copy(point)
                        path.lineTo(point.x, point.y)
                        index += 2
                    }
                case "H":
                    let numbers = try parseFloats(data)
                    for value in numbers {
                        point.x = value
                        control.copy(point)
                        path.lineTo(point.x, point.y)
                    }
                case "V":
                    let numbers = try parseFloats(data)
                    for value in numbers {
                        point.y = value
                        control.copy(point)
                        path.lineTo(point.x, point.y)
                    }
                case "C":
                    let numbers = try parseFloats(data)
                    var index = 0
                    while index + 5 < numbers.count {
                        path.bezierCurveTo(
                            numbers[index],
                            numbers[index + 1],
                            numbers[index + 2],
                            numbers[index + 3],
                            numbers[index + 4],
                            numbers[index + 5],
                        )
                        control.set(numbers[index + 2], numbers[index + 3])
                        point.set(numbers[index + 4], numbers[index + 5])
                        index += 6
                    }
                case "S":
                    let numbers = try parseFloats(data)
                    var index = 0
                    while index + 3 < numbers.count {
                        let cx = reflection(point.x, control.x)
                        let cy = reflection(point.y, control.y)
                        path.bezierCurveTo(
                            cx,
                            cy,
                            numbers[index],
                            numbers[index + 1],
                            numbers[index + 2],
                            numbers[index + 3],
                        )
                        control.set(numbers[index], numbers[index + 1])
                        point.set(numbers[index + 2], numbers[index + 3])
                        index += 4
                    }
                case "Q":
                    let numbers = try parseFloats(data)
                    var index = 0
                    while index + 3 < numbers.count {
                        path.quadraticCurveTo(
                            numbers[index],
                            numbers[index + 1],
                            numbers[index + 2],
                            numbers[index + 3],
                        )
                        control.set(numbers[index], numbers[index + 1])
                        point.set(numbers[index + 2], numbers[index + 3])
                        index += 4
                    }
                case "T":
                    let numbers = try parseFloats(data)
                    var index = 0
                    while index + 1 < numbers.count {
                        let rx = reflection(point.x, control.x)
                        let ry = reflection(point.y, control.y)
                        path.quadraticCurveTo(rx, ry, numbers[index], numbers[index + 1])
                        control.set(rx, ry)
                        point.set(numbers[index], numbers[index + 1])
                        index += 2
                    }
                case "A":
                    let numbers = try parseFloats(data, flags: [3, 4], stride: 7)
                    var index = 0
                    while index + 6 < numbers.count {
                        if numbers[index + 5] != point.x || numbers[index + 6] != point.y {
                            let start = point.clone()
                            point.set(numbers[index + 5], numbers[index + 6])
                            control.copy(point)
                            parseArcCommand(
                                path,
                                numbers[index],
                                numbers[index + 1],
                                numbers[index + 2],
                                numbers[index + 3],
                                numbers[index + 4],
                                start,
                                point,
                            )
                        }
                        index += 7
                    }
                case "m":
                    let numbers = try parseFloats(data)
                    var index = 0
                    while index + 1 < numbers.count {
                        point.x += numbers[index]
                        point.y += numbers[index + 1]
                        control.copy(point)
                        if index == 0 {
                            path.moveTo(point.x, point.y)
                            firstPoint.copy(point)
                        } else {
                            path.lineTo(point.x, point.y)
                        }
                        index += 2
                    }
                case "l":
                    let numbers = try parseFloats(data)
                    var index = 0
                    while index + 1 < numbers.count {
                        point.x += numbers[index]
                        point.y += numbers[index + 1]
                        control.copy(point)
                        path.lineTo(point.x, point.y)
                        index += 2
                    }
                case "h":
                    let numbers = try parseFloats(data)
                    for value in numbers {
                        point.x += value
                        control.copy(point)
                        path.lineTo(point.x, point.y)
                    }
                case "v":
                    let numbers = try parseFloats(data)
                    for value in numbers {
                        point.y += value
                        control.copy(point)
                        path.lineTo(point.x, point.y)
                    }
                case "c":
                    let numbers = try parseFloats(data)
                    var index = 0
                    while index + 5 < numbers.count {
                        path.bezierCurveTo(
                            point.x + numbers[index],
                            point.y + numbers[index + 1],
                            point.x + numbers[index + 2],
                            point.y + numbers[index + 3],
                            point.x + numbers[index + 4],
                            point.y + numbers[index + 5],
                        )
                        control.set(point.x + numbers[index + 2], point.y + numbers[index + 3])
                        point.x += numbers[index + 4]
                        point.y += numbers[index + 5]
                        index += 6
                    }
                case "s":
                    let numbers = try parseFloats(data)
                    var index = 0
                    while index + 3 < numbers.count {
                        let rx = reflection(point.x, control.x)
                        let ry = reflection(point.y, control.y)
                        path.bezierCurveTo(
                            rx,
                            ry,
                            point.x + numbers[index],
                            point.y + numbers[index + 1],
                            point.x + numbers[index + 2],
                            point.y + numbers[index + 3],
                        )
                        control.set(point.x + numbers[index], point.y + numbers[index + 1])
                        point.x += numbers[index + 2]
                        point.y += numbers[index + 3]
                        index += 4
                    }
                case "q":
                    let numbers = try parseFloats(data)
                    var index = 0
                    while index + 3 < numbers.count {
                        path.quadraticCurveTo(
                            point.x + numbers[index],
                            point.y + numbers[index + 1],
                            point.x + numbers[index + 2],
                            point.y + numbers[index + 3],
                        )
                        control.set(point.x + numbers[index], point.y + numbers[index + 1])
                        point.x += numbers[index + 2]
                        point.y += numbers[index + 3]
                        index += 4
                    }
                case "t":
                    let numbers = try parseFloats(data)
                    var index = 0
                    while index + 1 < numbers.count {
                        let rx = reflection(point.x, control.x)
                        let ry = reflection(point.y, control.y)
                        path.quadraticCurveTo(
                            rx,
                            ry,
                            point.x + numbers[index],
                            point.y + numbers[index + 1],
                        )
                        control.set(rx, ry)
                        point.x += numbers[index]
                        point.y += numbers[index + 1]
                        index += 2
                    }
                case "a":
                    let numbers = try parseFloats(data, flags: [3, 4], stride: 7)
                    var index = 0
                    while index + 6 < numbers.count {
                        if numbers[index + 5] != 0 || numbers[index + 6] != 0 {
                            let start = point.clone()
                            point.x += numbers[index + 5]
                            point.y += numbers[index + 6]
                            control.copy(point)
                            parseArcCommand(
                                path,
                                numbers[index],
                                numbers[index + 1],
                                numbers[index + 2],
                                numbers[index + 3],
                                numbers[index + 4],
                                start,
                                point,
                            )
                        }
                        index += 7
                    }
                case "Z", "z":
                    if let current = path.currentPath {
                        current.autoClose = true
                        if !current.curves.isEmpty {
                            point.copy(firstPoint)
                            current.currentPoint.copy(point)
                            isPathClosed = true
                        }
                    }
                default:
                    break
                }
            }
            return path
        }

        func parsePolyNode(_ node: LoaderXMLNode, close: Bool) throws -> ShapePath {
            let path = ShapePath()
            let pointsText = node.attribute("points") ?? ""
            let numbers = try parseFloats(pointsText)
            var index = 0
            while index + 1 < numbers.count {
                if index == 0 {
                    path.moveTo(numbers[index], numbers[index + 1])
                } else {
                    path.lineTo(numbers[index], numbers[index + 1])
                }
                index += 2
            }
            path.currentPath?.autoClose = close
            return path
        }

        func parseRectNode(_ node: LoaderXMLNode) -> ShapePath {
            let x = parseFloatWithUnits(node.attribute("x") ?? "0")
            let y = parseFloatWithUnits(node.attribute("y") ?? "0")
            let rx = parseFloatWithUnits(node.attribute("rx") ?? node.attribute("ry") ?? "0")
            let ry = parseFloatWithUnits(node.attribute("ry") ?? node.attribute("rx") ?? "0")
            let w = parseFloatWithUnits(node.attribute("width"))
            let h = parseFloatWithUnits(node.attribute("height"))
            let bci: CGFloat = 1 - 0.551915024494
            let path = ShapePath()
            path.moveTo(x + rx, y)
            path.lineTo(x + w - rx, y)
            if rx != 0 || ry != 0 {
                path.bezierCurveTo(
                    x + w - rx * bci,
                    y,
                    x + w,
                    y + ry * bci,
                    x + w,
                    y + ry,
                )
            }
            path.lineTo(x + w, y + h - ry)
            if rx != 0 || ry != 0 {
                path.bezierCurveTo(
                    x + w,
                    y + h - ry * bci,
                    x + w - rx * bci,
                    y + h,
                    x + w - rx,
                    y + h,
                )
            }
            path.lineTo(x + rx, y + h)
            if rx != 0 || ry != 0 {
                path.bezierCurveTo(
                    x + rx * bci,
                    y + h,
                    x,
                    y + h - ry * bci,
                    x,
                    y + h - ry,
                )
            }
            path.lineTo(x, y + ry)
            if rx != 0 || ry != 0 {
                path.bezierCurveTo(x, y + ry * bci, x + rx * bci, y, x + rx, y)
            }
            return path
        }

        func parseCircleNode(_ node: LoaderXMLNode) -> ShapePath {
            let x = parseFloatWithUnits(node.attribute("cx") ?? "0")
            let y = parseFloatWithUnits(node.attribute("cy") ?? "0")
            let r = parseFloatWithUnits(node.attribute("r") ?? "0")
            let subpath = Path()
            _ = subpath.absarc(x, y, r, 0, CGFloat.pi * 2)
            let path = ShapePath()
            path.subPaths.append(subpath)
            return path
        }

        func parseEllipseNode(_ node: LoaderXMLNode) -> ShapePath {
            let x = parseFloatWithUnits(node.attribute("cx") ?? "0")
            let y = parseFloatWithUnits(node.attribute("cy") ?? "0")
            let rx = parseFloatWithUnits(node.attribute("rx") ?? "0")
            let ry = parseFloatWithUnits(node.attribute("ry") ?? "0")
            let subpath = Path()
            _ = subpath.absellipse(x, y, rx, ry, 0, CGFloat.pi * 2)
            let path = ShapePath()
            path.subPaths.append(subpath)
            return path
        }

        func parseLineNode(_ node: LoaderXMLNode) -> ShapePath {
            let x1 = parseFloatWithUnits(node.attribute("x1") ?? "0")
            let y1 = parseFloatWithUnits(node.attribute("y1") ?? "0")
            let x2 = parseFloatWithUnits(node.attribute("x2") ?? "0")
            let y2 = parseFloatWithUnits(node.attribute("y2") ?? "0")
            let path = ShapePath()
            path.moveTo(x1, y1)
            path.lineTo(x2, y2)
            path.currentPath?.autoClose = false
            return path
        }

        var transformStack: [Matrix3] = []
        var currentTransform = Matrix3()

        func parseNode(_ node: LoaderXMLNode, _ style: SVGStyle, depth: Int = 0) throws {
            guard depth < 64 else { return }
            var localStyle = style
            var transform: Matrix3?
            if node.attribute("transform") != nil
                || (node.name == "use" && (node.attribute("x") != nil || node.attribute("y") != nil))
            {
                var nodeTransform = parseNodeTransform(node)
                if let parent = transformStack.last {
                    nodeTransform.premultiply(parent)
                }
                currentTransform = nodeTransform
                transformStack.append(nodeTransform)
                transform = nodeTransform
            }

            var isDefs = false
            var path: ShapePath?

            switch node.name {
            case "svg", "g":
                localStyle = parseStyle(node, localStyle)
            case "style":
                parseCSS(node.text)
            case "path":
                localStyle = parseStyle(node, localStyle)
                if node.attribute("d") != nil {
                    path = try parsePathNode(node)
                }
            case "rect":
                localStyle = parseStyle(node, localStyle)
                path = parseRectNode(node)
            case "polygon":
                localStyle = parseStyle(node, localStyle)
                path = try parsePolyNode(node, close: true)
            case "polyline":
                localStyle = parseStyle(node, localStyle)
                path = try parsePolyNode(node, close: false)
            case "circle":
                localStyle = parseStyle(node, localStyle)
                path = parseCircleNode(node)
            case "ellipse":
                localStyle = parseStyle(node, localStyle)
                path = parseEllipseNode(node)
            case "line":
                localStyle = parseStyle(node, localStyle)
                path = parseLineNode(node)
            case "defs":
                isDefs = true
            case "use":
                localStyle = parseStyle(node, localStyle)
                let href = node.attribute("xlink:href") ?? node.attribute("href") ?? ""
                if href.hasPrefix("#"), let used = ids[String(href.dropFirst())] {
                    try parseNode(used, localStyle, depth: depth + 1)
                }
            default:
                break
            }

            if let path {
                if localStyle.fill != "none", !localStyle.fill.hasPrefix("url") {
                    path.color.setStyle(localStyle.fill, SRGBColorSpace)
                }
                transformPath(path, currentTransform)
                paths.append(path)
                path.userData["style"] = localStyle.dictionary()
                path.userData["transform"] = currentTransform
                path.userData["gradients"] = [String: Any]()
            }

            for child in node.children {
                if isDefs, child.name != "style", child.name != "defs" {
                    continue
                }
                try parseNode(child, localStyle, depth: depth + 1)
            }

            if transform != nil {
                transformStack.removeLast()
                if let top = transformStack.last {
                    currentTransform = top
                } else {
                    currentTransform = Matrix3()
                }
            }
        }

        let initialStyle = SVGStyle()
        try parseNode(root, initialStyle)
        return SVGResult(paths: paths, xml: text)
    }

    /// Parses SVG bytes and returns the extracted shape paths.
    public func parse(_ data: Data) throws -> SVGResult {
        try parse(String(decoding: data, as: UTF8.self))
    }

    /// Parses SVG data through the untyped `Loader` entry point.
    open override func parse(_ data: Any) -> Any? {
        if let text = data as? String {
            return try? parse(text)
        }
        if let data = data as? Data {
            return try? parse(data)
        }
        return nil
    }

    /// Converts a shape path into shapes. Prefer `shapePath.toShapes()`.
    public static func createShapes(_ shapePath: ShapePath) -> [Shape] {
        shapePath.toShapes()
    }

    /// Creates a fill material for a parsed shape path.
    public static func createFillMaterial(_ shapePath: ShapePath) -> MeshBasicMaterial? {
        guard let style = shapePath.userData["style"] as? [String: Any],
            let fill = style["fill"] as? String,
            fill != "none", !fill.hasPrefix("url")
        else { return nil }
        let fillOpacity = (style["fillOpacity"] as? CGFloat) ?? 1
        let opacity = (style["opacity"] as? CGFloat) ?? 1
        let material = MeshBasicMaterial()
        material.color = shapePath.color
        material.opacity = fillOpacity * opacity
        material.transparent = true
        material.side = DoubleSide
        material.depthWrite = false
        return material
    }

    /// Creates a stroke material for a parsed shape path.
    public static func createStrokeMaterial(_ shapePath: ShapePath) -> MeshBasicMaterial? {
        guard let style = shapePath.userData["style"] as? [String: Any],
            let stroke = style["stroke"] as? String,
            stroke != "none"
        else { return nil }
        let strokeOpacity = (style["strokeOpacity"] as? CGFloat) ?? 1
        let opacity = (style["opacity"] as? CGFloat) ?? 1
        var color = Color()
        color.setStyle(stroke, SRGBColorSpace)
        let material = MeshBasicMaterial()
        material.color = color
        material.opacity = strokeOpacity * opacity
        material.transparent = true
        material.side = DoubleSide
        material.depthWrite = false
        return material
    }

    /// Returns a stroke style value describing width, color, joins, caps, and miter limit.
    public static func getStrokeStyle(
        width: CGFloat = 1,
        color: String = "#000",
        lineJoin: String = "miter",
        lineCap: String = "butt",
        miterLimit: CGFloat = 4,
    ) -> StrokeStyle {
        StrokeStyle(
            strokeColor: color,
            strokeWidth: width,
            strokeLineJoin: lineJoin,
            strokeLineCap: lineCap,
            strokeMiterLimit: miterLimit,
        )
    }

    /// Creates a stroke `BufferGeometry` from a point list and stroke style.
    public static func pointsToStroke(
        _ points: [Vector2],
        _ style: StrokeStyle,
        _ arcDivisions: CGFloat = 12,
        _ minDistance: CGFloat = 0.001,
    ) -> BufferGeometry? {
        var vertices: [CGFloat] = []
        var normals: [CGFloat] = []
        var uvs: [CGFloat] = []
        if pointsToStrokeWithBuffers(
            points,
            style,
            arcDivisions,
            minDistance,
            &vertices,
            &normals,
            &uvs,
        ) == 0 {
            return nil
        }
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute(vertices, 3))
        geometry.setAttribute("normal", Float32BufferAttribute(normals, 3))
        geometry.setAttribute("uv", Float32BufferAttribute(uvs, 2))
        return geometry
    }

    /// Appends stroke geometry from a point list into vertex, normal, and UV buffers.
    @discardableResult
    public static func pointsToStrokeWithBuffers(
        _ points: [Vector2],
        _ style: StrokeStyle,
        _ arcDivisions: CGFloat = 12,
        _ minDistance: CGFloat = 0.001,
        _ vertices: inout [CGFloat],
        _ normals: inout [CGFloat],
        _ uvs: inout [CGFloat],
        _ vertexOffset: Int = 0,
    ) -> Int {
        var filtered: [Vector2] = []
        for point in points {
            if let last = filtered.last, last.distanceTo(point) < minDistance {
                continue
            }
            filtered.append(point)
        }
        guard filtered.count >= 2 else { return 0 }
        let halfWidth = style.strokeWidth / 2
        var distance: CGFloat = 0
        var generated = 0
        for index in 0..<(filtered.count - 1) {
            let start = filtered[index]
            let end = filtered[index + 1]
            var direction = Vector2(end.x - start.x, end.y - start.y)
            let length = direction.length()
            guard length > 0 else { continue }
            _ = direction.multiplyScalar(1 / length)
            let normal = Vector2(-direction.y, direction.x)
            let baseOffset = CGFloat(vertexOffset + generated)
            let u0 = distance
            let u1 = distance + length
            let pointsToAdd: [(Vector2, CGFloat, CGFloat)] = [
                (Vector2(start.x + normal.x * halfWidth, start.y + normal.y * halfWidth), u0, 0),
                (Vector2(start.x - normal.x * halfWidth, start.y - normal.y * halfWidth), u0, 1),
                (Vector2(end.x + normal.x * halfWidth, end.y + normal.y * halfWidth), u1, 0),
                (Vector2(end.x - normal.x * halfWidth, end.y - normal.y * halfWidth), u1, 1),
            ]
            for entry in pointsToAdd {
                vertices.append(entry.0.x)
                vertices.append(entry.0.y)
                vertices.append(0)
                normals.append(normal.x)
                normals.append(normal.y)
                normals.append(0)
                uvs.append(entry.1)
                uvs.append(entry.2)
                generated += 1
            }
            distance = u1
            _ = baseOffset
        }
        return generated
    }

    private static func eigenDecomposition(
        _ a: CGFloat,
        _ b: CGFloat,
        _ c: CGFloat,
    ) -> (rt1: CGFloat, rt2: CGFloat, cs: CGFloat, sn: CGFloat) {
        let sm = a + c
        let df = a - c
        let rt = sqrt(df * df + 4 * b * b)
        var rt1: CGFloat
        var rt2: CGFloat
        if sm > 0 {
            rt1 = 0.5 * (sm + rt)
            let t = 1 / rt1
            rt2 = a * t * c - b * t * b
        } else if sm < 0 {
            rt1 = 0
            rt2 = 0.5 * (sm - rt)
        } else {
            rt1 = 0.5 * rt
            rt2 = -0.5 * rt
        }
        var cs: CGFloat
        if df > 0 {
            cs = df + rt
        } else {
            cs = df - rt
        }
        var sn: CGFloat
        if abs(cs) > 2 * abs(b) {
            let t = -2 * b / cs
            sn = 1 / sqrt(1 + t * t)
            cs = t * sn
        } else if abs(b) == 0 {
            cs = 1
            sn = 0
        } else {
            let t = -0.5 * cs / b
            cs = 1 / sqrt(1 + t * t)
            sn = t * cs
        }
        if df > 0 {
            let t = cs
            cs = -sn
            sn = t
        }
        return (rt1, rt2, cs, sn)
    }

    private func startLoad(
        _ url: String,
        onLoad: ((SVGResult) -> Void)?,
        onProgress: ((Loader.Progress) -> Void)?,
        onError: ((Error) -> Void)?,
    ) {
        let fileLoader = FileLoader(manager)
        fileLoader.setPriority(priority)
        fileLoader.setCache(cache)
        fileLoader.setPath(path)
        fileLoader.setResponseType("")
        fileLoader.setRequestHeader(requestHeader)
        fileLoader.setWithCredentials(withCredentials)
        fileLoader.load(
            url,
            { payload in
                guard let text = payload as? String else {
                    let error = LoaderError("SVGLoader: Expected text SVG data for \"\(url)\".")
                    onError?(error)
                    self.manager.itemError(url)
                    return
                }
                do {
                    onLoad?(try self.parse(text))
                } catch {
                    onError?(error)
                    self.manager.itemError(url)
                }
            },
            onProgress,
            onError,
        )
    }
}
