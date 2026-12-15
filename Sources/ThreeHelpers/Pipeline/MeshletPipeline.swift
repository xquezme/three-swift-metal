import CoreGraphics
import Foundation
import Metal
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeNodes
import ThreeObjects
import ThreeRenderMetal
import ThreeTextures
import simd

/// Errors thrown by the meshlet pipeline helpers.
public enum MeshletPipelineError: Error, LocalizedError, Sendable, Equatable {
    /// The geometry has no position attribute.
    case missingPosition
    /// The geometry has no normal attribute.
    case missingNormal
    /// The geometry index is out of range.
    case invalidIndex(Int)
    /// A group range is invalid.
    case invalidGroup
    /// A configuration value is invalid.
    case invalidConfiguration(String)
    /// The scene has too many instances for the visibility buffer.
    case tooManyInstances(Int)

    public var errorDescription: String? {
        switch self {
        case .missingPosition:
            return "MeshletPipeline: The geometry has no position attribute."
        case .missingNormal:
            return "MeshletPipeline: The geometry has no normal attribute."
        case .invalidIndex(let index):
            return "MeshletPipeline: The index \(index) is out of range."
        case .invalidGroup:
            return "MeshletPipeline: The geometry group range is invalid."
        case .invalidConfiguration(let message):
            return "MeshletPipeline: \(message)"
        case .tooManyInstances(let count):
            return "MeshletPipeline: \(count) instances exceed the instance limit."
        }
    }
}

/// A triangle with three local vertex indices.
@ThreeMemberwiseInit
public struct MeshletTriangle: Sendable, Equatable, Hashable {
    /// The first vertex index.
    @ThreeInit(label: "_")
    public var a: UInt32
    /// The second vertex index.
    @ThreeInit(label: "_")
    public var b: UInt32
    /// The third vertex index.
    @ThreeInit(label: "_")
    public var c: UInt32
}

/// One meshlet cluster with bounds and backface cone data.
@ThreeMemberwiseInit
public struct MeshletCluster: Sendable, Equatable {
    /// The first triangle of the cluster in its level triangle list.
    public var triangleStart: Int
    /// The number of triangles in the cluster.
    public var triangleCount: Int
    /// The unique vertices used by the cluster.
    public var vertexIndices: [UInt32]
    /// The center of the cluster bounding sphere.
    public var center: Vector3
    /// The radius of the cluster bounding sphere.
    public var radius: CGFloat
    /// The unit axis of the normal cone.
    public var coneAxis: Vector3
    /// The backface culling cutoff. A value of one disables culling.
    public var coneCutoff: CGFloat
    /// The fraction of cluster triangles that face along the cone axis.
    public var backfaceRatio: CGFloat
}

/// One simplified level of detail of a clustered geometry.
@ThreeMemberwiseInit
public struct MeshletLevel: Sendable, Equatable {
    /// The triangles of the level.
    public var triangles: [MeshletTriangle]
    /// The clusters of the level.
    public var clusters: [MeshletCluster]
    /// The accumulated simplification error in world units.
    public var error: CGFloat
    /// The target triangle ratio of the level.
    public var targetRatio: CGFloat
}

/// Clustered triangles and levels of detail for one geometry.
public struct MeshletClusterSet: Sendable, Equatable {
    /// The vertex positions.
    public let positions: [Vector3]
    /// The vertex normals.
    public let normals: [Vector3]
    /// The levels of detail, from the most to the least detailed.
    public let levels: [MeshletLevel]
    /// The geometry bounding box.
    public let boundingBox: Box3
    /// The geometry bounding sphere.
    public let boundingSphere: Sphere

    /// The clusters of the most detailed level.
    public var clusters: [MeshletCluster] { levels.first?.clusters ?? [] }
    /// The triangle count of the most detailed level.
    public var triangleCount: Int { levels.first?.triangles.count ?? 0 }
    /// The number of levels of detail.
    public var lodCount: Int { levels.count }
    /// The number of clusters of the most detailed level.
    public var maxChunks: Int { levels.first?.clusters.count ?? 0 }
}

/// Builds meshlet clusters and simplified levels of detail from triangles.
@MainActor
public enum MeshletClusterizer {
    /// The maximum triangles in one meshlet.
    public static let meshletSize = 64
    /// The maximum vertices in one meshlet.
    public static let maxMeshletVertices = 192
    /// The maximum number of levels of detail.
    public static let maxLODs = 6
    /// The target triangle ratios of the levels of detail.
    public static let lodRatios: [CGFloat] = [1.0, 0.55, 0.25, 0.1, 0.04, 0.015]

    /// Builds one cluster level from positions and triangles.
    ///
    /// ```js
    /// const meshlets = MeshoptClusterizer.buildMeshlets( indices, positions, 3, 192, 64, 0.25 );
    /// ```
    ///
    /// ```swift
    /// let set = try MeshletClusterizer.cluster(positions: positions, indices: indices)
    /// ```
    public static func cluster(
        positions: [Vector3],
        normals: [Vector3]? = nil,
        indices: [UInt32]? = nil,
        maxTriangles: Int = meshletSize,
        maxVertices: Int = maxMeshletVertices,
    ) throws -> MeshletClusterSet {
        guard maxTriangles > 0, maxVertices > 0 else {
            throw MeshletPipelineError.invalidConfiguration("Meshlet limits must be positive.")
        }
        guard !positions.isEmpty else {
            throw MeshletPipelineError.invalidConfiguration("Meshlet positions are empty.")
        }
        let sourceIndices: [UInt32]
        if let indices {
            guard indices.count % 3 == 0 else {
                throw MeshletPipelineError.invalidConfiguration("Triangle indices are not a multiple of three.")
            }
            sourceIndices = indices
        } else {
            guard positions.count % 3 == 0 else {
                throw MeshletPipelineError.invalidConfiguration("Position count is not a multiple of three.")
            }
            sourceIndices = (0..<positions.count).map { UInt32($0) }
        }
        for index in sourceIndices where Int(index) >= positions.count {
            throw MeshletPipelineError.invalidIndex(Int(index))
        }
        var triangles: [MeshletTriangle] = []
        triangles.reserveCapacity(sourceIndices.count / 3)
        var i = 0
        while i + 2 < sourceIndices.count {
            triangles.append(MeshletTriangle(sourceIndices[i], sourceIndices[i + 1], sourceIndices[i + 2]))
            i += 3
        }
        let clusterSet = try buildSet(
            positions: positions,
            normals: normals,
            triangles: triangles,
            maxTriangles: maxTriangles,
            maxVertices: maxVertices,
            ratios: [1.0],
            buildLODs: false,
        )
        return clusterSet
    }

    /// Builds clusters and a simplified level-of-detail chain.
    ///
    /// ```js
    /// const data = createMeshlets( geometry );
    /// ```
    ///
    /// ```swift
    /// let data = try MeshletClusterizer.createMeshletData(from: geometry)
    /// ```
    public static func clusterWithLODs(
        positions: [Vector3],
        normals: [Vector3]? = nil,
        indices: [UInt32]? = nil,
        maxTriangles: Int = meshletSize,
        maxVertices: Int = maxMeshletVertices,
        ratios: [CGFloat] = lodRatios,
    ) throws -> MeshletClusterSet {
        guard maxTriangles > 0, maxVertices > 0 else {
            throw MeshletPipelineError.invalidConfiguration("Meshlet limits must be positive.")
        }
        guard !positions.isEmpty else {
            throw MeshletPipelineError.invalidConfiguration("Meshlet positions are empty.")
        }
        let sourceIndices: [UInt32]
        if let indices {
            guard indices.count % 3 == 0 else {
                throw MeshletPipelineError.invalidConfiguration("Triangle indices are not a multiple of three.")
            }
            sourceIndices = indices
        } else {
            guard positions.count % 3 == 0 else {
                throw MeshletPipelineError.invalidConfiguration("Position count is not a multiple of three.")
            }
            sourceIndices = (0..<positions.count).map { UInt32($0) }
        }
        for index in sourceIndices where Int(index) >= positions.count {
            throw MeshletPipelineError.invalidIndex(Int(index))
        }
        var triangles: [MeshletTriangle] = []
        triangles.reserveCapacity(sourceIndices.count / 3)
        var i = 0
        while i + 2 < sourceIndices.count {
            triangles.append(MeshletTriangle(sourceIndices[i], sourceIndices[i + 1], sourceIndices[i + 2]))
            i += 3
        }
        return try buildSet(
            positions: positions,
            normals: normals,
            triangles: triangles,
            maxTriangles: maxTriangles,
            maxVertices: maxVertices,
            ratios: ratios,
            buildLODs: true,
        )
    }

    /// Builds compatible meshlet buffers for a geometry.
    ///
    /// ```js
    /// const data = createMeshlets( geometry );
    /// ```
    ///
    /// ```swift
    /// let data = try MeshletClusterizer.createMeshletData(from: geometry)
    /// ```
    public static func createMeshletData(
        from geometry: BufferGeometry,
        group: GeometryGroup? = nil,
    ) throws -> MeshletGeometryData {
        try createMeshletData(from: geometry, group: group, ratios: lodRatios)
    }

    /// Alias for `createMeshletData(from:group:)`.
    public static func createMeshlets(
        from geometry: BufferGeometry,
        group: GeometryGroup? = nil,
    ) throws -> MeshletGeometryData {
        try createMeshletData(from: geometry, group: group)
    }

    static func createMeshletData(
        from geometry: BufferGeometry,
        group: GeometryGroup?,
        ratios: [CGFloat],
    ) throws -> MeshletGeometryData {
        guard let positionAttribute = geometry.attributes["position"] as? BufferAttribute else {
            throw MeshletPipelineError.missingPosition
        }
        let normalAttribute = geometry.attributes["normal"] as? BufferAttribute
        let uvAttribute = geometry.attributes["uv"] as? BufferAttribute
        let sourceCount = positionAttribute.count
        let indexAttribute = geometry.index
        let indexCount = indexAttribute?.count ?? sourceCount
        let start = group?.start ?? 0
        let available = max(0, indexCount - start)
        let requestedCount = group.map { max(0, $0.count) } ?? available
        let count = (group == nil ? indexCount : min(requestedCount, available))
        guard start >= 0, available >= 0, count % 3 == 0 || group != nil else {
            throw MeshletPipelineError.invalidGroup
        }
        let clampedCount = count / 3 * 3
        guard start <= indexCount, clampedCount >= 0 else {
            throw MeshletPipelineError.invalidGroup
        }

        var sourceIndices: [UInt32] = []
        sourceIndices.reserveCapacity(clampedCount)
        var referenced = [Bool](repeating: false, count: sourceCount)
        var offset = start
        while offset + 2 < start + clampedCount {
            for corner in 0..<3 {
                let sourceIndex: Int
                if let indexAttribute {
                    sourceIndex = Int(indexAttribute.getX(offset + corner))
                } else {
                    sourceIndex = offset + corner
                }
                guard sourceIndex >= 0, sourceIndex < sourceCount else {
                    throw MeshletPipelineError.invalidIndex(sourceIndex)
                }
                referenced[sourceIndex] = true
                sourceIndices.append(UInt32(sourceIndex))
            }
            offset += 3
        }
        if group == nil {
            referenced = [Bool](repeating: true, count: sourceCount)
        }

        var positions: [Vector3] = []
        var normals: [Vector3] = []
        var uvs: [Vector2] = []
        positions.reserveCapacity(sourceCount)
        normals.reserveCapacity(sourceCount)
        uvs.reserveCapacity(sourceCount)
        for i in 0..<sourceCount {
            positions.append(Vector3(positionAttribute.getX(i), positionAttribute.getY(i), positionAttribute.getZ(i)))
            if let normalAttribute {
                normals.append(Vector3(normalAttribute.getX(i), normalAttribute.getY(i), normalAttribute.getZ(i)))
            } else {
                normals.append(Vector3(0, 0, 1))
            }
            if let uvAttribute {
                uvs.append(Vector2(uvAttribute.getX(i), uvAttribute.getY(i)))
            } else {
                uvs.append(Vector2())
            }
        }

        let extraNames = geometry.attributes.keys
            .filter { name in
                guard let attribute = geometry.attributes[name] else { return false }
                return name != "position" && name != "normal" && name != "uv"
                    && !(attribute is InstancedBufferAttribute)
                    && attribute.itemSize <= 4
            }
            .sorted()

        let clusterSet = try clusterWithLODs(
            positions: positions,
            normals: normals,
            indices: sourceIndices,
            maxTriangles: meshletSize,
            maxVertices: maxMeshletVertices,
            ratios: ratios,
        )

        let stride = 2 + extraNames.count
        var vertexArray = [CGFloat](repeating: 0, count: sourceCount * stride * 4)
        for i in 0..<sourceCount {
            let base = i * stride * 4
            let p = positions[i]
            let n = normals[i]
            let uv = uvs[i]
            vertexArray[base] = p.x
            vertexArray[base + 1] = p.y
            vertexArray[base + 2] = p.z
            vertexArray[base + 3] = uv.x
            vertexArray[base + 4] = n.x
            vertexArray[base + 5] = n.y
            vertexArray[base + 6] = n.z
            vertexArray[base + 7] = uv.y
            for (extraIndex, name) in extraNames.enumerated() {
                guard let attribute = geometry.attributes[name] as? BufferAttribute else { continue }
                let extraBase = base + (2 + extraIndex) * 4
                for component in 0..<min(4, attribute.itemSize) {
                    vertexArray[extraBase + component] = attribute.getComponent(i, component)
                }
            }
        }

        let totalLevels = max(1, min(maxLODs, clusterSet.levels.count))
        var indexArray: [UInt32] = []
        var chunkArray: [CGFloat] = []
        var lodOffsets: [Vector4] = []
        var lodTriangleEnds: [Int] = []
        var totalChunks = 0
        var triangleOffset = 0
        var chunkOffset = 0

        for levelIndex in 0..<clampedLevelCount(clusterSet, totalLevels) {
            let level = clusterSet.levels[levelIndex]
            let levelClusters = level.clusters
            let levelTriangleStart = triangleOffset
            let levelChunkStart = chunkOffset
            for cluster in levelClusters {
                let upper = min(level.triangles.count, cluster.triangleStart + cluster.triangleCount)
                let clusterTriangles =
                    cluster.triangleStart < upper
                    ? Array(level.triangles[cluster.triangleStart..<upper])
                    : []
                for t in 0..<meshletSize {
                    if t < clusterTriangles.count {
                        let triangle = clusterTriangles[t]
                        indexArray.append(triangle.a)
                        indexArray.append(triangle.b)
                        indexArray.append(triangle.c)
                    } else if let first = clusterTriangles.first {
                        indexArray.append(first.a)
                        indexArray.append(first.a)
                        indexArray.append(first.a)
                    } else {
                        indexArray.append(0)
                        indexArray.append(0)
                        indexArray.append(0)
                    }
                }
                chunkArray.append(cluster.center.x)
                chunkArray.append(cluster.center.y)
                chunkArray.append(cluster.center.z)
                chunkArray.append(cluster.radius)
                chunkArray.append(cluster.coneAxis.x)
                chunkArray.append(cluster.coneAxis.y)
                chunkArray.append(cluster.coneAxis.z)
                chunkArray.append(cluster.coneCutoff)
                chunkOffset += 1
                totalChunks += 1
            }
            let numTriangles = levelClusters.count * meshletSize
            triangleOffset += numTriangles
            lodOffsets.append(
                Vector4(
                    CGFloat(levelTriangleStart),
                    CGFloat(numTriangles),
                    CGFloat(levelChunkStart),
                    level.error,
                )
            )
            lodTriangleEnds.append(levelTriangleStart + numTriangles)
        }
        while lodOffsets.count < maxLODs {
            lodOffsets.append(Vector4())
        }

        let usedPositions: [Vector3] = positions.enumerated().compactMap { index, position in
            referenced[index] ? position : nil
        }
        var boundsBox = Box3()
        var boundsCenter = Vector3()
        var boundsRadius: CGFloat = 0
        if group != nil {
            boundsBox.setFromPoints(usedPositions)
            if geometry.boundingSphere == nil {
                geometry.computeBoundingSphere()
            }
            let center = geometry.boundingSphere?.center ?? Vector3()
            boundsCenter.copy(center)
            for position in usedPositions {
                boundsRadius = max(boundsRadius, position.distanceTo(center))
            }
        } else {
            boundsBox.setFromPoints(positions)
            boundsBox.getCenter(&boundsCenter)
            for position in positions {
                boundsRadius = max(boundsRadius, position.distanceTo(boundsCenter))
            }
        }
        let sphere = Sphere(boundsCenter, boundsRadius)
        let attributeNames = geometry.attributes.keys.sorted()
        let instancedAttributes = geometry.attributes.keys.filter { name in
            guard let attribute = geometry.attributes[name] else { return false }
            return attribute is InstancedBufferAttribute && attribute.itemSize <= 4
        }.sorted()
        let layoutKey =
            extraNames.map { name in
                "\(name):\(geometry.attributes[name]?.itemSize ?? 0)"
            }.joined(separator: ",") + "|"
            + instancedAttributes.map { name in
                "\(name):\(geometry.attributes[name]?.itemSize ?? 0)"
            }.joined(separator: ",")

        return MeshletGeometryData(
            vertexArray: vertexArray,
            stride: stride,
            indexArray: indexArray,
            chunkArray: chunkArray,
            chunkCount: totalChunks,
            lodOffsets: lodOffsets,
            lodTriangleEnds: lodTriangleEnds,
            maxChunks: max(1, (clusterSet.levels.first?.clusters.count ?? 1)),
            attributeNames: attributeNames,
            layoutKey: layoutKey,
            geometry: geometry,
            boundingSphere: sphere,
            boundingBox: boundsBox,
        )
    }

