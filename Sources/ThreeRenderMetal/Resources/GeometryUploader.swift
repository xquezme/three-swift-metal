import CoreGraphics
import Foundation
import Metal
import ThreeCore
import ThreeGeometries
import ThreeMath

@MainActor
struct GeometryGPUData {
    let vertexBuffer: MetalBufferHandle
    let indexBuffer: MetalBufferHandle?
    let indexFormat: MTLIndexType?
    let vertexCount: Int
    let indexCount: Int?
}

/// Identifies the geometry attribute state that a cached GPU buffer was built from.
struct GeometrySignature: Equatable {
    struct Attribute: Equatable {
        let object: ObjectIdentifier
        let version: Int
        let count: Int
        let itemSize: Int
        let kind: MathUtils.TypedArrayKind
    }

    let position: Attribute
    let uv: Attribute?
    let uv1: Attribute?
    let uv2: Attribute?
    let normal: Attribute?
    let color: Attribute?
    let index: Attribute?
    let indexKind: MathUtils.TypedArrayKind?

    @MainActor
    init?(geometry: BufferGeometry) {
        guard let position = geometry.attributes["position"] else { return nil }
        self.position = Self.signature(of: position)
        uv = geometry.attributes["uv"].map(Self.signature)
        uv1 = geometry.attributes["uv1"].map(Self.signature)
        uv2 = geometry.attributes["uv2"].map(Self.signature)
        normal = geometry.attributes["normal"].map(Self.signature)
        color = geometry.attributes["color"].map(Self.signature)
        index = geometry.index.map(Self.signature)
        indexKind = geometry.index?.array.kind
    }

    @MainActor
    private static func signature(of attribute: any GeometryAttribute) -> Attribute {
        Attribute(
            object: ObjectIdentifier(attribute),
            version: attributeVersion(attribute),
            count: attribute.count,
            itemSize: attribute.itemSize,
            kind: attribute.array.kind,
        )
    }

    @MainActor
    private static func attributeVersion(_ attribute: any GeometryAttribute) -> Int {
        if let buffer = attribute as? BufferAttribute { return buffer.version }
        if let interleaved = attribute as? InterleavedBufferAttribute { return interleaved.data.version }
        return 0
    }
}

/// Uploads and caches interleaved position/uv/normal/color/uv1/uv2 vertex buffers and index buffers.
///
/// Geometries without a `normal` attribute receive area-weighted smooth vertex normals computed
/// from their triangles at upload time; degenerate normals fall back to `(0, 0, 1)`.
@MainActor
final class GeometryUploader {
    /// Bytes per vertex: position float3, uv float2, normal float3, color float4, uv1 float2, uv2 float2.
    static let vertexStride = 64
    static let vertexFloatCount = 16

    private let bufferUploader: BufferUploader
    private var cache: [Int: Entry] = [:]

    private struct Entry {
        let signature: GeometrySignature
        let data: GeometryGPUData
    }

    init(bufferUploader: BufferUploader) {
        self.bufferUploader = bufferUploader
    }

    var cachedCount: Int { cache.count }

