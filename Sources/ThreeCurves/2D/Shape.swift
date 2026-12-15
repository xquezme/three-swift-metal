import ThreeCore
import ThreeMacros
import ThreeMath

/// A 2D shape defined by a path with optional holes.
///
/// ```js
/// const heartShape = new THREE.Shape();
/// heartShape.moveTo( 25, 25 );
/// heartShape.bezierCurveTo( 25, 25, 20, 0, 0, 0 );
/// heartShape.bezierCurveTo( - 30, 0, - 30, 35, - 30, 35 );
/// heartShape.bezierCurveTo( - 30, 55, - 10, 77, 25, 95 );
/// heartShape.bezierCurveTo( 60, 77, 80, 55, 80, 35 );
/// heartShape.bezierCurveTo( 80, 35, 80, 0, 50, 0 );
/// heartShape.bezierCurveTo( 35, 0, 25, 25, 25, 25 );
/// const contours = heartShape.extractPoints( 12 );
/// ```
///
/// ```swift
/// let heartShape = Shape()
/// heartShape.moveTo(25, 25)
/// heartShape.bezierCurveTo(25, 25, 20, 0, 0, 0)
/// heartShape.bezierCurveTo(-30, 0, -30, 35, -30, 35)
/// heartShape.bezierCurveTo(-30, 55, -10, 77, 25, 95)
/// heartShape.bezierCurveTo(60, 77, 80, 55, 80, 35)
/// heartShape.bezierCurveTo(80, 35, 80, 0, 50, 0)
/// heartShape.bezierCurveTo(35, 0, 25, 25, 25, 25)
/// let contours = heartShape.extractPoints(12)
/// ```
@MainActor
open class Shape: Path {
    /// The shape contour and its hole contours.
    ///
    /// ```js
    /// const { shape, holes } = shape.extractPoints( 12 );
    /// ```
    ///
    /// ```swift
    /// let contours = shape.extractPoints(12)
    /// let points = contours.shape
    /// let holePoints = contours.holes
    /// ```
    @ThreeMemberwiseInit
    public struct ExtractPoints: Sendable, Equatable {
        @ThreeInit(default: [])
        public var shape: [Vector2]
        @ThreeInit(default: [])
        public var holes: [[Vector2]]
    }

    /// The UUID of the shape.
    public var uuid: String = MathUtils.generateUUID()

    /// The holes of the shape. Hole contours use the opposite winding order of the outer shape.
    public var holes: [Path] = []

    public required init() {
        super.init()
        type = "Shape"
    }

    public convenience init(_ points: [Vector2]? = nil) {
        self.init()
        if let points {
            _ = setFromPoints(points)
        }
    }

    /// Returns the points of each hole contour sampled at `divisions`.
    public func getPointsHoles(_ divisions: Int) -> [[Vector2]] {
        holes.map { $0.getPoints(divisions) }
    }

    /// Returns the sampled outer contour and hole contours.
    public func extractPoints(_ divisions: Int) -> ExtractPoints {
        ExtractPoints(
            shape: getPoints(divisions),
            holes: getPointsHoles(divisions),
        )
    }

    @discardableResult
    public override func copy(_ source: Curve<Vector2>) -> Self {
        super.copy(source)
        holes = []
        if let source = source as? Shape {
            holes = source.holes.map { $0.clone() }
        }
        return self
    }

    public override func toJSON() -> [String: Any] {
        var data = super.toJSON()
        data["uuid"] = uuid
        data["holes"] = holes.map { $0.toJSON() }
        return data
    }

    @discardableResult
    public override func fromJSON(_ json: [String: Any]) -> Self {
        super.fromJSON(json)
        if let uuid = JSONSupport.string(json["uuid"]) {
            self.uuid = uuid
        }
        holes = []
        if let items = JSONSupport.array(json["holes"]) {
            for item in items {
                guard let holeJSON = JSONSupport.dictionary(item) else { continue }
                let hole = Path()
                hole.fromJSON(holeJSON)
                holes.append(hole)
            }
        }
        return self
    }
}
