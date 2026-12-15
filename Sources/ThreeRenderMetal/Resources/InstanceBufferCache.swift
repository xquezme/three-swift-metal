import CoreGraphics
import Foundation
import Metal
import ThreeCore
import ThreeObjects

/// Uploaded per-instance buffers and draw count for one `InstancedMesh`.
@MainActor
struct InstancedMeshGPUData {
    let matrixBuffer: MetalBufferHandle
    let colorBuffer: MetalBufferHandle?
    let count: Int
}

/// Uploaded pooled per-instance buffers for one `BatchedMesh`.
@MainActor
struct BatchedMeshGPUData {
    let matrixBuffer: MetalBufferHandle
    let colorBuffer: MetalBufferHandle?
}

/// Uploads and caches per-instance attribute buffers for instanced and batched meshes.
///
/// Matrix buffers hold column-major `float4x4` values with a 64-byte stride per instance. Color
/// buffers hold RGBA values with a 16-byte stride per instance. Entries refresh when the source
/// attribute or texture version changes and the cached buffer is replaced.
@MainActor
final class InstanceBufferCache {
    private struct AttributeSignature: Equatable {
        let object: ObjectIdentifier
        let version: Int
        let length: Int
        let capacity: Int
        let itemSize: Int
    }

    private struct AttributeEntry {
        let signature: AttributeSignature
        let buffer: MetalBufferHandle
    }

    private struct BatchedSignature: Equatable {
        let matrixVersion: Int
        let matrixLength: Int
        let colorVersion: Int
        let colorLength: Int
        let hasColors: Bool
    }

    private struct BatchedEntry {
        let signature: BatchedSignature
        let data: BatchedMeshGPUData
    }

    private let bufferUploader: BufferUploader
    private var instancedMatrices: [ObjectIdentifier: AttributeEntry] = [:]
    private var instancedColors: [ObjectIdentifier: AttributeEntry] = [:]
    private var batched: [ObjectIdentifier: BatchedEntry] = [:]

    init(bufferUploader: BufferUploader) {
        self.bufferUploader = bufferUploader
    }

    var cachedCount: Int {
        instancedMatrices.count + instancedColors.count + batched.count
    }

    func instancedMeshData(_ mesh: InstancedMesh) throws -> InstancedMeshGPUData? {
        let matrixAttribute = mesh.instanceMatrix
        let matrixCapacity = matrixAttribute.array.length / 16
        let count = min(max(0, mesh.count), matrixCapacity)
        guard count > 0 else { return nil }
        let matrixBuffer = try instancedMatrixBuffer(matrixAttribute, capacity: matrixCapacity)
        var colorBuffer: MetalBufferHandle?
        if let colorAttribute = mesh.instanceColor, colorAttribute.itemSize >= 3 {
            colorBuffer = try instancedColorBuffer(colorAttribute, capacity: matrixCapacity)
        }
        return InstancedMeshGPUData(matrixBuffer: matrixBuffer, colorBuffer: colorBuffer, count: count)
    }

    func batchedMeshData(_ mesh: BatchedMesh) throws -> BatchedMeshGPUData? {
        let renderData = mesh.renderData
        guard let matrices = renderData.matrices, matrices.length > 0 else { return nil }
        let key = ObjectIdentifier(mesh)
        let signature = BatchedSignature(
            matrixVersion: renderData.matricesVersion,
            matrixLength: matrices.length,
            colorVersion: renderData.colorsVersion,
            colorLength: renderData.colors?.length ?? 0,
            hasColors: renderData.hasColors,
        )
        if let entry = batched[key], entry.signature == signature {
            return entry.data
        }
        let matrixBuffer = try bufferUploader.upload(matrices.toArray().map { Float($0) })
        var colorBuffer: MetalBufferHandle?
        if renderData.hasColors, let colors = renderData.colors, colors.length > 0 {
            colorBuffer = try bufferUploader.upload(colors.toArray().map { Float($0) })
        }
        let data = BatchedMeshGPUData(matrixBuffer: matrixBuffer, colorBuffer: colorBuffer)
        batched[key] = BatchedEntry(signature: signature, data: data)
        return data
    }

    func invalidateAll() {
        instancedMatrices.removeAll()
        instancedColors.removeAll()
        batched.removeAll()
    }

    private func instancedMatrixBuffer(
        _ attribute: InstancedBufferAttribute,
        capacity: Int,
    ) throws -> MetalBufferHandle {
        let key = ObjectIdentifier(attribute)
        let signature = AttributeSignature(
            object: key,
            version: attribute.version,
            length: attribute.array.length,
            capacity: capacity,
            itemSize: attribute.itemSize,
        )
        if let entry = instancedMatrices[key], entry.signature == signature {
            return entry.buffer
        }
        let values = attribute.array.toArray().map { Float($0) }
        let buffer = try bufferUploader.upload(values)
        instancedMatrices[key] = AttributeEntry(signature: signature, buffer: buffer)
        return buffer
    }

    private func instancedColorBuffer(
        _ attribute: InstancedBufferAttribute,
        capacity: Int,
    ) throws -> MetalBufferHandle {
        let key = ObjectIdentifier(attribute)
        let signature = AttributeSignature(
            object: key,
            version: attribute.version,
            length: attribute.array.length,
            capacity: capacity,
            itemSize: attribute.itemSize,
        )
        if let entry = instancedColors[key], entry.signature == signature {
            return entry.buffer
        }
        var values = [CGFloat](repeating: 1, count: capacity * 4)
        let available = min(capacity, attribute.count)
        for index in 0..<available {
            let base = index * 4
            values[base] = CGFloat(attribute.getX(index))
            values[base + 1] = CGFloat(attribute.getY(index))
            values[base + 2] = CGFloat(attribute.getZ(index))
        }
        let buffer = try bufferUploader.upload(values.map { Float($0) })
        instancedColors[key] = AttributeEntry(signature: signature, buffer: buffer)
        return buffer
    }
}
