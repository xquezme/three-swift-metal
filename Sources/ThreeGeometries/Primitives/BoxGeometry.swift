import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// A geometry for a rectangular cuboid with a given width, height, and depth.
///
/// On creation, the cuboid is centred on the origin, with each edge parallel to one
/// of the axes.
///
/// ```js
/// const geometry = new THREE.BoxGeometry( 1, 1, 1 );
/// const material = new THREE.MeshBasicMaterial( { color: 0x00ff00 } );
/// const cube = new THREE.Mesh( geometry, material );
/// scene.add( cube );
/// ```
///
/// ```swift
/// let geometry = BoxGeometry(1, 1, 1)
/// geometry.computeBoundingBox()
/// ```
@MainActor
@ThreeFlag("isBoxGeometry")
public final class BoxGeometry: BufferGeometry {
    /// The constructor parameters used to generate the geometry.
    @ThreeMemberwiseInit
    public struct Parameters: Sendable, Equatable {
        @ThreeInit(default: 1)
        public var width: CGFloat
        @ThreeInit(default: 1)
        public var height: CGFloat
        @ThreeInit(default: 1)
        public var depth: CGFloat
        @ThreeInit(default: 1)
        public var widthSegments: CGFloat
        @ThreeInit(default: 1)
        public var heightSegments: CGFloat
        @ThreeInit(default: 1)
        public var depthSegments: CGFloat
    }

    /// The constructor parameters used to generate the geometry.
    public var parameters: Parameters

    public init(
        _ width: CGFloat = 1,
        _ height: CGFloat = 1,
        _ depth: CGFloat = 1,
        _ widthSegments: CGFloat = 1,
        _ heightSegments: CGFloat = 1,
        _ depthSegments: CGFloat = 1,
    ) {
        parameters = Parameters(
            width: width,
            height: height,
            depth: depth,
            widthSegments: widthSegments,
            heightSegments: heightSegments,
            depthSegments: depthSegments,
        )
        super.init()
        type = "BoxGeometry"

        let gridX = Int(floor(widthSegments))
        let gridY = Int(floor(heightSegments))
        let gridZ = Int(floor(depthSegments))

        var indices: [Int] = []
        var vertices: [CGFloat] = []
        var normals: [CGFloat] = []
        var uvs: [CGFloat] = []

        var numberOfVertices = 0
        var groupStart = 0

        func buildPlane(
            _ u: Int,
            _ v: Int,
            _ w: Int,
            _ udir: CGFloat,
            _ vdir: CGFloat,
            _ width: CGFloat,
            _ height: CGFloat,
            _ depth: CGFloat,
            _ gridX: Int,
            _ gridY: Int,
            _ materialIndex: Int,
        ) {
            let segmentWidth = width / CGFloat(gridX)
            let segmentHeight = height / CGFloat(gridY)

            let widthHalf = width / 2
            let heightHalf = height / 2
            let depthHalf = depth / 2

            let gridX1 = gridX + 1
            let gridY1 = gridY + 1

            var vertexCounter = 0
            var groupCount = 0
            var vector = Vector3()

            for iy in 0..<gridY1 {
                let y = CGFloat(iy) * segmentHeight - heightHalf
                for ix in 0..<gridX1 {
                    let x = CGFloat(ix) * segmentWidth - widthHalf

                    setVectorComponent(&vector, axis: u, value: x * udir)
                    setVectorComponent(&vector, axis: v, value: y * vdir)
                    setVectorComponent(&vector, axis: w, value: depthHalf)

                    vertices.append(vector.x)
                    vertices.append(vector.y)
                    vertices.append(vector.z)

                    setVectorComponent(&vector, axis: u, value: 0)
                    setVectorComponent(&vector, axis: v, value: 0)
                    setVectorComponent(&vector, axis: w, value: depth > 0 ? 1 : -1)

                    normals.append(vector.x)
                    normals.append(vector.y)
                    normals.append(vector.z)

                    uvs.append(CGFloat(ix) / CGFloat(gridX))
                    uvs.append(1 - CGFloat(iy) / CGFloat(gridY))

                    vertexCounter += 1
                }
            }

            for iy in 0..<gridY {
                for ix in 0..<gridX {
                    let a = numberOfVertices + ix + gridX1 * iy
                    let b = numberOfVertices + ix + gridX1 * (iy + 1)
                    let c = numberOfVertices + (ix + 1) + gridX1 * (iy + 1)
                    let d = numberOfVertices + (ix + 1) + gridX1 * iy

                    indices.append(a)
                    indices.append(b)
                    indices.append(d)
                    indices.append(b)
                    indices.append(c)
                    indices.append(d)

                    groupCount += 6
                }
            }

            addGroup(groupStart, groupCount, materialIndex)
            groupStart += groupCount
            numberOfVertices += vertexCounter
        }

        buildPlane(2, 1, 0, -1, -1, depth, height, width, gridZ, gridY, 0)
        buildPlane(2, 1, 0, 1, -1, depth, height, -width, gridZ, gridY, 1)
        buildPlane(0, 2, 1, 1, 1, width, depth, height, gridX, gridZ, 2)
        buildPlane(0, 2, 1, 1, -1, width, depth, -height, gridX, gridZ, 3)
        buildPlane(0, 1, 2, 1, -1, width, height, depth, gridX, gridY, 4)
        buildPlane(0, 1, 2, -1, -1, width, height, -depth, gridX, gridY, 5)

        setIndex(indices)
        setAttribute("position", Float32BufferAttribute(vertices, 3))
        setAttribute("normal", Float32BufferAttribute(normals, 3))
        setAttribute("uv", Float32BufferAttribute(uvs, 2))
    }

    @discardableResult
    public override func copy(_ source: BufferGeometry) -> Self {
        super.copy(source)
        if let source = source as? BoxGeometry {
            parameters = source.parameters
        }
        return self
    }

    public override func clone() -> BoxGeometry {
        let cloned = BoxGeometry()
        return cloned.copy(self)
    }

    override var parameterValues: [String: Any]? {
        [
            "width": parameters.width,
            "height": parameters.height,
            "depth": parameters.depth,
            "widthSegments": parameters.widthSegments,
            "heightSegments": parameters.heightSegments,
            "depthSegments": parameters.depthSegments,
        ]
    }
}
