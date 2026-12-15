import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMath

/// Modifies a geometry by breaking edges longer than a maximum length.
///
/// ```js
/// const modifier = new TessellateModifier( 8, 6 );
/// geometry = modifier.modify( geometry );
/// ```
///
/// ```swift
/// let modifier = TessellateModifier(maxEdgeLength: 8, maxIterations: 6)
/// geometry = modifier.modify(geometry)
/// ```
@MainActor
public final class TessellateModifier {
    /// The maximum edge length.
    public var maxEdgeLength: CGFloat

    /// The maximum number of tessellation iterations.
    public var maxIterations: Int

    /// Creates a tessellation modifier.
    public init(maxEdgeLength: CGFloat = 0.1, maxIterations: Int = 6) {
        self.maxEdgeLength = maxEdgeLength
        self.maxIterations = maxIterations
    }

    /// Returns a new non-indexed geometry with long edges subdivided.
    public func modify(_ geometry: BufferGeometry) -> BufferGeometry {
        let source = geometry.index != nil ? geometry.toNonIndexed() : geometry
        let attributes = source.attributes
        let hasNormals = attributes["normal"] != nil
        let hasColors = attributes["color"] != nil
        let hasUVs = attributes["uv"] != nil
        let hasUV1s = attributes["uv1"] != nil
        var positions = attributes["position"]?.array.toArray() ?? []
        var normals = hasNormals ? attributes["normal"]?.array.toArray() ?? [] : nil
        var colors = hasColors ? attributes["color"]?.array.toArray() ?? [] : nil
        var uvs = hasUVs ? attributes["uv"]?.array.toArray() ?? [] : nil
        var uv1s = hasUV1s ? attributes["uv1"]?.array.toArray() ?? [] : nil
        var positions2 = positions
        var normals2 = normals
        var colors2 = colors
        var uvs2 = uvs
        var uv1s2 = uv1s
        let maxEdgeLengthSquared = maxEdgeLength * maxEdgeLength

        func addTriangle(
            _ a: (pos: [CGFloat], normal: [CGFloat]?, color: [CGFloat]?, uv: [CGFloat]?, uv1: [CGFloat]?),
            _ b: (pos: [CGFloat], normal: [CGFloat]?, color: [CGFloat]?, uv: [CGFloat]?, uv1: [CGFloat]?),
            _ c: (pos: [CGFloat], normal: [CGFloat]?, color: [CGFloat]?, uv: [CGFloat]?, uv1: [CGFloat]?),
        ) {
            positions2.append(contentsOf: a.pos)
            positions2.append(contentsOf: b.pos)
            positions2.append(contentsOf: c.pos)
            if hasNormals {
                normals2?.append(contentsOf: a.normal ?? [0, 0, 0])
                normals2?.append(contentsOf: b.normal ?? [0, 0, 0])
                normals2?.append(contentsOf: c.normal ?? [0, 0, 0])
            }
            if hasColors {
                colors2?.append(contentsOf: a.color ?? [0, 0, 0])
                colors2?.append(contentsOf: b.color ?? [0, 0, 0])
                colors2?.append(contentsOf: c.color ?? [0, 0, 0])
            }
            if hasUVs {
                uvs2?.append(contentsOf: a.uv ?? [0, 0])
                uvs2?.append(contentsOf: b.uv ?? [0, 0])
                uvs2?.append(contentsOf: c.uv ?? [0, 0])
            }
            if hasUV1s {
                uv1s2?.append(contentsOf: a.uv1 ?? [0, 0])
                uv1s2?.append(contentsOf: b.uv1 ?? [0, 0])
                uv1s2?.append(contentsOf: c.uv1 ?? [0, 0])
            }
        }

        var iteration = 0
        var tessellating = true
        while tessellating && iteration < maxIterations {
            iteration += 1
            tessellating = false
            positions = positions2
            positions2 = []
            if hasNormals {
                normals = normals2
                normals2 = []
            }
            if hasColors {
                colors = colors2
                colors2 = []
            }
            if hasUVs {
                uvs = uvs2
                uvs2 = []
            }
            if hasUV1s {
                uv1s = uv1s2
                uv1s2 = []
            }
            var i = 0
            var i2 = 0
            while i + 8 < positions.count {
                let va = [positions[i], positions[i + 1], positions[i + 2]]
                let vb = [positions[i + 3], positions[i + 4], positions[i + 5]]
                let vc = [positions[i + 6], positions[i + 7], positions[i + 8]]
                let normalA = hasNormals ? Array(normals![i..<i + 3]) : nil
                let normalB = hasNormals ? Array(normals![i + 3..<i + 6]) : nil
                let normalC = hasNormals ? Array(normals![i + 6..<i + 9]) : nil
                let colorA = hasColors ? Array(colors![i..<i + 3]) : nil
                let colorB = hasColors ? Array(colors![i + 3..<i + 6]) : nil
                let colorC = hasColors ? Array(colors![i + 6..<i + 9]) : nil
                let uvA = hasUVs ? Array(uvs![i2..<i2 + 2]) : nil
                let uvB = hasUVs ? Array(uvs![i2 + 2..<i2 + 4]) : nil
                let uvC = hasUVs ? Array(uvs![i2 + 4..<i2 + 6]) : nil
                let uv1A = hasUV1s ? Array(uv1s![i2..<i2 + 2]) : nil
                let uv1B = hasUV1s ? Array(uv1s![i2 + 2..<i2 + 4]) : nil
                let uv1C = hasUV1s ? Array(uv1s![i2 + 4..<i2 + 6]) : nil
                let dab = squaredDistance(va, vb)
                let dbc = squaredDistance(vb, vc)
                let dac = squaredDistance(va, vc)
                let vA = (pos: va, normal: normalA, color: colorA, uv: uvA, uv1: uv1A)
                let vB = (pos: vb, normal: normalB, color: colorB, uv: uvB, uv1: uv1B)
                let vC = (pos: vc, normal: normalC, color: colorC, uv: uvC, uv1: uv1C)
                if dab > maxEdgeLengthSquared || dbc > maxEdgeLengthSquared || dac > maxEdgeLengthSquared {
                    tessellating = true
                    if dab >= dbc && dab >= dac {
                        let vM = midpoint(vA, vB)
                        addTriangle(vA, vM, vC)
                        addTriangle(vM, vB, vC)
                    } else if dbc >= dab && dbc >= dac {
                        let vM = midpoint(vB, vC)
                        addTriangle(vA, vB, vM)
                        addTriangle(vM, vC, vA)
                    } else {
                        let vM = midpoint(vA, vC)
                        addTriangle(vA, vB, vM)
                        addTriangle(vM, vB, vC)
                    }
                } else {
                    addTriangle(vA, vB, vC)
                }
                i += 9
                i2 += 6
            }
        }

        let result = BufferGeometry()
        result.setAttribute("position", Float32BufferAttribute(positions2, 3))
        if hasNormals {
            result.setAttribute("normal", Float32BufferAttribute(normals2 ?? [], 3))
        }
        if hasColors {
            result.setAttribute("color", Float32BufferAttribute(colors2 ?? [], 3))
        }
        if hasUVs {
            result.setAttribute("uv", Float32BufferAttribute(uvs2 ?? [], 2))
        }
        if hasUV1s {
            result.setAttribute("uv1", Float32BufferAttribute(uv1s2 ?? [], 2))
        }
        return result
    }

