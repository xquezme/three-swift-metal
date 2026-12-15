import CoreGraphics
import ThreeCore
import ThreeMath

/// A curve that joins a sequence of connected curves.
///
/// ```js
/// const path = new THREE.CurvePath();
/// path.add( new THREE.LineCurve( new THREE.Vector2( 0, 0 ), new THREE.Vector2( 1, 1 ) ) );
/// const point = path.getPoint( 0.5 );
/// ```
///
/// ```swift
/// let path = CurvePath<Vector2>()
/// path.add(LineCurve(Vector2(0, 0), Vector2(1, 1)))
/// let point = path.getPoint(0.5)
/// ```
@MainActor
open class CurvePath<Point: CurvePoint>: Curve<Point> {
    /// The curves defining the path.
    public var curves: [Curve<Point>] = []

    /// Whether the path is automatically closed by a line curve.
    public var autoClose: Bool = false

    var cacheLengths: [CGFloat]?

    public required init() {
        super.init()
        type = "CurvePath"
    }

    /// Adds a curve to this curve path.
    public func add(_ curve: Curve<Point>) {
        curves.append(curve)
    }

    /// Adds a line curve from the end of the path back to its start when needed.
    @discardableResult
    public func closePath() -> Self {
        guard let first = curves.first, let last = curves.last else { return self }
        let startPoint = first.getPoint(0)
        let endPoint = last.getPoint(1)

        if !startPoint.equals(endPoint) {
            if let start2 = startPoint as? Vector2, let end2 = endPoint as? Vector2 {
                curves.append(LineCurve(end2, start2) as! Curve<Point>)
            } else if let start3 = startPoint as? Vector3, let end3 = endPoint as? Vector3 {
                curves.append(LineCurve3(end3, start3) as! Curve<Point>)
            }
        }

        return self
    }

    /// Returns a point on the path at the interpolation factor `t`.
    ///
    /// Returns a zero point when the path has no curves.
    public override func getPoint(_ t: CGFloat) -> Point {
        let d = t * getLength()
        let curveLengths = getCurveLengths()
        var i = 0

        while i < curveLengths.count {
            if curveLengths[i] >= d {
                let diff = curveLengths[i] - d
                let curve = curves[i]
                let segmentLength = curve.getLength()
                let u = segmentLength == 0 ? 0 : 1 - diff / segmentLength
                return curve.getPointAt(u)
            }
            i += 1
        }

        return Point()
    }

    /// Returns the total length of all curves in the path.
    public override func getLength() -> CGFloat {
        let lengths = getCurveLengths()
        return lengths.last ?? 0
    }

    /// Invalidates the curve length cache and recomputes it.
    public override func updateArcLengths() {
        needsUpdate = true
        cacheLengths = nil
        _ = getCurveLengths()
    }

    /// Returns the cumulative lengths of the curves in the path.
    public func getCurveLengths() -> [CGFloat] {
        if let cacheLengths, cacheLengths.count == curves.count {
            return cacheLengths
        }

        var lengths: [CGFloat] = []
        var sums: CGFloat = 0
        for curve in curves {
            sums += curve.getLength()
            lengths.append(sums)
        }

        cacheLengths = lengths
        return lengths
    }

    /// Samples the path at `divisions + 1` equally spaced arc lengths.
    public override func getSpacedPoints(_ divisions: Int = 40) -> [Point] {
        guard divisions >= 0 else { return [] }
        var points: [Point] = []
        points.reserveCapacity(divisions + 1)
        for i in 0...divisions {
            points.append(getPoint(CGFloat(i) / CGFloat(divisions)))
        }

        if autoClose, let first = points.first {
            points.append(first)
        }

        return points
    }

    /// Samples each curve in the path with a resolution chosen by curve type.
    public override func getPoints(_ divisions: Int = 12) -> [Point] {
        var points: [Point] = []
        var last: Point?

        for curve in curves {
            let resolution: Int
            if curve is EllipseCurve {
                resolution = divisions * 2
            } else if curve is LineCurve || curve is LineCurve3 {
                resolution = 1
            } else if let spline = curve as? SplineCurve {
                resolution = divisions * spline.points.count
            } else {
                resolution = divisions
            }

            for point in curve.getPoints(resolution) {
                if let last, last.equals(point) {
                    continue
                }
                points.append(point)
                last = point
            }
        }

        if autoClose, points.count > 1, let first = points.first, let last = points.last,
            !last.equals(first)
        {
            points.append(first)
        }

        return points
    }

    @discardableResult
    public override func copy(_ source: Curve<Point>) -> Self {
        super.copy(source)
        if let source = source as? CurvePath<Point> {
            curves = source.curves.map { $0.clone() }
            autoClose = source.autoClose
            cacheLengths = nil
        }
        return self
    }

    public override func toJSON() -> [String: Any] {
        var data = super.toJSON()
        data["autoClose"] = autoClose
        data["curves"] = curves.map { $0.toJSON() }
        return data
    }

    @discardableResult
    public override func fromJSON(_ json: [String: Any]) -> Self {
        super.fromJSON(json)
        if let autoClose = JSONSupport.bool(json["autoClose"]) {
            self.autoClose = autoClose
        }
        curves = []

        if let items = JSONSupport.array(json["curves"]) {
            for item in items {
                guard let curveJSON = JSONSupport.dictionary(item),
                    let type = JSONSupport.string(curveJSON["type"])
                else {
                    continue
                }

                if Point.self == Vector2.self {
                    if let curve = Curves.makeCurve2D(type) {
                        curve.fromJSON(curveJSON)
                        if let typed = curve as? Curve<Point> {
                            curves.append(typed)
                        }
                    }
                } else if Point.self == Vector3.self {
                    if let curve = Curves.makeCurve3D(type) {
                        curve.fromJSON(curveJSON)
                        if let typed = curve as? Curve<Point> {
                            curves.append(typed)
                        }
                    }
                }
            }
        }

        cacheLengths = nil
        return self
    }
}
