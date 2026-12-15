import CoreGraphics
import Foundation

/// MikkTSpace tangent generation for unindexed triangles.
///
/// Native Swift implementation of the MikkTSpace reference algorithm: attribute welding,
/// connected orientation groups, angular subgroups, corner-angle weighting,
/// float32 arithmetic, and degenerate-triangle fallback.
enum MikkTSpaceGenerator {
    static let floatMin = CGFloat.leastNormalMagnitude
    static let groupWithAny: UInt8 = 4
    static let orientationPreserving: UInt8 = 8

    struct Mismatch: Error {}

    static func generateTangents(
        position: [CGFloat],
        normal: [CGFloat],
        texcoord: [CGFloat],
    ) throws -> [CGFloat] {
        let vertexCount = position.count / 3
        guard position.count % 9 == 0,
            normal.count == position.count,
            texcoord.count == vertexCount * 2
        else {
            throw Mismatch()
        }
        var output = [CGFloat](repeating: 0, count: vertexCount * 4)
        for v in 0..<vertexCount {
            output[v * 4] = 1
            output[v * 4 + 3] = -1
        }
        if vertexCount == 0 { return output }

        let weldedIndices = weldVertices(position, normal, texcoord, vertexCount)
        let triangleCount = vertexCount / 3
        var triangleVertices = [Int](repeating: 0, count: vertexCount)
        var originalTriangles = [Int](repeating: 0, count: triangleCount)
        var degenerateTriangles = [Bool](repeating: false, count: triangleCount)
        var activeTriangleCount = 0

        for f in 0..<triangleCount {
            let a = f * 9
            let b = a + 3
            let c = a + 6
            let sameAB =
                position[a] == position[b] && position[a + 1] == position[b + 1] && position[a + 2] == position[b + 2]
            let sameAC =
                position[a] == position[c] && position[a + 1] == position[c + 1] && position[a + 2] == position[c + 2]
            let sameBC =
                position[b] == position[c] && position[b + 1] == position[c + 1] && position[b + 2] == position[c + 2]
            if sameAB || sameAC || sameBC {
                degenerateTriangles[f] = true
                continue
            }
            originalTriangles[activeTriangleCount] = f
            triangleVertices[activeTriangleCount * 3] = weldedIndices[f * 3]
            triangleVertices[activeTriangleCount * 3 + 1] = weldedIndices[f * 3 + 1]
            triangleVertices[activeTriangleCount * 3 + 2] = weldedIndices[f * 3 + 2]
            activeTriangleCount += 1
        }

        let cornerCount = activeTriangleCount * 3
        var triangleFlags = [UInt8](repeating: 0, count: activeTriangleCount)
        let faceDerivatives = computeFaceDerivatives(
            triangleVertices,
            activeTriangleCount,
            position,
            texcoord,
            &triangleFlags,
        )
        let neighbors = buildNeighbors(triangleVertices, cornerCount)
        generateTangentSpaces(
            triangleVertices,
            originalTriangles,
            &triangleFlags,
            faceDerivatives,
            neighbors,
            position,
            normal,
            &output,
            cornerCount,
        )

        if activeTriangleCount != triangleCount {
            var firstTangent = [Int](repeating: -1, count: vertexCount)
            for c in 0..<cornerCount where firstTangent[triangleVertices[c]] == -1 {
                firstTangent[triangleVertices[c]] = (originalTriangles[c / 3] * 3 + c % 3) * 4
            }
            for f in 0..<triangleCount where degenerateTriangles[f] {
                for c in 0..<3 {
                    let v = f * 3 + c
                    let src = firstTangent[weldedIndices[v]]
                    let dst = v * 4
                    if src >= 0 {
                        for i in 0..<4 { output[dst + i] = output[src + i] }
                    }
                }
            }
        }
        return output
    }

