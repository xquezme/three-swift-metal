import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// A geometry for a tetrahedron.
///
/// ```js
/// const geometry = new THREE.TetrahedronGeometry();
/// const material = new THREE.MeshBasicMaterial( { color: 0xffff00 } );
/// const tetrahedron = new THREE.Mesh( geometry, material );
/// scene.add( tetrahedron );
/// ```
///
/// ```swift
/// let geometry = TetrahedronGeometry()
/// geometry.computeBoundingSphere()
/// ```
@MainActor
@ThreeFlag("isTetrahedronGeometry")
public final class TetrahedronGeometry: PolyhedronGeometry {
    /// The constructor parameters used to generate the geometry.
    public typealias Parameters = PolyhedronGeometry.Parameters

    public init(_ radius: CGFloat = 1, _ detail: Int = 0) {
        let vertices: [CGFloat] = [
            1, 1, 1, -1, -1, 1, -1, 1, -1, 1, -1, -1,
        ]
        let indices: [Int] = [
            2, 1, 0, 0, 3, 2, 1, 3, 0, 2, 3, 1,
        ]
        super.init(vertices, indices, radius, detail)
        type = "TetrahedronGeometry"
        parameters = Parameters(vertices: vertices, indices: indices, radius: radius, detail: detail)
    }

    public override func clone() -> TetrahedronGeometry {
        let cloned = TetrahedronGeometry()
        return cloned.copy(self)
    }

    override var parameterValues: [String: Any]? {
        [
            "radius": parameters.radius,
            "detail": parameters.detail,
        ]
    }
}
