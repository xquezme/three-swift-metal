import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMath

/// Meshlet geometry generation helpers.
///
/// ```js
/// const data = createMeshlets( geometry );
/// ```
///
/// ```swift
/// let data = try MeshletGeometryUtils.createMeshlets(geometry)
/// ```
@MainActor
public enum MeshletGeometryUtils {
    /// Maximum triangles in one meshlet chunk.
    public static let MESHLET_SIZE = 64
    /// Maximum number of simplified LOD levels.
    public static let MAX_LODS = 6

    /// Creates chunked meshlet buffers for a geometry.
    public static func createMeshlets(
        _ geometry: BufferGeometry,
        group: GeometryGroup? = nil,
    ) throws -> MeshletGeometryData {
        guard let positionAttribute = geometry.attributes["position"] as? BufferAttribute else {
            throw MeshletGeometryError.missingPosition
        }
        let normalAttribute = geometry.attributes["normal"] as? BufferAttribute
        let uvAttribute = geometry.attributes["uv"] as? BufferAttribute
        let sourceCount = positionAttribute.count
        let indexAttribute = geometry.index
        let indexCount = indexAttribute?.count ?? sourceCount
        let start = group?.start ?? 0
        let available = max(0, indexCount - start)
        let count = group == nil ? indexCount : max(0, min(group?.count ?? available, available) / 3 * 3)
        guard start >= 0, count % 3 == 0 else {
            throw MeshletGeometryError.invalidGroup
        }
        var vertexMap: [String: Int] = [:]
        var vertexArray: [CGFloat] = []
        var indexArray: [UInt32] = []
        var positions: [Vector3] = []
        var boundsMin = Vector3(CGFloat.infinity, CGFloat.infinity, CGFloat.infinity)
        var boundsMax = Vector3(-CGFloat.infinity, -CGFloat.infinity, -CGFloat.infinity)
        var stride = 2
        let extraNames = geometry.attributes.keys
            .filter { name in
                guard let attr = geometry.attributes[name] else { return false }
                return name != "position" && name != "normal" && name != "uv" && !(attr is InstancedBufferAttribute)
                    && attr.itemSize <= 4
            }
            .sorted()
        stride += extraNames.count
        var triangle = start
        while triangle + 2 < start + count {
            for corner in 0..<3 {
                let sourceIndex = indexAttribute.map { Int($0.getX(triangle + corner)) } ?? (triangle + corner)
                guard sourceIndex >= 0 && sourceIndex < sourceCount else {
                    throw MeshletGeometryError.invalidIndex
                }
                let position = Vector3(
                    positionAttribute.getX(sourceIndex),
                    positionAttribute.getY(sourceIndex),
                    positionAttribute.getZ(sourceIndex),
                )
                let normal =
                    normalAttribute.map { Vector3($0.getX(sourceIndex), $0.getY(sourceIndex), $0.getZ(sourceIndex)) }
                    ?? Vector3(0, 0, 1)
                let uv = uvAttribute.map { Vector2($0.getX(sourceIndex), $0.getY(sourceIndex)) } ?? Vector2(0, 0)
                let extraValues: [[CGFloat]] = extraNames.map { name -> [CGFloat] in
                    if let attr = geometry.attributes[name] {
                        return [
                            attr.getX(sourceIndex), attr.itemSize > 1 ? attr.getY(sourceIndex) : 0,
                            attr.itemSize > 2 ? attr.getZ(sourceIndex) : 0,
                            attr.itemSize > 3 ? attr.getW(sourceIndex) : 0,
                        ]
                    }
                    return [0, 0, 0, 0]
                }
                let key =
                    "\(position.x),\(position.y),\(position.z),\(normal.x),\(normal.y),\(normal.z),\(uv.x),\(uv.y),\(extraValues)"
                let vertexIndex: Int
                if let existing = vertexMap[key] {
                    vertexIndex = existing
                } else {
                    vertexIndex = positions.count
                    vertexMap[key] = vertexIndex
                    positions.append(position)
                    vertexArray.append(position.x)
                    vertexArray.append(position.y)
                    vertexArray.append(position.z)
                    vertexArray.append(uv.x)
                    vertexArray.append(normal.x)
                    vertexArray.append(normal.y)
                    vertexArray.append(normal.z)
                    vertexArray.append(uv.y)
                    for extra in extraValues {
                        vertexArray.append(contentsOf: extra)
                    }
                    boundsMin.x = min(boundsMin.x, position.x)
                    boundsMin.y = min(boundsMin.y, position.y)
                    boundsMin.z = min(boundsMin.z, position.z)
                    boundsMax.x = max(boundsMax.x, position.x)
                    boundsMax.y = max(boundsMax.y, position.y)
                    boundsMax.z = max(boundsMax.z, position.z)
                }
                indexArray.append(UInt32(vertexIndex))
            }
            triangle += 3
        }
        let totalTriangles = indexArray.count / 3
        let chunkCount = max(1, Int(ceil(Double(totalTriangles) / Double(MESHLET_SIZE))))
        var chunkArray = [CGFloat](repeating: 0, count: chunkCount * 8)
        for chunk in 0..<chunkCount {
            let firstTriangle = chunk * MESHLET_SIZE
            let lastTriangle = min(firstTriangle + MESHLET_SIZE, totalTriangles)
            var minBox = Vector3(CGFloat.infinity, CGFloat.infinity, CGFloat.infinity)
            var maxBox = Vector3(-CGFloat.infinity, -CGFloat.infinity, -CGFloat.infinity)
            for t in firstTriangle..<lastTriangle {
                for c in 0..<3 {
                    let vertex = Int(indexArray[t * 3 + c])
                    if vertex < positions.count {
                        let p = positions[vertex]
                        minBox.x = min(minBox.x, p.x)
                        minBox.y = min(minBox.y, p.y)
                        minBox.z = min(minBox.z, p.z)
                        maxBox.x = max(maxBox.x, p.x)
                        maxBox.y = max(maxBox.y, p.y)
                        maxBox.z = max(maxBox.z, p.z)
                    }
                }
            }
            let center = Vector3((minBox.x + maxBox.x) / 2, (minBox.y + maxBox.y) / 2, (minBox.z + maxBox.z) / 2)
            let radius = center.distanceTo(maxBox)
            let base = chunk * 8
            chunkArray[base] = minBox.x
            chunkArray[base + 1] = minBox.y
            chunkArray[base + 2] = minBox.z
            chunkArray[base + 3] = radius
            chunkArray[base + 4] = center.x
            chunkArray[base + 5] = center.y
            chunkArray[base + 6] = center.z
            chunkArray[base + 7] = radius
        }
        let lod0 = Vector4(0, CGFloat(totalTriangles), 0, 0)
        let lodOffsets = [lod0] + Array(repeating: Vector4(), count: MAX_LODS - 1)
        let bounds = Box3(boundsMin, boundsMax)
        var boundsCenter = Vector3()
        bounds.getCenter(&boundsCenter)
        var boundsSize = Vector3()
        bounds.getSize(&boundsSize)
        let sphere = Sphere(boundsCenter, boundsSize.length() / 2)
        let attrs = Set(geometry.attributes.keys)
        let layoutKey =
            extraNames.map { name in "\(name):\(geometry.attributes[name]?.itemSize ?? 0)" }.joined(separator: ",")
            + "|"
        return MeshletGeometryData(
            vertexArray: vertexArray,
            stride: stride,
            indexArray: indexArray,
            chunkArray: chunkArray,
            chunkCount: chunkCount,
            lodOffsets: lodOffsets,
            lodTriangleEnds: [totalTriangles],
            maxChunks: chunkCount,
            attributeNames: Array(attrs),
            layoutKey: layoutKey,
            geometry: geometry,
            boundingSphere: sphere,
            boundingBox: bounds,
        )
    }
}