    private static func clampedLevelCount(_ set: MeshletClusterSet, _ requested: Int) -> Int {
        max(1, min(requested, set.levels.count))
    }

    private static func buildSet(
        positions: [Vector3],
        normals: [Vector3]?,
        triangles: [MeshletTriangle],
        maxTriangles: Int,
        maxVertices: Int,
        ratios: [CGFloat],
        buildLODs: Bool,
    ) throws -> MeshletClusterSet {
        guard !triangles.isEmpty else {
            let box = Box3()
            var center = Vector3()
            var radius: CGFloat = 0
            if !positions.isEmpty {
                var computed = Box3()
                computed.setFromPoints(positions)
                computed.getCenter(&center)
                for position in positions {
                    radius = max(radius, position.distanceTo(center))
                }
                return MeshletClusterSet(
                    positions: positions,
                    normals: normals ?? [],
                    levels: [MeshletLevel(triangles: [], clusters: [], error: 0, targetRatio: 1)],
                    boundingBox: computed,
                    boundingSphere: Sphere(center, radius),
                )
            }
            return MeshletClusterSet(
                positions: positions,
                normals: normals ?? [],
                levels: [MeshletLevel(triangles: [], clusters: [], error: 0, targetRatio: 1)],
                boundingBox: box,
                boundingSphere: Sphere(center, radius),
            )
        }

        let targetRatios = buildLODs ? ratios : [1.0]
        let levelCount = max(1, min(maxLODs, targetRatios.count))
        var levels: [MeshletLevel] = []
        var currentTriangles = triangles
        var previousError: CGFloat = 0
        var cumulativeError: CGFloat = 0

        for levelIndex in 0..<levelCount {
            let ratio = levelIndex < targetRatios.count ? targetRatios[levelIndex] : targetRatios.last ?? 1
            if levelIndex > 0 {
                let targetCount = max(1, Int(floor(CGFloat(triangles.count) * ratio)))
                let simplified = simplify(
                    triangles: currentTriangles,
                    positions: positions,
                    targetCount: targetCount,
                )
                if !simplified.triangles.isEmpty {
                    currentTriangles = simplified.triangles
                    cumulativeError = previousError + simplified.error
                } else {
                    cumulativeError = previousError
                }
                previousError = cumulativeError
            } else {
                previousError = 0
                cumulativeError = 0
            }
            let indexed = buildIndexedClusters(
                triangles: currentTriangles,
                positions: positions,
                normals: normals,
                maxTriangles: maxTriangles,
                maxVertices: maxVertices,
            )
            levels.append(
                MeshletLevel(
                    triangles: indexed.triangles,
                    clusters: indexed.clusters,
                    error: cumulativeError,
                    targetRatio: ratio,
                )
            )
        }

        var box = Box3()
        box.setFromPoints(positions)
        var center = Vector3()
        box.getCenter(&center)
        var radius: CGFloat = 0
        for position in positions {
            radius = max(radius, position.distanceTo(center))
        }
        return MeshletClusterSet(
            positions: positions,
            normals: normals ?? [],
            levels: levels,
            boundingBox: box,
            boundingSphere: Sphere(center, radius),
        )
    }

    private static func buildClusters(
        triangles: [MeshletTriangle],
        positions: [Vector3],
        normals: [Vector3]?,
        maxTriangles: Int,
        maxVertices: Int,
    ) -> [MeshletCluster] {
        buildIndexedClusters(
            triangles: triangles,
            positions: positions,
            normals: normals,
            maxTriangles: maxTriangles,
            maxVertices: maxVertices,
        ).clusters
    }

    private static func buildIndexedClusters(
        triangles: [MeshletTriangle],
        positions: [Vector3],
        normals: [Vector3]?,
        maxTriangles: Int,
        maxVertices: Int,
    ) -> (triangles: [MeshletTriangle], clusters: [MeshletCluster]) {
        guard !triangles.isEmpty else { return ([], []) }
        var incident: [UInt32: [Int]] = [:]
        incident.reserveCapacity(positions.count)
        for (triangleIndex, triangle) in triangles.enumerated() {
            for vertex in [triangle.a, triangle.b, triangle.c] {
                incident[vertex, default: []].append(triangleIndex)
            }
        }
        var visited = [Bool](repeating: false, count: triangles.count)
        var queuedStamp = [Int](repeating: -1, count: triangles.count)
        var clusterStamp = 0
        var orderedTriangles: [MeshletTriangle] = []
        orderedTriangles.reserveCapacity(triangles.count)
        var clusters: [MeshletCluster] = []

        for seed in 0..<triangles.count where !visited[seed] {
            clusterStamp += 1
            var memberIndices: [Int] = []
            var vertexMap: [UInt32: Int] = [:]
            var queue: [Int] = [seed]
            queuedStamp[seed] = clusterStamp
            var head = 0
            var clusterVertices: [UInt32] = []
            while head < queue.count && memberIndices.count < maxTriangles {
                let candidate = queue[head]
                head += 1
                if visited[candidate] { continue }
                let triangle = triangles[candidate]
                var requiredVertices: [UInt32] = []
                for vertex in [triangle.a, triangle.b, triangle.c] where vertexMap[vertex] == nil {
                    requiredVertices.append(vertex)
                }
                if vertexMap.count + requiredVertices.count > maxVertices { continue }
                visited[candidate] = true
                memberIndices.append(candidate)
                for vertex in requiredVertices {
                    vertexMap[vertex] = clusterVertices.count
                    clusterVertices.append(vertex)
                }
                for vertex in [triangle.a, triangle.b, triangle.c] {
                    guard let neighbors = incident[vertex] else { continue }
                    for neighbor in neighbors where !visited[neighbor] && queuedStamp[neighbor] != clusterStamp {
                        queuedStamp[neighbor] = clusterStamp
                        queue.append(neighbor)
                    }
                }
            }
            if memberIndices.isEmpty {
                visited[seed] = true
                continue
            }
            let triangleStart = orderedTriangles.count
            for index in memberIndices {
                orderedTriangles.append(triangles[index])
            }
            let bounds = clusterBounds(
                triangles: memberIndices.map { triangles[$0] },
                positions: positions,
                normals: normals,
            )
            clusters.append(
                MeshletCluster(
                    triangleStart: triangleStart,
                    triangleCount: memberIndices.count,
                    vertexIndices: clusterVertices.sorted(),
                    center: bounds.center,
                    radius: bounds.radius,
                    coneAxis: bounds.coneAxis,
                    coneCutoff: bounds.coneCutoff,
                    backfaceRatio: bounds.backfaceRatio,
                )
            )
        }
        return (orderedTriangles, clusters)
    }

    private static func clusterBounds(
        triangles: [MeshletTriangle],
        positions: [Vector3],
        normals: [Vector3]?,
    ) -> (center: Vector3, radius: CGFloat, coneAxis: Vector3, coneCutoff: CGFloat, backfaceRatio: CGFloat) {
        var box = Box3()
        var vertexSet = Set<UInt32>()
        for triangle in triangles {
            for vertex in [triangle.a, triangle.b, triangle.c] {
                let index = Int(vertex)
                if index >= 0 && index < positions.count {
                    vertexSet.insert(vertex)
                    box.expandByPoint(positions[index])
                }
            }
        }
        var center = Vector3()
        box.getCenter(&center)
        var radius: CGFloat = 0
        for vertex in vertexSet {
            let index = Int(vertex)
            if index >= 0 && index < positions.count {
                radius = max(radius, positions[index].distanceTo(center))
            }
        }
        var areaWeighted = Vector3()
        var faceNormals: [Vector3] = []
        var areas: [CGFloat] = []
        faceNormals.reserveCapacity(triangles.count)
        areas.reserveCapacity(triangles.count)
        for triangle in triangles {
            let ia = Int(triangle.a)
            let ib = Int(triangle.b)
            let ic = Int(triangle.c)
            guard ia < positions.count, ib < positions.count, ic < positions.count else {
                faceNormals.append(Vector3(0, 0, 1))
                areas.append(0)
                continue
            }
            let a = positions[ia]
            let b = positions[ib]
            let c = positions[ic]
            var edge1 = b
            edge1.sub(a)
            var edge2 = c
            edge2.sub(a)
            var normal = edge1
            normal.cross(edge2)
            let length = normal.length()
            var area: CGFloat = length * 0.5
            if length > 1e-12 {
                normal.multiplyScalar(1 / length)
            } else if let normals, ia < normals.count {
                normal = normals[ia]
                area = 0
            } else {
                normal = Vector3(0, 0, 1)
                area = 0
            }
            faceNormals.append(normal)
            areas.append(area)
            areaWeighted.addScaledVector(normal, area)
        }
        var axis = areaWeighted.clone()
        if axis.length() < 1e-8 {
            for (index, normal) in faceNormals.enumerated() {
                axis.addScaledVector(normal, areas[index] > 0 ? areas[index] : 1)
            }
        }
        if axis.length() < 1e-8 {
            axis = Vector3(0, 0, 1)
        } else {
            axis.normalize()
        }
        var minDot: CGFloat = 1
        var frontCount = 0
        for normal in faceNormals {
            let dotValue = axis.dot(normal)
            minDot = min(minDot, dotValue)
            if dotValue >= 0 { frontCount += 1 }
        }
        let cutoff: CGFloat
        if minDot <= 0 || faceNormals.isEmpty {
            cutoff = 1
        } else {
            cutoff = min(1, sqrt(max(0, 1 - minDot * minDot)))
        }
        let ratio = faceNormals.isEmpty ? 0 : CGFloat(frontCount) / CGFloat(faceNormals.count)
        return (center, radius, axis, cutoff, ratio)
    }

    private static func simplify(
        triangles: [MeshletTriangle],
        positions: [Vector3],
        targetCount: Int,
    ) -> (triangles: [MeshletTriangle], error: CGFloat) {
        guard targetCount < triangles.count else { return (triangles, 0) }
        var minPoint = Vector3(CGFloat.infinity, CGFloat.infinity, CGFloat.infinity)
        var maxPoint = Vector3(-CGFloat.infinity, -CGFloat.infinity, -CGFloat.infinity)
        for triangle in triangles {
            for vertex in [triangle.a, triangle.b, triangle.c] {
                let index = Int(vertex)
                guard index >= 0 && index < positions.count else { continue }
                let p = positions[index]
                minPoint.x = min(minPoint.x, p.x)
                minPoint.y = min(minPoint.y, p.y)
                minPoint.z = min(minPoint.z, p.z)
                maxPoint.x = max(maxPoint.x, p.x)
                maxPoint.y = max(maxPoint.y, p.y)
                maxPoint.z = max(maxPoint.z, p.z)
            }
        }
        let extent = maxPoint.x - minPoint.x
        let extentY = maxPoint.y - minPoint.y
        let extentZ = maxPoint.z - minPoint.z
        let maxExtent = max(extent, max(extentY, extentZ))
        guard maxExtent > 0 else { return (triangles, 0) }

        var bestTriangles: [MeshletTriangle] = []
        var bestError: CGFloat = 0
        var bestCount = Int.max
        for resolution in 1...96 {
            let cell = maxExtent / CGFloat(resolution)
            guard cell > 0 else { continue }
            var representative: [UInt64: UInt32] = [:]
            var collapsed: [MeshletTriangle] = []
            var seen = Set<UInt64>()
            var maxCollapse: CGFloat = 0
            for triangle in triangles {
                var mapped: [UInt32] = []
                mapped.reserveCapacity(3)
                for vertex in [triangle.a, triangle.b, triangle.c] {
                    let index = Int(vertex)
                    guard index >= 0 && index < positions.count else {
                        mapped.append(vertex)
                        continue
                    }
                    let p = positions[index]
                    let cx = Int(floor((p.x - minPoint.x) / cell))
                    let cy = Int(floor((p.y - minPoint.y) / cell))
                    let cz = Int(floor((p.z - minPoint.z) / cell))
                    let key = (UInt64(cx & 0x1fffff) << 42) | (UInt64(cy & 0x1fffff) << 21) | UInt64(cz & 0x1fffff)
                    let rep: UInt32
                    if let existing = representative[key] {
                        rep = existing
                    } else {
                        representative[key] = vertex
                        rep = vertex
                    }
                    if rep != vertex, rep < UInt32(positions.count), index < positions.count {
                        maxCollapse = max(maxCollapse, positions[Int(rep)].distanceTo(positions[index]))
                    }
                    mapped.append(rep)
                }
                if mapped[0] == mapped[1] || mapped[1] == mapped[2] || mapped[0] == mapped[2] { continue }
                let sorted = mapped.sorted()
                let dedupeKey = (UInt64(sorted[0]) << 42) | (UInt64(sorted[1]) << 21) | UInt64(sorted[2])
                if seen.contains(dedupeKey) { continue }
                seen.insert(dedupeKey)
                collapsed.append(MeshletTriangle(mapped[0], mapped[1], mapped[2]))
            }
            let count = collapsed.count
            if count > 0 && count <= targetCount && abs(count - targetCount) < abs(bestCount - targetCount) {
                bestTriangles = collapsed
                bestError = maxCollapse
                bestCount = count
                if count == targetCount { break }
            }
        }
        if bestTriangles.isEmpty {
            // Fall back to the closest non-zero result.
            var fallback: [MeshletTriangle] = triangles
            var fallbackCount = triangles.count
            var fallbackError: CGFloat = 0
            for resolution in 1...32 {
                let cell = maxExtent / CGFloat(resolution)
                var representative: [UInt64: UInt32] = [:]
                var collapsed: [MeshletTriangle] = []
                var seen = Set<UInt64>()
                var maxCollapse: CGFloat = 0
                for triangle in triangles {
                    var mapped: [UInt32] = []
                    for vertex in [triangle.a, triangle.b, triangle.c] {
                        let index = Int(vertex)
                        guard index >= 0, index < positions.count else {
                            mapped.append(vertex)
                            continue
                        }
                        let p = positions[index]
                        let cx = Int(floor((p.x - minPoint.x) / cell))
                        let cy = Int(floor((p.y - minPoint.y) / cell))
                        let cz = Int(floor((p.z - minPoint.z) / cell))
                        let key = (UInt64(cx & 0x1fffff) << 42) | (UInt64(cy & 0x1fffff) << 21) | UInt64(cz & 0x1fffff)
                        let rep: UInt32
                        if let existing = representative[key] {
                            rep = existing
                        } else {
                            representative[key] = vertex
                            rep = vertex
                        }
                        if rep != vertex {
                            maxCollapse = max(maxCollapse, positions[Int(rep)].distanceTo(positions[index]))
                        }
                        mapped.append(rep)
                    }
                    if mapped[0] == mapped[1] || mapped[1] == mapped[2] || mapped[0] == mapped[2] { continue }
                    let sorted = mapped.sorted()
                    let dedupeKey = (UInt64(sorted[0]) << 42) | (UInt64(sorted[1]) << 21) | UInt64(sorted[2])
                    if seen.contains(dedupeKey) { continue }
                    seen.insert(dedupeKey)
                    collapsed.append(MeshletTriangle(mapped[0], mapped[1], mapped[2]))
                }
                if !collapsed.isEmpty && collapsed.count < fallbackCount {
                    fallback = collapsed
                    fallbackCount = collapsed.count
                    fallbackError = maxCollapse
                    if fallbackCount <= targetCount { break }
                }
            }
            return (fallback, fallbackError)
        }
        return (bestTriangles, bestError)
    }
}

