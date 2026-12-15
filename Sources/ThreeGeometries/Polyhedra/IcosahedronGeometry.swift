import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// A geometry for an icosahedron.
///
/// ```js
/// const geometry = new THREE.IcosahedronGeometry();
/// const material = new THREE.MeshBasicMaterial( { color: 0xffff00 } );
/// const icosahedron = new THREE.Mesh( geometry, material );
/// scene.add( icosahedron );
/// ```
///
/// ```swift
/// let geometry = IcosahedronGeometry()
/// geometry.computeBoundingSphere()
/// ```
@MainActor
@ThreeFlag("isIcosahedronGeometry")
public final class IcosahedronGeometry: PolyhedronGeometry {
    /// The constructor parameters used to generate the geometry.
    public typealias Parameters = PolyhedronGeometry.Parameters

    public init(_ radius: CGFloat = 1, _ detail: Int = 0) {
        let t = (1 + sqrt(CGFloat(5))) / 2
        let vertices: [CGFloat] = [
            -1, t, 0, 1, t, 0, -1, -t, 0, 1, -t, 0,
            0, -1, t, 0, 1, t, 0, -1, -t, 0, 1, -t,
            t, 0, -1, t, 0, 1, -t, 0, -1, -t, 0, 1,
        ]
        let indices: [Int] = [
            0, 11, 5, 0, 5, 1, 0, 1, 7, 0, 7, 10, 0, 10, 11,
            1, 5, 9, 5, 11, 4, 11, 10, 2, 10, 7, 6, 7, 1, 8,
            3, 9, 4, 3, 4, 2, 3, 2, 6, 3, 6, 8, 3, 8, 9,
            4, 9, 5, 2, 4, 11, 6, 2, 10, 8, 6, 7, 9, 8, 1,
        ]
        super.init(vertices, indices, radius, detail)
        type = "IcosahedronGeometry"
        parameters = Parameters(vertices: vertices, indices: indices, radius: radius, detail: detail)
    }

    public override func clone() -> IcosahedronGeometry {
        let cloned = IcosahedronGeometry()
        return cloned.copy(self)
    }

    override var parameterValues: [String: Any]? {
        [
            "radius": parameters.radius,
            "detail": parameters.detail,
        ]
    }
}