/// Errors thrown while creating meshlet geometry data.
public enum MeshletGeometryError: Error, LocalizedError, Sendable, Equatable {
    case missingPosition
    case invalidGroup
    case invalidIndex

    public var errorDescription: String? {
        switch self {
        case .missingPosition: return "MeshletGeometryUtils: Geometry has no position attribute."
        case .invalidGroup: return "MeshletGeometryUtils: Invalid geometry group range."
        case .invalidIndex: return "MeshletGeometryUtils: Geometry index is out of range."
        }
    }
}

/// Chunked meshlet buffers and accessors.
@MainActor
public final class MeshletGeometryData {
    public let vertexArray: [CGFloat]
    public let stride: Int
    public let indexArray: [UInt32]
    public let chunkArray: [CGFloat]
    public let chunkCount: Int
    public let lodOffsets: [Vector4]
    public let lodTriangleEnds: [Int]
    public let maxChunks: Int
    public var lodCount: Int { lodOffsets.count }
    public let attributeNames: [String]
    public let layoutKey: String
    public let geometry: BufferGeometry
    public let boundingSphere: Sphere
    public let boundingBox: Box3

    init(
        vertexArray: [CGFloat],
        stride: Int,
        indexArray: [UInt32],
        chunkArray: [CGFloat],
        chunkCount: Int,
        lodOffsets: [Vector4],
        lodTriangleEnds: [Int],
        maxChunks: Int,
        attributeNames: [String],
        layoutKey: String,
        geometry: BufferGeometry,
        boundingSphere: Sphere,
        boundingBox: Box3,
    ) {
        self.vertexArray = vertexArray
        self.stride = stride
        self.indexArray = indexArray
        self.chunkArray = chunkArray
        self.chunkCount = chunkCount
        self.lodOffsets = lodOffsets
        self.lodTriangleEnds = lodTriangleEnds
        self.maxChunks = maxChunks
        self.attributeNames = attributeNames
        self.layoutKey = layoutKey
        self.geometry = geometry
        self.boundingSphere = boundingSphere
        self.boundingBox = boundingBox
    }