/// Layout of a cached vertex attribute in the meshlet vertex buffer.
@ThreeMemberwiseInit
public struct MeshletAttributeLayout: Sendable, Equatable, Hashable {
    /// The offset in four-component elements from the start of a vertex.
    public var offset: Int
    /// The number of components in the attribute.
    public var itemSize: Int
}

/// A cached attribute lookup that evaluates each key at most once.
///
/// ```js
/// const getAttribute = cacheAttributes( ( name, builder ) => ... );
/// ```
///
/// ```swift
/// let getAttribute = cacheAttributes { name in attributes[name] }
/// ```
public func cacheAttributes<Value>(_ getAttribute: @escaping (String) -> Value) -> (String) -> Value {
    var cache: [String: Value] = [:]
    return { name in
        if let cached = cache[name] {
            return cached
        }
        let value = getAttribute(name)
        cache[name] = value
        return value
    }
}

// MARK: - Materials

/// Computes the bright debug color of a cluster and instance pair.
///
/// ```js
/// const color = hashColor( cluster.add( instance.mul( 7919 ) ) );
/// ```
///
/// ```swift
/// let color = debugHashColor(cluster: 0, instance: 2)
/// ```
public func debugHashColor(cluster: UInt32, instance: UInt32) -> Color {
    var hash = (cluster &+ instance &* 7919) &* 747_796_405 &+ 289_559_509
    hash = (hash >> 16 ^ hash) &* 277_803_737
    hash = hash >> 16 ^ hash
    let r = CGFloat(hash & 255) / 255
    let g = CGFloat((hash >> 8) & 255) / 255
    let b = CGFloat((hash >> 16) & 255) / 255
    return Color(r * 0.8 + 0.2, g * 0.8 + 0.2, b * 0.8 + 0.2)
}

/// Creates an unlit node material that colors each cluster of each object differently.
///
/// ```js
/// const material = createDebugMaterial( cluster, instance );
/// ```
///
/// ```swift
/// let material = createDebugMaterial(cluster: 0, instance: 2)
/// ```
@MainActor
public func createDebugMaterial(cluster: Int, instance: Int) -> MeshBasicNodeMaterial {
    let debugColor = debugHashColor(
        cluster: UInt32(truncatingIfNeeded: cluster),
        instance: UInt32(truncatingIfNeeded: instance),
    )
    return makeDebugMaterial(colorNode: color(debugColor))
}

/// Creates an unlit node material that hashes cluster and instance nodes in the shader.
///
/// ```js
/// material.colorNode = hashColor( cluster.add( instance.mul( 7919 ) ) );
/// ```
///
/// ```swift
/// let material = createDebugMaterial(cluster: uint(0), instance: uint(2))
/// ```
@MainActor
public func createDebugMaterial(cluster: Node, instance: Node) -> MeshBasicNodeMaterial {
    let sum = uint(cluster).add(uint(instance).mul(uint(7919)))
    var hash = sum.mul(uint(747_796_405)).add(uint(289_559_509))
    hash = hash.shiftRight(uint(16)).bitXor(hash).mul(uint(277_803_737))
    hash = hash.shiftRight(uint(16)).bitXor(hash)
    let r = float(hash.bitAnd(uint(255))).div(255).mul(0.8).add(0.2)
    let g = float(hash.shiftRight(uint(8)).bitAnd(uint(255))).div(255).mul(0.8).add(0.2)
    let b = float(hash.shiftRight(uint(16)).bitAnd(uint(255))).div(255).mul(0.8).add(0.2)
    return makeDebugMaterial(colorNode: vec4(r, g, b, float(1)))
}

@MainActor
private func makeDebugMaterial(colorNode: Node) -> MeshBasicNodeMaterial {
    let material = MeshBasicNodeMaterial()
    material.colorNode = colorNode
    material.toneMapped = false
    material.fog = false
    return material
}

/// A node material that reads live properties from a source material.
///
/// ```js
/// const material = createDrawMaterial( source, renderer );
/// ```
///
/// ```swift
/// let material = createDrawMaterial(source)
/// ```
@MainActor
public final class MeshletDrawMaterial: NodeMaterial {
    /// The source material whose properties are read.
    public weak var source: Material?

    public required init() {
        super.init()
        type = "NodeMaterial"
    }

    /// Copies the current source properties to this material.
    public func syncFromSource() {
        guard let source else { return }
        copyDrawProperties(to: self, from: source)
    }
}

@MainActor
private func copyDrawProperties(to destination: NodeMaterial, from source: Material) {
    _ = destination.copy(source)
    if let nodeSource = source as? NodeMaterial {
        destination.fog = nodeSource.fog
        destination.lights = nodeSource.lights
        destination.colorNode = nodeSource.colorNode
        destination.opacityNode = nodeSource.opacityNode
        destination.normalNode = nodeSource.normalNode
        destination.positionNode = nodeSource.positionNode
        destination.fragmentNode = nodeSource.fragmentNode
        destination.vertexNode = nodeSource.vertexNode
        destination.contextNode = nodeSource.contextNode
        destination.alphaTestNode = nodeSource.alphaTestNode
        destination.maskNode = nodeSource.maskNode
        destination.aoNode = nodeSource.aoNode
        destination.color.copy(nodeSource.color)
        destination.map = nodeSource.map
        return
    }
    if let material = source as? MeshBasicMaterial {
        destination.color.copy(material.color)
        destination.opacity = material.opacity
        destination.alphaTest = material.alphaTest
        destination.toneMapped = material.toneMapped
        destination.map = material.map
    } else if let material = source as? MeshStandardMaterial {
        destination.color.copy(material.color)
        destination.opacity = material.opacity
        destination.alphaTest = material.alphaTest
        destination.toneMapped = material.toneMapped
        destination.map = material.map
    } else if let material = source as? MeshPhongMaterial {
        destination.color.copy(material.color)
        destination.opacity = material.opacity
        destination.alphaTest = material.alphaTest
        destination.toneMapped = material.toneMapped
        destination.map = material.map
    } else if let material = source as? MeshLambertMaterial {
        destination.color.copy(material.color)
        destination.opacity = material.opacity
        destination.alphaTest = material.alphaTest
        destination.toneMapped = material.toneMapped
        destination.map = material.map
    } else if let material = source as? MeshToonMaterial {
        destination.color.copy(material.color)
        destination.opacity = material.opacity
        destination.alphaTest = material.alphaTest
        destination.toneMapped = material.toneMapped
        destination.map = material.map
    }
}

/// Creates a node material that draws the merged objects of a batch.
///
/// ```js
/// const material = createDrawMaterial( source, renderer );
/// ```
///
/// ```swift
/// let material = createDrawMaterial(source: source)
/// ```
@MainActor
public func createDrawMaterial(source: Material, renderer: MetalRenderer? = nil) -> NodeMaterial {
    let material = MeshletDrawMaterial()
    material.source = source
    material.syncFromSource()
    if source is NodeMaterial {
        material.type = source.type
    } else if source is MeshBasicMaterial {
        material.type = "MeshBasicNodeMaterial"
    } else {
        material.type = "NodeMaterial"
    }
    _ = renderer
    return material
}

/// Creates a depth-only node material for alpha-tested draws.
///
/// ```js
/// const material = createAlphaDepthMaterial( source );
/// ```
///
/// ```swift
/// let material = createAlphaDepthMaterial(source: source)
/// ```
@MainActor
public func createAlphaDepthMaterial(source: Material) -> NodeMaterial {
    let material = createDrawMaterial(source: source)
    material.colorNode = nil
    material.fog = false
    material.lights = false
    return material
}

/// Returns whether the material can be drawn by the meshlet pipeline.
///
/// ```js
/// if ( isSupportedMaterial( material, renderer ) ) { ... }
/// ```
///
/// ```swift
/// let supported = isSupportedMaterial(material)
/// ```
@MainActor
public func isSupportedMaterial(_ material: Material) -> Bool {
    if material.transparent || material.alphaHash || material.alphaToCoverage {
        return false
    }
    if material.side != FrontSide || material.vertexColors || material.polygonOffset {
        return false
    }
    if !material.depthTest || !material.depthWrite || !material.colorWrite {
        return false
    }
    if let clippingPlanes = material.clippingPlanes, !clippingPlanes.isEmpty {
        return false
    }
    if let physical = material as? MeshPhysicalMaterial, physical.transmission > 0 {
        return false
    }
    if let basic = material as? MeshBasicMaterial {
        if basic.wireframe { return false }
    }
    if let standard = material as? MeshStandardMaterial {
        if standard.wireframe || standard.flatShading || standard.displacementMap != nil { return false }
    }
    if let phong = material as? MeshPhongMaterial {
        if phong.wireframe || phong.flatShading || phong.displacementMap != nil { return false }
    }
    if let lambert = material as? MeshLambertMaterial {
        if lambert.wireframe || lambert.flatShading || lambert.displacementMap != nil { return false }
    }
    if let toon = material as? MeshToonMaterial {
        if toon.wireframe || toon.displacementMap != nil { return false }
    }
    if let matcap = material as? MeshMatcapMaterial {
        if matcap.wireframe || matcap.flatShading || matcap.displacementMap != nil { return false }
    }
    if let normal = material as? MeshNormalMaterial {
        if normal.wireframe || normal.flatShading || normal.displacementMap != nil { return false }
    }
    if let depth = material as? MeshDepthMaterial {
        if depth.wireframe || depth.displacementMap != nil { return false }
    }
    if let distance = material as? MeshDistanceMaterial, distance.displacementMap != nil {
        return false
    }
    if let nodeMaterial = material as? NodeMaterial {
        if nodeMaterial.vertexNode != nil || nodeMaterial.fragmentNode != nil { return false }
        if nodeMaterial.alphaTestNode != nil || nodeMaterial.contextNode != nil { return false }
        if nodeMaterial.positionNode != nil && nodeMaterial.maskNode != nil { return false }
        if let map = nodeMaterial.map, map.channel != 0 { return false }
    }
    if let basic = material as? MeshBasicMaterial, let map = basic.map, map.channel != 0 {
        return false
    }
    if let basic = material as? MeshBasicMaterial, let map = basic.alphaMap, map.channel != 0 {
        return false
    }
    return true
}

@MainActor
private func materialBaseColor(_ material: Material) -> Color {
    if let nodeMaterial = material as? NodeMaterial {
        if let colorNode = nodeMaterial.colorNode {
            if let input = colorNode as? InputNode, let color = input.value as? Color {
                return color
            }
            if let colorNode = colorNode as? ColorNode, let color = colorNode.value as? Color {
                return color
            }
        }
        return nodeMaterial.color
    }
    if let material = material as? MeshBasicMaterial { return material.color }
    if let material = material as? MeshStandardMaterial { return material.color }
    if let material = material as? MeshPhongMaterial { return material.color }
    if let material = material as? MeshLambertMaterial { return material.color }
    if let material = material as? MeshToonMaterial { return material.color }
    if material is MeshNormalMaterial { return Color(0.5, 0.5, 1) }
    if material is MeshDepthMaterial { return Color(1, 1, 1) }
    return Color(1, 1, 1)
}

// MARK: - Occlusion

/// One level of the hierarchical depth buffer.
@ThreeMemberwiseInit
public struct MeshletHZBLevel: Sendable, Equatable {
    /// The offset of the level in the HZB storage buffer.
    public var offset: Int
    /// The width of the level in texels.
    public var width: Int
    /// The height of the level in texels.
    public var height: Int
}

/// Descriptor of one hierarchical depth compute dispatch.
@ThreeMemberwiseInit
public struct MeshletHZBComputeNode: Sendable, Equatable {
    /// The display name of the compute node.
    @ThreeInit(default: "MeshletDrawingPipeline HZB")
    public let name: String
    /// The index of the destination level.
    public let levelIndex: Int
    /// The offset of the destination level.
    public let offset: Int
    /// The width of the destination level.
    public let width: Int
    /// The height of the destination level.
    public let height: Int

    /// The number of compute invocations.
    public var count: Int { width * height }
}

/// Occlusion data of a view: depth target, scene, and hierarchical depth levels.
///
/// ```js
/// const occlusion = createOcclusion( width, height );
/// ```
///
/// ```swift
/// let occlusion = createOcclusion(width: 128, height: 128)
/// ```
@MainActor
public final class MeshletOcclusion {
    /// The maximum number of hierarchical depth levels.
    public static let maxLevels = 16

    /// The width of the view in pixels.
    public let width: Int
    /// The height of the view in pixels.
    public let height: Int
    /// The render target holding the occlusion depth.
    public let target: RenderTarget
    /// The scene used to draw occlusion depth.
    public let scene: Scene
    /// The depth texture of the occlusion target.
    public let depthTexture: RenderTargetTexture
    /// The hierarchical depth levels.
    public let levels: [MeshletHZBLevel]
    /// The level descriptors uploaded as a uniform array.
    public let hzbLevels: [Vector4]
    /// The number of hierarchical depth levels.
    public let hzbLevelCount: Int
    /// The view size as a two-component vector.
    public let hzbSize: Vector2
    /// The hierarchical depth values in level order.
    public private(set) var hzb: [CGFloat]
    /// The compute descriptors for each hierarchical level.
    public let computeNodes: [MeshletHZBComputeNode]
    /// Whether the occlusion resources are disposed.
    public private(set) var isDisposed = false

