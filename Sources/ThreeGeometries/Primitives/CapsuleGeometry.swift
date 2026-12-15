import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// A geometry for a capsule.
///
/// ```js
/// const geometry = new THREE.CapsuleGeometry( 1, 1, 4, 8, 1 );
/// const material = new THREE.MeshBasicMaterial( { color: 0x00ff00 } );
/// const capsule = new THREE.Mesh( geometry, material );
/// scene.add( capsule );
/// ```
///
/// ```swift
/// let geometry = CapsuleGeometry(1, 1, 4, 8, 1)
/// geometry.computeBoundingBox()
/// ```
@MainActor
@ThreeFlag("isCapsuleGeometry")
public final class CapsuleGeometry: BufferGeometry {
    /// The constructor parameters used to generate the geometry.
    @ThreeMemberwiseInit
    public struct Parameters: Sendable, Equatable {
        @ThreeInit(default: 1)
        public var radius: CGFloat
        @ThreeInit(default: 1)
        public var height: CGFloat
        @ThreeInit(default: 4)
        public var capSegments: CGFloat
        @ThreeInit(default: 8)
        public var radialSegments: CGFloat
        @ThreeInit(default: 1)
        public var heightSegments: CGFloat
    }

    /// The constructor parameters used to generate the geometry.
    public var parameters: Parameters

    public init(
        _ radius: CGFloat = 1,
        _ height: CGFloat = 1,
        _ capSegments: CGFloat = 4,
        _ radialSegments: CGFloat = 8,
        _ heightSegments: CGFloat = 1,
    ) {
        parameters = Parameters(
            radius: radius,
            height: height,
            capSegments: capSegments,
            radialSegments: radialSegments,
            heightSegments: heightSegments,
        )
        super.init()
        type = "CapsuleGeometry"

        let height = Swift.max(0, height)
        let capCount = Swift.max(1, Int(floor(capSegments)))
        let radialCount = Swift.max(3, Int(floor(radialSegments)))
        let heightCount = Swift.max(1, Int(floor(heightSegments)))

        var indices: [Int] = []
        var vertices: [CGFloat] = []
        var normals: [CGFloat] = []
        var uvs: [CGFloat] = []

        let halfHeight = height / 2
        let capArcLength = (.pi / 2) * radius
        let cylinderPartLength = height
        let totalArcLength = 2 * capArcLength + cylinderPartLength

        let numVerticalSegments = capCount * 2 + heightCount
        let verticesPerRow = radialCount + 1

        var normal = Vector3()
        var vertex = Vector3()

        for iy in 0...numVerticalSegments {
            var currentArcLength: CGFloat = 0
            var profileY: CGFloat = 0
            var profileRadius: CGFloat = 0
            var normalYComponent: CGFloat = 0

            if iy <= capCount {
                let segmentProgress = CGFloat(iy) / CGFloat(capCount)
                let angle = (segmentProgress * .pi) / 2
                profileY = -halfHeight - radius * cos(angle)
                profileRadius = radius * sin(angle)
                normalYComponent = -radius * cos(angle)
                currentArcLength = segmentProgress * capArcLength
            } else if iy <= capCount + heightCount {
                let segmentProgress = CGFloat(iy - capCount) / CGFloat(heightCount)
                profileY = -halfHeight + segmentProgress * height
                profileRadius = radius
                normalYComponent = 0
                currentArcLength = capArcLength + segmentProgress * cylinderPartLength
            } else {
                let segmentProgress = CGFloat(iy - capCount - heightCount) / CGFloat(capCount)
                let angle = (segmentProgress * .pi) / 2
                profileY = halfHeight + radius * sin(angle)
                profileRadius = radius * cos(angle)
                normalYComponent = radius * sin(angle)
                currentArcLength = capArcLength + cylinderPartLength + segmentProgress * capArcLength
            }

            let v = Swift.max(0, Swift.min(1, currentArcLength / totalArcLength))

            var uOffset: CGFloat = 0
            if iy == 0 {
                uOffset = 0.5 / CGFloat(radialCount)
            } else if iy == numVerticalSegments {
                uOffset = -0.5 / CGFloat(radialCount)
            }

            for ix in 0...radialCount {
                let u = CGFloat(ix) / CGFloat(radialCount)
                let theta = u * .pi * 2

                let sinTheta = sin(theta)
                let cosTheta = cos(theta)

                vertex.x = -profileRadius * cosTheta
                vertex.y = profileY
                vertex.z = profileRadius * sinTheta
                vertices.append(vertex.x)
                vertices.append(vertex.y)
                vertices.append(vertex.z)

                normal.set(-profileRadius * cosTheta, normalYComponent, profileRadius * sinTheta)
                normal.normalize()
                normals.append(normal.x)
                normals.append(normal.y)
                normals.append(normal.z)

                uvs.append(u + uOffset)
                uvs.append(v)
            }

            if iy > 0 {
                let prevIndexRow = (iy - 1) * verticesPerRow
                for ix in 0..<radialCount {
                    let i1 = prevIndexRow + ix
                    let i2 = prevIndexRow + ix + 1
                    let i3 = iy * verticesPerRow + ix
                    let i4 = iy * verticesPerRow + ix + 1

                    indices.append(i1)
                    indices.append(i2)
                    indices.append(i3)
                    indices.append(i2)
                    indices.append(i4)
                    indices.append(i3)
                }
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
        if let source = source as? CapsuleGeometry {
            parameters = source.parameters
        }
        return self
    }

    public override func clone() -> CapsuleGeometry {
        let cloned = CapsuleGeometry()
        return cloned.copy(self)
    }

    override var parameterValues: [String: Any]? {
        [
            "radius": parameters.radius,
            "height": parameters.height,
            "capSegments": parameters.capSegments,
            "radialSegments": parameters.radialSegments,
            "heightSegments": parameters.heightSegments,
        ]
    }
}
