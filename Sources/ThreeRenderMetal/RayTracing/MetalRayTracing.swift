import CoreGraphics
import Foundation
import Metal
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMath
import ThreeObjects

/// Errors raised while building or tracing Metal acceleration structures.
public enum MetalRayTracingError: Error, CustomStringConvertible, Sendable, Equatable {
    /// The Metal device does not support hardware ray tracing.
    case unsupportedDevice
    /// A command queue could not be created.
    case noCommandQueue
    /// The input geometry has no triangle positions.
    case emptyGeometry
    /// The scene contains no traceable mesh instances.
    case emptyScene
    /// Metal could not allocate an acceleration structure resource.
    case accelerationStructureCreation
    /// An acceleration structure or ray query command buffer failed.
    case commandBuffer
    /// No acceleration structure has been built yet.
    case notBuilt
    /// Ray sources failed to compile.
    case shaderCompilation(String)
    /// The ray tracing compute pipeline could not be created.
    case pipelineCreation
    /// A ray has a zero-length or non-finite direction.
    case invalidRay

    public var description: String {
        switch self {
        case .unsupportedDevice:
            return "the Metal device does not support ray tracing"
        case .noCommandQueue:
            return "could not create a Metal command queue"
        case .emptyGeometry:
            return "geometry has no triangle positions to trace"
        case .emptyScene:
            return "scene has no mesh instances to trace"
        case .accelerationStructureCreation:
            return "could not allocate a Metal acceleration structure"
        case .commandBuffer:
            return "Metal ray tracing command buffer failed"
        case .notBuilt:
            return "no acceleration structure has been built"
        case .shaderCompilation(let message):
            return "ray tracing shader compilation failed: \(message)"
        case .pipelineCreation:
            return "ray tracing compute pipeline creation failed"
        case .invalidRay:
            return "ray direction must be finite and non-zero"
        }
    }
}

/// A ray to trace against a `MetalRayTracingScene`.
@ThreeMemberwiseInit
public struct MetalRayTracingRay: Sendable, Equatable {
    /// The ray origin in world space.
    public var origin: Vector3
    /// The ray direction. It does not need to be normalized; distance is measured along it.
    public var direction: Vector3
    /// The maximum distance along the ray to test.
    @ThreeInit(default: 1.0e30)
    public var maxDistance: CGFloat
}

/// The intersection of a ray with the acceleration structure.
@ThreeMemberwiseInit
public struct MetalRayTracingHit: Sendable, Equatable {
    /// The distance along the ray direction.
    public let distance: CGFloat
    /// The triangle barycentric coordinates at the hit point.
    public let barycentricCoordinates: Vector2
    /// The primitive (triangle) index inside the hit geometry.
    public let primitiveIndex: Int
    /// The top-level instance index that was hit.
    public let instanceIndex: Int
    /// The geometry index inside that instance.
    public let geometryIndex: Int

    /// The raw hit buffer layout expected by `MetalRayTracingScene`.
    init?(distance: CGFloat, baryX: CGFloat, baryY: CGFloat, primitive: CGFloat, instance: CGFloat, geometry: CGFloat) {
        guard distance >= 0, distance.isFinite else { return nil }
        self.distance = CGFloat(distance)
        self.barycentricCoordinates = Vector2(CGFloat(baryX), CGFloat(baryY))
        self.primitiveIndex = Int(primitive)
        self.instanceIndex = Int(instance)
        self.geometryIndex = Int(geometry)
    }
}

/// An explicit bottom-level geometry and transform pair for acceleration structure builds.
@ThreeMemberwiseInit
public struct MetalRayTracingInstance: Sendable {
    /// The zero-based index of the bottom-level geometry.
    public var geometryIndex: Int
    /// The world transform applied to the bottom-level geometry.
    @ThreeInit(default: Matrix4())
    public var transform: Matrix4
    /// The 8-bit instance mask tested by rays.
    @ThreeInit(default: 0xFF)
    public var mask: UInt32
    /// Whether the instance is treated as opaque geometry.
    @ThreeInit(default: true)
    public var opaque: Bool
}

