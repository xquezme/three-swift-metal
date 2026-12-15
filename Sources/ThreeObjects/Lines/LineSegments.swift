import CoreGraphics
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath

/// A series of lines drawn between pairs of vertices.
///
/// ```js
/// const geometry = new THREE.BufferGeometry().setFromPoints( points );
/// const material = new THREE.LineBasicMaterial( { color: 0x0000ff } );
/// const segments = new THREE.LineSegments( geometry, material );
/// ```
///
/// ```swift
/// let geometry = BufferGeometry().setFromPoints(points)
/// let material = LineBasicMaterial(parameters: .init(color: 0x0000ff))
/// let segments = LineSegments(geometry, material)
/// ```
@MainActor
@ThreeFlag("isLineSegments")
open class LineSegments: Line {
    public required init() {
        super.init()
        type = "LineSegments"
    }

    @discardableResult
    public override func computeLineDistances() -> Self {
        if geometry.index == nil,
            let positionAttribute = readableGeometryAttribute(geometry, "position")
        {
            let count = positionAttribute.count
            var lineDistances = [CGFloat](repeating: 0, count: count)
            var start = Vector3()
            var end = Vector3()
            var i = 0
            while i + 1 < count {
                start.fromBufferAttribute(positionAttribute, i)
                end.fromBufferAttribute(positionAttribute, i + 1)
                lineDistances[i] = i == 0 ? 0 : lineDistances[i - 1]
                lineDistances[i + 1] = lineDistances[i] + start.distanceTo(end)
                i += 2
            }
            geometry.setAttribute(
                "lineDistance",
                Float32BufferAttribute(lineDistances, 1),
            )
        }
        return self
    }
}
