import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// A geometry for a torus.
///
/// ```js
/// const geometry = new THREE.TorusGeometry( 10, 3, 16, 100 );
/// const material = new THREE.MeshBasicMaterial( { color: 0xffff00 } );
/// const torus = new THREE.Mesh( geometry, material );
/// scene.add( torus );
/// ```
///
/// ```swift
/// let geometry = TorusGeometry(10, 3, 16, 100)
/// geometry.computeBoundingSphere()
/// ```
@MainActor
@ThreeFlag("isTorusGeometry")
public final class TorusGeometry: BufferGeometry {
    /// The constructor parameters used to generate the geometry.
    @ThreeMemberwiseInit
    public struct Parameters: Sendable, Equatable {
        @ThreeInit(default: 1)
        public var radius: CGFloat
        @ThreeInit(default: 0.4)
        public var tube: CGFloat
        @ThreeInit(default: 12)
        public var radialSegments: CGFloat
        @ThreeInit(default: 48)
        public var tubularSegments: CGFloat
        @ThreeInit(default: CGFloat.pi * 2)
        public var arc: CGFloat
        @ThreeInit(default: 0)
        public var thetaStart: CGFloat
        @ThreeInit(default: CGFloat.pi * 2)
        public var thetaLength: CGFloat
    }

    /// The constructor parameters used to generate the geometry.
    public var parameters: Parameters

    public init(
        _ radius: CGFloat = 1,
        _ tube: CGFloat = 0.4,
        _ radialSegments: CGFloat = 12,
        _ tubularSegments: CGFloat = 48,
        _ arc: CGFloat = .pi * 2,
        _ thetaStart: CGFloat = 0,
        _ thetaLength: CGFloat = .pi * 2,
    ) {
        parameters = Parameters(
            radius: radius,
            tube: tube,
            radialSegments: radialSegments,
            tubularSegments: tubularSegments,
            arc: arc,
            thetaStart: thetaStart,
            thetaLength: thetaLength,
        )
        super.init()
        type = "TorusGeometry"

        let radialCount = Int(floor(radialSegments))
        let tubularCount = Int(floor(tubularSegments))

        var indices: [Int] = []
        var vertices: [CGFloat] = []
        var normals: [CGFloat] = []
        var uvs: [CGFloat] = []

        var center = Vector3()
        var vertex = Vector3()
        var normal = Vector3()

        for j in 0...radialCount {
            let v = thetaStart + (CGFloat(j) / CGFloat(radialCount)) * thetaLength

            for i in 0...tubularCount {
                let u = CGFloat(i) / CGFloat(tubularCount) * arc

                vertex.x = (radius + tube * cos(v)) * cos(u)
                vertex.y = (radius + tube * cos(v)) * sin(u)
                vertex.z = tube * sin(v)

                vertices.append(vertex.x)
                vertices.append(vertex.y)
                vertices.append(vertex.z)

                center.x = radius * cos(u)
                center.y = radius * sin(u)
                normal.subVectors(vertex, center)
                normal.normalize()
                normals.append(normal.x)
                normals.append(normal.y)
                normals.append(normal.z)

                uvs.append(CGFloat(i) / CGFloat(tubularCount))
                uvs.append(CGFloat(j) / CGFloat(radialCount))
            }
        }

        for j in 1...Swift.max(1, radialCount) where j <= radialCount {
            for i in 1...Swift.max(1, tubularCount) where i <= tubularCount {
                let a = (tubularCount + 1) * j + i - 1
                let b = (tubularCount + 1) * (j - 1) + i - 1
                let c = (tubularCount + 1) * (j - 1) + i
                let d = (tubularCount + 1) * j + i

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
        if let source = source as? TorusGeometry {
            parameters = source.parameters
        }
        return self
    }

    public override func clone() -> TorusGeometry {
        let cloned = TorusGeometry()
        return cloned.copy(self)
    }

    override var parameterValues: [String: Any]? {
        [
            "radius": parameters.radius,
            "tube": parameters.tube,
            "radialSegments": parameters.radialSegments,
            "tubularSegments": parameters.tubularSegments,
            "arc": parameters.arc,
            "thetaStart": parameters.thetaStart,
            "thetaLength": parameters.thetaLength,
        ]
    }
}