    func upload(_ geometry: BufferGeometry) throws -> GeometryGPUData? {
        guard let position = geometry.attributes["position"],
            position.itemSize >= 3,
            position.count > 0,
            let signature = GeometrySignature(geometry: geometry)
        else {
            return nil
        }
        if let entry = cache[geometry.id], entry.signature == signature {
            return entry.data
        }

        let uv = geometry.attributes["uv"]
        let uv1 = geometry.attributes["uv1"]
        let uv2 = geometry.attributes["uv2"]
        let color = geometry.attributes["color"]
        let normalAttribute = geometry.attributes["normal"]
        let vertexCount = position.count
        let fallbackNormals: [CGFloat]?
        if let normalAttribute, normalAttribute.count == vertexCount, normalAttribute.itemSize >= 3 {
            fallbackNormals = nil
        } else {
            fallbackNormals = Self.computedNormals(geometry: geometry, position: position)
        }
        func rawValues(_ attribute: any GeometryAttribute) -> [CGFloat]? {
            guard let attribute = attribute as? BufferAttribute, !attribute.normalized else { return nil }
            return attribute.toArray().map { CGFloat($0) }
        }
        let rawPosition = rawValues(position)
        let rawUV = uv.flatMap(rawValues)
        let rawNormal = normalAttribute.flatMap(rawValues)
        let rawColor = color.flatMap(rawValues)
        let rawUV1 = uv1.flatMap(rawValues)
        let rawUV2 = uv2.flatMap(rawValues)
        let uvSize = uv?.itemSize ?? 0
        let colorSize = color?.itemSize ?? 0
        let uv1Size = uv1?.itemSize ?? 0
        let uv2Size = uv2?.itemSize ?? 0
        let normalSize = normalAttribute?.itemSize ?? 0
        var vertices = [CGFloat](repeating: 0, count: vertexCount * Self.vertexFloatCount)
        for index in 0..<vertexCount {
            let base = index * Self.vertexFloatCount
            let i3 = index * 3
            vertices[base] = rawPosition?[i3] ?? CGFloat(position.getX(index))
            vertices[base + 1] = rawPosition?[i3 + 1] ?? CGFloat(position.getY(index))
            vertices[base + 2] = rawPosition?[i3 + 2] ?? CGFloat(position.getZ(index))
            if let uv {
                if let rawUV {
                    let uvBase = index * uvSize
                    vertices[base + 3] = rawUV[uvBase]
                    vertices[base + 4] = rawUV[uvBase + 1]
                } else {
                    vertices[base + 3] = CGFloat(uv.getX(index))
                    vertices[base + 4] = CGFloat(uv.getY(index))
                }
            }
            if let normalAttribute, fallbackNormals == nil {
                if let rawNormal {
                    let normalBase = index * normalSize
                    vertices[base + 5] = rawNormal[normalBase]
                    vertices[base + 6] = rawNormal[normalBase + 1]
                    vertices[base + 7] = rawNormal[normalBase + 2]
                } else {
                    vertices[base + 5] = CGFloat(normalAttribute.getX(index))
                    vertices[base + 6] = CGFloat(normalAttribute.getY(index))
                    vertices[base + 7] = CGFloat(normalAttribute.getZ(index))
                }
            } else if let fallbackNormals {
                vertices[base + 5] = fallbackNormals[i3]
                vertices[base + 6] = fallbackNormals[i3 + 1]
                vertices[base + 7] = fallbackNormals[i3 + 2]
            } else {
                vertices[base + 7] = 1
            }
            if let color {
                if let rawColor {
                    let colorBase = index * colorSize
                    vertices[base + 8] = rawColor[colorBase]
                    vertices[base + 9] = rawColor[colorBase + 1]
                    vertices[base + 10] = rawColor[colorBase + 2]
                    vertices[base + 11] = colorSize >= 4 ? rawColor[colorBase + 3] : 1
                } else {
                    vertices[base + 8] = CGFloat(color.getX(index))
                    vertices[base + 9] = CGFloat(color.getY(index))
                    vertices[base + 10] = CGFloat(color.getZ(index))
                    vertices[base + 11] = colorSize >= 4 ? CGFloat(color.getW(index)) : 1
                }
            } else {
                vertices[base + 8] = 1
                vertices[base + 9] = 1
                vertices[base + 10] = 1
                vertices[base + 11] = 1
            }
            if let uv1 {
                if let rawUV1 {
                    let uv1Base = index * uv1Size
                    vertices[base + 12] = rawUV1[uv1Base]
                    vertices[base + 13] = rawUV1[uv1Base + 1]
                } else {
                    vertices[base + 12] = CGFloat(uv1.getX(index))
                    vertices[base + 13] = CGFloat(uv1.getY(index))
                }
            }
            if let uv2 {
                if let rawUV2 {
                    let uv2Base = index * uv2Size
                    vertices[base + 14] = rawUV2[uv2Base]
                    vertices[base + 15] = rawUV2[uv2Base + 1]
                } else {
                    vertices[base + 14] = CGFloat(uv2.getX(index))
                    vertices[base + 15] = CGFloat(uv2.getY(index))
                }
            }
        }
        let vertexBuffer = try bufferUploader.upload(vertices.map { Float($0) })

        var indexBuffer: MetalBufferHandle?
        var indexFormat: MTLIndexType?
        var indexCount: Int?
        if let index = geometry.index {
            guard index.count > 0 else { return nil }
            let indexValues = index.toArray()
            var maximum = 0
            for value in indexValues {
                let intValue = Int(value)
                if intValue > maximum { maximum = intValue }
            }
            let needsUInt32 = index.array.kind == .uint32 || maximum > 65_535
            if needsUInt32 {
                var values: [UInt32] = []
                values.reserveCapacity(index.count)
                for value in indexValues {
                    values.append(UInt32(max(0, Int(value))))
                }
                indexBuffer = try bufferUploader.upload(values)
                indexFormat = .uint32
            } else {
                var values: [UInt16] = []
                values.reserveCapacity(index.count)
                for value in indexValues {
                    values.append(UInt16(clamping: Int(value)))
                }
                indexBuffer = try bufferUploader.upload(values)
                indexFormat = .uint16
            }
            indexCount = index.count
        }

        let data = GeometryGPUData(
            vertexBuffer: vertexBuffer,
            indexBuffer: indexBuffer,
            indexFormat: indexFormat,
            vertexCount: vertexCount,
            indexCount: indexCount,
        )
        cache[geometry.id] = Entry(signature: signature, data: data)
        return data
    }