    private func squaredDistance(_ a: [CGFloat], _ b: [CGFloat]) -> CGFloat {
        let dx = a[0] - b[0]
        let dy = a[1] - b[1]
        let dz = a[2] - b[2]
        return dx * dx + dy * dy + dz * dz
    }

    private func midpoint(
        _ a: (pos: [CGFloat], normal: [CGFloat]?, color: [CGFloat]?, uv: [CGFloat]?, uv1: [CGFloat]?),
        _ b: (pos: [CGFloat], normal: [CGFloat]?, color: [CGFloat]?, uv: [CGFloat]?, uv1: [CGFloat]?),
    ) -> (pos: [CGFloat], normal: [CGFloat]?, color: [CGFloat]?, uv: [CGFloat]?, uv1: [CGFloat]?) {
        (
            [
                (a.pos[0] + b.pos[0]) * 0.5,
                (a.pos[1] + b.pos[1]) * 0.5,
                (a.pos[2] + b.pos[2]) * 0.5,
            ],
            lerpOptional(a.normal, b.normal),
            lerpOptional(a.color, b.color),
            lerpOptional(a.uv, b.uv),
            lerpOptional(a.uv1, b.uv1),
        )
    }

    private func lerpOptional(_ a: [CGFloat]?, _ b: [CGFloat]?) -> [CGFloat]? {
        guard let a, let b else { return nil }
        return zip(a, b).map { ($0 + $1) * 0.5 }
    }
}