    /// Returns the position of a meshlet vertex.
    public func position(_ vertex: Int) -> Vector3 {
        let base = vertex * stride * 4
        guard base + 2 < vertexArray.count else { return Vector3() }
        return Vector3(vertexArray[base], vertexArray[base + 1], vertexArray[base + 2])
    }

    /// Returns the normal of a meshlet vertex.
    public func normal(_ vertex: Int) -> Vector3 {
        let base = (vertex * stride + 1) * 4
        guard base + 2 < vertexArray.count else { return Vector3() }
        return Vector3(vertexArray[base], vertexArray[base + 1], vertexArray[base + 2])
    }

    /// Returns the UV of a meshlet vertex.
    public func uv(_ vertex: Int) -> Vector2 {
        let base = vertex * stride * 4
        let normalBase = (vertex * stride + 1) * 4
        guard base + 3 < vertexArray.count, normalBase + 3 < vertexArray.count else { return Vector2() }
        return Vector2(vertexArray[base + 3], vertexArray[normalBase + 3])
    }

    /// Returns whether the geometry has the named attribute.
    public func hasAttribute(_ name: String) -> Bool {
        attributeNames.contains(name)
    }

    /// Returns the chunk bounding sphere as `(center xyz, radius)`.
    public func chunkBounds(_ chunk: Int) -> Vector4 {
        guard chunk >= 0 && chunk < chunkCount else { return Vector4() }
        let base = chunk * 2 * 4
        return Vector4(chunkArray[base], chunkArray[base + 1], chunkArray[base + 2], chunkArray[base + 3])
    }

    /// Returns the chunk cone data as a four-component vector.
    public func chunkCone(_ chunk: Int) -> Vector4 {
        guard chunk >= 0 && chunk < chunkCount else { return Vector4() }
        let base = (chunk * 2 + 1) * 4
        return Vector4(chunkArray[base], chunkArray[base + 1], chunkArray[base + 2], chunkArray[base + 3])
    }
}
