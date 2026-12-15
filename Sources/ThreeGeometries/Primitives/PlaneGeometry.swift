import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// A geometry for a plane.
///
/// ```js
/// const geometry = new THREE.PlaneGeometry( 1, 1 );
/// const material = new THREE.MeshBasicMaterial( { color: 0xffff00, side: THREE.DoubleSide } );
/// const plane = new THREE.Mesh( geometry, material );
/// scene.add( plane );
/// ```
///
/// ```swift
/// let geometry = PlaneGeometry(1, 1)
/// geometry.computeBoundingBox()
/// ```
@MainActor
@ThreeFlag("isPlaneGeometry")
public final class PlaneGeometry: BufferGeometry {
    /// The constructor parameters used to generate the geometry.
    @ThreeMemberwiseInit
    public struct Parameters: Sendable, Equatable {
        @ThreeInit(default: 1)
        public var width: CGFloat
        @ThreeInit(default: 1)
        public var height: CGFloat
        @ThreeInit(default: 1)
        public var widthSegments: CGFloat
        @ThreeInit(default: 1)
        public var heightSegments: CGFloat
    }

    /// The constructor parameters used to generate the geometry.
    public var parameters: Parameters

    public init(
        _ width: CGFloat = 1,
        _ height: CGFloat = 1,
        _ widthSegments: CGFloat = 1,
        _ heightSegments: CGFloat = 1,
    ) {
        parameters = Parameters(
            width: width,
            height: height,
            widthSegments: widthSegments,
            heightSegments: heightSegments,
        )
        super.init()
        type = "PlaneGeometry"

        let widthHalf = width / 2
        let heightHalf = height / 2

        let gridX = Int(floor(widthSegments))
        let gridY = Int(floor(heightSegments))
        let gridX1 = gridX + 1
        let gridY1 = gridY + 1

        let segmentWidth = width / CGFloat(gridX)
        let segmentHeight = height / CGFloat(gridY)

        var indices: [Int] = []
        var vertices: [CGFloat] = []
        var normals: [CGFloat] = []
        var uvs: [CGFloat] = []

        for iy in 0..<gridY1 {
            let y = CGFloat(iy) * segmentHeight - heightHalf
            for ix in 0..<gridX1 {
                let x = CGFloat(ix) * segmentWidth - widthHalf
                vertices.append(x)
                vertices.append(-y)
                vertices.append(0)

                normals.append(0)
                normals.append(0)
                normals.append(1)

                uvs.append(CGFloat(ix) / CGFloat(gridX))
                uvs.append(1 - CGFloat(iy) / CGFloat(gridY))
            }
        }

        for iy in 0..<gridY {
            for ix in 0..<gridX {
                let a = ix + gridX1 * iy
                let b = ix + gridX1 * (iy + 1)
                let c = (ix + 1) + gridX1 * (iy + 1)
                let d = (ix + 1) + gridX1 * iy

                indices.append(a)
                indices.append(b)
                indices.append(d)
                indices.append(b)
                indices.append(c)
                indices.append(d)
            }
        }

        setIndex(indices)
        setAttribute("position", Float32BufferAttribute(vertices, 3))
        setAttribute("normal", Float32BufferAttribute(normals, 3))
        setAttribute("uv", Float32BufferAttribute(uvs, 2))
    }

    @discardableResult
    public override func copy(_ source: BufferGeometry) -> Self {
        super.copy(source)
        if let source = source as? PlaneGeometry {
            parameters = source.parameters
        }
        return self
    }

    public override func clone() -> PlaneGeometry {
        let cloned = PlaneGeometry()
        return cloned.copy(self)
    }

    override var parameterValues: [String: Any]? {
        [
            "width": parameters.width,
            "height": parameters.height,
            "widthSegments": parameters.widthSegments,
            "heightSegments": parameters.heightSegments,
        ]
    }
}
