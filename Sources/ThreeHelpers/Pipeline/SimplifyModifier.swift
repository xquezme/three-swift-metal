import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMath

/// Errors thrown by `SimplifyModifier`.
public enum SimplifyModifierError: Error, LocalizedError, Sendable, Equatable {
    case missingPosition
    case invalidCount

    public var errorDescription: String? {
        switch self {
        case .missingPosition: return "SimplifyModifier: Geometry has no position attribute."
        case .invalidCount: return "SimplifyModifier: Count must be non-negative."
        }
    }
}

/// Simplifies indexed or non-indexed geometry by collapsing edges.
///
/// ```js
/// const geometry = await new SimplifyModifier().modify( source, 4 );
/// ```
///
/// ```swift
/// let geometry = try await SimplifyModifier().modify(source, 4)
/// ```
@MainActor
public final class SimplifyModifier {
    public init() {}

    /// Simplifies a geometry by removing approximately `count` vertices.
    public func modify(_ geometry: BufferGeometry, _ count: Int) async throws -> BufferGeometry {
        guard count >= 0 else { throw SimplifyModifierError.invalidCount }
        guard let position = geometry.attributes["position"] as? BufferAttribute else {
            throw SimplifyModifierError.missingPosition
        }
        let vertexCount = position.count
        guard count > 0, vertexCount > 3 else { return geometry.clone() }
        var indices: [Int]
        if let index = geometry.index {
            indices = (0..<index.count).map { Int(index.getX($0)) }
        } else {
            indices = Array(0..<vertexCount)
        }
        indices =
            indices.count - indices.count % 3 == indices.count
            ? indices : Array(indices.prefix(indices.count - indices.count % 3))
        let targetRemoved = min(count, max(0, vertexCount - 3))
        let coordinate = (0..<vertexCount).map { i in
            [position.getX(i), position.getY(i), position.getZ(i)]
        }
        var alive = [Bool](repeating: true, count: vertexCount)
        var removed = 0
        var attempts = 0
        while removed < targetRemoved && attempts < targetRemoved * 8 + 64 {
            attempts += 1
            var shortest: (a: Int, b: Int, length: CGFloat)?
            var tri = 0
            while tri + 2 < indices.count {
                let a = indices[tri]
                let b = indices[tri + 1]
                if a != b && alive[a] && alive[b] {
                    let pa = coordinate[a]
                    let pb = coordinate[b]
                    let dx = pb[0] - pa[0]
                    let dy = pb[1] - pa[1]
                    let dz = pb[2] - pa[2]
                    let length = dx * dx + dy * dy + dz * dz
                    if shortest == nil || length < shortest!.length {
                        shortest = (a, b, length)
                    }
                }
                let c = indices[tri + 2]
                if b != c && alive[b] && alive[c] {
                    let pb = coordinate[b]
                    let pc = coordinate[c]
                    let dx = pc[0] - pb[0]
                    let dy = pc[1] - pb[1]
                    let dz = pc[2] - pb[2]
                    let length = dx * dx + dy * dy + dz * dz
                    if shortest == nil || length < shortest!.length {
                        shortest = (b, c, length)
                    }
                }
                if a != c && alive[a] && alive[c] {
                    let pa = coordinate[a]
                    let pc = coordinate[c]
                    let dx = pc[0] - pa[0]
                    let dy = pc[1] - pa[1]
                    let dz = pc[2] - pa[2]
                    let length = dx * dx + dy * dy + dz * dz
                    if shortest == nil || length < shortest!.length {
                        shortest = (a, c, length)
                    }
                }
                tri += 3
            }
            guard let edge = shortest else { break }
            let keep = edge.a
            let drop = edge.b
            alive[drop] = false
            removed += 1
            for i in 0..<indices.count where indices[i] == drop {
                indices[i] = keep
            }
            indices = removeDegenerateTriangles(indices)
        }
        var remap = [Int](repeating: -1, count: vertexCount)
        var next = 0
        var keptIndices: [Int] = []
        var used = [Bool](repeating: false, count: vertexCount)
        for index in indices where alive[index] {
            used[index] = true
        }
        for i in 0..<vertexCount where alive[i] && used[i] {
            remap[i] = next
            next += 1
        }
        keptIndices.reserveCapacity(indices.count)
        var tri = 0
        while tri + 2 < indices.count {
            let a = indices[tri]
            let b = indices[tri + 1]
            let c = indices[tri + 2]
            if a != b && b != c && a != c && remap[a] >= 0 && remap[b] >= 0 && remap[c] >= 0 {
                keptIndices.append(remap[a])
                keptIndices.append(remap[b])
                keptIndices.append(remap[c])
            }
            tri += 3
        }
        let result = BufferGeometry()
        for (name, attribute) in geometry.attributes {
            guard let attr = attribute as? BufferAttribute else { continue }
            let itemSize = attr.itemSize
            var data: [CGFloat] = []
            data.reserveCapacity(next * itemSize)
            for old in 0..<vertexCount where remap[old] >= 0 {
                for k in 0..<itemSize {
                    switch k {
                    case 0: data.append(attr.getX(old))
                    case 1: data.append(attr.getY(old))
                    case 2: data.append(attr.getZ(old))
                    default: data.append(attr.getW(old))
                    }
                }
            }
            let newAttr = Float32BufferAttribute(data, itemSize)
            newAttr.normalized = attr.normalized
            result.setAttribute(name, newAttr)
        }
        result.setIndex(keptIndices)
        result.computeBoundingBox()
        result.computeBoundingSphere()
        return result
    }

    private func removeDegenerateTriangles(_ indices: [Int]) -> [Int] {
        var result: [Int] = []
        result.reserveCapacity(indices.count)
        var i = 0
        while i + 2 < indices.count {
            let a = indices[i]
            let b = indices[i + 1]
            let c = indices[i + 2]
            if a != b && b != c && a != c {
                result.append(a)
                result.append(b)
                result.append(c)
            }
            i += 3
        }
        return result
    }
}
