import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// A geometry for a cone.
///
/// ```js
/// const geometry = new THREE.ConeGeometry( 5, 20, 32 );
/// const material = new THREE.MeshBasicMaterial( { color: 0xffff00 } );
/// const cone = new THREE.Mesh( geometry, material );
/// scene.add( cone );
/// ```
///
/// ```swift
/// let geometry = ConeGeometry(5, 20, 32)
/// geometry.computeBoundingBox()
/// ```
@MainActor
@ThreeFlag("isConeGeometry")
public final class ConeGeometry: CylinderGeometry {
    /// The constructor parameters used to generate the geometry.
    public typealias Parameters = CylinderGeometry.Parameters

    public init(
        _ radius: CGFloat = 1,
        _ height: CGFloat = 1,
        _ radialSegments: CGFloat = 32,
        _ heightSegments: CGFloat = 1,
        _ openEnded: Bool = false,
        _ thetaStart: CGFloat = 0,
        _ thetaLength: CGFloat = .pi * 2,
    ) {
        super.init(
            0,
            radius,
            height,
            radialSegments,
            heightSegments,
            openEnded,
            thetaStart,
            thetaLength,
        )
        type = "ConeGeometry"
        parameters = Parameters(
            radiusTop: 0,
            radiusBottom: radius,
            height: height,
            radialSegments: radialSegments,
            heightSegments: heightSegments,
            openEnded: openEnded,
            thetaStart: thetaStart,
            thetaLength: thetaLength,
        )
    }

    public override func clone() -> ConeGeometry {
        let cloned = ConeGeometry()
        return cloned.copy(self)
    }

    override var parameterValues: [String: Any]? {
        [
            "radius": parameters.radius,
            "height": parameters.height,
            "radialSegments": parameters.radialSegments,
            "heightSegments": parameters.heightSegments,
            "openEnded": parameters.openEnded,
            "thetaStart": parameters.thetaStart,
            "thetaLength": parameters.thetaLength,
        ]
    }
}
