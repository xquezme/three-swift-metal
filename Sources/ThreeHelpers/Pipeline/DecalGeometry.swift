import CoreGraphics
import Foundation
import ThreeCore
import ThreeCurves
import ThreeGeometries
import ThreeMacros
import ThreeMath
import ThreeObjects

/// A vertex pair used while clipping decal geometry in projector space.
///
/// ```js
/// const decalVertex = new DecalVertex( position, normal );
/// ```
///
/// ```swift
/// let decalVertex = DecalVertex(position, normal)
/// ```
@ThreeMemberwiseInit
public struct DecalVertex: Sendable, Equatable {
    /// The vertex position in projector space.
    @ThreeInit(label: "_")
    public var position: Vector3

    /// The vertex normal, or `nil` when the source geometry has no normals.
    @ThreeInit(label: "_", default: nil)
    public var normal: Vector3?

    /// Returns a copy of this vertex.
    public func clone() -> DecalVertex {
        DecalVertex(position.clone(), normal?.clone())
    }
}

/// A geometry projected onto a mesh surface as a decal.
///
/// ```js
/// const geometry = new DecalGeometry( mesh, position, orientation, size );
/// const material = new THREE.MeshBasicMaterial( { color: 0x00ff00 } );
/// const decal = new THREE.Mesh( geometry, material );
/// ```
///
/// ```swift
/// let geometry = DecalGeometry(mesh, position, orientation, size)
/// let material = MeshBasicMaterial(parameters: .init(color: 0x00ff00))
/// let decal = Mesh(geometry, material)
/// ```
@MainActor
@ThreeFlag("isDecalGeometry")
public final class DecalGeometry: BufferGeometry {
    /// Projects a decal onto the given mesh.
    public init(
        _ mesh: Mesh = Mesh(),
        _ position: Vector3 = Vector3(),
        _ orientation: Euler = Euler(),
        _ size: Vector3 = Vector3(1, 1, 1),
    ) {
        super.init()
        type = "DecalGeometry"

        var vertices: [CGFloat] = []
        var normals: [CGFloat] = []
        var uvs: [CGFloat] = []

        var normalMatrix = Matrix3()
        normalMatrix.getNormalMatrix(mesh.matrixWorld)

        var projectorMatrix = Matrix4()
        projectorMatrix.makeRotationFromEuler(orientation)
        projectorMatrix.setPosition(position)

        var projectorMatrixInverse = Matrix4()
        projectorMatrixInverse.copy(projectorMatrix)
        projectorMatrixInverse.invert()

        func readVertex(_ attribute: any BufferAttributeReadable, _ index: Int) -> Vector3 {
            Vector3(attribute.getX(index), attribute.getY(index), attribute.getZ(index))
        }

        func pushDecalVertex(
            _ decalVertices: inout [DecalVertex],
            _ vertex: Vector3,
            _ normal: Vector3?,
        ) {
            var transformed = vertex
            transformed.applyMatrix4(mesh.matrixWorld)
            transformed.applyMatrix4(projectorMatrixInverse)
            if var normal {
                normal.applyNormalMatrix(normalMatrix)
                decalVertices.append(DecalVertex(transformed, normal))
            } else {
                decalVertices.append(DecalVertex(transformed))
            }
        }

        func clip(_ v0: DecalVertex, _ v1: DecalVertex, _ plane: Vector3, _ s: CGFloat) -> DecalVertex {
            let d0 = v0.position.dot(plane) - s
            let d1 = v1.position.dot(plane) - s
            let s0 = d0 / (d0 - d1)
            let position = Vector3(
                v0.position.x + s0 * (v1.position.x - v0.position.x),
                v0.position.y + s0 * (v1.position.y - v0.position.y),
                v0.position.z + s0 * (v1.position.z - v0.position.z),
            )
            var normal: Vector3?
            if let n0 = v0.normal, let n1 = v1.normal {
                normal = Vector3(
                    n0.x + s0 * (n1.x - n0.x),
                    n0.y + s0 * (n1.y - n0.y),
                    n0.z + s0 * (n1.z - n0.z),
                )
            }
            return DecalVertex(position, normal)
        }

        func clipGeometry(_ inVertices: [DecalVertex], _ plane: Vector3) -> [DecalVertex] {
            var outVertices: [DecalVertex] = []
            let s = 0.5 * abs(size.dot(plane))
            var i = 0
            while i < inVertices.count {
                let v0 = inVertices[i]
                let v1 = inVertices[i + 1]
                let v2 = inVertices[i + 2]
                let d1 = v0.position.dot(plane) - s
                let d2 = v1.position.dot(plane) - s
                let d3 = v2.position.dot(plane) - s
                let v1Out = d1 > 0
                let v2Out = d2 > 0
                let v3Out = d3 > 0
                let total = (v1Out ? 1 : 0) + (v2Out ? 1 : 0) + (v3Out ? 1 : 0)
                switch total {
                case 0:
                    outVertices.append(v0)
                    outVertices.append(v1)
                    outVertices.append(v2)
                case 1:
                    if v1Out {
                        let nV1 = v1
                        let nV2 = v2
                        let nV3 = clip(v0, nV1, plane, s)
                        let nV4 = clip(v0, nV2, plane, s)
                        outVertices.append(contentsOf: [nV1, nV2, nV3])
                        outVertices.append(contentsOf: [nV4, nV3.clone(), nV2.clone()])
                    } else if v2Out {
                        let nV1 = v0
                        let nV2 = v2
                        let nV3 = clip(v1, nV1, plane, s)
                        let nV4 = clip(v1, nV2, plane, s)
                        outVertices.append(contentsOf: [nV3, nV2.clone(), nV1.clone()])
                        outVertices.append(contentsOf: [nV2.clone(), nV3.clone(), nV4])
                    } else if v3Out {
                        let nV1 = v0
                        let nV2 = v1
                        let nV3 = clip(v2, nV1, plane, s)
                        let nV4 = clip(v2, nV2, plane, s)
                        outVertices.append(contentsOf: [nV1.clone(), nV2.clone(), nV3])
                        outVertices.append(contentsOf: [nV4, nV3.clone(), nV2.clone()])
                    }
                case 2:
                    if !v1Out {
                        let nV1 = v0.clone()
                        let nV2 = clip(nV1, v1, plane, s)
                        let nV3 = clip(nV1, v2, plane, s)
                        outVertices.append(contentsOf: [nV1, nV2, nV3])
                    }
                    if !v2Out {
                        let nV1 = v1.clone()
                        let nV2 = clip(nV1, v2, plane, s)
                        let nV3 = clip(nV1, v0, plane, s)
                        outVertices.append(contentsOf: [nV1, nV2, nV3])
                    }
                    if !v3Out {
                        let nV1 = v2.clone()
                        let nV2 = clip(nV1, v0, plane, s)
                        let nV3 = clip(nV1, v1, plane, s)
                        outVertices.append(contentsOf: [nV1, nV2, nV3])
                    }
                default:
                    break
                }
                i += 3
            }
            return outVertices
        }

        var decalVertices: [DecalVertex] = []
        let geometry = mesh.geometry
        let positionAttribute = geometry.attributes["position"] as? any BufferAttributeReadable
        let normalAttribute = geometry.attributes["normal"] as? any BufferAttributeReadable

        if let index = geometry.index {
            if let positionAttribute {
                for i in 0..<index.count {
                    let vertexIndex = Int(index.getX(i))
                    let vertex = readVertex(positionAttribute, vertexIndex)
                    if let normalAttribute {
                        let normal = readVertex(normalAttribute, vertexIndex)
                        pushDecalVertex(&decalVertices, vertex, normal)
                    } else {
                        pushDecalVertex(&decalVertices, vertex, nil)
                    }
                }
            }
        } else if let positionAttribute {
            for i in 0..<positionAttribute.count {
                let vertex = readVertex(positionAttribute, i)
                if let normalAttribute {
                    let normal = readVertex(normalAttribute, i)
                    pushDecalVertex(&decalVertices, vertex, normal)
                } else {
                    pushDecalVertex(&decalVertices, vertex, nil)
                }
            }
        }

        decalVertices = clipGeometry(decalVertices, Vector3(1, 0, 0))
        decalVertices = clipGeometry(decalVertices, Vector3(-1, 0, 0))
        decalVertices = clipGeometry(decalVertices, Vector3(0, 1, 0))
        decalVertices = clipGeometry(decalVertices, Vector3(0, -1, 0))
        decalVertices = clipGeometry(decalVertices, Vector3(0, 0, 1))
        decalVertices = clipGeometry(decalVertices, Vector3(0, 0, -1))

        for decalVertex in decalVertices {
            uvs.append(contentsOf: [
                0.5 + decalVertex.position.x / size.x,
                0.5 + decalVertex.position.y / size.y,
            ])
            var position = decalVertex.position
            position.applyMatrix4(projectorMatrix)
            vertices.append(contentsOf: [position.x, position.y, position.z])
            if let normal = decalVertex.normal {
                normals.append(contentsOf: [normal.x, normal.y, normal.z])
            }
        }

        setAttribute("position", Float32BufferAttribute(vertices, 3))
        setAttribute("uv", Float32BufferAttribute(uvs, 2))
        if !normals.isEmpty {
            setAttribute("normal", Float32BufferAttribute(normals, 3))
        }
    }
}