    init(width: Int, height: Int) {
        self.width = width
        self.height = height
        let depthTexture = RenderTargetTexture(width: width, height: height)
        depthTexture.type = .float
        self.depthTexture = depthTexture
        self.target = RenderTarget(
            width,
            height,
            RenderTarget.Options(depthBuffer: true, count: 0),
            depthTexture: depthTexture,
        )
        self.scene = Scene()

        var levels: [MeshletHZBLevel] = []
        var levelWidth = width
        var levelHeight = height
        var size = 0
        repeat {
            levelWidth = max(1, Int(ceil(Double(levelWidth) / 2)))
            levelHeight = max(1, Int(ceil(Double(levelHeight) / 2)))
            levels.append(MeshletHZBLevel(offset: size, width: levelWidth, height: levelHeight))
            size += levelWidth * levelHeight
        } while levelWidth > 1 || levelHeight > 1
        self.levels = levels
        self.hzb = [CGFloat](repeating: 0, count: size)

        var levelData: [Vector4] = []
        for index in 0..<Self.maxLevels {
            let level = levels[min(index, max(0, levels.count - 1))]
            levelData.append(Vector4(CGFloat(level.offset), CGFloat(level.width), CGFloat(level.height), 0))
        }
        self.hzbLevels = levelData
        self.hzbLevelCount = levels.count
        self.hzbSize = Vector2(CGFloat(width), CGFloat(height))
        self.computeNodes = levels.enumerated().map { index, level in
            MeshletHZBComputeNode(levelIndex: index, offset: level.offset, width: level.width, height: level.height)
        }
    }

    /// Computes the hierarchical depth from a full-resolution depth image.
    ///
    /// ```js
    /// // The compute nodes build each HZB level from the previous level.
    /// ```
    ///
    /// ```swift
    /// occlusion.update(fromDepth: depth)
    /// ```
    public func update(fromDepth depth: [CGFloat]) {
        guard !isDisposed else { return }
        let count = width * height
        var base = [CGFloat](repeating: 0, count: count)
        let copyCount = min(count, depth.count)
        if copyCount > 0 {
            base.replaceSubrange(0..<copyCount, with: depth[0..<copyCount])
        }
        for (index, level) in levels.enumerated() {
            let sourceWidth = index == 0 ? width : levels[index - 1].width
            let sourceHeight = index == 0 ? height : levels[index - 1].height
            let sourceOffset = index == 0 ? 0 : levels[index - 1].offset
            for y in 0..<level.height {
                for x in 0..<level.width {
                    var value: CGFloat = 0
                    for j in 0..<4 {
                        let sourceX = min(x * 2 + (j & 1), sourceWidth - 1)
                        let sourceY = min(y * 2 + (j >> 1), sourceHeight - 1)
                        let sample: CGFloat
                        if index == 0 {
                            sample = base[sourceY * width + sourceX]
                        } else {
                            sample = hzb[sourceOffset + sourceY * sourceWidth + sourceX]
                        }
                        value = max(value, sample)
                    }
                    hzb[level.offset + y * level.width + x] = value
                }
            }
        }
    }

    /// Releases the render target and depth texture.
    public func dispose() {
        guard !isDisposed else { return }
        isDisposed = true
        target.dispose()
        hzb = []
        scene.children.removeAll()
    }
}

/// Creates the occlusion data of a view.
///
/// ```js
/// const occlusion = createOcclusion( width, height );
/// ```
///
/// ```swift
/// let occlusion = createOcclusion(width: 128, height: 128)
/// ```
@MainActor
public func createOcclusion(width: Int, height: Int) -> MeshletOcclusion {
    MeshletOcclusion(width: max(1, width), height: max(1, height))
}

// MARK: - Batch

/// One object instance stored by a meshlet batch.
@ThreeMemberwiseInit
public struct MeshletBatchInstance: Sendable, Equatable {
    /// The ID of the source object.
    public let objectID: Int
    /// The instance index in a source instanced mesh.
    public let instanceIndex: Int
    /// The world matrix of the instance.
    public let matrixWorld: Matrix4
    /// The world matrix of the instance in the previous frame.
    public let previousMatrixWorld: Matrix4
    /// The color of the instance, if the source has instance colors.
    @ThreeInit(default: nil)
    public let instanceColor: Color?
    /// Whether the instance is frustum culled.
    @ThreeInit(default: true)
    public let frustumCulled: Bool
    /// An optional requested level of detail.
    @ThreeInit(default: nil)
    public let requestedLevel: Int?
}

/// The capacity of a meshlet culling pass.
@ThreeMemberwiseInit
public struct MeshletCullingCapacity: Sendable, Equatable {
    /// The maximum number of batches.
    @ThreeInit(default: 0)
    public var batches: Int
    /// The maximum number of objects.
    @ThreeInit(default: 0)
    public var objects: Int
    /// The maximum number of work queue items.
    @ThreeInit(default: 0)
    public var queue: Int
    /// The maximum number of clusters drawn in a frame.
    @ThreeInit(default: 0)
    public var clusters: Int
    /// The maximum number of visibility entries.
    @ThreeInit(default: 0)
    public var visibility: Int
    /// The maximum number of chunks.
    @ThreeInit(default: 0)
    public var chunks: Int
}

/// The shared state of the batches in one render list.
///
/// ```js
/// const culling = new MeshletCulling( capacity, { shadow, occlusion, boundsNode, view } );
/// ```
///
/// ```swift
/// let culling = MeshletCulling(capacity: .init(batches: 4, objects: 64))
/// ```
@MainActor
public final class MeshletCulling {
    /// The capacity of the shared buffers.
    public var capacity: MeshletCullingCapacity
    /// Whether the culling draws shadow casters.
    public var shadow: Bool
    /// The occlusion data of the view.
    public var occlusion: MeshletOcclusion?
    /// The batches registered for culling.
    public private(set) var batches: [MeshletBatch] = []

    public init(
        capacity: MeshletCullingCapacity = .init(),
        shadow: Bool = false,
        occlusion: MeshletOcclusion? = nil,
    ) {
        self.capacity = capacity
        self.shadow = shadow
        self.occlusion = occlusion
    }

    /// Registers a batch.
    @discardableResult
    public func add(_ batch: MeshletBatch) -> Bool {
        if batches.contains(where: { $0 === batch }) { return true }
        if capacity.batches > 0 && batches.count >= capacity.batches { return false }
        batches.append(batch)
        return true
    }

    /// Removes a batch.
    public func remove(_ batch: MeshletBatch) {
        batches.removeAll { $0 === batch }
    }

    /// Releases the registered batches.
    public func dispose() {
        for batch in batches {
            batch.dispose()
        }
        batches.removeAll()
    }
}

/// A batch of objects sharing clusters and a material.
///
/// ```js
/// const batch = new MeshletBatch( clusters, material, receiveShadow, capacity, renderer, culling );
/// ```
///
/// ```swift
/// let batch = MeshletBatch(clusters: clusters, material: material, capacity: 16)
/// ```
@MainActor
public final class MeshletBatch {
    /// Batch configuration parameters.
    @ThreeMemberwiseInit
    public struct Parameters: Sendable, Equatable {
        /// Whether the clusters are shown instead of the material.
        @ThreeInit(default: false)
        public var debug: Bool
        /// The number of levels of detail used.
        @ThreeInit(default: nil)
        public var lodCount: Int?
        /// Whether depth is drawn before the material.
        @ThreeInit(default: false)
        public var depthPrepass: Bool
        /// Whether objects are instanced meshes.
        @ThreeInit(default: false)
        public var instanced: Bool
        /// Whether instanced meshes have instance colors.
        @ThreeInit(default: false)
        public var instanceColor: Bool
        /// The minimum number of work queue items.
        @ThreeInit(default: 0)
        public var queueBudget: Int
        /// The number of chunks of the most detailed level.
        @ThreeInit(default: nil)
        public var maxChunks: Int?
    }

    /// The cluster data of the geometry.
    public let clusters: MeshletGeometryData
    /// The material of the objects.
    public let material: Material
    /// The material version at creation.
    public let materialVersion: Int
    /// Whether the objects receive shadows.
    public let receiveShadow: Bool
    /// Whether the clusters are shown instead of the material.
    public let debug: Bool
    /// The culling state.
    public weak var culling: MeshletCulling?
    /// The occlusion data of the view.
    public var occlusion: MeshletOcclusion?
    /// Whether depth is drawn before the material.
    public let depthPrepass: Bool
    /// Whether objects are instanced meshes.
    public private(set) var instanced: Bool
    /// Whether instanced meshes have instance colors.
    public private(set) var instanceColor: Bool
    /// Whether the material deforms positions with a node.
    public let deformed: Bool
    /// Whether transforms are evaluated on the GPU in the reference pipeline.
    public let gpuTransform: Bool
    /// The number of levels of detail used.
    public let lodCount: Int
    /// The minimum number of work queue items.
    public let queueBudget: Int
    /// The number of chunks of the most detailed level.
    public let maxChunks: Int
    /// Whether the batch uses cluster cone culling.
    public let cone: Bool
    /// Whether the batch was registered with its culling state.
    public private(set) var added: Bool
    /// Whether the batch is a shadow pass batch.
    public var shadow: Bool { culling?.shadow ?? false }
    /// The maximum number of objects.
    public private(set) var capacity: Int
    /// The number of active objects.
    public var count: Int { instances.count }
    /// The cached attribute layouts of the vertex buffer.
    public let attributeLayout: [String: MeshletAttributeLayout]
    /// The renderer used for device access.
    public weak var renderer: MetalRenderer?
    /// The compacted object instances.
    public private(set) var instances: [MeshletBatchInstance] = []
    /// The cached vertex buffer.
    public private(set) var vertexBuffer: (any MTLBuffer)?
    /// The cached index buffer.
    public private(set) var indexBuffer: (any MTLBuffer)?
    /// The cached chunk buffer.
    public private(set) var chunkBuffer: (any MTLBuffer)?
    /// The compacted world matrix buffer.
    public private(set) var instanceBuffer: (any MTLBuffer)?
    /// The previous world matrix buffer.
    public private(set) var previousInstanceBuffer: (any MTLBuffer)?
    /// The names of compute nodes used by the batch.
    public var computeNodes: [String] = []

    /// Creates a batch.
    public init(
        clusters: MeshletGeometryData,
        material: Material,
        receiveShadow: Bool = false,
        capacity: Int = 0,
        renderer: MetalRenderer? = nil,
        culling: MeshletCulling? = nil,
        parameters: Parameters = Parameters(),
    ) {
        self.clusters = clusters
        self.material = material
        self.receiveShadow = receiveShadow
        self.materialVersion = material.version
        self.debug = parameters.debug
        self.culling = culling
        self.occlusion = culling?.occlusion
        self.depthPrepass = parameters.depthPrepass
        self.instanced = parameters.instanced
        self.instanceColor = parameters.instanceColor
        let deformed = (material as? NodeMaterial)?.positionNode != nil
        self.deformed = deformed
        self.gpuTransform = parameters.instanced || deformed
        self.lodCount = parameters.lodCount ?? clusters.lodCount
        self.queueBudget = parameters.queueBudget
        self.maxChunks = parameters.maxChunks ?? clusters.maxChunks
        self.cone = (culling?.shadow ?? false) == false && !deformed
        self.capacity = max(0, capacity)
        self.renderer = renderer
        self.added = true
        var layout: [String: MeshletAttributeLayout] = [:]
        let extras = clusters.attributeNames.filter { name in
            name != "position" && name != "normal" && name != "uv"
        }
        for (index, name) in extras.enumerated() {
            let itemSize = clusters.geometry.attributes[name]?.itemSize ?? 4
            layout[name] = MeshletAttributeLayout(offset: 2 + index, itemSize: itemSize)
        }
        self.attributeLayout = layout

        let device = renderer?.device ?? MTLCreateSystemDefaultDevice()
        self.vertexBuffer = Self.makeBuffer(clusters.vertexArray, device: device)
        self.indexBuffer = Self.makeBuffer(clusters.indexArray, device: device)
        self.chunkBuffer = Self.makeBuffer(clusters.chunkArray, device: device)
        if let culling {
            self.added = culling.add(self)
        }
    }

    /// Updates and compacts the objects of the batch.
    ///
    /// ```js
    /// batch.update( objects, pipeline, true );
    /// ```
    ///
    /// ```swift
    /// batch.update([mesh])
    /// ```
    public func update(
        _ objects: [Object3D],
        pipeline: MeshletDrawingPipeline? = nil,
        upload: Bool = true,
        levels: [Int]? = nil,
    ) {
        guard added else { return }
        var previousMatrices: [InstanceKey: Matrix4] = [:]
        previousMatrices.reserveCapacity(instances.count)
        for instance in instances {
            previousMatrices[InstanceKey(objectID: instance.objectID, instanceIndex: instance.instanceIndex)] =
                instance.matrixWorld
        }
        var next: [MeshletBatchInstance] = []
        var hasInstanceColor = false
        var hasInstancedObject = false
        for (objectIndex, object) in objects.enumerated() {
            guard object.visible, let mesh = object as? Mesh else { continue }
            guard object.matrixWorld.determinant() > 0 else { continue }
            let requested = levels.flatMap { $0.indices.contains(objectIndex) ? $0[objectIndex] : nil }
            if let instancedMesh = mesh as? InstancedMesh {
                hasInstancedObject = true
                let count = max(0, instancedMesh.count)
                for instanceIndex in 0..<count {
                    var local = Matrix4()
                    instancedMesh.getMatrixAt(instanceIndex, &local)
                    var world = Matrix4()
                    world.multiplyMatrices(mesh.matrixWorld, local)
                    guard world.determinant() > 0 else { continue }
                    var color: Color?
                    if let instanceColorAttribute = instancedMesh.instanceColor {
                        _ = instanceColorAttribute
                        color = instancedMesh.getColorAt(instanceIndex)
                        hasInstanceColor = true
                    }
                    let key = InstanceKey(objectID: mesh.id, instanceIndex: instanceIndex)
                    let previous = previousMatrices[key] ?? world
                    next.append(
                        MeshletBatchInstance(
                            objectID: mesh.id,
                            instanceIndex: instanceIndex,
                            matrixWorld: world,
                            previousMatrixWorld: previous,
                            instanceColor: color,
                            frustumCulled: mesh.frustumCulled,
                            requestedLevel: requested,
                        )
                    )
                }
            } else {
                let matrix = mesh.matrixWorld
                guard matrix.determinant() > 0 else { continue }
                let key = InstanceKey(objectID: mesh.id, instanceIndex: 0)
                let previous = previousMatrices[key] ?? matrix
                next.append(
                    MeshletBatchInstance(
                        objectID: mesh.id,
                        instanceIndex: 0,
                        matrixWorld: matrix,
                        previousMatrixWorld: previous,
                        instanceColor: nil,
                        frustumCulled: mesh.frustumCulled,
                        requestedLevel: requested,
                    )
                )
            }
        }
        instanced = instanced || hasInstancedObject
        instanceColor = instanceColor || hasInstanceColor
        if next.count > capacity {
            if capacity <= 0 {
                capacity = max(1, next.count)
            } else {
                var grown = capacity
                while grown < next.count {
                    grown = max(grown + 1, Int(ceil(Double(grown) * 1.25)))
                }
                capacity = grown
            }
        }
        instances = next
        if upload {
            var worldValues: [CGFloat] = []
            var previousValues: [CGFloat] = []
            worldValues.reserveCapacity(next.count * 16)
            previousValues.reserveCapacity(next.count * 16)
            for instance in next {
                worldValues.append(contentsOf: instance.matrixWorld.toArray())
                previousValues.append(contentsOf: instance.previousMatrixWorld.toArray())
            }
            let device = renderer?.device ?? MTLCreateSystemDefaultDevice()
            instanceBuffer = Self.makeBuffer(worldValues, device: device)
            previousInstanceBuffer = Self.makeBuffer(previousValues, device: device)
        }
        _ = pipeline
    }