    static func vectorLength(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> CGFloat {
        (x * x + y * y + z * z).squareRoot()
    }

    static func isNonZero(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> Bool {
        abs(x) > floatMin || abs(y) > floatMin || abs(z) > floatMin
    }

    static func getHashTableSize(_ count: Int) -> Int {
        var n = 16
        while n < count * 2 { n *= 2 }
        return n
    }

    static func weldVertices(
        _ position: [CGFloat],
        _ normal: [CGFloat],
        _ texcoord: [CGFloat],
        _ vertexCount: Int,
    ) -> [Int] {
        let tableSize = getHashTableSize(vertexCount)
        let mask = tableSize - 1
        let table = UnsafeMutablePointer<Int>.allocate(capacity: tableSize)
        table.initialize(repeating: 0, count: tableSize)
        defer { table.deallocate() }
        var result = [Int](repeating: 0, count: vertexCount)

        func hashWord(_ value: CGFloat) -> UInt32 {
            value == 0 ? 0 : value.floatBitPattern
        }
        func mix(_ hash: UInt32, _ word: UInt32) -> UInt32 {
            (hash ^ word) &* 16_777_619
        }

        for v in 0..<vertexCount {
            let p = v * 3
            let t = v * 2
            var hash: UInt32 = 2_166_136_261
            for c in 0..<3 {
                hash = mix(hash, hashWord(position[p + c]))
                hash = mix(hash, hashWord(normal[p + c]))
            }
            for c in 0..<2 {
                hash = mix(hash, hashWord(texcoord[t + c]))
            }
            hash ^= hash >> 16
            var slot = Int(hash) & mask
            while table[slot] != 0 {
                let r = table[slot] - 1
                let q = r * 3
                let u = r * 2
                if position[p] == position[q]
                    && position[p + 1] == position[q + 1]
                    && position[p + 2] == position[q + 2]
                    && normal[p] == normal[q]
                    && normal[p + 1] == normal[q + 1]
                    && normal[p + 2] == normal[q + 2]
                    && texcoord[t] == texcoord[u]
                    && texcoord[t + 1] == texcoord[u + 1]
                {
                    break
                }
                slot = (slot + 1) & mask
            }
            if table[slot] == 0 { table[slot] = v + 1 }
            result[v] = table[slot] - 1
        }
        return result
    }

    static func computeFaceDerivatives(
        _ triangleVertices: [Int],
        _ activeTriangleCount: Int,
        _ position: [CGFloat],
        _ texcoord: [CGFloat],
        _ triangleFlags: inout [UInt8],
    ) -> [CGFloat] {
        var faceDerivatives = [CGFloat](repeating: 0, count: activeTriangleCount * 6)
        for f in 0..<activeTriangleCount {
            let a = triangleVertices[f * 3]
            let b = triangleVertices[f * 3 + 1]
            let c = triangleVertices[f * 3 + 2]
            let x1 = texcoord[b * 2] - texcoord[a * 2]
            let y1 = texcoord[b * 2 + 1] - texcoord[a * 2 + 1]
            let x2 = texcoord[c * 2] - texcoord[a * 2]
            let y2 = texcoord[c * 2 + 1] - texcoord[a * 2 + 1]
            let dx1 = position[b * 3] - position[a * 3]
            let dy1 = position[b * 3 + 1] - position[a * 3 + 1]
            let dz1 = position[b * 3 + 2] - position[a * 3 + 2]
            let dx2 = position[c * 3] - position[a * 3]
            let dy2 = position[c * 3 + 1] - position[a * 3 + 1]
            let dz2 = position[c * 3 + 2] - position[a * 3 + 2]
            let area = x1 * y2 - y1 * x2
            triangleFlags[f] = groupWithAny | (area > 0 ? orientationPreserving : 0)
            if !(abs(area) > floatMin) { continue }
            let sx = y2 * dx1 - y1 * dx2
            let sy = y2 * dy1 - y1 * dy2
            let sz = y2 * dz1 - y1 * dz2
            let tx = -x2 * dx1 + x1 * dx2
            let ty = -x2 * dy1 + x1 * dy2
            let tz = -x2 * dz1 + x1 * dz2
            let sl = vectorLength(sx, sy, sz)
            let tl = vectorLength(tx, ty, tz)
            let sign: CGFloat = area > 0 ? 1 : -1
            let d = f * 6
            if abs(sl) > floatMin {
                let scale = sign / sl
                faceDerivatives[d] = sx * scale
                faceDerivatives[d + 1] = sy * scale
                faceDerivatives[d + 2] = sz * scale
            }
            if abs(tl) > floatMin {
                let scale = sign / tl
                faceDerivatives[d + 3] = tx * scale
                faceDerivatives[d + 4] = ty * scale
                faceDerivatives[d + 5] = tz * scale
            }
            if abs(sl / abs(area)) > floatMin && abs(tl / abs(area)) > floatMin {
                triangleFlags[f] &= ~groupWithAny
            }
        }
        return faceDerivatives
    }

    static func buildNeighbors(_ triangleVertices: [Int], _ cornerCount: Int) -> [Int] {
        var neighbors = [Int](repeating: -1, count: cornerCount)
        var next = [Int](repeating: 0, count: cornerCount)
        let tableSize = getHashTableSize(cornerCount)
        let mask = tableSize - 1
        let table = UnsafeMutablePointer<Int>.allocate(capacity: tableSize)
        table.initialize(repeating: 0, count: tableSize)
        defer { table.deallocate() }

        if cornerCount > 0 {
            for e in stride(from: cornerCount - 1, through: 0, by: -1) {
                let base = e - e % 3
                let end = base + (e + 1) % 3
                let a = triangleVertices[e]
                let b = triangleVertices[end]
                let lo = min(a, b)
                let hi = max(a, b)
                var h = UInt32(truncatingIfNeeded: lo) &* 0x9e37_79b1 ^ UInt32(truncatingIfNeeded: hi) &* 0x85eb_ca6b
                h ^= h >> 16
                var slot = Int(h) & mask
                while table[slot] != 0 {
                    let edge = table[slot] - 1
                    let edgeEnd = edge - edge % 3 + (edge + 1) % 3
                    let x = triangleVertices[edge]
                    let y = triangleVertices[edgeEnd]
                    if lo == min(x, y) && hi == max(x, y) { break }
                    slot = (slot + 1) & mask
                }
                next[e] = table[slot] - 1
                table[slot] = e + 1
            }
        }

        for e in 0..<cornerCount where neighbors[e] == -1 {
            let base = e - e % 3
            let a = triangleVertices[e]
            let b = triangleVertices[base + (e + 1) % 3]
            var other = next[e]
            while other != -1 {
                if neighbors[other] == -1 {
                    let obase = other - other % 3
                    if a == triangleVertices[obase + (other + 1) % 3] && b == triangleVertices[other] {
                        neighbors[e] = obase / 3
                        neighbors[other] = base / 3
                        break
                    }
                }
                other = next[other]
            }
        }
        return neighbors
    }

    static func generateTangentSpaces(
        _ triangleVertices: [Int],
        _ originalTriangles: [Int],
        _ triangleFlags: inout [UInt8],
        _ faceDerivatives: [CGFloat],
        _ neighbors: [Int],
        _ position: [CGFloat],
        _ normal: [CGFloat],
        _ output: inout [CGFloat],
        _ cornerCount: Int,
    ) {
        var assignedCorners = [Bool](repeating: false, count: cornerCount)
        var stack = [Int](repeating: 0, count: cornerCount / 3 + 1)
        var groupMembers = [Int](repeating: 0, count: cornerCount / 3)
        var projectedDerivatives = [CGFloat](repeating: 0, count: 64 * 6)
        var cornerAngles = [CGFloat](repeating: 0, count: 64)
        var subgroupMembers = [Int](repeating: 0, count: 64)
        var memberAny = [Bool](repeating: false, count: 64)

        for seed in 0..<cornerCount {
            let seedTriangle = seed / 3
            if assignedCorners[seed] || (triangleFlags[seedTriangle] & groupWithAny) != 0 {
                continue
            }
            let representative = triangleVertices[seed]
            let orientation = triangleFlags[seedTriangle] & orientationPreserving
            var groupSize = 0
            var stackSize = 0
            stack[stackSize] = seedTriangle
            stackSize += 1

            while stackSize > 0 {
                stackSize -= 1
                let f = stack[stackSize]
                let base = f * 3
                let c =
                    triangleVertices[base] == representative
                    ? 0
                    : (triangleVertices[base + 1] == representative ? 1 : 2)
                let corner = base + c
                if assignedCorners[corner] { continue }
                if (triangleFlags[f] & groupWithAny) != 0
                    && !assignedCorners[base]
                    && !assignedCorners[base + 1]
                    && !assignedCorners[base + 2]
                {
                    triangleFlags[f] = (triangleFlags[f] & ~orientationPreserving) | orientation
                }
                if (triangleFlags[f] & orientationPreserving) != orientation { continue }
                assignedCorners[corner] = true
                groupMembers[groupSize] = corner
                groupSize += 1
                let left = neighbors[corner]
                let right = neighbors[base + (c + 2) % 3]
                if right >= 0 {
                    stack[stackSize] = right
                    stackSize += 1
                }
                if left >= 0 {
                    stack[stackSize] = left
                    stackSize += 1
                }
            }

            if groupSize > 1 {
                for i in 1..<groupSize {
                    let corner = groupMembers[i]
                    var j = i - 1
                    while j >= 0 && groupMembers[j] > corner {
                        groupMembers[j + 1] = groupMembers[j]
                        j -= 1
                    }
                    groupMembers[j + 1] = corner
                }
            }

            if cornerAngles.count < groupSize {
                cornerAngles = [CGFloat](repeating: 0, count: groupSize)
                projectedDerivatives = [CGFloat](repeating: 0, count: groupSize * 6)
                subgroupMembers = [Int](repeating: 0, count: groupSize)
                memberAny = [Bool](repeating: false, count: groupSize)
            }

            let n = representative * 3
            let nx = normal[n]
            let ny = normal[n + 1]
            let nz = normal[n + 2]

            for i in 0..<groupSize {
                let corner = groupMembers[i]
                let f = corner / 3
                let d = f * 6
                let p = i * 6
                var sx = faceDerivatives[d]
                var sy = faceDerivatives[d + 1]
                var sz = faceDerivatives[d + 2]
                let sd = sx * nx + sy * ny + sz * nz
                sx -= sd * nx
                sy -= sd * ny
                sz -= sd * nz
                if abs(sx) > floatMin || abs(sy) > floatMin || abs(sz) > floatMin {
                    let s = 1 / (sx * sx + sy * sy + sz * sz).squareRoot()
                    sx *= s
                    sy *= s
                    sz *= s
                }
                projectedDerivatives[p] = sx
                projectedDerivatives[p + 1] = sy
                projectedDerivatives[p + 2] = sz
                var tx = faceDerivatives[d + 3]
                var ty = faceDerivatives[d + 4]
                var tz = faceDerivatives[d + 5]
                let td = tx * nx + ty * ny + tz * nz
                tx -= td * nx
                ty -= td * ny
                tz -= td * nz
                if abs(tx) > floatMin || abs(ty) > floatMin || abs(tz) > floatMin {
                    let s = 1 / (tx * tx + ty * ty + tz * tz).squareRoot()
                    tx *= s
                    ty *= s
                    tz *= s
                }
                projectedDerivatives[p + 3] = tx
                projectedDerivatives[p + 4] = ty
                projectedDerivatives[p + 5] = tz
                memberAny[i] = (triangleFlags[f] & groupWithAny) != 0
                if memberAny[i] {
                    cornerAngles[i] = 0
                    continue
                }
                let c = corner % 3
                let base = corner - c
                let prev = triangleVertices[base + (c + 2) % 3] * 3
                let after = triangleVertices[base + (c + 1) % 3] * 3
                var ax = position[prev] - position[n]
                var ay = position[prev + 1] - position[n + 1]
                var az = position[prev + 2] - position[n + 2]
                var e = ax * nx + ay * ny + az * nz
                ax -= e * nx
                ay -= e * ny
                az -= e * nz
                if abs(ax) > floatMin || abs(ay) > floatMin || abs(az) > floatMin {
                    let s = 1 / (ax * ax + ay * ay + az * az).squareRoot()
                    ax *= s
                    ay *= s
                    az *= s
                }
                var bx = position[after] - position[n]
                var by = position[after + 1] - position[n + 1]
                var bz = position[after + 2] - position[n + 2]
                e = bx * nx + by * ny + bz * nz
                bx -= e * nx
                by -= e * ny
                bz -= e * nz
                if abs(bx) > floatMin || abs(by) > floatMin || abs(bz) > floatMin {
                    let s = 1 / (bx * bx + by * by + bz * bz).squareRoot()
                    bx *= s
                    by *= s
                    bz *= s
                }
                let cosine = ax * bx + ay * by + az * bz
                cornerAngles[i] = CGFloat(acos(Double(max(-1, min(1, cosine)))))
            }

            var previousSubgroupSize = -1
            var tangentX: CGFloat = 0
            var tangentY: CGFloat = 0
            var tangentZ: CGFloat = 0
            var split = false

            var i = 0
            while i < groupSize && !split {
                if !memberAny[i] {
                    let p = i * 6
                    var j = i + 1
                    while j < groupSize {
                        let q = j * 6
                        let sDot =
                            projectedDerivatives[p] * projectedDerivatives[q]
                            + projectedDerivatives[p + 1] * projectedDerivatives[q + 1]
                            + projectedDerivatives[p + 2] * projectedDerivatives[q + 2]
                        let tDot =
                            projectedDerivatives[p + 3] * projectedDerivatives[q + 3]
                            + projectedDerivatives[p + 4] * projectedDerivatives[q + 4]
                            + projectedDerivatives[p + 5] * projectedDerivatives[q + 5]
                        if !memberAny[j] && !(sDot > -1 && tDot > -1) {
                            split = true
                            break
                        }
                        j += 1
                    }
                }
                i += 1
            }

            if !split {
                for j in 0..<groupSize { subgroupMembers[j] = j }
            }

            for i in 0..<groupSize {
                let f = groupMembers[i] / 3
                let p = i * 6
                var subgroupSize = split ? 0 : groupSize
                var sameSubgroup = true
                let anyI = memberAny[i]
                let sx = projectedDerivatives[p]
                let sy = projectedDerivatives[p + 1]
                let sz = projectedDerivatives[p + 2]
                let tx = projectedDerivatives[p + 3]
                let ty = projectedDerivatives[p + 4]
                let tz = projectedDerivatives[p + 5]

                if split {
                    for j in 0..<groupSize {
                        let q = j * 6
                        if i == j || anyI || memberAny[j] {
                            if subgroupMembers[subgroupSize] != j { sameSubgroup = false }
                            if subgroupSize < subgroupMembers.count { subgroupMembers[subgroupSize] = j }
                            subgroupSize += 1
                        } else {
                            let sDot =
                                sx * projectedDerivatives[q]
                                + sy * projectedDerivatives[q + 1]
                                + sz * projectedDerivatives[q + 2]
                            let tDot =
                                tx * projectedDerivatives[q + 3]
                                + ty * projectedDerivatives[q + 4]
                                + tz * projectedDerivatives[q + 5]
                            if sDot > -1 && tDot > -1 {
                                if subgroupMembers[subgroupSize] != j { sameSubgroup = false }
                                if subgroupSize < subgroupMembers.count { subgroupMembers[subgroupSize] = j }
                                subgroupSize += 1
                            }
                        }
                    }
                }

                if subgroupSize != previousSubgroupSize || !sameSubgroup {
                    var x: CGFloat = 0
                    var y: CGFloat = 0
                    var z: CGFloat = 0
                    for j in 0..<subgroupSize {
                        let index = subgroupMembers[j]
                        if memberAny[index] { continue }
                        let q = index * 6
                        let a = cornerAngles[index]
                        x += a * projectedDerivatives[q]
                        y += a * projectedDerivatives[q + 1]
                        z += a * projectedDerivatives[q + 2]
                    }
                    if isNonZero(x, y, z) {
                        let s = 1 / vectorLength(x, y, z)
                        x *= s
                        y *= s
                        z *= s
                    }
                    previousSubgroupSize = subgroupSize
                    tangentX = x
                    tangentY = y
                    tangentZ = z
                }

                let corner = groupMembers[i]
                let dst = (originalTriangles[f] * 3 + corner % 3) * 4
                output[dst] = tangentX
                output[dst + 1] = tangentY
                output[dst + 2] = tangentZ
                output[dst + 3] = orientation != 0 ? 1 : -1
            }
        }
    }
}