/// A Metal hardware ray tracing scene built from ThreeSwift scene geometry.
///
/// Building a scene creates bottom-level acceleration structures for each unique mesh geometry
/// and a top-level instance acceleration structure for the mesh and instanced-mesh transforms.
/// `trace(_:)` dispatches a compute kernel that uses `intersector<triangle_data, instancing>`
/// and returns asynchronous hit results. Requires a Metal device with ray tracing support.
///
/// ```js
/// // Three.js has no core WebGLRenderer acceleration-structure API; ray queries are a native
/// // Metal capability exposed by this package.
/// ```
///
/// ```swift
/// let tracing = try MetalRayTracingScene()
/// try tracing.build(from: scene)
/// let hit = try await tracing.trace(MetalRayTracingRay(
///     origin: Vector3(-5, 0, 0),
///     direction: Vector3(1, 0, 0)
/// ))
/// ```
@MainActor
public final class MetalRayTracingScene {
    private struct BottomLevel {
        let accelerationStructure: any MTLAccelerationStructure
        let vertexBuffer: any MTLBuffer
        let indexBuffer: any MTLBuffer
        let triangleCount: Int
    }

    private struct InstanceRecord {
        let mesh: Mesh?
        let geometry: BufferGeometry?
        let geometryIndex: Int
        let transform: Matrix4
    }

    /// The Metal device used for acceleration structure builds and ray queries.
    public let device: any MTLDevice

    /// The command queue used for acceleration structure builds and ray queries.
    public let commandQueue: any MTLCommandQueue

    /// Whether a top-level acceleration structure has been built.
    public var isBuilt: Bool { topLevelAccelerationStructure != nil }

    /// The number of top-level instances in the latest build.
    public private(set) var instanceCount = 0

    /// The number of unique bottom-level geometries in the latest build.
    public private(set) var geometryCount = 0

    /// The sum of triangles across all unique bottom-level geometries in the latest build.
    public private(set) var triangleCount = 0

    private var bottomLevels: [BottomLevel] = []
    private var instanceRecords: [InstanceRecord] = []
    private var topLevelAccelerationStructure: (any MTLAccelerationStructure)?
    private var rayPipeline: (any MTLComputePipelineState)?

    /// Creates a ray tracing context for a Metal device.
    ///
    /// - Parameters:
    ///   - device: The Metal device. Defaults to the system default device.
    ///   - commandQueue: An optional command queue owned by the caller.
    /// - Throws: `MetalRayTracingError.unsupportedDevice` when the device lacks ray tracing,
    ///   or `MetalRayTracingError.noCommandQueue` when a queue cannot be created.
    public init(
        device: (any MTLDevice)? = nil,
        commandQueue: (any MTLCommandQueue)? = nil,
    ) throws {
        guard let device = device ?? MTLCreateSystemDefaultDevice() else {
            throw MetalRayTracingError.unsupportedDevice
        }
        guard device.supportsRaytracing else {
            throw MetalRayTracingError.unsupportedDevice
        }
        let queue: any MTLCommandQueue
        if let commandQueue {
            queue = commandQueue
        } else if let created = device.makeCommandQueue() {
            queue = created
        } else {
            throw MetalRayTracingError.noCommandQueue
        }
        self.device = device
        self.commandQueue = queue
    }

    /// Creates a ray tracing context using a renderer's Metal device and command queue.
    public convenience init(renderer: MetalRenderer) throws {
        try self.init(device: renderer.device, commandQueue: renderer.commandQueue)
    }