    func invalidateAll() {
        cache.removeAll()
    }

    private static func computedNormals(
        geometry: BufferGeometry,
        position: any GeometryAttribute,
    ) -> [CGFloat] {
        let vertexCount = position.count
        var normals = [CGFloat](repeating: 0, count: vertexCount * 3)

        func accumulate(_ a: Int, _ b: Int, _ c: Int) {
            guard a >= 0, b >= 0, c >= 0, a < vertexCount, b < vertexCount, c < vertexCount else {
                return
            }
            let ax = position.getX(a)
            let ay = position.getY(a)
            let az = position.getZ(a)
            let bx = position.getX(b)
            let by = position.getY(b)
            let bz = position.getZ(b)
            let cx = position.getX(c)
            let cy = position.getY(c)
            let cz = position.getZ(c)
            let abx = bx - ax
            let aby = by - ay
            let abz = bz - az
            let acx = cx - ax
            let acy = cy - ay
            let acz = cz - az
            let nx = aby * acz - abz * acy
            let ny = abz * acx - abx * acz
            let nz = abx * acy - aby * acx
            normals[a * 3] += nx
            normals[a * 3 + 1] += ny
            normals[a * 3 + 2] += nz
            normals[b * 3] += nx
            normals[b * 3 + 1] += ny
            normals[b * 3 + 2] += nz
            normals[c * 3] += nx
            normals[c * 3 + 1] += ny
            normals[c * 3 + 2] += nz
        }

        if let index = geometry.index {
            let indexValues = index.toArray()
            var i = 0
            while i + 2 < indexValues.count {
                accumulate(Int(indexValues[i]), Int(indexValues[i + 1]), Int(indexValues[i + 2]))
                i += 3
            }
        } else {
            var i = 0
            while i + 2 < vertexCount {
                accumulate(i, i + 1, i + 2)
                i += 3
            }
        }

        for vertex in 0..<vertexCount {
            let x = normals[vertex * 3]
            let y = normals[vertex * 3 + 1]
            let z = normals[vertex * 3 + 2]
            let length = (x * x + y * y + z * z).squareRoot()
            if length > 0, length.isFinite {
                normals[vertex * 3] = x / length
                normals[vertex * 3 + 1] = y / length
                normals[vertex * 3 + 2] = z / length
            } else {
                normals[vertex * 3] = 0
                normals[vertex * 3 + 1] = 0
                normals[vertex * 3 + 2] = 1
            }
        }
        return normals.map { CGFloat($0) }
    }

    private func maximumIndex(in index: BufferAttribute) -> Int {
        var maximum = 0
        for component in 0..<index.count {
            maximum = max(maximum, Int(index.array[component]))
        }
        return maximum
    }
}