/// Modifies a geometry by splitting faces at sharp edges.
///
/// ```js
/// const modifier = new EdgeSplitModifier();
/// geometry = modifier.modify( geometry, Math.PI * 0.4 );
/// ```
///
/// ```swift
/// let modifier = EdgeSplitModifier()
/// geometry = modifier.modify(geometry, CGFloat.pi * 0.4)
/// ```
@MainActor
public final class EdgeSplitModifier {
    /// Creates an edge split modifier.
    public init() {}

    /// Returns a new indexed geometry with sharp edges split.
    public func modify(
        _ geometry: BufferGeometry,
        _ cutOffAngle: CGFloat,
        tryKeepNormals: Bool = true,
    ) -> BufferGeometry {
        var working = geometry
        var hadNormals = false
        var oldNormals: TypedArray?
        if working.attributes["normal"] != nil {
            hadNormals = true
            working = geometry.clone()
            if tryKeepNormals && working.index != nil {
                oldNormals = working.attributes["normal"]?.array.copy()
            }
            working.deleteAttribute("normal")
        }
        if working.index == nil {
            working = BufferGeometryUtils.mergeVertices(working)
        }
        guard let indexAttribute = working.index,
            let positionAttribute = working.getAttribute("position")
        else {
            return working
        }
        let indexes = (0..<indexAttribute.count).map { Int(indexAttribute.getX($0)) }
        let positionsArray = positionAttribute.array
        var normals = [CGFloat](repeating: 0, count: indexes.count * 3)
        var pointToIndexMap = [[Int]?](repeating: nil, count: positionAttribute.count)

        func vector(at index: Int) -> Vector3 {
            Vector3(
                positionsArray[index * 3],
                positionsArray[index * 3 + 1],
                positionsArray[index * 3 + 2],
            )
        }

        func computeNormals() {
            normals = [CGFloat](repeating: 0, count: indexes.count * 3)
            var i = 0
            while i < indexes.count {
                let a = vector(at: indexes[i])
                let b = vector(at: indexes[i + 1])
                let c = vector(at: indexes[i + 2])
                var cb = Vector3()
                cb.subVectors(c, b)
                var ba = Vector3()
                ba.subVectors(a, b)
                var normal = Vector3()
                normal.crossVectors(cb, ba)
                normal.normalize()
                for j in 0..<3 {
                    normals[3 * (i + j)] = normal.x
                    normals[3 * (i + j) + 1] = normal.y
                    normals[3 * (i + j) + 2] = normal.z
                }
                i += 3
            }
        }

        func mapPositionsToIndexes() {
            pointToIndexMap = [[Int]?](repeating: nil, count: positionAttribute.count)
            for i in 0..<indexes.count {
                let index = indexes[i]
                if pointToIndexMap[index] == nil {
                    pointToIndexMap[index] = []
                }
                pointToIndexMap[index]?.append(i)
            }
        }

        func edgeSplitToGroups(
            _ indices: [Int],
            _ cutOff: CGFloat,
            _ firstIndex: Int,
        ) -> (splitGroup: [Int], currentGroup: [Int]) {
            var a = Vector3(
                normals[3 * firstIndex],
                normals[3 * firstIndex + 1],
                normals[3 * firstIndex + 2],
            )
            a.normalize()
            var splitGroup: [Int] = []
            var currentGroup = [firstIndex]
            for j in indices where j != firstIndex {
                var b = Vector3(
                    normals[3 * j],
                    normals[3 * j + 1],
                    normals[3 * j + 2],
                )
                b.normalize()
                if b.dot(a) < cutOff {
                    splitGroup.append(j)
                } else {
                    currentGroup.append(j)
                }
            }
            return (splitGroup, currentGroup)
        }

        var splitIndexes: [(original: Int, indexes: [Int])] = []
        func edgeSplit(_ indices: [Int], _ cutOff: CGFloat, _ original: Int? = nil) {
            if indices.isEmpty { return }
            var groupResults: [(splitGroup: [Int], currentGroup: [Int])] = []
            for index in indices {
                groupResults.append(edgeSplitToGroups(indices, cutOff, index))
            }
            var result = groupResults[0]
            for groupResult in groupResults where groupResult.currentGroup.count > result.currentGroup.count {
                result = groupResult
            }
            if let original {
                splitIndexes.append((original, result.currentGroup))
            }
            if !result.splitGroup.isEmpty {
                edgeSplit(result.splitGroup, cutOff, original ?? result.currentGroup[0])
            }
        }

        computeNormals()
        mapPositionsToIndexes()
        let threshold = cos(cutOffAngle) - 0.001
        for vertexIndexes in pointToIndexMap {
            if let vertexIndexes {
                edgeSplit(vertexIndexes, threshold)
            }
        }

        var newAttributes: [String: BufferAttribute] = [:]
        for (name, oldAttribute) in working.attributes {
            let total = (indexes.count + splitIndexes.count) * oldAttribute.itemSize
            let newArray = TypedArray(kind: oldAttribute.array.kind, length: total)
            let sourceArray = oldAttribute.array
            for i in 0..<sourceArray.length {
                newArray[i] = sourceArray[i]
            }
            newAttributes[name] = BufferAttribute(newArray, oldAttribute.itemSize, oldAttribute.normalized)
        }
        var newIndexes = [Int](repeating: 0, count: indexes.count)
        for i in 0..<indexes.count {
            newIndexes[i] = indexes[i]
        }
        for (i, split) in splitIndexes.enumerated() {
            let index = indexes[split.original]
            for attribute in newAttributes.values {
                for j in 0..<attribute.itemSize {
                    attribute.array[(indexes.count + i) * attribute.itemSize + j] =
                        attribute.array[index * attribute.itemSize + j]
                }
            }
            for j in split.indexes {
                newIndexes[j] = indexes.count + i
            }
        }
        let result = BufferGeometry()
        result.setIndex(Uint32BufferAttribute(newIndexes.map { UInt32($0) }, 1))
        for (name, attribute) in newAttributes {
            result.setAttribute(name, attribute)
        }
        if hadNormals {
            result.computeVertexNormals()
            if let oldNormals, let normal = result.attributes["normal"] as? BufferAttribute {
                var changedNormals = [Bool](repeating: false, count: oldNormals.length / 3)
                for splitData in splitIndexes where splitData.original < changedNormals.count {
                    changedNormals[splitData.original] = true
                }
                for i in 0..<changedNormals.count where !changedNormals[i] {
                    for j in 0..<3 {
                        normal.array[3 * i + j] = oldNormals[3 * i + j]
                    }
                }
            }
        }
        return result
    }
}
