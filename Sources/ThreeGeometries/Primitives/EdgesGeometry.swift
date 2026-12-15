import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// A helper geometry that contains the edges of a source geometry.
///
/// ```js
/// const geometry = new THREE.BoxGeometry();
/// const edges = new THREE.EdgesGeometry( geometry );
/// const line = new THREE.LineSegments( edges );
/// scene.add( line );
/// ```
///
/// ```swift
/// let geometry = BoxGeometry()
/// let edges = EdgesGeometry(geometry)
/// edges.getAttribute("position")?.count
/// ```
///
/// Serialization of this geometry is not supported.
@MainActor
@ThreeFlag("isEdgesGeometry")
public final class EdgesGeometry: BufferGeometry {
    /// The constructor parameters used to generate the geometry.
    @ThreeMemberwiseInit
    public struct Parameters {
        /// The source geometry.
        @ThreeInit(default: nil)
        public var geometry: BufferGeometry?

        /// The minimum angle in degrees between adjoining face normals.
        @ThreeInit(default: 1)
        public var thresholdAngle: CGFloat
    }

    /// The constructor parameters used to generate the geometry.
    public var parameters: Parameters

    public init(_ geometry: BufferGeometry? = nil, _ thresholdAngle: CGFloat = 1) {
        parameters = Parameters(geometry: geometry, thresholdAngle: thresholdAngle)
        super.init()
        type = "EdgesGeometry"

        guard let geometry, let positionAttr = geometry.getAttribute("position"),
            let positionReadable = readableAttribute(positionAttr)
        else { return }

        let precision: CGFloat = 10000
        let thresholdDot = cos(MathUtils.DEG2RAD * thresholdAngle)

        let indexAttr = geometry.getIndex()
        let indexCount = indexAttr?.count ?? positionAttr.count

        enum EdgeEntry {
            case edge(index0: Int, index1: Int, normal: Vector3)
            case matched
        }

        var edgeData: [String: EdgeEntry] = [:]
        var keyOrder: [String] = []
        var vertices: [CGFloat] = []
        var triangle = Triangle()
        var normal = Vector3()
        var indexArr = [0, 0, 0]

        var i = 0
        while i < indexCount {
            if let indexAttr {
                indexArr[0] = Int(indexAttr.getX(i))
                indexArr[1] = Int(indexAttr.getX(i + 1))
                indexArr[2] = Int(indexAttr.getX(i + 2))
            } else {
                indexArr[0] = i
                indexArr[1] = i + 1
                indexArr[2] = i + 2
            }

            triangle.a.fromBufferAttribute(positionReadable, indexArr[0])
            triangle.b.fromBufferAttribute(positionReadable, indexArr[1])
            triangle.c.fromBufferAttribute(positionReadable, indexArr[2])
            triangle.getNormal(&normal)

            let hashes = [
                edgeHash(triangle.a, precision),
                edgeHash(triangle.b, precision),
                edgeHash(triangle.c, precision),
            ]

            if hashes[0] == hashes[1] || hashes[1] == hashes[2] || hashes[2] == hashes[0] {
                i += 3
                continue
            }

            let verticesByIndex = [triangle.a, triangle.b, triangle.c]

            for j in 0..<3 {
                let jNext = (j + 1) % 3
                let vecHash0 = hashes[j]
                let vecHash1 = hashes[jNext]
                let v0 = verticesByIndex[j]
                let v1 = verticesByIndex[jNext]

                let hash = "\(vecHash0)_\(vecHash1)"
                let reverseHash = "\(vecHash1)_\(vecHash0)"

                if case .edge(_, _, let siblingNormal)? = edgeData[reverseHash] {
                    if normal.dot(siblingNormal) <= thresholdDot {
                        vertices.append(v0.x)
                        vertices.append(v0.y)
                        vertices.append(v0.z)
                        vertices.append(v1.x)
                        vertices.append(v1.y)
                        vertices.append(v1.z)
                    }
                    edgeData[reverseHash] = .matched
                } else if edgeData[hash] == nil {
                    edgeData[hash] = .edge(
                        index0: indexArr[j],
                        index1: indexArr[jNext],
                        normal: normal.clone(),
                    )
                    keyOrder.append(hash)
                }
            }

            i += 3
        }

        for key in keyOrder {
            if case .edge(let index0, let index1, _)? = edgeData[key] {
                var v0 = Vector3()
                var v1 = Vector3()
                v0.fromBufferAttribute(positionReadable, index0)
                v1.fromBufferAttribute(positionReadable, index1)
                vertices.append(v0.x)
                vertices.append(v0.y)
                vertices.append(v0.z)
                vertices.append(v1.x)
                vertices.append(v1.y)
                vertices.append(v1.z)
            }
        }

        setAttribute("position", Float32BufferAttribute(vertices, 3))
    }

    @discardableResult
    public override func copy(_ source: BufferGeometry) -> Self {
        super.copy(source)
        if let source = source as? EdgesGeometry {
            parameters = source.parameters
        }
        return self
    }

    public override func clone() -> EdgesGeometry {
        let cloned = EdgesGeometry()
        return cloned.copy(self)
    }

    override var parameterValues: [String: Any]? {
        ["thresholdAngle": parameters.thresholdAngle]
    }
}

private func edgeHash(_ vector: Vector3, _ precision: CGFloat) -> String {
    let x = Int(jsRound(vector.x * precision))
    let y = Int(jsRound(vector.y * precision))
    let z = Int(jsRound(vector.z * precision))
    return "\(x),\(y),\(z)"
}