    /// Builds acceleration structures for every `Mesh` and `InstancedMesh` in the scene.
    ///
    /// Updates world matrices before collecting instances. Unique geometries share bottom-level
    /// acceleration structures. Meshes with empty or non-triangle geometry are skipped.
    public func build(from scene: Scene) throws {
        scene.updateMatrixWorld()
        var geometryCache: [Int: Int] = [:]
        var newBottomLevels: [BottomLevel] = []
        var newRecords: [InstanceRecord] = []
        var totalTriangles = 0

        scene.traverse { object in
            guard let mesh = object as? Mesh else { return }
            let geometry = mesh.geometry
            let geometryID = geometry.id
            var geometryIndex = geometryCache[geometryID]
            if geometryIndex == nil {
                do {
                    guard let bottom = try self.makeBottomLevel(for: geometry) else { return }
                    let index = newBottomLevels.count
                    newBottomLevels.append(bottom)
                    totalTriangles += bottom.triangleCount
                    geometryCache[geometryID] = index
                    geometryIndex = index
                } catch {
                    return
                }
            }
            guard let geometryIndex else { return }
            if let instanced = mesh as? InstancedMesh {
                let count = max(0, instanced.count)
                for instance in 0..<count {
                    var local = Matrix4()
                    _ = instanced.getMatrixAt(instance, &local)
                    var world = Matrix4()
                    world.multiplyMatrices(mesh.matrixWorld, local)
                    newRecords.append(
                        InstanceRecord(
                            mesh: mesh,
                            geometry: geometry,
                            geometryIndex: geometryIndex,
                            transform: world,
                        )
                    )
                }
            } else if !(mesh is SkinnedMesh) {
                newRecords.append(
                    InstanceRecord(
                        mesh: mesh,
                        geometry: geometry,
                        geometryIndex: geometryIndex,
                        transform: mesh.matrixWorld.clone(),
                    )
                )
            }
        }

        guard !newRecords.isEmpty else {
            throw MetalRayTracingError.emptyScene
        }

        let tlas = try makeTopLevel(
            geometryCount: newBottomLevels.count,
            instances: newRecords.map { record in
                MetalRayTracingInstance(
                    geometryIndex: record.geometryIndex,
                    transform: record.transform,
                )
            },
            bottomLevels: newBottomLevels,
        )

        clearAccelerationStructures()
        bottomLevels = newBottomLevels
        instanceRecords = newRecords
        topLevelAccelerationStructure = tlas
        geometryCount = newBottomLevels.count
        instanceCount = newRecords.count
        triangleCount = totalTriangles
    }

    /// Builds a ray tracing scene from explicit bottom-level geometries and instance transforms.
    public func build(
        geometries: [BufferGeometry],
        instances: [MetalRayTracingInstance],
    ) throws {
        guard !instances.isEmpty else { throw MetalRayTracingError.emptyScene }
        var newBottomLevels: [BottomLevel] = []
        for geometry in geometries {
            guard let bottom = try makeBottomLevel(for: geometry) else {
                throw MetalRayTracingError.emptyGeometry
            }
            newBottomLevels.append(bottom)
        }
        guard !newBottomLevels.isEmpty else { throw MetalRayTracingError.emptyScene }
        let triangleTotal = newBottomLevels.reduce(0) { $0 + $1.triangleCount }
        let tlas = try makeTopLevel(
            geometryCount: newBottomLevels.count,
            instances: instances,
            bottomLevels: newBottomLevels,
        )
        clearAccelerationStructures()
        bottomLevels = newBottomLevels
        instanceRecords = instances.map { instance in
            InstanceRecord(
                mesh: nil,
                geometry: nil,
                geometryIndex: instance.geometryIndex,
                transform: instance.transform.clone(),
            )
        }
        topLevelAccelerationStructure = tlas
        geometryCount = newBottomLevels.count
        instanceCount = instances.count
        triangleCount = triangleTotal
    }

    /// Returns the mesh that produced the top-level instance at `index`, if available.
    public func mesh(atInstance index: Int) -> Mesh? {
        guard index >= 0, index < instanceRecords.count else { return nil }
        return instanceRecords[index].mesh
    }

