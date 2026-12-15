import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMath
import ThreeObjects

/// Computes creased vertex normals for scene tile geometries asynchronously.
///
/// ```js
/// tiles.registerPlugin( new TileCreasedNormalsPlugin( { creaseAngle: Math.PI / 6 } ) );
/// ```
///
/// ```swift
/// let plugin = TileCreasedNormalsPlugin(creaseAngle: CGFloat.pi / 6)
/// await plugin.processTileModel(tileModel)
/// ```
@MainActor
public final class TileCreasedNormalsPlugin {
    /// The crease angle in radians. Defaults to `pi / 3`.
    public var creaseAngle: CGFloat

    /// Creates a tile normals plugin.
    public init(creaseAngle: CGFloat = CGFloat.pi / 3) {
        self.creaseAngle = creaseAngle
    }

    /// Computes creased normals for every mesh geometry in the scene.
    public func processTileModel(_ scene: Object3D) async {
        var meshes: [Mesh] = []
        var geometries: [BufferGeometry] = []
        var positionArrays: [[CGFloat]] = []
        scene.traverse { node in
            guard let mesh = node as? Mesh else { return }
            let geometry = mesh.geometry.index != nil ? mesh.geometry.toNonIndexed() : mesh.geometry
            guard let position = geometry.attributes["position"] as? BufferAttribute else { return }
            meshes.append(mesh)
            geometries.append(geometry)
            positionArrays.append(position.toArray())
        }
        if meshes.isEmpty { return }
        let angle = creaseAngle
        var normalsArrays = [[CGFloat]](repeating: [], count: meshes.count)
        await withTaskGroup(of: (Int, [CGFloat]).self) { group in
            for (index, positions) in positionArrays.enumerated() {
                group.addTask {
                    let normals = await Task.detached(priority: .userInitiated) {
                        computeCreasedNormals(positions, creaseAngle: angle)
                    }.value
                    return (index, normals)
                }
            }
            for await (index, normals) in group {
                normalsArrays[index] = normals
            }
        }
        for index in meshes.indices {
            let geometry = geometries[index]
            let positions = positionArrays[index]
            let normals = normalsArrays[index]
            geometry.setAttribute("position", BufferAttribute(TypedArray(positions, kind: .float32), 3))
            geometry.setAttribute("normal", BufferAttribute(TypedArray(normals, kind: .float32), 3))
            meshes[index].geometry = geometry
        }
    }

    /// Releases resources associated with the plugin.
    public func dispose() {}
}

private func computeCreasedNormals(_ positions: [CGFloat], creaseAngle: CGFloat) -> [CGFloat] {
    let creaseDot = cos(creaseAngle)
    let hashMultiplier: CGFloat = (1 + 1e-10) * 100
    let vertexCount = positions.count / 3
    let faceCount = vertexCount / 3
    var faceNormals = [CGFloat](repeating: 0, count: faceCount * 3)
    for face in 0..<faceCount {
        let f9 = 9 * face
        let ax = positions[f9]
        let ay = positions[f9 + 1]
        let az = positions[f9 + 2]
        let bx = positions[f9 + 3]
        let by = positions[f9 + 4]
        let bz = positions[f9 + 5]
        let cx = positions[f9 + 6]
        let cy = positions[f9 + 7]
        let cz = positions[f9 + 8]
        let v1x = cx - bx
        let v1y = cy - by
        let v1z = cz - bz
        let v2x = ax - bx
        let v2y = ay - by
        let v2z = az - bz
        let nx = v1y * v2z - v1z * v2y
        let ny = v1z * v2x - v1x * v2z
        let nz = v1x * v2y - v1y * v2x
        let length = sqrt(nx * nx + ny * ny + nz * nz)
        let invLength = length == 0 ? 1 : 1 / length
        faceNormals[3 * face] = nx * invLength
        faceNormals[3 * face + 1] = ny * invLength
        faceNormals[3 * face + 2] = nz * invLength
    }

    var vertexIds = [Int32](repeating: 0, count: vertexCount)
    var quantized = [Int32](repeating: 0, count: vertexCount * 3)
    var tableSize = 1
    while tableSize < vertexCount * 2 { tableSize <<= 1 }
    let tableMask = tableSize - 1
    var table = [Int32](repeating: 0, count: tableSize)
    var uniqueCount = 0
    for i in 0..<vertexCount {
        let i3 = 3 * i
        let qx = Int32(truncatingIfNeeded: Int(positions[i3] * hashMultiplier))
        let qy = Int32(truncatingIfNeeded: Int(positions[i3 + 1] * hashMultiplier))
        let qz = Int32(truncatingIfNeeded: Int(positions[i3 + 2] * hashMultiplier))
        let hash = (qx &* 73_856_093) ^ (qy &* 19_349_663) ^ (qz &* 83_492_791)
        var slot = Int(hash) & tableMask
        while true {
            let id = table[slot]
            if id == 0 {
                let q3 = 3 * uniqueCount
                quantized[q3] = qx
                quantized[q3 + 1] = qy
                quantized[q3 + 2] = qz
                table[slot] = Int32(uniqueCount + 1)
                vertexIds[i] = Int32(uniqueCount)
                uniqueCount += 1
                break
            }
            let q3 = 3 * (Int(id) - 1)
            if quantized[q3] == qx && quantized[q3 + 1] == qy && quantized[q3 + 2] == qz {
                vertexIds[i] = id - 1
                break
            }
            slot = (slot + 1) & tableMask
        }
    }

    var bucketOffsets = [Int32](repeating: 0, count: uniqueCount + 1)
    for i in 0..<vertexCount {
        bucketOffsets[Int(vertexIds[i]) + 1] += 1
    }
    if uniqueCount >= 0 {
        for i in 0..<uniqueCount {
            bucketOffsets[i + 1] += bucketOffsets[i]
        }
    }
    var bucketFaces = [Int32](repeating: 0, count: vertexCount)
    var bucketCursors = Array(bucketOffsets[0..<uniqueCount])
    for face in 0..<faceCount {
        let f3 = 3 * face
        for n in 0..<3 {
            let cursorIndex = Int(vertexIds[f3 + n])
            bucketFaces[Int(bucketCursors[cursorIndex])] = Int32(face)
            bucketCursors[cursorIndex] += 1
        }
    }

    var normalArray = [CGFloat](repeating: 0, count: vertexCount * 3)
    for face in 0..<faceCount {
        let f3 = 3 * face
        let nx = faceNormals[f3]
        let ny = faceNormals[f3 + 1]
        let nz = faceNormals[f3 + 2]
        for n in 0..<3 {
            let i = f3 + n
            let id = Int(vertexIds[i])
            var sumX: CGFloat = 0
            var sumY: CGFloat = 0
            var sumZ: CGFloat = 0
            for k in Int(bucketOffsets[id])..<Int(bucketOffsets[id + 1]) {
                let o3 = 3 * Int(bucketFaces[k])
                let ox = faceNormals[o3]
                let oy = faceNormals[o3 + 1]
                let oz = faceNormals[o3 + 2]
                if nx * ox + ny * oy + nz * oz > creaseDot {
                    sumX += ox
                    sumY += oy
                    sumZ += oz
                }
            }
            let length = sqrt(sumX * sumX + sumY * sumY + sumZ * sumZ)
            let invLength = length == 0 ? 1 : 1 / length
            normalArray[3 * i] = sumX * invLength
            normalArray[3 * i + 1] = sumY * invLength
            normalArray[3 * i + 2] = sumZ * invLength
        }
    }
    return normalArray
}
