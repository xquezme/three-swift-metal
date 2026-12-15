import CoreGraphics
import ThreeMath

/// A 2D path representation with methods similar to the 2D Canvas API.
///
/// ```js
/// const path = new THREE.Path();
/// path.lineTo( 0, 0.8 );
/// path.quadraticCurveTo( 0, 1, 0.2, 1 );
/// path.lineTo( 1, 1 );
/// const points = path.getPoints();
/// ```
///
/// ```swift
/// let path = Path()
/// path.lineTo(0, 0.8)
/// path.quadraticCurveTo(0, 1, 0.2, 1)
/// path.lineTo(1, 1)
/// let points = path.getPoints()
/// ```
@MainActor
open class Path: CurvePath<Vector2> {
    /// The current offset of the path. New curves start here.
    public var currentPoint: Vector2 = Vector2()

    public required init() {
        super.init()
        type = "Path"
    }

    public convenience init(_ points: [Vector2]? = nil) {
        self.init()
        if let points {
            _ = setFromPoints(points)
        }
    }

    /// Creates a path from the given points as a sequence of `LineCurve` instances.
    @discardableResult
    public func setFromPoints(_ points: [Vector2]) -> Self {
        guard let first = points.first else { return self }
        moveTo(first.x, first.y)
        for i in 1..<points.count {
            lineTo(points[i].x, points[i].y)
        }
        return self
    }

    /// Moves `currentPoint` to the given point.
    @discardableResult
    public func moveTo(_ x: CGFloat, _ y: CGFloat) -> Self {
        currentPoint.set(x, y)
        return self
    }

    /// Adds a `LineCurve` from the current point to the given point.
    @discardableResult
    public func lineTo(_ x: CGFloat, _ y: CGFloat) -> Self {
        let curve = LineCurve(currentPoint.clone(), Vector2(x, y))
        curves.append(curve)
        currentPoint.set(x, y)
        return self
    }

    /// Adds a `QuadraticBezierCurve` from the current point to the end point.
    @discardableResult
    public func quadraticCurveTo(_ aCPx: CGFloat, _ aCPy: CGFloat, _ aX: CGFloat, _ aY: CGFloat) -> Self {
        let curve = QuadraticBezierCurve(
            currentPoint.clone(),
            Vector2(aCPx, aCPy),
            Vector2(aX, aY),
        )
        curves.append(curve)
        currentPoint.set(aX, aY)
        return self
    }

    /// Adds a `CubicBezierCurve` from the current point to the end point.
    @discardableResult
    public func bezierCurveTo(
        _ aCP1x: CGFloat,
        _ aCP1y: CGFloat,
        _ aCP2x: CGFloat,
        _ aCP2y: CGFloat,
        _ aX: CGFloat,
        _ aY: CGFloat,
    ) -> Self {
        let curve = CubicBezierCurve(
            currentPoint.clone(),
            Vector2(aCP1x, aCP1y),
            Vector2(aCP2x, aCP2y),
            Vector2(aX, aY),
        )
        curves.append(curve)
        currentPoint.set(aX, aY)
        return self
    }

    /// Adds a `SplineCurve` through the given points starting at the current point.
    @discardableResult
    public func splineThru(_ pts: [Vector2]) -> Self {
        guard let last = pts.last else { return self }
        let npts = [currentPoint.clone()] + pts
        curves.append(SplineCurve(npts))
        currentPoint.copy(last)
        return self
    }

    /// Adds a circular arc as an `EllipseCurve` positioned relative to the current point.
    @discardableResult
    public func arc(
        _ aX: CGFloat = 0,
        _ aY: CGFloat = 0,
        _ aRadius: CGFloat = 1,
        _ aStartAngle: CGFloat = 0,
        _ aEndAngle: CGFloat = CGFloat.pi * 2,
        _ aClockwise: Bool = false,
    ) -> Self {
        let x0 = currentPoint.x
        let y0 = currentPoint.y
        absarc(aX + x0, aY + y0, aRadius, aStartAngle, aEndAngle, aClockwise)
        return self
    }

    /// Adds an absolutely positioned circular arc as an `EllipseCurve`.
    @discardableResult
    public func absarc(
        _ aX: CGFloat = 0,
        _ aY: CGFloat = 0,
        _ aRadius: CGFloat = 1,
        _ aStartAngle: CGFloat = 0,
        _ aEndAngle: CGFloat = CGFloat.pi * 2,
        _ aClockwise: Bool = false,
    ) -> Self {
        absellipse(aX, aY, aRadius, aRadius, aStartAngle, aEndAngle, aClockwise)
        return self
    }

    /// Adds an ellipse as an `EllipseCurve` positioned relative to the current point.
    @discardableResult
    public func ellipse(
        _ aX: CGFloat = 0,
        _ aY: CGFloat = 0,
        _ xRadius: CGFloat = 1,
        _ yRadius: CGFloat = 1,
        _ aStartAngle: CGFloat = 0,
        _ aEndAngle: CGFloat = CGFloat.pi * 2,
        _ aClockwise: Bool = false,
        _ aRotation: CGFloat = 0,
    ) -> Self {
        let x0 = currentPoint.x
        let y0 = currentPoint.y
        absellipse(
            aX + x0,
            aY + y0,
            xRadius,
            yRadius,
            aStartAngle,
            aEndAngle,
            aClockwise,
            aRotation,
        )
        return self
    }

    /// Adds an absolutely positioned ellipse as an `EllipseCurve`.
    @discardableResult
    public func absellipse(
        _ aX: CGFloat = 0,
        _ aY: CGFloat = 0,
        _ xRadius: CGFloat = 1,
        _ yRadius: CGFloat = 1,
        _ aStartAngle: CGFloat = 0,
        _ aEndAngle: CGFloat = CGFloat.pi * 2,
        _ aClockwise: Bool = false,
        _ aRotation: CGFloat = 0,
    ) -> Self {
        let curve = EllipseCurve(
            aX,
            aY,
            xRadius,
            yRadius,
            aStartAngle,
            aEndAngle,
            aClockwise,
            aRotation,
        )

        if !curves.isEmpty {
            let firstPoint = curve.getPoint(0)
            if !firstPoint.equals(currentPoint) {
                lineTo(firstPoint.x, firstPoint.y)
            }
        }

        curves.append(curve)
        let lastPoint = curve.getPoint(1)
        currentPoint.copy(lastPoint)
        return self
    }

    @discardableResult
    public override func copy(_ source: Curve<Vector2>) -> Self {
        super.copy(source)
        if let source = source as? Path {
            currentPoint.copy(source.currentPoint)
        }
        return self
    }

    public override func toJSON() -> [String: Any] {
        var data = super.toJSON()
        data["currentPoint"] = currentPoint.toArray()
        return data
    }

    @discardableResult
    public override func fromJSON(_ json: [String: Any]) -> Self {
        super.fromJSON(json)
        if let value = CurveJSON.vector2(json["currentPoint"]) {
            currentPoint = value
        }
        return self
    }
}