    /// Releases the cached buffers and instances.
    public func dispose() {
        instances.removeAll()
        vertexBuffer = nil
        indexBuffer = nil
        chunkBuffer = nil
        instanceBuffer = nil
        previousInstanceBuffer = nil
        capacity = 0
        if let culling {
            culling.remove(self)
        }
    }

    private struct InstanceKey: Hashable {
        let objectID: Int
        let instanceIndex: Int
    }

    private static func makeBuffer<T>(_ values: [T], device: (any MTLDevice)?) -> (any MTLBuffer)? {
        guard let device, !values.isEmpty else { return nil }
        let length = values.count * MemoryLayout<T>.stride
        return values.withUnsafeBytes { raw in
            guard let base = raw.baseAddress else { return nil }
            return device.makeBuffer(bytes: base, length: length, options: .storageModeShared)
        }
    }
}

// MARK: - Render results and visibility buffer

/// The rendered counters of a meshlet pipeline.
@ThreeMemberwiseInit
public struct MeshletPipelineInfo: Sendable, Equatable {
    /// The number of visible clusters.
    @ThreeInit(default: 0)
    public var clusters: Int
    /// The number of triangles of the visible clusters.
    @ThreeInit(default: 0)
    public var triangles: Int
}

/// A CPU-readable render result with color and depth.
@ThreeMemberwiseInit
public struct MeshletRenderResult: Sendable, Equatable {
    /// The width of the result in pixels.
    public let width: Int
    /// The height of the result in pixels.
    public let height: Int
    /// The row-major RGBA8 pixels, top row first.
    public let pixels: [UInt8]
    /// The row-major normalized depth values, top row first. Near is zero.
    public let depth: [CGFloat]
    /// The number of visible clusters.
    @ThreeInit(default: 0)
    public let clusterCount: Int
    /// The number of visible triangles.
    @ThreeInit(default: 0)
    public let triangleCount: Int
    /// The number of triangles rasterized in software.
    @ThreeInit(default: 0)
    public let softwareTriangleCount: Int
    /// The number of triangles drawn by the hardware path.
    @ThreeInit(default: 0)
    public let hardwareTriangleCount: Int
    /// The number of draw calls.
    @ThreeInit(default: 0)
    public let drawCallCount: Int

    /// The RGBA8 pixel bytes.
    public var color: [UInt8] { pixels }

    /// Returns the color at a top-left pixel coordinate.
    public func colorAt(x: Int, y: Int) -> Color? {
        guard x >= 0, x < width, y >= 0, y < height else { return nil }
        let index = (y * width + x) * 4
        guard index + 3 < pixels.count else { return nil }
        return Color(
            CGFloat(pixels[index]) / 255,
            CGFloat(pixels[index + 1]) / 255,
            CGFloat(pixels[index + 2]) / 255,
        )
    }

    /// Returns the normalized depth at a top-left pixel coordinate.
    public func depthAt(x: Int, y: Int) -> CGFloat? {
        guard x >= 0, x < width, y >= 0, y < height else { return nil }
        let index = y * width + x
        guard index < depth.count else { return nil }
        return depth[index]
    }
}

/// The visibility buffer of a view.
///
/// ```js
/// const { screenTriAtomic, screenInstAtomic } = createView( width, height );
/// ```
///
/// ```swift
/// let view = pipeline.createView(width: 128, height: 128)
/// ```
@MainActor
public final class VisibilityBufferView {
    /// The number of bits used by the triangle index payload.
    public static let TRIANGLE_INDEX_BITS = 16
    /// The number of bits used by the instance index payload.
    public static let INSTANCE_INDEX_BITS = 17
    /// The triangle index mask.
    public static let TRIANGLE_INDEX_MASK: UInt32 = (1 << 16) - 1
    /// The instance index mask.
    public static let INSTANCE_INDEX_MASK: UInt32 = (1 << 17) - 1
    /// The maximum packed triangle depth.
    public static let DEPTH_TRI_MAX: UInt32 = (1 << 16) - 1
    /// The maximum packed instance depth.
    public static let DEPTH_INST_MAX: UInt32 = (1 << 15) - 1
    /// The maximum number of triangles in a visibility buffer.
    public static let MAX_TRIANGLES = 1 << 16
    /// The maximum number of instances in a visibility buffer.
    public static let MAX_INSTANCES = 1 << 17

    /// The width of the view in pixels.
    public let width: Int
    /// The height of the view in pixels.
    public let height: Int
    /// The packed triangle words, indexed bottom-up.
    public internal(set) var screenTri: [UInt32]
    /// The packed instance words, indexed bottom-up.
    public internal(set) var screenInst: [UInt32]
    /// The Metal texture holding the packed triangle words.
    public private(set) var screenTriTexture: (any MTLTexture)?
    /// The Metal texture holding the packed instance words.
    public private(set) var screenInstTexture: (any MTLTexture)?
    /// The occlusion data of the view.
    public var occlusion: MeshletOcclusion?
    /// The names of the compute nodes of the view.
    public let computeNodes: [String] = ["VisibilityBufferDrawingPipeline Clear"]

    init(width: Int, height: Int, device: (any MTLDevice)?, occlusion: MeshletOcclusion? = nil) {
        self.width = max(1, width)
        self.height = max(1, height)
        let pixels = self.width * self.height
        self.screenTri = [UInt32](repeating: 0, count: pixels)
        self.screenInst = [UInt32](repeating: 0, count: pixels)
        self.occlusion = occlusion
        if let device {
            self.screenTriTexture = Self.makeTexture(device: device, width: self.width, height: self.height)
            self.screenInstTexture = Self.makeTexture(device: device, width: self.width, height: self.height)
        }
        uploadTextures()
    }

    /// Decodes normalized depth from a packed payload.
    public static func unpackDepth(_ bits: UInt32, maxValue: UInt32) -> CGFloat {
        guard maxValue > 0 else { return 1 }
        let encoded = CGFloat(bits) / CGFloat(maxValue)
        let squared = encoded * encoded
        return 1 - squared * squared
    }

    /// Encodes normalized depth into a packed payload.
    public static func packDepth(_ depth: CGFloat, maxValue: UInt32) -> UInt32 {
        let clamped = min(1, max(0, depth))
        let encoded = sqrt(sqrt(1 - clamped))
        return UInt32(encoded * CGFloat(maxValue))
    }

    /// Clears both visibility buffers.
    public func clear() {
        for index in screenTri.indices {
            screenTri[index] = 0
            screenInst[index] = 0
        }
        uploadTextures()
    }

    /// Stores a visible triangle and instance at a bottom-left pixel coordinate.
    ///
    /// The write keeps the nearest depth, like the atomic maximum of the GPU path.
    public func write(
        x: Int,
        y: Int,
        triangleIndex: UInt32,
        instanceIndex: UInt32,
        depth: CGFloat,
    ) {
        guard x >= 0, x < width, y >= 0, y < height else { return }
        let pixel = y * width + x
        let depthTri = Self.packDepth(depth, maxValue: Self.DEPTH_TRI_MAX)
        let depthInst = Self.packDepth(depth, maxValue: Self.DEPTH_INST_MAX)
        let existingTri = screenTri[pixel]
        let existingInst = screenInst[pixel]
        if depthTri >= existingTri >> Self.TRIANGLE_INDEX_BITS {
            let triWord =
                (depthTri << Self.TRIANGLE_INDEX_BITS)
                | (triangleIndex & Self.TRIANGLE_INDEX_MASK)
            if triWord > existingTri { screenTri[pixel] = triWord }
            let instWord =
                (depthInst << Self.INSTANCE_INDEX_BITS)
                | (instanceIndex & Self.INSTANCE_INDEX_MASK)
            if instWord > existingInst { screenInst[pixel] = instWord }
        }
    }

    /// Returns the packed triangle word at a bottom-left pixel coordinate.
    public func packedTriangle(x: Int, y: Int) -> UInt32 {
        guard x >= 0, x < width, y >= 0, y < height else { return 0 }
        return screenTri[y * width + x]
    }

    /// Returns the packed instance word at a bottom-left pixel coordinate.
    public func packedInstance(x: Int, y: Int) -> UInt32 {
        guard x >= 0, x < width, y >= 0, y < height else { return 0 }
        return screenInst[y * width + x]
    }

    /// Returns the triangle index at a bottom-left pixel coordinate.
    public func triangleIndex(x: Int, y: Int) -> UInt32? {
        let word = packedTriangle(x: x, y: y)
        let depth = word >> Self.TRIANGLE_INDEX_BITS
        guard depth != 0 else { return nil }
        return word & Self.TRIANGLE_INDEX_MASK
    }

    /// Returns the instance index at a bottom-left pixel coordinate.
    public func instanceIndex(x: Int, y: Int) -> UInt32? {
        let word = packedInstance(x: x, y: y)
        guard (word >> Self.INSTANCE_INDEX_BITS) != 0 else { return nil }
        return word & Self.INSTANCE_INDEX_MASK
    }

    /// Returns the decoded normalized depth at a bottom-left pixel coordinate.
    public func depth(x: Int, y: Int) -> CGFloat? {
        let word = packedTriangle(x: x, y: y)
        let depth = word >> Self.TRIANGLE_INDEX_BITS
        guard depth != 0 else { return nil }
        return Self.unpackDepth(depth, maxValue: Self.DEPTH_TRI_MAX)
    }

    /// Uploads the packed arrays to the Metal textures.
    public func uploadTextures() {
        if let screenTriTexture {
            screenTri.withUnsafeBytes { raw in
                if let base = raw.baseAddress {
                    screenTriTexture.replace(
                        region: MTLRegionMake2D(0, 0, width, height),
                        mipmapLevel: 0,
                        withBytes: base,
                        bytesPerRow: width * MemoryLayout<UInt32>.stride,
                    )
                }
            }
        }
        if let screenInstTexture {
            screenInst.withUnsafeBytes { raw in
                if let base = raw.baseAddress {
                    screenInstTexture.replace(
                        region: MTLRegionMake2D(0, 0, width, height),
                        mipmapLevel: 0,
                        withBytes: base,
                        bytesPerRow: width * MemoryLayout<UInt32>.stride,
                    )
                }
            }
        }
    }

    /// Releases the Metal textures.
    public func dispose() {
        screenTriTexture = nil
        screenInstTexture = nil
        if let occlusion {
            occlusion.dispose()
            self.occlusion = nil
        }
    }

    private static func makeTexture(device: any MTLDevice, width: Int, height: Int) -> (any MTLTexture)? {
        let descriptor = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .r32Uint,
            width: width,
            height: height,
            mipmapped: false,
        )
        descriptor.usage = [.shaderRead, .shaderWrite]
        descriptor.storageMode = .shared
        return device.makeTexture(descriptor: descriptor)
    }
}

/// The result of a visibility-buffer render.
@MainActor
public struct VisibilityBufferRenderResult {
    /// The resolved color and depth image.
    public let result: MeshletRenderResult
    /// The visibility buffer of the view.
    public let view: VisibilityBufferView
    /// The number of triangles routed to the software rasterizer.
    public let softwareTriangleCount: Int
    /// The number of triangles routed to the hardware path.
    public let hardwareTriangleCount: Int
}

// MARK: - Meshlet drawing pipeline

/// A drawing pipeline that clusters meshes into meshlets, culls them, and draws them.
///
/// ```js
/// renderer.drawingPipeline = new MeshletDrawingPipeline( { lodThreshold: 1, debug: true } );
/// ```
///
/// ```swift
/// let pipeline = MeshletDrawingPipeline(lodThreshold: 1, debug: true)
/// let result = try pipeline.render(scene: scene, camera: camera, width: 128, height: 128)
/// ```
@MainActor
open class MeshletDrawingPipeline {
    /// Pipeline configuration parameters.
    @ThreeMemberwiseInit
    public struct Parameters: Sendable, Equatable {
        /// The projected error in pixels below which a simpler level of detail is selected.
        @ThreeInit(default: 1)
        public var lodThreshold: CGFloat
        /// The projected error in shadow texels below which a simpler level is selected.
        @ThreeInit(default: 1)
        public var shadowLodThreshold: CGFloat
        /// The radius in pixels below which objects are not drawn.
        @ThreeInit(default: 0)
        public var minScreenRadius: CGFloat
        /// The radius in pixels below which objects use their simplest level.
        @ThreeInit(default: 0)
        public var coarseScreenRadius: CGFloat
        /// Whether clusters are shown with a flat color each.
        @ThreeInit(default: false)
        public var debug: Bool
        /// Whether hidden clusters are occlusion culled.
        @ThreeInit(default: true)
        public var occlusionCulling: Bool
        /// Whether depth is drawn before the material.
        @ThreeInit(default: false)
        public var depthPrepass: Bool
    }

    /// The maximum number of objects in one render list.
    public static let MAX_INSTANCES = 1 << 24
    /// The default maximum storage buffer binding size.
    public static let DEFAULT_MAX_BINDING_SIZE = 134_217_728
    /// The growth factor of a resized batch capacity.
    public static let BATCH_GROWTH: CGFloat = 1.25
    /// The work items per object of a work queue.
    public static let QUEUE_ITEMS_PER_OBJECT = 4
    /// The minimum number of work items of a work queue.
    public static let QUEUE_MIN_OBJECTS = 64
    /// The maximum number of work items of a work queue.
    public static let MAX_WORK_ITEMS = 1 << 20

    /// Whether this pipeline is a meshlet drawing pipeline.
    public let isMeshletDrawingPipeline = true
    /// The projected error in pixels below which a simpler level is selected.
    public var lodThreshold: CGFloat
    /// The projected error in shadow texels below which a simpler level is selected.
    public var shadowLodThreshold: CGFloat
    /// The radius in pixels below which objects are not drawn.
    public var minScreenRadius: CGFloat
    /// The radius in pixels below which objects use their simplest level.
    public var coarseScreenRadius: CGFloat
    /// Whether clusters are shown with a flat color each.
    public var debug: Bool
    /// Whether hidden clusters are occlusion culled.
    public var occlusionCulling: Bool
    /// Whether depth is drawn before the material.
    public var depthPrepass: Bool
    /// The drawn cluster and triangle counters.
    public var info = MeshletPipelineInfo()
    /// The renderer that owns the canvas and device.
    public weak var renderer: MetalRenderer?

    private struct ClusterKey: Hashable {
        let geometryID: Int
        let groupStart: Int
        let groupCount: Int
    }

    private struct BatchKey: Hashable {
        let geometryID: Int
        let groupStart: Int
        let groupCount: Int
        let materialID: Int
        let receiveShadow: Bool
        let instanced: Bool
    }

    fileprivate struct PreparedCluster {
        var triangleStart: Int
        var triangleCount: Int
        var chunkIndex: Int
    }

    fileprivate struct PreparedInstance {
        var batch: MeshletBatch
        var instance: MeshletBatchInstance
        var globalIndex: Int
        var mvp: Matrix4
        var world: Matrix4
        var scale: CGFloat
        var level: Int
        var clusters: [PreparedCluster]
        var color: Color
        var visible: Bool
    }

    fileprivate struct PreparedFrame {
        var instances: [PreparedInstance]
        var instanceColors: [Color]
        var clusterCount: Int
        var triangleCount: Int
        var drawCallCount: Int
    }

    private var clusterCache: [ClusterKey: MeshletGeometryData] = [:]
    private var batchCache: [BatchKey: MeshletBatch] = [:]

    /// Creates a meshlet drawing pipeline.
    public init(
        lodThreshold: CGFloat = 1,
        shadowLodThreshold: CGFloat = 1,
        minScreenRadius: CGFloat = 0,
        coarseScreenRadius: CGFloat = 0,
        debug: Bool = false,
        occlusionCulling: Bool = true,
        depthPrepass: Bool = false,
    ) {
        self.lodThreshold = lodThreshold
        self.shadowLodThreshold = shadowLodThreshold
        self.minScreenRadius = minScreenRadius
        self.coarseScreenRadius = coarseScreenRadius
        self.debug = debug
        self.occlusionCulling = occlusionCulling
        self.depthPrepass = depthPrepass
    }

