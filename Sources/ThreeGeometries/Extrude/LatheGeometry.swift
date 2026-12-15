import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// Creates meshes with axial symmetry like vases. The lathe rotates around the Y axis.
///
/// ```js
/// const points = [];
/// for ( let i = 0; i < 10; i ++ ) {
/// 	points.push( new THREE.Vector2( Math.sin( i * 0.2 ) * 10 + 5, ( i - 5 ) * 2 ) );
/// }
/// const geometry = new THREE.LatheGeometry( points );
/// const material = new THREE.MeshBasicMaterial( { color: 0xffff00 } );
/// const lathe = new THREE.Mesh( geometry, material );
/// scene.add( lathe );
/// ```
///
/// ```swift
/// var points: [Vector2] = []
/// for i in 0..<10 {
///     points.append(Vector2(sin(CGFloat(i) * 0.2) * 10 + 5, CGFloat(i - 5) * 2))
/// }
/// let geometry = LatheGeometry(points)
/// geometry.computeBoundingSphere()
/// ```
@MainActor
@ThreeFlag("isLatheGeometry")
public final class LatheGeometry: BufferGeometry {
    /// The constructor parameters used to generate the geometry.
    @ThreeMemberwiseInit
    public struct Parameters: Sendable, Equatable {
        @ThreeInit(default: [Vector2(0, -0.5), Vector2(0.5, 0), Vector2(0, 0.5)])
        public var points: [Vector2]
        @ThreeInit(default: 12)
        public var segments: CGFloat
        @ThreeInit(default: 0)
        public var phiStart: CGFloat
        @ThreeInit(default: CGFloat.pi * 2)
        public var phiLength: CGFloat
    }

    /// The constructor parameters used to generate the geometry.
    public var parameters: Parameters

    public init(
        _ points: [Vector2] = [
            Vector2(0, -0.5),
            Vector2(0.5, 0),
            Vector2(0, 0.5),
        ],
        _ segments: CGFloat = 12,
        _ phiStart: CGFloat = 0,
        _ phiLength: CGFloat = .pi * 2,
    ) {
        parameters = Parameters(
            points: points,
            segments: segments,
            phiStart: phiStart,
            phiLength: phiLength,
        )
        super.init()
        type = "LatheGeometry"

        let segmentCount = max(0, Int(floor(segments)))
        let clampedPhiLength = MathUtils.clamp(phiLength, 0, .pi * 2)

        var indices: [Int] = []
        var vertices: [CGFloat] = []
        var uvs: [CGFloat] = []
        var initNormals: [CGFloat] = []
        var normals: [CGFloat] = []

        if points.count >= 2 {
            let inverseSegments = 1 / CGFloat(segmentCount)
            var vertex = Vector3()
            var uv = Vector2()
            var normal = Vector3()
            var curNormal = Vector3()
            var prevNormal = Vector3()
            var dx: CGFloat = 0
            var dy: CGFloat = 0

            for j in 0..<points.count {
                if j == 0 {
                    dx = points[j + 1].x - points[j].x
                    dy = points[j + 1].y - points[j].y

                    normal.x = dy
                    normal.y = -dx
                    normal.z = 0

                    prevNormal.copy(normal)

                    normal.normalize()

                    initNormals.append(normal.x)
                    initNormals.append(normal.y)
                    initNormals.append(normal.z)
                } else if j == points.count - 1 {
                    prevNormal.normalize()

                    initNormals.append(prevNormal.x)
                    initNormals.append(prevNormal.y)
                    initNormals.append(prevNormal.z)
                } else {
                    dx = points[j + 1].x - points[j].x
                    dy = points[j + 1].y - points[j].y

                    normal.x = dy
                    normal.y = -dx
                    normal.z = 0

                    curNormal.copy(normal)

                    normal.x += prevNormal.x
                    normal.y += prevNormal.y
                    normal.z += prevNormal.z

                    normal.normalize()

                    initNormals.append(normal.x)
                    initNormals.append(normal.y)
                    initNormals.append(normal.z)

                    prevNormal.copy(curNormal)
                }
            }

            for i in 0...segmentCount {
                let phi = phiStart + CGFloat(i) * inverseSegments * clampedPhiLength
                let sinPhi = sin(phi)
                let cosPhi = cos(phi)

                for j in 0..<points.count {
                    vertex.x = points[j].x * sinPhi
                    vertex.y = points[j].y
                    vertex.z = points[j].x * cosPhi

                    vertices.append(vertex.x)
                    vertices.append(vertex.y)
                    vertices.append(vertex.z)

                    uv.x = CGFloat(i) / CGFloat(segmentCount)
                    uv.y = CGFloat(j) / CGFloat(points.count - 1)

                    uvs.append(uv.x)
                    uvs.append(uv.y)

                    let x = initNormals[3 * j + 0] * sinPhi
                    let y = initNormals[3 * j + 1]
                    let z = initNormals[3 * j + 0] * cosPhi

                    normals.append(x)
                    normals.append(y)
                    normals.append(z)
                }
            }

            for i in 0..<segmentCount {
                for j in 0..<(points.count - 1) {
                    let base = j + i * points.count
                    let a = base
                    let b = base + points.count
                    let c = base + points.count + 1
                    let d = base + 1

                    indices.append(a)
                    indices.append(b)
                    indices.append(d)
                    indices.append(c)
                    indices.append(d)
                    indices.append(b)
                }
            }
        }

        setIndex(indices)
        setAttribute("position", Float32BufferAttribute(vertices, 3))
        setAttribute("uv", Float32BufferAttribute(uvs, 2))
        setAttribute("normal", Float32BufferAttribute(normals, 3))
    }

    @discardableResult
    public override func copy(_ source: BufferGeometry) -> Self {
        super.copy(source)
        if let source = source as? LatheGeometry {
            parameters = source.parameters
        }
        return self
    }

    public override func clone() -> LatheGeometry {
        let cloned = LatheGeometry()
        return cloned.copy(self)
    }

    override var parameterValues: [String: Any]? {
        [
            "points": parameters.points.map { $0.toArray() },
            "segments": parameters.segments,
            "phiStart": parameters.phiStart,
            "phiLength": parameters.phiLength,
        ]
    }
}
