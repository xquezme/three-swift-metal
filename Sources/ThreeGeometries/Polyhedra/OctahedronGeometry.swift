import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// A geometry for an octahedron.
///
/// ```js
/// const geometry = new THREE.OctahedronGeometry();
/// const material = new THREE.MeshBasicMaterial( { color: 0xffff00 } );
/// const octahedron = new THREE.Mesh( geometry, material );
/// scene.add( octahedron );
/// ```
///
/// ```swift
/// let geometry = OctahedronGeometry()
/// geometry.computeBoundingSphere()
/// ```
@MainActor
@ThreeFlag("isOctahedronGeometry")
public final class OctahedronGeometry: PolyhedronGeometry {
    /// The constructor parameters used to generate the geometry.
    public typealias Parameters = PolyhedronGeometry.Parameters

    public init(_ radius: CGFloat = 1, _ detail: Int = 0) {
        let vertices: [CGFloat] = [
            1, 0, 0, -1, 0, 0, 0, 1, 0,
            0, -1, 0, 0, 0, 1, 0, 0, -1,
        ]
        let indices: [Int] = [
            0, 2, 4, 0, 4, 3, 0, 3, 5,
            0, 5, 2, 1, 2, 5, 1, 5, 3,
            1, 3, 4, 1, 4, 2,
        ]
        super.init(vertices, indices, radius, detail)
        type = "OctahedronGeometry"
        parameters = Parameters(vertices: vertices, indices: indices, radius: radius, detail: detail)
    }

    public override func clone() -> OctahedronGeometry {
        let cloned = OctahedronGeometry()
        return cloned.copy(self)
    }

    override var parameterValues: [String: Any]? {
        [
            "radius": parameters.radius,
            "detail": parameters.detail,
        ]
    }
}
