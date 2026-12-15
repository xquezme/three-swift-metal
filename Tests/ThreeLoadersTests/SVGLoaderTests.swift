import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeCurves
import ThreeGeometries
import ThreeLoaders
import ThreeMaterials
import ThreeMath

private let svgFixture = """
    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">
      <style>.blue { fill: #0000ff; stroke: #ff0000; stroke-width: 2; }</style>
      <g transform="translate(10 20)">
        <path id="p1" class="blue" d="M0 0 L10 0 L10 10 Z"/>
        <rect x="0" y="0" width="20" height="10" rx="2" fill="#00ff00"/>
        <circle cx="5" cy="5" r="3" fill="none" stroke="#123456"/>
        <ellipse cx="6" cy="7" rx="4" ry="2"/>
        <polygon points="0,0 4,0 2,3" fill="#abcdef"/>
        <polyline points="0 0 5 5 10 0"/>
        <line x1="0" y1="0" x2="8" y2="4"/>
      </g>
      <defs><path id="defPath" d="M0 0L1 1"/></defs>
      <use href="#defPath" transform="translate(1 2)"/>
    </svg>
    """

@MainActor
@Suite("SVGLoader")
struct SVGLoaderTests {
    @Test("Extending")
    func extending() {
        let object = SVGLoader()
        let base: Loader = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let loader = SVGLoader()
        #expect(loader.priority == "auto")
        #expect(loader.path == "")
        #expect(loader.defaultDPI == 90)
        #expect(loader.defaultUnit == "px")
    }

    @Test("parse paths, shapes, styles, and transforms")
    func parseSVG() throws {
        let result = try SVGLoader().parse(svgFixture)
        #expect(result.xml == svgFixture)
        #expect(result.paths.count == 8)

        let path = result.paths[0]
        var blue = Color()
        blue.setStyle("#0000ff", SRGBColorSpace)
        #expect(path.color == blue)
        #expect(path.subPaths.count == 1)
        #expect(path.subPaths[0].autoClose == true)
        #expect(path.subPaths[0].curves.count == 2)
        let firstLine = try #require(path.subPaths[0].curves[0] as? LineCurve)
        #expect(abs(firstLine.v1.x - 10) < 0.0001)
        #expect(abs(firstLine.v1.y - 20) < 0.0001)
        #expect(abs(firstLine.v2.x - 20) < 0.0001)
        #expect(abs(firstLine.v2.y - 20) < 0.0001)
        let style = try #require(path.userData["style"] as? [String: Any])
        #expect(style["fill"] as? String == "#0000ff")
        #expect(style["stroke"] as? String == "#ff0000")
        #expect(style["strokeWidth"] as? CGFloat == 2)
        #expect(style["fillOpacity"] as? CGFloat == 1)
        let transform = try #require(path.userData["transform"] as? Matrix3)
        #expect(abs(transform.elements[6] - 10) < 0.0001)
        #expect(abs(transform.elements[7] - 20) < 0.0001)

        let rect = result.paths[1]
        var green = Color()
        green.setStyle("#00ff00", SRGBColorSpace)
        #expect(rect.color == green)
        let rectLine = try #require(rect.subPaths[0].curves.first as? LineCurve)
        #expect(abs(rectLine.v1.x - 12) < 0.0001)
        #expect(abs(rectLine.v1.y - 20) < 0.0001)
        #expect(abs(rectLine.v2.x - 28) < 0.0001)
        #expect(rect.subPaths[0].curves.count > 4)

        let circle = result.paths[2]
        let circleStyle = try #require(circle.userData["style"] as? [String: Any])
        #expect(circleStyle["fill"] as? String == "none")
        #expect(circleStyle["stroke"] as? String == "#123456")
        let circleCurve = try #require(circle.subPaths[0].curves.first as? EllipseCurve)
        #expect(circleCurve.isEllipseCurve)
        #expect(abs(circleCurve.aX - 15) < 0.0001)
        #expect(abs(circleCurve.aY - 25) < 0.0001)
        #expect(abs(circleCurve.xRadius - 3) < 0.0001)
        #expect(abs(circleCurve.yRadius - 3) < 0.0001)

        let ellipse = result.paths[3]
        let ellipseCurve = try #require(ellipse.subPaths[0].curves.first as? EllipseCurve)
        #expect(abs(ellipseCurve.aX - 16) < 0.0001)
        #expect(abs(ellipseCurve.aY - 27) < 0.0001)
        #expect(abs(ellipseCurve.xRadius - 4) < 0.0001)
        #expect(abs(ellipseCurve.yRadius - 2) < 0.0001)

        let polygon = result.paths[4]
        var purple = Color()
        purple.setStyle("#abcdef", SRGBColorSpace)
        #expect(polygon.color == purple)
        #expect(polygon.subPaths[0].autoClose == true)
        #expect(polygon.subPaths[0].curves.count == 2)

        let polyline = result.paths[5]
        #expect(polyline.subPaths[0].autoClose == false)

        let line = result.paths[6]
        #expect(line.subPaths[0].curves.count == 1)
        #expect(line.subPaths[0].autoClose == false)

        let used = result.paths[7]
        let usedLine = try #require(used.subPaths[0].curves.first as? LineCurve)
        #expect(abs(usedLine.v1.x - 1) < 0.0001)
        #expect(abs(usedLine.v1.y - 2) < 0.0001)
        #expect(abs(usedLine.v2.x - 2) < 0.0001)
        #expect(abs(usedLine.v2.y - 3) < 0.0001)
    }

