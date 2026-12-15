import CoreGraphics
import Foundation
import ThreeCore
import ThreeCurves
import ThreeMacros
import ThreeMath

/// Creates a tube that extrudes along a 3D curve.
///
/// ```js
/// const path = new THREE.CatmullRomCurve3( [
/// 	new THREE.Vector3( - 1, - 1, 0 ),
/// 	new THREE.Vector3( - 1, 1, 0 ),
/// 	new THREE.Vector3( 1, 1, 0 )
/// ] );
/// const geometry = new THREE.TubeGeometry( path, 20, 2, 8, false );
/// const material = new THREE.MeshBasicMaterial( { color: 0x00ff00 } );
/// const mesh = new THREE.Mesh( geometry, material );
/// scene.add( mesh );
/// ```
///
/// ```swift
/// let path = CatmullRomCurve3([
///     Vector3(-1, -1, 0),
///     Vector3(-1, 1, 0),
///     Vector3(1, 1, 0),
/// ])
/// let geometry = TubeGeometry(path, 20, 2, 8, false)
/// geometry.computeBoundingSphere()
/// ```
@MainActor
@ThreeFlag("isTubeGeometry")
public final class TubeGeometry: BufferGeometry {
    /// The constructor parameters used to generate the geometry.
    @ThreeMemberwiseInit
    public struct Parameters {
        /// The 3D curve defining the path of the tube.
        public var path: Curve<Vector3>

        /// The number of segments that make up the tube.
        @ThreeInit(default: 64)
        public var tubularSegments: CGFloat

        /// The radius of the tube.
        @ThreeInit(default: 1)
        public var radius: CGFloat

        /// The number of segments that make up the cross-section.
        @ThreeInit(default: 8)
        public var radialSegments: CGFloat

        /// Whether the tube is closed.
        @ThreeInit(default: false)
        public var closed: Bool
    }

    /// The constructor parameters used to generate the geometry.
    public var parameters: Parameters

    /// The tangent vectors computed along the path.
    public var tangents: [Vector3]

    /// The normal vectors computed along the path.
    public var normals: [Vector3]

    /// The binormal vectors computed along the path.
    public var binormals: [Vector3]

    public init(
        _ path: Curve<Vector3>? = nil,
        _ tubularSegments: CGFloat = 64,
        _ radius: CGFloat = 1,
        _ radialSegments: CGFloat = 8,
        _ closed: Bool = false,
    ) {
        let resolvedPath =
            path
            ?? QuadraticBezierCurve3(
                Vector3(-1, -1, 0),
                Vector3(-1, 1, 0),
                Vector3(1, 1, 0),
            )
        parameters = Parameters(
            path: resolvedPath,
            tubularSegments: tubularSegments,
            radius: radius,
            radialSegments: radialSegments,
            closed: closed,
        )

        let tubularCount = max(0, Int(floor(tubularSegments)))
        let radialCount = max(0, Int(floor(radialSegments)))
        let frames = resolvedPath.computeFrenetFrames(tubularCount, closed)

        tangents = frames.tangents
        normals = frames.normals
        binormals = frames.binormals

        super.init()
        type = "TubeGeometry"

        var vertices: [CGFloat] = []
        var vertexNormals: [CGFloat] = []
        var uvs: [CGFloat] = []
        var indices: [Int] = []

        var vertex = Vector3()
        var normal = Vector3()

        func generateSegment(_ i: Int) {
            let progress = CGFloat(i) / CGFloat(tubularCount)
            let point = resolvedPath.getPointAt(progress)
            let n = frames.normals[i]
            let b = frames.binormals[i]

            for j in 0...radialCount {
                let v = CGFloat(j) / CGFloat(radialCount) * .pi * 2
                let sinV = sin(v)
                let cosV = -cos(v)

                normal.x = cosV * n.x + sinV * b.x
                normal.y = cosV * n.y + sinV * b.y
                normal.z = cosV * n.z + sinV * b.z
                normal.normalize()

                vertexNormals.append(normal.x)
                vertexNormals.append(normal.y)
                vertexNormals.append(normal.z)

                vertex.x = point.x + radius * normal.x
                vertex.y = point.y + radius * normal.y
                vertex.z = point.z + radius * normal.z

                vertices.append(vertex.x)
                vertices.append(vertex.y)
                vertices.append(vertex.z)
            }
        }

        if tubularCount > 0 {
            for i in 0..<tubularCount {
                generateSegment(i)
            }

            generateSegment(closed ? 0 : tubularCount)

            for i in 0...tubularCount {
                for j in 0...radialCount {
                    uvs.append(CGFloat(i) / CGFloat(tubularCount))
                    uvs.append(CGFloat(j) / CGFloat(radialCount))
                }
            }

            if radialCount > 0 {
                for j in 1...tubularCount {
                    for i in 1...radialCount {
                        let a = (radialCount + 1) * (j - 1) + (i - 1)
                        let b = (radialCount + 1) * j + (i - 1)
                        let c = (radialCount + 1) * j + i
                        let d = (radialCount + 1) * (j - 1) + i

                        indices.append(a)
                        indices.append(b)
                        indices.append(d)
                        indices.append(b)
                        indices.append(c)
                        indices.append(d)
                    }
                }
            }
        }

        setIndex(indices)
        setAttribute("position", Float32BufferAttribute(vertices, 3))
        setAttribute("normal", Float32BufferAttribute(vertexNormals, 3))
        setAttribute("uv", Float32BufferAttribute(uvs, 2))
    }

    @discardableResult
    public override func copy(_ source: BufferGeometry) -> Self {
        super.copy(source)
        if let source = source as? TubeGeometry {
            parameters = source.parameters
            tangents = source.tangents
            normals = source.normals
            binormals = source.binormals
        }
        return self
    }

    public override func clone() -> TubeGeometry {
        let cloned = TubeGeometry()
        return cloned.copy(self)
    }

    override var parameterValues: [String: Any]? {
        [
            "path": parameters.path.toJSON(),
            "tubularSegments": parameters.tubularSegments,
            "radius": parameters.radius,
            "radialSegments": parameters.radialSegments,
            "closed": parameters.closed,
        ]
    }
}
