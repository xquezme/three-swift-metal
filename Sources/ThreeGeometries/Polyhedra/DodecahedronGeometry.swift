import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// A geometry for a dodecahedron.
///
/// ```js
/// const geometry = new THREE.DodecahedronGeometry();
/// const material = new THREE.MeshBasicMaterial( { color: 0xffff00 } );
/// const dodecahedron = new THREE.Mesh( geometry, material );
/// scene.add( dodecahedron );
/// ```
///
/// ```swift
/// let geometry = DodecahedronGeometry()
/// geometry.computeBoundingSphere()
/// ```
@MainActor
@ThreeFlag("isDodecahedronGeometry")
public final class DodecahedronGeometry: PolyhedronGeometry {
    /// The constructor parameters used to generate the geometry.
    public typealias Parameters = PolyhedronGeometry.Parameters

    public init(_ radius: CGFloat = 1, _ detail: Int = 0) {
        let t = (1 + sqrt(CGFloat(5))) / 2
        let r = 1 / t
        let vertices: [CGFloat] = [
            -1, -1, -1, -1, -1, 1,
            -1, 1, -1, -1, 1, 1,
            1, -1, -1, 1, -1, 1,
            1, 1, -1, 1, 1, 1,

            0, -r, -t, 0, -r, t,
            0, r, -t, 0, r, t,

            -r, -t, 0, -r, t, 0,
            r, -t, 0, r, t, 0,

            -t, 0, -r, t, 0, -r,
            -t, 0, r, t, 0, r,
        ]
        let indices: [Int] = [
            3, 11, 7, 3, 7, 15, 3, 15, 13,
            7, 19, 17, 7, 17, 6, 7, 6, 15,
            17, 4, 8, 17, 8, 10, 17, 10, 6,
            8, 0, 16, 8, 16, 2, 8, 2, 10,
            0, 12, 1, 0, 1, 18, 0, 18, 16,
            6, 10, 2, 6, 2, 13, 6, 13, 15,
            2, 16, 18, 2, 18, 3, 2, 3, 13,
            18, 1, 9, 18, 9, 11, 18, 11, 3,
            4, 14, 12, 4, 12, 0, 4, 0, 8,
            11, 9, 5, 11, 5, 19, 11, 19, 7,
            19, 5, 14, 19, 14, 4, 19, 4, 17,
            1, 12, 14, 1, 14, 5, 1, 5, 9,
        ]
        super.init(vertices, indices, radius, detail)
        type = "DodecahedronGeometry"
        parameters = Parameters(vertices: vertices, indices: indices, radius: radius, detail: detail)
    }

    public override func clone() -> DodecahedronGeometry {
        let cloned = DodecahedronGeometry()
        return cloned.copy(self)
    }

    override var parameterValues: [String: Any]? {
        [
            "radius": parameters.radius,
            "detail": parameters.detail,
        ]
    }
}