    @Test("path commands and arcs")
    func pathCommands() throws {
        let arc = try SVGLoader().parse("<svg><path d=\"M0 0 A10 10 0 0 1 10 0\"/></svg>")
        #expect(arc.paths.count == 1)
        let curve = try #require(arc.paths[0].subPaths[0].curves.first as? EllipseCurve)
        #expect(abs(curve.aX - 5) < 0.01)
        #expect(abs(curve.aY - 8.660254) < 0.01)
        #expect(abs(curve.xRadius - 10) < 0.01)
        #expect(abs(curve.yRadius - 10) < 0.01)
        #expect(curve.aClockwise == false)

        let relative = try SVGLoader().parse("<svg><path d=\"m1 2 h3 v4 z\"/></svg>")
        let subPath = relative.paths[0].subPaths[0]
        #expect(subPath.curves.count == 2)
        let horizontal = try #require(subPath.curves[0] as? LineCurve)
        let vertical = try #require(subPath.curves[1] as? LineCurve)
        #expect(abs(horizontal.v1.x - 1) < 0.0001)
        #expect(abs(horizontal.v2.x - 4) < 0.0001)
        #expect(abs(horizontal.v2.y - 2) < 0.0001)
        #expect(abs(vertical.v2.x - 4) < 0.0001)
        #expect(abs(vertical.v2.y - 6) < 0.0001)
        #expect(subPath.autoClose == true)

        let transformed = try SVGLoader().parse(
            "<svg><path d=\"M0 0 L1 0\" transform=\"translate(5 6) scale(2)\"/></svg>"
        )
        let line = try #require(transformed.paths[0].subPaths[0].curves.first as? LineCurve)
        #expect(abs(line.v2.x - 7) < 0.0001)
        #expect(abs(line.v2.y - 6) < 0.0001)
    }

    @Test("unit conversion")
    func unitConversion() throws {
        let px = try SVGLoader().parse("<svg><rect width=\"1in\" height=\"1\"/></svg>")
        let pxPoints = px.paths[0].subPaths[0].getPoints(1)
        #expect(abs((pxPoints.map(\.x).max() ?? 0) - 90) < 0.0001)

        let loader = SVGLoader()
        loader.defaultUnit = "mm"
        let mm = try loader.parse("<svg><rect width=\"1in\" height=\"1\"/></svg>")
        let mmPoints = mm.paths[0].subPaths[0].getPoints(1)
        #expect(abs((mmPoints.map(\.x).max() ?? 0) - 25.4) < 0.0001)
    }

    @Test("static helpers")
    func staticHelpers() throws {
        let result = try SVGLoader().parse(svgFixture)
        let polygon = result.paths[4]
        let shapes = SVGLoader.createShapes(polygon)
        #expect(shapes.count == 1)

        let fill = try #require(SVGLoader.createFillMaterial(polygon))
        #expect(fill.transparent == true)
        #expect(fill.side == DoubleSide)
        #expect(fill.depthWrite == false)
        #expect(abs(fill.opacity - 1) < 0.0001)
        #expect(fill.color == polygon.color)
        #expect(SVGLoader.createFillMaterial(result.paths[2]) == nil)

        let strokePath = result.paths[0]
        let stroke = try #require(SVGLoader.createStrokeMaterial(strokePath))
        var red = Color()
        red.setStyle("#ff0000", SRGBColorSpace)
        #expect(stroke.color == red)
        #expect(stroke.transparent == true)
        #expect(stroke.side == DoubleSide)
        #expect(SVGLoader.createStrokeMaterial(result.paths[1]) == nil)

        let style = SVGLoader.getStrokeStyle()
        #expect(style.strokeWidth == 1)
        #expect(style.strokeColor == "#000")
        #expect(style.strokeLineJoin == "miter")
        #expect(style.strokeLineCap == "butt")
        #expect(style.strokeMiterLimit == 4)
        let custom = SVGLoader.getStrokeStyle(
            width: 3,
            color: "#123456",
            lineJoin: "round",
            lineCap: "square",
            miterLimit: 2,
        )
        #expect(custom.strokeWidth == 3)
        #expect(custom.strokeColor == "#123456")
        #expect(custom.strokeLineJoin == "round")
        #expect(custom.strokeLineCap == "square")
        #expect(custom.strokeMiterLimit == 2)

        let points = [Vector2(0, 0), Vector2(10, 0)]
        let geometry = try #require(SVGLoader.pointsToStroke(points, style))
        #expect(geometry.getAttribute("position")?.count == 4)
        #expect(geometry.getAttribute("normal")?.count == 4)
        #expect(geometry.getAttribute("uv")?.count == 4)
        #expect(SVGLoader.pointsToStroke([Vector2(0, 0)], style) == nil)
    }

    @Test("load asynchronously and base entry point")
    func loadAsync() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "image.svg", data: Data(svgFixture.utf8), in: directory)
        let loader = SVGLoader()
        let result = try await loader.loadAsync(url.path) as? SVGResult
        #expect(result?.paths.count == 8)
        let parsed = SVGLoader().parse(svgFixture as Any) as? SVGResult
        #expect(parsed?.paths.count == 8)
        let parsedData = SVGLoader().parse(Data(svgFixture.utf8) as Any) as? SVGResult
        #expect(parsedData?.paths.count == 8)
    }

    @Test("malformed input throws")
    func malformedInput() throws {
        #expect(throws: LoaderError.self) {
            _ = try SVGLoader().parse("<svg><path")
        }
        #expect(throws: LoaderError.self) {
            _ = try SVGLoader().parse("<svg><path d=\"M 0 0 L .\"/></svg>")
        }
        #expect(throws: LoaderError.self) {
            _ = try SVGLoader().parse("<svg><polygon points=\".\"/></svg>")
        }
    }
}