    /// Creates a meshlet drawing pipeline from parameters.
    public convenience init(parameters: Parameters) {
        self.init(
            lodThreshold: parameters.lodThreshold,
            shadowLodThreshold: parameters.shadowLodThreshold,
            minScreenRadius: parameters.minScreenRadius,
            coarseScreenRadius: parameters.coarseScreenRadius,
            debug: parameters.debug,
            occlusionCulling: parameters.occlusionCulling,
            depthPrepass: parameters.depthPrepass,
        )
    }

    /// The maximum number of objects drawn by the pipeline per render list.
    open var maxInstances: Int {
        var bindingSize = Self.DEFAULT_MAX_BINDING_SIZE
        if let device = renderer?.device {
            bindingSize = min(Int(device.maxBufferLength), Self.DEFAULT_MAX_BINDING_SIZE)
        }
        return min(max(0, bindingSize / 128), Self.MAX_INSTANCES)
    }

    /// Returns the cluster data of a geometry, creating it on first use.
    public func getClusters(
        for geometry: BufferGeometry,
        group: GeometryGroup? = nil,
        prepare: Bool = false,
    ) throws -> MeshletGeometryData {
        let key = ClusterKey(
            geometryID: geometry.id,
            groupStart: group?.start ?? -1,
            groupCount: group?.count ?? -1,
        )
        if let existing = clusterCache[key] {
            return existing
        }
        let data = try MeshletClusterizer.createMeshletData(from: geometry, group: group)
        clusterCache[key] = data
        return data
    }

    /// Prepares the meshlets and levels of detail of a scene.
    ///
    /// ```js
    /// await pipeline.prepareAsync( scene, camera );
    /// ```
    ///
    /// ```swift
    /// await pipeline.prepareAsync(scene: scene, camera: camera)
    /// ```
    public func prepareAsync(scene: Object3D, camera: Camera? = nil) async {
        scene.updateMatrixWorld(true)
        var visited = Set<Int>()
        var stack: [Object3D] = [scene]
        while let node = stack.popLast() {
            stack.append(contentsOf: node.children)
            guard node.visible, let mesh = node as? Mesh else { continue }
            guard !(mesh is SkinnedMesh), !(mesh is BatchedMesh) else { continue }
            guard Self.supportsGeometry(mesh.geometry) else { continue }
            let configs = Self.materialConfigurations(for: mesh)
            for config in configs {
                guard let group = config.group else {
                    let key = ClusterKey(geometryID: mesh.geometry.id, groupStart: -1, groupCount: -1)
                    if visited.insert(key.hashValue).inserted, clusterCache[key] == nil {
                        _ = try? getClusters(for: mesh.geometry, group: nil, prepare: true)
                    }
                    continue
                }
                let key = ClusterKey(geometryID: mesh.geometry.id, groupStart: group.start, groupCount: group.count)
                if visited.insert(key.hashValue).inserted, clusterCache[key] == nil {
                    _ = try? getClusters(for: mesh.geometry, group: group, prepare: true)
                }
            }
        }
    }

    /// Returns whether the pipeline supports a material.
    func supportsMaterial(_ material: Material) -> Bool {
        isSupportedMaterial(material)
    }

    private static func supportsGeometry(_ geometry: BufferGeometry) -> Bool {
        guard let position = geometry.attributes["position"] as? BufferAttribute,
            let normal = geometry.attributes["normal"] as? BufferAttribute
        else { return false }
        guard position.itemSize == 3, normal.itemSize == 3 else { return false }
        guard geometry.drawRange.start == 0, geometry.drawRange.count == .infinity else { return false }
        guard geometry.morphAttributes.isEmpty else { return false }
        return true
    }

    private struct MaterialConfiguration {
        let group: GeometryGroup?
        let material: Material
    }

    private static func materialConfigurations(for mesh: Mesh) -> [MaterialConfiguration] {
        if let materials = mesh.materialArray {
            guard !mesh.geometry.groups.isEmpty else { return [] }
            var result: [MaterialConfiguration] = []
            for group in mesh.geometry.groups where group.materialIndex >= 0 && group.materialIndex < materials.count {
                result.append(MaterialConfiguration(group: group, material: materials[group.materialIndex]))
            }
            return result
        }
        return [MaterialConfiguration(group: nil, material: mesh.material)]
    }

    private func collectBatches(scene: Object3D) throws -> (batches: [(MeshletBatch, [Object3D])], order: [BatchKey]) {
        var entries: [BatchKey: (MeshletBatch, [Object3D])] = [:]
        var order: [BatchKey] = []

        func addMesh(_ mesh: Mesh) throws {
            guard !(mesh is SkinnedMesh), !(mesh is BatchedMesh) else { return }
            guard Self.supportsGeometry(mesh.geometry) else { return }
            guard mesh.matrixWorld.determinant() > 0 else { return }
            for configuration in Self.materialConfigurations(for: mesh) where supportsMaterial(configuration.material) {
                let group = configuration.group
                let clusters = try getClusters(for: mesh.geometry, group: group)
                let key = BatchKey(
                    geometryID: mesh.geometry.id,
                    groupStart: group?.start ?? -1,
                    groupCount: group?.count ?? -1,
                    materialID: configuration.material.id,
                    receiveShadow: mesh.receiveShadow,
                    instanced: mesh is InstancedMesh,
                )
                if var entry = entries[key] {
                    entry.1.append(mesh)
                    entries[key] = entry
                    continue
                }
                let batch: MeshletBatch
                if let existing = batchCache[key] {
                    batch = existing
                } else {
                    let parameters = MeshletBatch.Parameters(
                        debug: debug,
                        depthPrepass: depthPrepass,
                        instanced: mesh is InstancedMesh,
                        maxChunks: clusters.maxChunks,
                    )
                    batch = MeshletBatch(
                        clusters: clusters,
                        material: configuration.material,
                        receiveShadow: mesh.receiveShadow,
                        capacity: 0,
                        renderer: renderer,
                        parameters: parameters,
                    )
                    batchCache[key] = batch
                }
                entries[key] = (batch, [mesh])
                order.append(key)
            }
        }

        func visit(_ node: Object3D) throws {
            guard node.visible else { return }
            if let mesh = node as? Mesh {
                try addMesh(mesh)
            }
            for child in node.children {
                try visit(child)
            }
        }
        try visit(scene)
        let result = order.compactMap { key in entries[key] }
        return (result, order)
    }

    fileprivate func prepareFrame(
        scene: Object3D,
        camera: Camera,
        width: Int,
        height: Int,
    ) throws -> PreparedFrame {
        scene.updateMatrixWorld(true)
        camera.updateMatrixWorld(true)
        let viewMatrix = camera.matrixWorldInverse
        var projScreen = Matrix4()
        projScreen.multiplyMatrices(camera.projectionMatrix, viewMatrix)
        var frustum = Frustum()
        frustum.setFromProjectionMatrix(projScreen, camera.coordinateSystem)
        let cameraPosition = camera.getWorldPosition()
        let projection = camera.projectionMatrix.elements
        let perspective = abs(projection[11] + 1) < 1e-4
        let projectionYScale = abs(projection[5])
        let screenHeight = CGFloat(max(1, height))

        let collected = try collectBatches(scene: scene)
        var preparedInstances: [PreparedInstance] = []
        var instanceColors: [Color] = []
        var totalClusters = 0
        var totalTriangles = 0
        var visibleDrawCalls = 0
        var globalIndex = 0

        for (batch, objects) in collected.batches {
            batch.update(objects, pipeline: self, upload: true)
            let clusters = batch.clusters
            let lodCount = max(1, min(batch.lodCount, Self.validLODCount(clusters)))
            let baseColor = materialBaseColor(batch.material)
            let geometrySphere = clusters.boundingSphere
            for instance in batch.instances {
                let currentGlobal = globalIndex
                globalIndex += 1
                instanceColors.append(instance.instanceColor ?? baseColor)
                let world = instance.matrixWorld
                let mvp = multiplyMatrices(projScreen, world)
                let scale = world.getMaxScaleOnAxis()
                var visible = scale > 0
                let worldSphere = applyMatrixToSphere(geometrySphere, world)
                if visible && instance.frustumCulled {
                    visible = frustum.intersectsSphere(worldSphere)
                }
                let pixelFactor: CGFloat
                if perspective {
                    let distance = max(0.01, cameraPosition.distanceTo(worldSphere.center))
                    pixelFactor = projectionYScale * screenHeight * 0.5 / distance
                } else {
                    pixelFactor = projectionYScale * screenHeight * 0.5
                }
                let screenRadius = scale * worldSphere.radius * pixelFactor
                if visible && minScreenRadius > 0 && screenRadius < minScreenRadius {
                    visible = false
                }
                var level = 0
                if visible {
                    if let requested = instance.requestedLevel, requested >= 0 {
                        level = min(requested, lodCount - 1)
                    } else {
                        for candidate in 1..<lodCount {
                            let lodData = clusters.lodOffsets[candidate]
                            let errorWorld = lodData.w * scale * pixelFactor
                            if lodData.y > 0 && errorWorld <= lodThreshold {
                                level = candidate
                            }
                        }
                        if coarseScreenRadius > 0 && screenRadius < coarseScreenRadius {
                            level = lodCount - 1
                        }
                    }
                }
                var preparedClusters: [PreparedCluster] = []
                if visible {
                    let lodData = clusters.lodOffsets[level]
                    let lodTriangleStart = Int(lodData.x)
                    let lodNumTriangles = Int(lodData.y)
                    let chunkBase = Int(lodData.z)
                    let triangleTotal = clusters.indexArray.count / 3
                    let numChunks = max(1, Int(ceil(Double(lodNumTriangles) / 64)))
                    let worldElements = world.elements
                    let scaleX = length3(worldElements[0], worldElements[1], worldElements[2])
                    let scaleY = length3(worldElements[4], worldElements[5], worldElements[6])
                    let scaleZ = length3(worldElements[8], worldElements[9], worldElements[10])
                    let maxScale = max(scaleX, max(scaleY, scaleZ))
                    let minScale = min(scaleX, min(scaleY, scaleZ))
                    let uniformPositive =
                        scaleX > 0 && scaleY > 0 && scaleZ > 0
                        && maxScale - minScale <= maxScale * 1e-4
                    for localChunk in 0..<numChunks {
                        let chunkIndex = chunkBase + localChunk
                        guard chunkIndex >= 0 && chunkIndex < clusters.chunkCount else { break }
                        let bounds = clusters.chunkBounds(chunkIndex)
                        var center = Vector3(bounds.x, bounds.y, bounds.z)
                        center.applyMatrix4(world)
                        let chunkRadius = bounds.w * scale
                        if instance.frustumCulled && !frustum.intersectsSphere(Sphere(center, chunkRadius)) {
                            continue
                        }
                        if batch.cone && uniformPositive {
                            let cone = clusters.chunkCone(chunkIndex)
                            var axis = Vector3(cone.x, cone.y, cone.z)
                            axis.transformDirection(world)
                            var toCluster = center
                            toCluster.sub(cameraPosition)
                            let distance = toCluster.length()
                            if toCluster.dot(axis) >= cone.w * distance + chunkRadius {
                                continue
                            }
                        }
                        let triangleStart = lodTriangleStart + localChunk * 64
                        let remainingLevel = lodTriangleStart + lodNumTriangles - triangleStart
                        let remainingData = triangleTotal - triangleStart
                        let triangleCount = min(64, min(remainingLevel, remainingData))
                        if triangleCount <= 0 { continue }
                        preparedClusters.append(
                            PreparedCluster(
                                triangleStart: triangleStart,
                                triangleCount: triangleCount,
                                chunkIndex: chunkIndex,
                            )
                        )
                    }
                    if preparedClusters.isEmpty { visible = false }
                }
                if visible {
                    totalClusters += preparedClusters.count
                    totalTriangles += preparedClusters.count * MeshletClusterizer.meshletSize
                    visibleDrawCalls += 1
                }
                preparedInstances.append(
                    PreparedInstance(
                        batch: batch,
                        instance: instance,
                        globalIndex: currentGlobal,
                        mvp: mvp,
                        world: world,
                        scale: scale,
                        level: level,
                        clusters: preparedClusters,
                        color: instance.instanceColor ?? baseColor,
                        visible: visible,
                    )
                )
            }
        }
        return PreparedFrame(
            instances: preparedInstances,
            instanceColors: instanceColors,
            clusterCount: totalClusters,
            triangleCount: totalTriangles,
            drawCallCount: visibleDrawCalls,
        )
    }

    private static func validLODCount(_ clusters: MeshletGeometryData) -> Int {
        var count = 0
        for offset in clusters.lodOffsets {
            if offset.y > 0 {
                count += 1
            } else {
                break
            }
        }
        return max(1, count)
    }

    /// Renders a scene into CPU-readable color and depth buffers.
    ///
    /// ```js
    /// renderer.drawingPipeline = new MeshletDrawingPipeline();
    /// renderer.render( scene, camera );
    /// ```
    ///
    /// ```swift
    /// let result = try pipeline.render(scene: scene, camera: camera, width: 128, height: 128)
    /// ```
    @discardableResult
    open func render(
        scene: Object3D,
        camera: Camera,
        width: Int,
        height: Int,
        clearColor: Color = Color(0, 0, 0),
    ) throws -> MeshletRenderResult {
        let frame = try prepareFrame(scene: scene, camera: camera, width: width, height: height)
        info = MeshletPipelineInfo(clusters: frame.clusterCount, triangles: frame.triangleCount)
        let renderWidth = max(1, width)
        let renderHeight = max(1, height)
        let pixelCount = renderWidth * renderHeight
        let clearBytes = colorBytes(clearColor)
        var pixels = [UInt8](repeating: 0, count: pixelCount * 4)
        for index in 0..<pixelCount {
            writeColor(clearBytes, into: &pixels, at: index)
        }
        var depth = [CGFloat](repeating: 1, count: pixelCount)
        let webGPU = camera.coordinateSystem == .webGPU
        var renderedTriangles = 0
        for prepared in frame.instances where prepared.visible {
            let clusters = prepared.batch.clusters
            for cluster in prepared.clusters {
                for local in 0..<cluster.triangleCount {
                    let triangleIndex = cluster.triangleStart + local
                    let offset = triangleIndex * 3
                    guard offset + 2 < clusters.indexArray.count else { continue }
                    let i0 = Int(clusters.indexArray[offset])
                    let i1 = Int(clusters.indexArray[offset + 1])
                    let i2 = Int(clusters.indexArray[offset + 2])
                    if i0 == i1 || i1 == i2 || i0 == i2 { continue }
                    let a = clusters.position(i0)
                    let b = clusters.position(i1)
                    let c = clusters.position(i2)
                    var p0 = Vector4(a.x, a.y, a.z, 1)
                    var p1 = Vector4(b.x, b.y, b.z, 1)
                    var p2 = Vector4(c.x, c.y, c.z, 1)
                    p0.applyMatrix4(prepared.mvp)
                    p1.applyMatrix4(prepared.mvp)
                    p2.applyMatrix4(prepared.mvp)
                    let color =
                        debug
                        ? debugHashColor(cluster: UInt32(triangleIndex / 64), instance: UInt32(prepared.globalIndex))
                        : prepared.color
                    rasterizeDirectTriangle(
                        p0: p0,
                        p1: p1,
                        p2: p2,
                        webGPU: webGPU,
                        color: colorBytes(color),
                        width: renderWidth,
                        height: renderHeight,
                        pixels: &pixels,
                        depth: &depth,
                    )
                    renderedTriangles += 1
                }
            }
        }
        let flipped = flipToTopDown(pixels: pixels, depth: depth, width: renderWidth, height: renderHeight)
        return MeshletRenderResult(
            width: renderWidth,
            height: renderHeight,
            pixels: flipped.pixels,
            depth: flipped.depth,
            clusterCount: frame.clusterCount,
            triangleCount: frame.triangleCount,
            softwareTriangleCount: 0,
            hardwareTriangleCount: 0,
            drawCallCount: frame.drawCallCount,
        )
    }

