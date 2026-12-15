import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// A geometry for a two-dimensional ring.
///
/// ```js
/// const geometry = new THREE.RingGeometry( 1, 5, 32 );
/// const material = new THREE.MeshBasicMaterial( { color: 0xffff00, side: THREE.DoubleSide } );
/// const mesh = new THREE.Mesh( geometry, material );
/// scene.add( mesh );
/// ```
///
/// ```swift
/// let geometry = RingGeometry(1, 5, 32)
/// geometry.computeBoundingBox()
/// ```
@MainActor
@ThreeFlag("isRingGeometry")
public final class RingGeometry: BufferGeometry {
    /// The constructor parameters used to generate the geometry.
    @ThreeMemberwiseInit
    public struct Parameters: Sendable, Equatable {
        @ThreeInit(default: 0.5)
        public var innerRadius: CGFloat
        @ThreeInit(default: 1)
        public var outerRadius: CGFloat
        @ThreeInit(default: 32)
        public var thetaSegments: CGFloat
        @ThreeInit(default: 1)
        public var phiSegments: CGFloat
        @ThreeInit(default: 0)
        public var thetaStart: CGFloat
        @ThreeInit(default: CGFloat.pi * 2)
        public var thetaLength: CGFloat
    }

    /// The constructor parameters used to generate the geometry.
    public var parameters: Parameters

    public init(
        _ innerRadius: CGFloat = 0.5,
        _ outerRadius: CGFloat = 1,
        _ thetaSegments: CGFloat = 32,
        _ phiSegments: CGFloat = 1,
        _ thetaStart: CGFloat = 0,
        _ thetaLength: CGFloat = .pi * 2,
    ) {
        parameters = Parameters(
            innerRadius: innerRadius,
            outerRadius: outerRadius,
            thetaSegments: thetaSegments,
            phiSegments: phiSegments,
            thetaStart: thetaStart,
            thetaLength: thetaLength,
        )
        super.init()
        type = "RingGeometry"

        let thetaCount = Swift.max(3, Int(floor(thetaSegments)))
        let phiCount = Swift.max(1, Int(floor(phiSegments)))

        var indices: [Int] = []
        var vertices: [CGFloat] = []
        var normals: [CGFloat] = []
        var uvs: [CGFloat] = []

        var radius = innerRadius
        let radiusStep = (outerRadius - innerRadius) / CGFloat(phiCount)
        var vertex = Vector3()

        for _ in 0...phiCount {
            for i in 0...thetaCount {
                let segment = thetaStart + CGFloat(i) / CGFloat(thetaCount) * thetaLength
                vertex.x = radius * cos(segment)
                vertex.y = radius * sin(segment)
                vertex.z = 0

                vertices.append(vertex.x)
                vertices.append(vertex.y)
                vertices.append(vertex.z)

                normals.append(0)
                normals.append(0)
                normals.append(1)

                uvs.append((vertex.x / outerRadius + 1) / 2)
                uvs.append((vertex.y / outerRadius + 1) / 2)
            }
            radius += radiusStep
        }

        for j in 0..<phiCount {
            let thetaSegmentLevel = j * (thetaCount + 1)
            for i in 0..<thetaCount {
                let segment = i + thetaSegmentLevel
                let a = segment
                let b = segment + thetaCount + 1
                let c = segment + thetaCount + 2
                let d = segment + 1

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
        if let source = source as? RingGeometry {
            parameters = source.parameters
        }
        return self
    }

    public override func clone() -> RingGeometry {
        let cloned = RingGeometry()
        return cloned.copy(self)
    }

    override var parameterValues: [String: Any]? {
        [
            "innerRadius": parameters.innerRadius,
            "outerRadius": parameters.outerRadius,
            "thetaSegments": parameters.thetaSegments,
            "phiSegments": parameters.phiSegments,
            "thetaStart": parameters.thetaStart,
            "thetaLength": parameters.thetaLength,
        ]
    }
}
