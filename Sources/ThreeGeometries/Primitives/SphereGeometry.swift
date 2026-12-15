import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// A geometry for a sphere.
///
/// ```js
/// const geometry = new THREE.SphereGeometry( 15, 32, 16 );
/// const material = new THREE.MeshBasicMaterial( { color: 0xffff00 } );
/// const sphere = new THREE.Mesh( geometry, material );
/// scene.add( sphere );
/// ```
///
/// ```swift
/// let geometry = SphereGeometry(15, 32, 16)
/// geometry.computeBoundingSphere()
/// ```
@MainActor
@ThreeFlag("isSphereGeometry")
public final class SphereGeometry: BufferGeometry {
    /// The constructor parameters used to generate the geometry.
    @ThreeMemberwiseInit
    public struct Parameters: Sendable, Equatable {
        @ThreeInit(default: 1)
        public var radius: CGFloat
        @ThreeInit(default: 32)
        public var widthSegments: CGFloat
        @ThreeInit(default: 16)
        public var heightSegments: CGFloat
        @ThreeInit(default: 0)
        public var phiStart: CGFloat
        @ThreeInit(default: CGFloat.pi * 2)
        public var phiLength: CGFloat
        @ThreeInit(default: 0)
        public var thetaStart: CGFloat
        @ThreeInit(default: CGFloat.pi)
        public var thetaLength: CGFloat
    }

    /// The constructor parameters used to generate the geometry.
    public var parameters: Parameters

    public init(
        _ radius: CGFloat = 1,
        _ widthSegments: CGFloat = 32,
        _ heightSegments: CGFloat = 16,
        _ phiStart: CGFloat = 0,
        _ phiLength: CGFloat = .pi * 2,
        _ thetaStart: CGFloat = 0,
        _ thetaLength: CGFloat = .pi,
    ) {
        parameters = Parameters(
            radius: radius,
            widthSegments: widthSegments,
            heightSegments: heightSegments,
            phiStart: phiStart,
            phiLength: phiLength,
            thetaStart: thetaStart,
            thetaLength: thetaLength,
        )
        super.init()
        type = "SphereGeometry"

        let widthCount = Swift.max(3, Int(floor(widthSegments)))
        let heightCount = Swift.max(2, Int(floor(heightSegments)))
        let thetaEnd = Swift.min(thetaStart + thetaLength, .pi)

        var index = 0
        var grid: [[Int]] = []

        var vertex = Vector3()
        var normal = Vector3()

        var indices: [Int] = []
        var vertices: [CGFloat] = []
        var normals: [CGFloat] = []
        var uvs: [CGFloat] = []

        for iy in 0...heightCount {
            var verticesRow: [Int] = []
            let v = CGFloat(iy) / CGFloat(heightCount)
            let theta = thetaStart + v * thetaLength

            let y = radius * cos(theta)
            let ringRadius = sqrt(radius * radius - y * y)

            var uOffset: CGFloat = 0
            if iy == 0 && thetaStart == 0 {
                uOffset = 0.5 / CGFloat(widthCount)
            } else if iy == heightCount && thetaEnd == .pi {
                uOffset = -0.5 / CGFloat(widthCount)
            }

            for ix in 0...widthCount {
                let u = CGFloat(ix) / CGFloat(widthCount)
                let phi = phiStart + u * phiLength

                vertex.x = -ringRadius * cos(phi)
                vertex.y = y
                vertex.z = ringRadius * sin(phi)

                vertices.append(vertex.x)
                vertices.append(vertex.y)
                vertices.append(vertex.z)

                normal.copy(vertex)
                normal.normalize()
                normals.append(normal.x)
                normals.append(normal.y)
                normals.append(normal.z)

                uvs.append(u + uOffset)
                uvs.append(1 - v)

                verticesRow.append(index)
                index += 1
            }
            grid.append(verticesRow)
        }

        for iy in 0..<heightCount {
            for ix in 0..<widthCount {
                let a = grid[iy][ix + 1]
                let b = grid[iy][ix]
                let c = grid[iy + 1][ix]
                let d = grid[iy + 1][ix + 1]

                if iy != 0 || thetaStart > 0 {
                    indices.append(a)
                    indices.append(b)
                    indices.append(d)
                }
                if iy != heightCount - 1 || thetaEnd < .pi {
                    indices.append(b)
                    indices.append(c)
                    indices.append(d)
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
        if let source = source as? SphereGeometry {
            parameters = source.parameters
        }
        return self
    }

    public override func clone() -> SphereGeometry {
        let cloned = SphereGeometry()
        return cloned.copy(self)
    }

    override var parameterValues: [String: Any]? {
        [
            "radius": parameters.radius,
            "widthSegments": parameters.widthSegments,
            "heightSegments": parameters.heightSegments,
            "phiStart": parameters.phiStart,
            "phiLength": parameters.phiLength,
            "thetaStart": parameters.thetaStart,
            "thetaLength": parameters.thetaLength,
        ]
    }
}