    /// Releases cached clusters, batches, and GPU resources.
    open func dispose() {
        for batch in batchCache.values {
            batch.dispose()
        }
        batchCache.removeAll()
        clusterCache.removeAll()
    }

    /// Number of work items for a batch queue.
    public static func getQueueCapacity(objects: Int, maxChunks: Int, budget: Int = 0) -> Int {
        let total = max(1, min(objects * maxChunks, MAX_WORK_ITEMS))
        let minimum = max(objects * QUEUE_ITEMS_PER_OBJECT, maxChunks * QUEUE_MIN_OBJECTS, budget)
        return max(1, min(total, minimum))
    }

    /// Returns whether an object can be drawn by the pipeline.
    public static func isSupportedObject(
        _ object: Object3D,
        geometry: BufferGeometry? = nil,
        group: GeometryGroup? = nil,
        allowEmpty: Bool = false,
    ) -> Bool {
        guard let mesh = object as? Mesh else { return false }
        if mesh is SkinnedMesh || mesh is BatchedMesh { return false }
        if mesh is InstancedMesh, !allowEmpty, mesh.count == 0 { return false }
        guard let geometry = geometry ?? (mesh.geometry as BufferGeometry?) else { return false }
        guard supportsGeometry(geometry) else { return false }
        if mesh.matrixWorld.determinant() <= 0 { return false }
        if group != nil && mesh.materialArray == nil { return true }
        return true
    }

    private func applyMatrixToSphere(_ sphere: Sphere, _ matrix: Matrix4) -> Sphere {
        var result = sphere
        result.applyMatrix4(matrix)
        return result
    }

    private func multiplyMatrices(_ a: Matrix4, _ b: Matrix4) -> Matrix4 {
        var result = Matrix4()
        result.multiplyMatrices(a, b)
        return result
    }

    private func length3(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> CGFloat {
        sqrt(x * x + y * y + z * z)
    }

    private func flipToTopDown(
        pixels: [UInt8],
        depth: [CGFloat],
        width: Int,
        height: Int,
    ) -> (pixels: [UInt8], depth: [CGFloat]) {
        var outPixels = [UInt8](repeating: 0, count: pixels.count)
        var outDepth = [CGFloat](repeating: 1, count: depth.count)
        let rowBytes = width * 4
        for y in 0..<height {
            let sourceY = height - 1 - y
            let sourcePixelStart = sourceY * width
            let targetPixelStart = y * width
            outDepth.replaceSubrange(
                targetPixelStart..<(targetPixelStart + width),
                with: depth[sourcePixelStart..<(sourcePixelStart + width)],
            )
            let sourceByteStart = sourcePixelStart * 4
            let targetByteStart = targetPixelStart * 4
            outPixels.replaceSubrange(
                targetByteStart..<(targetByteStart + rowBytes),
                with: pixels[sourceByteStart..<(sourceByteStart + rowBytes)],
            )
        }
        return (outPixels, outDepth)
    }
}

// MARK: - Visibility buffer drawing pipeline

/// A meshlet drawing pipeline with a hybrid visibility-buffer rasterizer.
///
/// ```js
/// renderer.drawingPipeline = new VisibilityBufferDrawingPipeline();
/// ```
///
/// ```swift
/// let pipeline = VisibilityBufferDrawingPipeline(maxRasterSize: 16)
/// let rendered = try pipeline.renderVisibility(scene: scene, camera: camera, width: 128, height: 128)
/// ```
@MainActor
public final class VisibilityBufferDrawingPipeline: MeshletDrawingPipeline {
    /// Visibility pipeline configuration parameters.
    @ThreeMemberwiseInit
    public struct Parameters: Sendable, Equatable {
        /// The projected error in pixels below which a simpler level is selected.
        @ThreeInit(default: 1)
        public var lodThreshold: CGFloat
        /// The projected error in shadow texels below which a simpler level is selected.
        @ThreeInit(default: 1)
        public var shadowLodThreshold: CGFloat
        /// The maximum screen-space size in pixels of software rasterized triangles.
        @ThreeInit(default: 8)
        public var maxRasterSize: Int
        /// Whether clusters are shown with a flat color each.
        @ThreeInit(default: false)
        public var debug: Bool
        /// Whether hidden clusters are occlusion culled.
        @ThreeInit(default: true)
        public var occlusionCulling: Bool
    }

    /// The maximum number of triangles in a visibility buffer.
    public static let MAX_TRIANGLES = VisibilityBufferView.MAX_TRIANGLES
    /// The maximum number of instances in a visibility buffer.
    public static let MAX_VISIBILITY_INSTANCES = VisibilityBufferView.MAX_INSTANCES
    /// The maximum number of hardware-rasterized triangles per batch.
    public static let MAX_HW_TRIANGLES = 65536

    /// Whether this pipeline uses a visibility buffer.
    public let isVisibilityBufferDrawingPipeline = true
    /// The maximum screen-space size in pixels of software rasterized triangles.
    public var maxRasterSize: Int

    /// Creates a visibility-buffer drawing pipeline.
    public init(
        lodThreshold: CGFloat = 1,
        shadowLodThreshold: CGFloat = 1,
        maxRasterSize: Int = 8,
        debug: Bool = false,
        occlusionCulling: Bool = true,
    ) {
        self.maxRasterSize = maxRasterSize
        super.init(
            lodThreshold: lodThreshold,
            shadowLodThreshold: shadowLodThreshold,
            debug: debug,
            occlusionCulling: occlusionCulling,
        )
    }

    /// Creates a visibility-buffer drawing pipeline from parameters.
    public convenience init(parameters: Parameters) {
        self.init(
            lodThreshold: parameters.lodThreshold,
            shadowLodThreshold: parameters.shadowLodThreshold,
            maxRasterSize: parameters.maxRasterSize,
            debug: parameters.debug,
            occlusionCulling: parameters.occlusionCulling,
        )
    }

    /// The maximum number of objects per render list.
    public override var maxInstances: Int {
        VisibilityBufferView.MAX_INSTANCES
    }

    override func supportsMaterial(_ material: Material) -> Bool {
        if let nodeMaterial = material as? NodeMaterial, nodeMaterial.maskNode != nil {
            return false
        }
        return super.supportsMaterial(material)
    }

    /// Creates the visibility buffer of a view.
    public func createView(width: Int, height: Int, occlusion: Bool = false) -> VisibilityBufferView {
        let device = renderer?.device ?? MTLCreateSystemDefaultDevice()
        let occlusionData = occlusion ? createOcclusion(width: max(1, width), height: max(1, height)) : nil
        return VisibilityBufferView(width: width, height: height, device: device, occlusion: occlusionData)
    }

    /// Renders a scene through the visibility buffer.
    @discardableResult
    public override func render(
        scene: Object3D,
        camera: Camera,
        width: Int,
        height: Int,
        clearColor: Color = Color(0, 0, 0),
    ) throws -> MeshletRenderResult {
        try renderVisibility(
            scene: scene,
            camera: camera,
            width: width,
            height: height,
            clearColor: clearColor,
        ).result
    }

    /// Renders a scene to a visibility buffer and resolves it to color and depth.
    ///
    /// ```js
    /// const resolve = pipeline.resolve( ... );
    /// ```
    ///
    /// ```swift
    /// let rendered = try pipeline.renderVisibility(scene: scene, camera: camera, width: 128, height: 128)
    /// ```
    @discardableResult
    public func renderVisibility(
        scene: Object3D,
        camera: Camera,
        width: Int,
        height: Int,
        clearColor: Color = Color(0, 0, 0),
    ) throws -> VisibilityBufferRenderResult {
        let renderWidth = max(1, width)
        let renderHeight = max(1, height)
        let frame = try prepareFrame(scene: scene, camera: camera, width: renderWidth, height: renderHeight)
        guard frame.instances.count <= VisibilityBufferView.MAX_INSTANCES else {
            throw MeshletPipelineError.tooManyInstances(frame.instances.count)
        }
        info = MeshletPipelineInfo(clusters: frame.clusterCount, triangles: frame.triangleCount)
        let view = createView(width: renderWidth, height: renderHeight, occlusion: occlusionCulling)
        let webGPU = camera.coordinateSystem == .webGPU
        let clearBytes = colorBytes(clearColor)
        let pixelCount = renderWidth * renderHeight
        var hardwareCommands: [MaskHardwareCommand] = []
        hardwareCommands.reserveCapacity(256)
        var softwareTriangles = 0
        var hardwareTriangles = 0

        for prepared in frame.instances where prepared.visible {
            let clusters = prepared.batch.clusters
            for cluster in prepared.clusters {
                for local in 0..<cluster.triangleCount {
                    let triangleIndex = cluster.triangleStart + local
                    let offset = triangleIndex * 3
                    guard offset + 2 < clusters.indexArray.count else { continue }
                    let i0 = Int(clusters.indexArray[offset])
                    let i1 = Int(clusters.indexArray[offset + 1])
                    let i2 = Int(clusters.indexArray[offset + 2])
                    if i0 == i1 || i1 == i2 || i0 == i2 { continue }
                    let a = clusters.position(i0)
                    let b = clusters.position(i1)
                    let c = clusters.position(i2)
                    var p0 = Vector4(a.x, a.y, a.z, 1)
                    var p1 = Vector4(b.x, b.y, b.z, 1)
                    var p2 = Vector4(c.x, c.y, c.z, 1)
                    p0.applyMatrix4(prepared.mvp)
                    p1.applyMatrix4(prepared.mvp)
                    p2.applyMatrix4(prepared.mvp)
                    let allInFront = p0.w > 0 && p1.w > 0 && p2.w > 0
                    let insideNear =
                        allInFront
                        && isInsideNear(p0, webGPU: webGPU)
                        && isInsideNear(p1, webGPU: webGPU)
                        && isInsideNear(p2, webGPU: webGPU)
                    let color =
                        debug
                        ? debugHashColor(cluster: UInt32(triangleIndex / 64), instance: UInt32(prepared.globalIndex))
                        : prepared.color
                    if insideNear {
                        let ndc0 = Vector3(p0.x / p0.w, p0.y / p0.w, p0.z / p0.w)
                        let ndc1 = Vector3(p1.x / p1.w, p1.y / p1.w, p1.z / p1.w)
                        let ndc2 = Vector3(p2.x / p2.w, p2.y / p2.w, p2.z / p2.w)
                        if edgeFunction(Vector2(ndc0.x, ndc0.y), Vector2(ndc1.x, ndc1.y), Vector2(ndc2.x, ndc2.y)) <= 0
                        {
                            continue
                        }
                        let s0 = Vector2(
                            (ndc0.x + 1) * 0.5 * CGFloat(renderWidth),
                            (ndc0.y + 1) * 0.5 * CGFloat(renderHeight),
                        )
                        let s1 = Vector2(
                            (ndc1.x + 1) * 0.5 * CGFloat(renderWidth),
                            (ndc1.y + 1) * 0.5 * CGFloat(renderHeight),
                        )
                        let s2 = Vector2(
                            (ndc2.x + 1) * 0.5 * CGFloat(renderWidth),
                            (ndc2.y + 1) * 0.5 * CGFloat(renderHeight),
                        )
                        let minSX = min(s0.x, min(s1.x, s2.x))
                        let maxSX = max(s0.x, max(s1.x, s2.x))
                        let minSY = min(s0.y, min(s1.y, s2.y))
                        let maxSY = max(s0.y, max(s1.y, s2.y))
                        let startX = Int(floor(max(0, minSX)))
                        let endX = Int(floor(min(CGFloat(renderWidth - 1), maxSX)))
                        let startY = Int(floor(max(0, minSY)))
                        let endY = Int(floor(min(CGFloat(renderHeight - 1), maxSY)))
                        guard startX <= endX, startY <= endY else { continue }
                        let small = (endX - startX) <= maxRasterSize && (endY - startY) <= maxRasterSize
                        if small && triangleIndex <= Int(VisibilityBufferView.TRIANGLE_INDEX_MASK)
                            && prepared.globalIndex <= Int(VisibilityBufferView.INSTANCE_INDEX_MASK)
                        {
                            softwareTriangles += 1
                            let z0 = webGPU ? ndc0.z : ndc0.z * 0.5 + 0.5
                            let z1 = webGPU ? ndc1.z : ndc1.z * 0.5 + 0.5
                            let z2 = webGPU ? ndc2.z : ndc2.z * 0.5 + 0.5
                            rasterizeVisibilitySoftware(
                                s0: s0,
                                s1: s1,
                                s2: s2,
                                z0: min(1, max(0, z0)),
                                z1: min(1, max(0, z1)),
                                z2: min(1, max(0, z2)),
                                triangleIndex: UInt32(triangleIndex),
                                instanceIndex: UInt32(prepared.globalIndex),
                                width: renderWidth,
                                height: renderHeight,
                                view: view,
                            )
                        } else if hardwareCommands.count < Self.MAX_HW_TRIANGLES {
                            hardwareTriangles += 1
                            hardwareCommands.append(
                                MaskHardwareCommand(
                                    p0: p0,
                                    p1: p1,
                                    p2: p2,
                                    color: colorBytes(color),
                                )
                            )
                        }
                    } else if p0.w > 0 || p1.w > 0 || p2.w > 0 {
                        if hardwareCommands.count < Self.MAX_HW_TRIANGLES {
                            hardwareTriangles += 1
                            hardwareCommands.append(
                                MaskHardwareCommand(
                                    p0: p0,
                                    p1: p1,
                                    p2: p2,
                                    color: colorBytes(color),
                                )
                            )
                        }
                    }
                }
            }
        }
        view.uploadTextures()

        var hardwarePixels = [UInt8](repeating: 0, count: pixelCount * 4)
        for index in 0..<pixelCount {
            writeColor(clearBytes, into: &hardwarePixels, at: index)
        }
        var hardwareDepth = [CGFloat](repeating: .infinity, count: pixelCount)
        for command in hardwareCommands {
            rasterizeDirectTriangle(
                p0: command.p0,
                p1: command.p1,
                p2: command.p2,
                webGPU: webGPU,
                color: command.color,
                width: renderWidth,
                height: renderHeight,
                pixels: &hardwarePixels,
                depth: &hardwareDepth,
            )
        }

        let result = resolvePixels(
            view,
            instanceColors: frame.instanceColors,
            clearColor: clearColor,
            debug: debug,
            hardwarePixels: hardwarePixels,
            hardwareDepth: hardwareDepth,
            stats: MeshletRenderResult(
                width: renderWidth,
                height: renderHeight,
                pixels: [],
                depth: [],
                clusterCount: frame.clusterCount,
                triangleCount: frame.triangleCount,
                softwareTriangleCount: softwareTriangles,
                hardwareTriangleCount: hardwareTriangles,
                drawCallCount: frame.drawCallCount,
            ),
        )
        if let occlusion = view.occlusion {
            let bottomUp = flipToBottomUp(depth: result.depth, width: renderWidth, height: renderHeight)
            occlusion.update(fromDepth: bottomUp)
        }
        return VisibilityBufferRenderResult(
            result: result,
            view: view,
            softwareTriangleCount: softwareTriangles,
            hardwareTriangleCount: hardwareTriangles,
        )
    }

