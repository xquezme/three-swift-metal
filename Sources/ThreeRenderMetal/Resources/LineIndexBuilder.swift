import Foundation
import ThreeGeometries

/// The line draw topology selected by a `Line`, `LineSegments`, or `LineLoop` object.
enum LineKind: Hashable, Sendable {
    case line
    case lineSegments
    case lineLoop
}

/// Builds `MTLPrimitiveType.line` index pairs for line geometries.
///
/// Metal has no line-loop primitive, so all three line topologies expand to consecutive vertex
/// pairs. Indexed geometry uses its index attribute values in order; non-indexed geometry uses
/// sequential vertex indices. `start` and `count` follow Three.js draw-range semantics over the
/// index or vertex sequence.
@MainActor
enum LineIndexBuilder {
    static func segments(
        geometry: BufferGeometry,
        kind: LineKind,
        start: Int,
        count: Int,
    ) -> [UInt32] {
        guard let position = geometry.attributes["position"], position.count > 0 else {
            return []
        }
        let vertexCount = position.count
        let rangeStart = max(0, start)
        var sequence: [Int] = []

        if let index = geometry.index {
            let total = index.count
            let available = max(0, total - rangeStart)
            let entryCount = min(available, max(0, count))
            guard entryCount > 0 else { return [] }
            sequence.reserveCapacity(entryCount)
            for offset in 0..<entryCount {
                sequence.append(Int(index.getX(rangeStart + offset)))
            }
        } else {
            let available = max(0, vertexCount - rangeStart)
            let entryCount = min(available, max(0, count))
            guard entryCount > 0 else { return [] }
            sequence.reserveCapacity(entryCount)
            for offset in 0..<entryCount {
                sequence.append(rangeStart + offset)
            }
        }

        var pairs: [UInt32] = []
        pairs.reserveCapacity(sequence.count * 2)

        func appendPair(_ a: Int, _ b: Int) {
            guard a >= 0, a < vertexCount, b >= 0, b < vertexCount else { return }
            pairs.append(UInt32(a))
            pairs.append(UInt32(b))
        }

        switch kind {
        case .line:
            guard sequence.count >= 2 else { return pairs }
            for i in 0..<(sequence.count - 1) {
                appendPair(sequence[i], sequence[i + 1])
            }
        case .lineSegments:
            var i = 0
            while i + 1 < sequence.count {
                appendPair(sequence[i], sequence[i + 1])
                i += 2
            }
        case .lineLoop:
            guard sequence.count >= 2 else { return pairs }
            for i in 0..<(sequence.count - 1) {
                appendPair(sequence[i], sequence[i + 1])
            }
            appendPair(sequence[sequence.count - 1], sequence[0])
        }
        return pairs
    }
}