    /// Returns the geometry that produced the top-level instance at `index`, if available.
    public func geometry(atInstance index: Int) -> BufferGeometry? {
        guard index >= 0, index < instanceRecords.count else { return nil }
        return instanceRecords[index].geometry
    }

    /// Traces a batch of rays and returns a hit result for each ray, or `nil` for misses.
    public func trace(_ rays: [MetalRayTracingRay]) async throws -> [MetalRayTracingHit?] {
        guard let topLevelAccelerationStructure else {
            throw MetalRayTracingError.notBuilt
        }
        guard !rays.isEmpty else { return [] }
        let pipeline = try rayTracingPipeline()
        var origins: [SIMD3<Float>] = []
        var directions: [SIMD3<Float>] = []
        var maxDistances: [Float] = []
        origins.reserveCapacity(rays.count)
        directions.reserveCapacity(rays.count)
        maxDistances.reserveCapacity(rays.count)
        for ray in rays {
            let direction = SIMD3<Float>(Float(ray.direction.x), Float(ray.direction.y), Float(ray.direction.z))
            let lengthSquared =
                direction.x * direction.x
                + direction.y * direction.y
                + direction.z * direction.z
            guard lengthSquared.isFinite, lengthSquared > 0 else {
                throw MetalRayTracingError.invalidRay
            }
            origins.append(SIMD3<Float>(Float(ray.origin.x), Float(ray.origin.y), Float(ray.origin.z)))
            directions.append(direction)
            maxDistances.append(Float(max(0, ray.maxDistance)))
        }
        let originBuffer = try makeBuffer(origins)
        let directionBuffer = try makeBuffer(directions)
        let maxDistanceBuffer = try makeBuffer(maxDistances)
        let resultCount = rays.count * 2
        guard
            let outputBuffer = device.makeBuffer(
                length: resultCount * MemoryLayout<SIMD4<Float>>.stride,
                options: .storageModeShared,
            )
        else {
            throw MetalRayTracingError.accelerationStructureCreation
        }
        memset(outputBuffer.contents(), 0, outputBuffer.length)

        guard let commandBuffer = commandQueue.makeCommandBuffer() else {
            throw MetalRayTracingError.commandBuffer
        }
        guard let encoder = commandBuffer.makeComputeCommandEncoder() else {
            throw MetalRayTracingError.commandBuffer
        }
        encoder.label = "ThreeSwift Ray Tracing"
        encoder.setComputePipelineState(pipeline)
        encoder.setBuffer(originBuffer, offset: 0, index: 0)
        encoder.setBuffer(directionBuffer, offset: 0, index: 1)
        encoder.setAccelerationStructure(topLevelAccelerationStructure, bufferIndex: 2)
        encoder.setBuffer(outputBuffer, offset: 0, index: 3)
        encoder.setBuffer(maxDistanceBuffer, offset: 0, index: 4)
        let threadsPerThreadgroup = MTLSize(
            width: min(pipeline.maxTotalThreadsPerThreadgroup, 64),
            height: 1,
            depth: 1,
        )
        encoder.dispatchThreads(
            MTLSize(width: rays.count, height: 1, depth: 1),
            threadsPerThreadgroup: threadsPerThreadgroup,
        )
        encoder.endEncoding()

        nonisolated(unsafe) let output = outputBuffer
        let count = rays.count
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            commandBuffer.addCompletedHandler { completed in
                guard completed.status == .completed else {
                    continuation.resume(throwing: MetalRayTracingError.commandBuffer)
                    return
                }
                continuation.resume()
            }
            commandBuffer.commit()
        }
        let words = output.contents().assumingMemoryBound(to: Float.self)
        var results: [MetalRayTracingHit?] = []
        results.reserveCapacity(count)
        let stride = MemoryLayout<SIMD4<Float>>.stride / MemoryLayout<Float>.stride
        for index in 0..<count {
            let base = index * stride * 2
            let distance = words[base]
            let baryX = words[base + 1]
            let baryY = words[base + 2]
            let primitive = words[base + 3]
            let instance = words[base + stride]
            let reportedGeometry = words[base + stride + 1]
            let instanceIndex = Int(instance)
            let geometryIndex: Int
            if instanceIndex >= 0, instanceIndex < instanceRecords.count {
                geometryIndex = instanceRecords[instanceIndex].geometryIndex
            } else {
                geometryIndex = Int(reportedGeometry)
            }
            guard distance >= 0, distance.isFinite else {
                results.append(nil)
                continue
            }
            results.append(
                MetalRayTracingHit(
                    distance: CGFloat(distance),
                    barycentricCoordinates: Vector2(CGFloat(baryX), CGFloat(baryY)),
                    primitiveIndex: Int(primitive),
                    instanceIndex: instanceIndex,
                    geometryIndex: geometryIndex,
                )
            )
        }
        return results
    }

    /// Traces a single ray and returns the closest hit, or `nil` when it misses.
    public func trace(_ ray: MetalRayTracingRay) async throws -> MetalRayTracingHit? {
        try await trace([ray]).first ?? nil
    }

    /// Releases acceleration structures and pipelines.
    public func dispose() {
        clearAccelerationStructures()
        rayPipeline = nil
    }

    private func clearAccelerationStructures() {
        topLevelAccelerationStructure = nil
        bottomLevels.removeAll()
        instanceRecords.removeAll()
        geometryCount = 0
        instanceCount = 0
        triangleCount = 0
    }

    private func makeBuffer<T>(_ values: [T]) throws -> any MTLBuffer {
        guard !values.isEmpty else {
            throw MetalRayTracingError.emptyGeometry
        }
        let length = values.count * MemoryLayout<T>.stride
        let buffer = values.withUnsafeBufferPointer { pointer -> (any MTLBuffer)? in
            guard let baseAddress = pointer.baseAddress else { return nil }
            return device.makeBuffer(bytes: baseAddress, length: length, options: .storageModeShared)
        }
        guard let buffer else {
            throw MetalRayTracingError.accelerationStructureCreation
        }
        return buffer
    }

    private func makeBottomLevel(for geometry: BufferGeometry) throws -> BottomLevel? {
        guard let position = geometry.getAttribute("position") else {
            return nil
        }
        let vertexCount = position.count
        guard vertexCount >= 3 else { return nil }
        var vertices: [SIMD3<Float>] = []
        vertices.reserveCapacity(vertexCount)
        for index in 0..<vertexCount {
            vertices.append(
                SIMD3<Float>(Float(position.getX(index)), Float(position.getY(index)), Float(position.getZ(index)))
            )
        }
        var indices: [UInt32] = []
        if let indexAttribute = geometry.index {
            let indexCount = indexAttribute.count
            indices.reserveCapacity(indexCount)
            for index in 0..<indexCount {
                let value = Int(indexAttribute.getX(index).rounded())
                guard value >= 0, value < vertexCount else { continue }
                indices.append(UInt32(value))
            }
        } else {
            indices.reserveCapacity(vertexCount)
            for index in 0..<vertexCount {
                indices.append(UInt32(index))
            }
        }
        let triangleCount = indices.count / 3
        if indices.count % 3 != 0 {
            indices.removeLast(indices.count % 3)
        }
        guard triangleCount > 0 else { return nil }
        let vertexBuffer = try makeBuffer(vertices)
        let indexBuffer = try makeBuffer(indices)
        let geometryDescriptor = MTLAccelerationStructureTriangleGeometryDescriptor()
        geometryDescriptor.vertexBuffer = vertexBuffer
        geometryDescriptor.vertexBufferOffset = 0
        geometryDescriptor.vertexFormat = .float3
        geometryDescriptor.vertexStride = MemoryLayout<SIMD3<Float>>.stride
        geometryDescriptor.indexBuffer = indexBuffer
        geometryDescriptor.indexBufferOffset = 0
        geometryDescriptor.indexType = .uint32
        geometryDescriptor.triangleCount = triangleCount
        geometryDescriptor.opaque = true
        let descriptor = MTLPrimitiveAccelerationStructureDescriptor()
        descriptor.geometryDescriptors = [geometryDescriptor]
        descriptor.usage = []
        let sizes = device.accelerationStructureSizes(descriptor: descriptor)
        guard
            let accelerationStructure = device.makeAccelerationStructure(
                size: sizes.accelerationStructureSize
            )
        else {
            throw MetalRayTracingError.accelerationStructureCreation
        }
        guard let commandBuffer = commandQueue.makeCommandBuffer() else {
            throw MetalRayTracingError.commandBuffer
        }
        guard let encoder = commandBuffer.makeAccelerationStructureCommandEncoder() else {
            throw MetalRayTracingError.commandBuffer
        }
        guard
            let scratch = device.makeBuffer(
                length: max(1, sizes.buildScratchBufferSize),
                options: .storageModePrivate,
            )
        else {
            throw MetalRayTracingError.accelerationStructureCreation
        }
        encoder.build(
            accelerationStructure: accelerationStructure,
            descriptor: descriptor,
            scratchBuffer: scratch,
            scratchBufferOffset: 0,
        )
        encoder.endEncoding()
        commandBuffer.commit()
        commandBuffer.waitUntilCompleted()
        guard commandBuffer.status == .completed else {
            throw MetalRayTracingError.commandBuffer
        }
        return BottomLevel(
            accelerationStructure: accelerationStructure,
            vertexBuffer: vertexBuffer,
            indexBuffer: indexBuffer,
            triangleCount: triangleCount,
        )
    }

    private func makeTopLevel(
        geometryCount: Int,
        instances: [MetalRayTracingInstance],
        bottomLevels: [BottomLevel],
    ) throws -> any MTLAccelerationStructure {
        let descriptor = MTLInstanceAccelerationStructureDescriptor()
        descriptor.instanceDescriptorBuffer = try makeInstanceDescriptorBuffer(instances)
        descriptor.instanceDescriptorBufferOffset = 0
        descriptor.instanceDescriptorStride = Self.instanceDescriptorStride
        descriptor.instanceCount = instances.count
        descriptor.instancedAccelerationStructures = bottomLevels.map(\.accelerationStructure)
        descriptor.usage = []
        let sizes = device.accelerationStructureSizes(descriptor: descriptor)
        guard
            let accelerationStructure = device.makeAccelerationStructure(
                size: sizes.accelerationStructureSize
            )
        else {
            throw MetalRayTracingError.accelerationStructureCreation
        }
        guard let commandBuffer = commandQueue.makeCommandBuffer() else {
            throw MetalRayTracingError.commandBuffer
        }
        guard let encoder = commandBuffer.makeAccelerationStructureCommandEncoder() else {
            throw MetalRayTracingError.commandBuffer
        }
        guard
            let scratch = device.makeBuffer(
                length: max(1, sizes.buildScratchBufferSize),
                options: .storageModePrivate,
            )
        else {
            throw MetalRayTracingError.accelerationStructureCreation
        }
        encoder.build(
            accelerationStructure: accelerationStructure,
            descriptor: descriptor,
            scratchBuffer: scratch,
            scratchBufferOffset: 0,
        )
        encoder.endEncoding()
        commandBuffer.commit()
        commandBuffer.waitUntilCompleted()
        guard commandBuffer.status == .completed else {
            throw MetalRayTracingError.commandBuffer
        }
        return accelerationStructure
    }

    private static let instanceDescriptorStride = 64

    private func makeInstanceDescriptorBuffer(_ instances: [MetalRayTracingInstance]) throws -> any MTLBuffer {
        var bytes = [UInt8](repeating: 0, count: instances.count * Self.instanceDescriptorStride)
        for (index, instance) in instances.enumerated() {
            let base = index * Self.instanceDescriptorStride
            let elements = instance.transform.elements
            var offset = base
            for column in 0..<4 {
                for row in 0..<3 {
                    let value = elements[column * 4 + row]
                    var bits = value.floatBitPattern.littleEndian
                    withUnsafeBytes(of: &bits) { raw in
                        for byte in 0..<4 {
                            bytes[offset + byte] = raw[byte]
                        }
                    }
                    offset += 4
                }
            }
            var options: UInt32 = instance.opaque ? (1 << 2) : (1 << 3)
            var mask = instance.mask
            var functionOffset: UInt32 = 0
            var geometryIndex = UInt32(instance.geometryIndex)
            withUnsafeBytes(of: &options) { raw in
                for byte in 0..<4 { bytes[offset + byte] = raw[byte] }
            }
            offset += 4
            withUnsafeBytes(of: &mask) { raw in
                for byte in 0..<4 { bytes[offset + byte] = raw[byte] }
            }
            offset += 4
            withUnsafeBytes(of: &functionOffset) { raw in
                for byte in 0..<4 { bytes[offset + byte] = raw[byte] }
            }
            offset += 4
            withUnsafeBytes(of: &geometryIndex) { raw in
                for byte in 0..<4 { bytes[offset + byte] = raw[byte] }
            }
        }
        guard
            let buffer = device.makeBuffer(
                bytes: bytes,
                length: bytes.count,
                options: .storageModeShared,
            )
        else {
            throw MetalRayTracingError.accelerationStructureCreation
        }
        return buffer
    }

    private func rayTracingPipeline() throws -> any MTLComputePipelineState {
        if let rayPipeline {
            return rayPipeline
        }
        let library: any MTLLibrary
        do {
            library = try device.makeLibrary(source: Self.rayKernelSource, options: nil)
        } catch {
            throw MetalRayTracingError.shaderCompilation(error.localizedDescription)
        }
        guard let function = library.makeFunction(name: "threeRayKernel") else {
            throw MetalRayTracingError.shaderCompilation("threeRayKernel was not found")
        }
        guard let pipeline = try? device.makeComputePipelineState(function: function) else {
            throw MetalRayTracingError.pipelineCreation
        }
        rayPipeline = pipeline
        return pipeline
    }

    private static let rayKernelSource = """
        #include <metal_stdlib>
        #include <metal_raytracing>
        using namespace metal;
        using namespace raytracing;

        kernel void threeRayKernel(
            device const float3* origins [[buffer(0)]],
            device const float3* directions [[buffer(1)]],
            instance_acceleration_structure accelerationStructure [[buffer(2)]],
            device float4* output [[buffer(3)]],
            device const float* maxDistances [[buffer(4)]],
            uint rayIndex [[thread_position_in_grid]]
        ) {
            ray queryRay(
                origins[rayIndex],
                directions[rayIndex],
                0.0f,
                maxDistances[rayIndex]
            );
            intersector<triangle_data, instancing> query;
            query.assume_geometry_type(geometry_type::triangle);
            auto result = query.intersect(queryRay, accelerationStructure, 0xFF);
            if (result.type == intersection_type::none) {
                output[rayIndex * 2] = float4(-1.0f, 0.0f, 0.0f, 0.0f);
                output[rayIndex * 2 + 1] = float4(0.0f);
                return;
            }
            output[rayIndex * 2] = float4(
                result.distance,
                result.triangle_barycentric_coord.x,
                result.triangle_barycentric_coord.y,
                float(result.primitive_id)
            );
            output[rayIndex * 2 + 1] = float4(
                float(result.instance_id),
                float(result.geometry_id),
                1.0f,
                1.0f
            );
        }
        """
}