    /// Resolves a visibility buffer to color and depth on the CPU.
    ///
    /// ```js
    /// const result = pipeline.resolve( view, instances );
    /// ```
    ///
    /// ```swift
    /// let result = pipeline.resolve(view, instanceColors: [Color(0xffffff)])
    /// ```
    public func resolve(
        _ view: VisibilityBufferView,
        instanceColors: [Color],
        clearColor: Color = Color(0, 0, 0),
        debug: Bool = false,
    ) -> MeshletRenderResult {
        resolvePixels(
            view,
            instanceColors: instanceColors,
            clearColor: clearColor,
            debug: debug,
            hardwarePixels: nil,
            hardwareDepth: nil,
            stats: MeshletRenderResult(width: view.width, height: view.height, pixels: [], depth: []),
        )
    }

    private func resolvePixels(
        _ view: VisibilityBufferView,
        instanceColors: [Color],
        clearColor: Color,
        debug: Bool,
        hardwarePixels: [UInt8]?,
        hardwareDepth: [CGFloat]?,
        stats: MeshletRenderResult,
    ) -> MeshletRenderResult {
        let width = view.width
        let height = view.height
        let clearBytes = colorBytes(clearColor)
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        var depthValues = [CGFloat](repeating: 1, count: width * height)
        for y in 0..<height {
            let sourceY = height - 1 - y
            for x in 0..<width {
                let sourcePixel = sourceY * width + x
                let targetPixel = y * width + x
                let triWord = view.screenTri[sourcePixel]
                let instWord = view.screenInst[sourcePixel]
                let depthTri = triWord >> VisibilityBufferView.TRIANGLE_INDEX_BITS
                let triangleIndex = triWord & VisibilityBufferView.TRIANGLE_INDEX_MASK
                let instanceIndex = instWord & VisibilityBufferView.INSTANCE_INDEX_MASK
                var covered = false
                var z: CGFloat = 1
                var bytes = clearBytes
                if depthTri != 0, Int(instanceIndex) < instanceColors.count,
                    Int(triangleIndex) < VisibilityBufferView.MAX_TRIANGLES
                {
                    covered = true
                    z = VisibilityBufferView.unpackDepth(depthTri, maxValue: VisibilityBufferView.DEPTH_TRI_MAX)
                    if debug {
                        bytes = colorBytes(
                            debugHashColor(
                                cluster: triangleIndex / 64,
                                instance: instanceIndex,
                            )
                        )
                    } else {
                        bytes = colorBytes(instanceColors[Int(instanceIndex)])
                    }
                }
                if let hardwareDepth, let hardwarePixels, hardwareDepth[sourcePixel].isFinite {
                    let hardwareZ = hardwareDepth[sourcePixel]
                    if !covered || hardwareZ < z {
                        covered = true
                        z = hardwareZ
                        let index = sourcePixel * 4
                        bytes = (
                            hardwarePixels[index],
                            hardwarePixels[index + 1],
                            hardwarePixels[index + 2],
                            hardwarePixels[index + 3],
                        )
                    }
                }
                if covered {
                    depthValues[targetPixel] = min(1, max(0, z))
                    writeColor(bytes, into: &pixels, at: targetPixel)
                } else {
                    depthValues[targetPixel] = 1
                    writeColor(clearBytes, into: &pixels, at: targetPixel)
                }
            }
        }
        return MeshletRenderResult(
            width: width,
            height: height,
            pixels: pixels,
            depth: depthValues,
            clusterCount: stats.clusterCount,
            triangleCount: stats.triangleCount,
            softwareTriangleCount: stats.softwareTriangleCount,
            hardwareTriangleCount: stats.hardwareTriangleCount,
            drawCallCount: stats.drawCallCount,
        )
    }

    private func flipToBottomUp(depth: [CGFloat], width: Int, height: Int) -> [CGFloat] {
        var out = [CGFloat](repeating: 1, count: depth.count)
        for y in 0..<height {
            let sourceY = height - 1 - y
            let start = sourceY * width
            let target = y * width
            if start + width <= depth.count, target + width <= out.count {
                out.replaceSubrange(target..<(target + width), with: depth[start..<(start + width)])
            }
        }
        return out
    }
}

// MARK: - CPU rasterizer helpers

private typealias MeshletRGBA = (r: UInt8, g: UInt8, b: UInt8, a: UInt8)

private struct MaskHardwareCommand {
    let p0: Vector4
    let p1: Vector4
    let p2: Vector4
    let color: MeshletRGBA
}

private struct MaskClippedTriangle {
    let p0: Vector4
    let p1: Vector4
    let p2: Vector4
}

private func colorBytes(_ color: Color, alpha: CGFloat = 1) -> MeshletRGBA {
    func byte(_ value: CGFloat) -> UInt8 {
        let clamped = min(1, max(0, value))
        return UInt8((clamped * 255).rounded())
    }
    return (byte(color.r), byte(color.g), byte(color.b), byte(alpha))
}

private func writeColor(_ color: MeshletRGBA, into pixels: inout [UInt8], at index: Int) {
    let base = index * 4
    guard base + 3 < pixels.count else { return }
    pixels[base] = color.r
    pixels[base + 1] = color.g
    pixels[base + 2] = color.b
    pixels[base + 3] = color.a
}

private func edgeFunction(_ a: Vector2, _ b: Vector2, _ c: Vector2) -> CGFloat {
    (c.y - a.y) * (b.x - a.x) - (c.x - a.x) * (b.y - a.y)
}

private func nearValue(_ p: Vector4, webGPU: Bool) -> CGFloat {
    webGPU ? p.z : p.z + p.w
}

private func isInsideNear(_ p: Vector4, webGPU: Bool) -> Bool {
    p.w > 0 && nearValue(p, webGPU: webGPU) >= 0
}

private func clipTriangleNear(_ p0: Vector4, _ p1: Vector4, _ p2: Vector4, webGPU: Bool) -> [MaskClippedTriangle] {
    let input = [p0, p1, p2]
    var output: [Vector4] = []
    output.reserveCapacity(4)
    for index in 0..<3 {
        let a = input[index]
        let b = input[(index + 1) % 3]
        let aInside = isInsideNear(a, webGPU: webGPU)
        let bInside = isInsideNear(b, webGPU: webGPU)
        if aInside { output.append(a) }
        if aInside != bInside {
            let fa = nearValue(a, webGPU: webGPU)
            let fb = nearValue(b, webGPU: webGPU)
            let denominator = fa - fb
            let t = abs(denominator) > 1e-9 ? fa / denominator : 0
            output.append(
                Vector4(
                    a.x + (b.x - a.x) * t,
                    a.y + (b.y - a.y) * t,
                    a.z + (b.z - a.z) * t,
                    a.w + (b.w - a.w) * t,
                )
            )
        }
    }
    guard output.count >= 3 else { return [] }
    var triangles: [MaskClippedTriangle] = []
    triangles.reserveCapacity(output.count - 2)
    for index in 1..<(output.count - 1) {
        triangles.append(MaskClippedTriangle(p0: output[0], p1: output[index], p2: output[index + 1]))
    }
    return triangles
}

private func rasterizeDirectTriangle(
    p0: Vector4,
    p1: Vector4,
    p2: Vector4,
    webGPU: Bool,
    color: MeshletRGBA,
    width: Int,
    height: Int,
    pixels: inout [UInt8],
    depth: inout [CGFloat],
) {
    guard width > 0, height > 0 else { return }
    let clipped = clipTriangleNear(p0, p1, p2, webGPU: webGPU)
    for triangle in clipped {
        guard triangle.p0.w > 1e-6, triangle.p1.w > 1e-6, triangle.p2.w > 1e-6 else { continue }
        let ndc0 = Vector3(triangle.p0.x / triangle.p0.w, triangle.p0.y / triangle.p0.w, triangle.p0.z / triangle.p0.w)
        let ndc1 = Vector3(triangle.p1.x / triangle.p1.w, triangle.p1.y / triangle.p1.w, triangle.p1.z / triangle.p1.w)
        let ndc2 = Vector3(triangle.p2.x / triangle.p2.w, triangle.p2.y / triangle.p2.w, triangle.p2.z / triangle.p2.w)
        let z0 = min(1, max(0, webGPU ? ndc0.z : ndc0.z * 0.5 + 0.5))
        let z1 = min(1, max(0, webGPU ? ndc1.z : ndc1.z * 0.5 + 0.5))
        let z2 = min(1, max(0, webGPU ? ndc2.z : ndc2.z * 0.5 + 0.5))
        let s0 = Vector2((ndc0.x + 1) * 0.5 * CGFloat(width), (ndc0.y + 1) * 0.5 * CGFloat(height))
        let s1 = Vector2((ndc1.x + 1) * 0.5 * CGFloat(width), (ndc1.y + 1) * 0.5 * CGFloat(height))
        let s2 = Vector2((ndc2.x + 1) * 0.5 * CGFloat(width), (ndc2.y + 1) * 0.5 * CGFloat(height))
        let area = edgeFunction(s0, s1, s2)
        if area <= 0 { continue }
        let minSX = min(s0.x, min(s1.x, s2.x))
        let maxSX = max(s0.x, max(s1.x, s2.x))
        let minSY = min(s0.y, min(s1.y, s2.y))
        let maxSY = max(s0.y, max(s1.y, s2.y))
        let startX = Int(floor(max(0, minSX)))
        let endX = Int(floor(min(CGFloat(width - 1), maxSX)))
        let startY = Int(floor(max(0, minSY)))
        let endY = Int(floor(min(CGFloat(height - 1), maxSY)))
        guard startX <= endX, startY <= endY else { continue }
        let stepX_w0 = s1.y - s2.y
        let stepY_w0 = s2.x - s1.x
        let stepX_w1 = s2.y - s0.y
        let stepY_w1 = s0.x - s2.x
        let stepX_w2 = s0.y - s1.y
        let stepY_w2 = s1.x - s0.x
        let bias0: CGFloat = (stepX_w0 < 0 || (stepX_w0 == 0 && stepY_w0 > 0)) ? 0 : -1e-5
        let bias1: CGFloat = (stepX_w1 < 0 || (stepX_w1 == 0 && stepY_w1 > 0)) ? 0 : -1e-5
        let bias2: CGFloat = (stepX_w2 < 0 || (stepX_w2 == 0 && stepY_w2 > 0)) ? 0 : -1e-5
        let pStart = Vector2(CGFloat(startX) + 0.5, CGFloat(startY) + 0.5)
        var rowW0 = edgeFunction(s1, s2, pStart) + bias0
        var rowW1 = edgeFunction(s2, s0, pStart) + bias1
        var rowW2 = edgeFunction(s0, s1, pStart) + bias2
        let invArea = 1 / area
        for y in startY...endY {
            var w0 = rowW0
            var w1 = rowW1
            var w2 = rowW2
            for x in startX...endX {
                if w0 >= 0 && w1 >= 0 && w2 >= 0 {
                    let z = (w0 * z0 + w1 * z1 + w2 * z2) * invArea
                    if z >= 0 && z <= 1 {
                        let pixel = y * width + x
                        if z < depth[pixel] {
                            depth[pixel] = z
                            writeColor(color, into: &pixels, at: pixel)
                        }
                    }
                }
                w0 += stepX_w0
                w1 += stepX_w1
                w2 += stepX_w2
            }
            rowW0 += stepY_w0
            rowW1 += stepY_w1
            rowW2 += stepY_w2
        }
    }
}

@MainActor
private func rasterizeVisibilitySoftware(
    s0: Vector2,
    s1: Vector2,
    s2: Vector2,
    z0: CGFloat,
    z1: CGFloat,
    z2: CGFloat,
    triangleIndex: UInt32,
    instanceIndex: UInt32,
    width: Int,
    height: Int,
    view: VisibilityBufferView,
) {
    let area = edgeFunction(s0, s1, s2)
    guard area > 0 else { return }
    let minSX = min(s0.x, min(s1.x, s2.x))
    let maxSX = max(s0.x, max(s1.x, s2.x))
    let minSY = min(s0.y, min(s1.y, s2.y))
    let maxSY = max(s0.y, max(s1.y, s2.y))
    let startX = Int(floor(max(0, minSX)))
    let endX = Int(floor(min(CGFloat(width - 1), maxSX)))
    let startY = Int(floor(max(0, minSY)))
    let endY = Int(floor(min(CGFloat(height - 1), maxSY)))
    guard startX <= endX, startY <= endY else { return }
    let stepX_w0 = s1.y - s2.y
    let stepY_w0 = s2.x - s1.x
    let stepX_w1 = s2.y - s0.y
    let stepY_w1 = s0.x - s2.x
    let stepX_w2 = s0.y - s1.y
    let stepY_w2 = s1.x - s0.x
    let bias0: CGFloat = (stepX_w0 < 0 || (stepX_w0 == 0 && stepY_w0 > 0)) ? 0 : -1e-5
    let bias1: CGFloat = (stepX_w1 < 0 || (stepX_w1 == 0 && stepY_w1 > 0)) ? 0 : -1e-5
    let bias2: CGFloat = (stepX_w2 < 0 || (stepX_w2 == 0 && stepY_w2 > 0)) ? 0 : -1e-5
    let pStart = Vector2(CGFloat(startX) + 0.5, CGFloat(startY) + 0.5)
    let invArea = 1 / area
    var rowW0 = edgeFunction(s1, s2, pStart) + bias0
    var rowW1 = edgeFunction(s2, s0, pStart) + bias1
    var rowW2 = edgeFunction(s0, s1, pStart) + bias2
    let stepX_z = (stepX_w0 * z0 + stepX_w1 * z1 + stepX_w2 * z2) * invArea
    let stepY_z = (stepY_w0 * z0 + stepY_w1 * z1 + stepY_w2 * z2) * invArea
    var rowZ = (rowW0 * z0 + rowW1 * z1 + rowW2 * z2) * invArea
    for y in startY...endY {
        var w0 = rowW0
        var w1 = rowW1
        var w2 = rowW2
        var z = rowZ
        for x in startX...endX {
            if w0 >= 0 && w1 >= 0 && w2 >= 0 && z >= 0 && z <= 1 {
                let zEncoded = sqrt(sqrt(max(0, 1 - z)))
                let depthTri = UInt32(zEncoded * CGFloat(VisibilityBufferView.DEPTH_TRI_MAX))
                let depthInst = UInt32(zEncoded * CGFloat(VisibilityBufferView.DEPTH_INST_MAX))
                let pixel = y * width + x
                let existingTri = view.screenTri[pixel]
                let existingInst = view.screenInst[pixel]
                if depthTri >= existingTri >> VisibilityBufferView.TRIANGLE_INDEX_BITS {
                    let triWord =
                        (depthTri << VisibilityBufferView.TRIANGLE_INDEX_BITS)
                        | (triangleIndex & VisibilityBufferView.TRIANGLE_INDEX_MASK)
                    if triWord > existingTri { view.screenTri[pixel] = triWord }
                    let instWord =
                        (depthInst << VisibilityBufferView.INSTANCE_INDEX_BITS)
                        | (instanceIndex & VisibilityBufferView.INSTANCE_INDEX_MASK)
                    if instWord > existingInst { view.screenInst[pixel] = instWord }
                }
            }
            w0 += stepX_w0
            w1 += stepX_w1
            w2 += stepX_w2
            z += stepX_z
        }
        rowW0 += stepY_w0
        rowW1 += stepY_w1
        rowW2 += stepY_w2
        rowZ += stepY_z
    }
}
