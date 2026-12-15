import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

/// Converts individual scene meshes into `BatchedMesh` or `InstancedMesh` instances.
///
/// ```js
/// const optimizer = new SceneOptimizer( scene );
/// optimizer.toBatchedMesh();
/// ```
///
/// ```swift
/// let optimizer = SceneOptimizer(scene)
/// optimizer.toBatchedMesh()
/// ```
@MainActor
public final class SceneOptimizer {
    /// Options for scene optimization.
    @ThreeMemberwiseInit
    public struct Options: Sendable {
        /// Whether to log optimization statistics.
        @ThreeInit(default: false)
        public var debug: Bool
    }

    /// The scene to optimize.
    public let scene: Scene

    /// Whether to log optimization statistics.
    public var debug: Bool

    private struct GeometryStats {
        let vertices: Int
        let indices: Int
    }

    private struct BatchGroup {
        var meshes: [Mesh] = []
        var geometryStats: [String: GeometryStats] = [:]
        var totalInstances = 0
        let materialProps: Material
    }

    private struct ModelAnalysis {
        let batchGroups: [BatchGroup]
        let singleGroups: [BatchGroup]
        let uniqueGeometries: Int
    }

    public init(_ scene: Scene, options: Options = Options()) {
        self.scene = scene
        self.debug = options.debug
    }

    private func elementByteSize(_ kind: MathUtils.TypedArrayKind) -> Int {
        switch kind {
        case .float32, .uint32, .int32:
            return 4
        case .float64:
            return 8
        case .uint16, .int16:
            return 2
        case .uint8, .uint8Clamped, .int8:
            return 1
        }
    }

    private func hashTypedArray(_ array: TypedArray) -> Int {
        guard array.length > 0 else { return 0 }
        var hash: Int32 = 0
        let elementSize = elementByteSize(array.kind)
        for index in 0..<array.length {
            let value = array[index]
            let bits: UInt64
            switch array.kind {
            case .float32:
                bits = UInt64(value.floatBitPattern)
            case .float64:
                bits = Double(value).bitPattern
            case .uint32:
                bits = UInt64(UInt32(truncatingIfNeeded: Int64(value)))
            case .uint16:
                bits = UInt64(UInt16(truncatingIfNeeded: Int64(value)))
            case .uint8:
                bits = UInt64(UInt8(truncatingIfNeeded: Int64(value)))
            case .uint8Clamped:
                bits = UInt64(UInt8(clamping: Int64(value)))
            case .int32:
                bits = UInt64(UInt32(truncatingIfNeeded: Int32(clamping: Int64(value))))
            case .int16:
                bits = UInt64(UInt16(truncatingIfNeeded: Int16(clamping: Int64(value))))
            case .int8:
                bits = UInt64(UInt8(truncatingIfNeeded: Int8(clamping: Int64(value))))
            }
            for shift in 0..<elementSize {
                let byte = Int32(UInt8(truncatingIfNeeded: bits >> UInt64(shift * 8)))
                hash = (hash &<< 5) &- hash &+ byte
            }
        }
        return Int(hash)
    }

    private func textureSignature(_ texture: Texture?) -> String {
        guard let texture else { return "0" }
        return
            "\(texture.uuid)_\(texture.offset.x)_\(texture.offset.y)_\(texture.repeat.x)_\(texture.repeat.y)_\(texture.rotation)"
    }

    private func materialColor(_ material: Material) -> Color? {
        if let material = material as? MeshBasicMaterial { return material.color }
        if let material = material as? MeshLambertMaterial { return material.color }
        if let material = material as? MeshPhongMaterial { return material.color }
        if let material = material as? MeshStandardMaterial { return material.color }
        if let material = material as? MeshToonMaterial { return material.color }
        if let material = material as? MeshMatcapMaterial { return material.color }
        if let material = material as? ShadowMaterial { return material.color }
        return nil
    }

    private func setMaterialColor(_ color: Color, on material: Material) {
        if let material = material as? MeshBasicMaterial {
            material.color = color
        } else if let material = material as? MeshLambertMaterial {
            material.color = color
        } else if let material = material as? MeshPhongMaterial {
            material.color = color
        } else if let material = material as? MeshStandardMaterial {
            material.color = color
        } else if let material = material as? MeshToonMaterial {
            material.color = color
        } else if let material = material as? MeshMatcapMaterial {
            material.color = color
        } else if let material = material as? ShadowMaterial {
            material.color = color
        }
    }

    private func materialMaps(_ material: Material) -> [Texture?] {
        if let material = material as? MeshBasicMaterial {
            return [
                material.map, material.alphaMap, material.aoMap, nil, nil, nil,
                material.envMap, material.lightMap, nil, nil, nil,
            ]
        }
        if let material = material as? MeshLambertMaterial {
            return [
                material.map, material.alphaMap, material.aoMap, material.bumpMap,
                material.displacementMap, material.emissiveMap, material.envMap,
                material.lightMap, nil, material.normalMap, nil,
            ]
        }
        if let material = material as? MeshPhongMaterial {
            return [
                material.map, material.alphaMap, material.aoMap, material.bumpMap,
                material.displacementMap, material.emissiveMap, material.envMap,
                material.lightMap, nil, material.normalMap, nil,
            ]
        }
        if let material = material as? MeshStandardMaterial {
            return [
                material.map, material.alphaMap, material.aoMap, material.bumpMap,
                material.displacementMap, material.emissiveMap, material.envMap,
                material.lightMap, material.metalnessMap, material.normalMap,
                material.roughnessMap,
            ]
        }
        if let material = material as? MeshToonMaterial {
            return [
                material.map, material.alphaMap, material.aoMap, material.bumpMap,
                material.displacementMap, material.emissiveMap, nil,
                material.lightMap, nil, material.normalMap, nil,
            ]
        }
        if let material = material as? MeshMatcapMaterial {
            return [
                material.map, material.alphaMap, nil, material.bumpMap,
                material.displacementMap, nil, nil, nil, nil, material.normalMap, nil,
            ]
        }
        if let material = material as? MeshDepthMaterial {
            return [
                material.map, material.alphaMap, nil, nil, material.displacementMap,
                nil, nil, nil, nil, nil, nil,
            ]
        }
        if let material = material as? MeshDistanceMaterial {
            return [
                material.map, material.alphaMap, nil, nil, material.displacementMap,
                nil, nil, nil, nil, nil, nil,
            ]
        }
        if let material = material as? MeshNormalMaterial {
            return [
                nil, nil, nil, material.bumpMap, material.displacementMap,
                nil, nil, nil, nil, material.normalMap, nil,
            ]
        }
        return [nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil]
    }

    private func wireframeValue(_ material: Material) -> String {
        if let material = material as? MeshBasicMaterial { return "\(material.wireframe)" }
        if let material = material as? MeshDepthMaterial { return "\(material.wireframe)" }
        if let material = material as? MeshLambertMaterial { return "\(material.wireframe)" }
        if let material = material as? MeshMatcapMaterial { return "\(material.wireframe)" }
        if let material = material as? MeshNormalMaterial { return "\(material.wireframe)" }
        if let material = material as? MeshPhongMaterial { return "\(material.wireframe)" }
        if let material = material as? MeshStandardMaterial { return "\(material.wireframe)" }
        if let material = material as? MeshToonMaterial { return "\(material.wireframe)" }
        return "0"
    }

    private func flatShadingValue(_ material: Material) -> String {
        if let material = material as? MeshLambertMaterial { return "\(material.flatShading)" }
        if let material = material as? MeshMatcapMaterial { return "\(material.flatShading)" }
        if let material = material as? MeshNormalMaterial { return "\(material.flatShading)" }
        if let material = material as? MeshPhongMaterial { return "\(material.flatShading)" }
        if let material = material as? MeshStandardMaterial { return "\(material.flatShading)" }
        return "0"
    }

    private func standardValue(
        _ material: Material,
        _ keyPath: KeyPath<MeshStandardMaterial, CGFloat>,
    ) -> String {
        guard let material = material as? MeshStandardMaterial else { return "0" }
        return "\(material[keyPath: keyPath])"
    }

    private func physicalValue(
        _ material: Material,
        _ keyPath: KeyPath<MeshPhysicalMaterial, CGFloat>,
    ) -> String {
        guard let material = material as? MeshPhysicalMaterial else { return "0" }
        return "\(material[keyPath: keyPath])"
    }

    private func reflectivityValue(_ material: Material) -> String {
        if let material = material as? MeshBasicMaterial { return "\(material.reflectivity)" }
        if let material = material as? MeshLambertMaterial { return "\(material.reflectivity)" }
        if let material = material as? MeshPhongMaterial { return "\(material.reflectivity)" }
        if let material = material as? MeshPhysicalMaterial { return "\(material.reflectivity)" }
        return "0"
    }

    private func emissiveHash(_ material: Material) -> String {
        if let material = material as? MeshLambertMaterial { return material.emissive.getHexString() }
        if let material = material as? MeshPhongMaterial { return material.emissive.getHexString() }
        if let material = material as? MeshStandardMaterial { return material.emissive.getHexString() }
        if let material = material as? MeshToonMaterial { return material.emissive.getHexString() }
        return "0"
    }

    private func attenuationColorHash(_ material: Material) -> String {
        if let material = material as? MeshPhysicalMaterial {
            return material.attenuationColor.getHexString()
        }
        return "0"
    }

    private func sheenColorHash(_ material: Material) -> String {
        if let material = material as? MeshPhysicalMaterial {
            return material.sheenColor.getHexString()
        }
        return "0"
    }

    private func materialPropertiesHash(_ material: Material) -> String {
        let mapHash = materialMaps(material).map { textureSignature($0) }.joined(separator: "|")
        let physicalProps = [
            "\(material.transparent)",
            "\(material.opacity)",
            "\(material.alphaTest)",
            "\(material.alphaToCoverage)",
            "\(material.side.rawValue)",
            "\(material.vertexColors)",
            "\(material.visible)",
            "\(material.blending.rawValue)",
            wireframeValue(material),
            flatShadingValue(material),
            "\(material.premultipliedAlpha)",
            "\(material.dithering)",
            "\(material.toneMapped)",
            "\(material.depthTest)",
            "\(material.depthWrite)",
            standardValue(material, \.metalness),
            standardValue(material, \.roughness),
            physicalValue(material, \.clearcoat),
            physicalValue(material, \.clearcoatRoughness),
            physicalValue(material, \.sheen),
            physicalValue(material, \.sheenRoughness),
            physicalValue(material, \.transmission),
            physicalValue(material, \.thickness),
            physicalValue(material, \.attenuationDistance),
            physicalValue(material, \.ior),
            physicalValue(material, \.iridescence),
            physicalValue(material, \.iridescenceIOR),
            physicalValue(material, \.iridescenceThicknessMinimum),
            physicalValue(material, \.iridescenceThicknessMaximum),
            reflectivityValue(material),
        ].joined(separator: "|")
        return [
            material.type,
            physicalProps,
            mapHash,
            emissiveHash(material),
            attenuationColorHash(material),
            sheenColorHash(material),
        ].joined(separator: "_")
    }

    private func attributesSignature(_ geometry: BufferGeometry) -> String {
        geometry.attributes.keys.sorted().map { name in
            let attribute = geometry.attributes[name]
            return "\(name)_\(attribute?.itemSize ?? 0)_\(attribute?.normalized ?? false)"
        }.joined(separator: "|")
    }

    private func geometryHash(_ geometry: BufferGeometry) -> String {
        let indexHash: String
        if let index = geometry.index {
            indexHash = "\(hashTypedArray(index.array))"
        } else {
            indexHash = "noIndex"
        }
        let position = geometry.attributes["position"] as? BufferAttribute
        let positionHash = position.map { hashTypedArray($0.array) } ?? 0
        return "\(indexHash)_\(positionHash)_\(attributesSignature(geometry))"
    }

    private func analyzeModel(groupByGeometry: Bool) -> ModelAnalysis {
        var batchGroups: [String: BatchGroup] = [:]
        var batchOrder: [String] = []
        var singleGroups: [String: BatchGroup] = [:]
        var singleOrder: [String] = []
        var uniqueGeometries = Set<String>()
        scene.updateMatrixWorld(true)
        scene.traverse { node in
            guard let mesh = node as? Mesh else { return }
            if groupByGeometry,
                node is InstancedMesh || node is SkinnedMesh || node is BatchedMesh
            {
                return
            }
            let materialProps = self.materialPropertiesHash(mesh.material)
            let signature = self.attributesSignature(mesh.geometry)
            let geometryHash = self.geometryHash(mesh.geometry)
            let batchKey =
                groupByGeometry
                ? "\(materialProps)_\(geometryHash)"
                : "\(materialProps)_\(signature)"
            uniqueGeometries.insert(geometryHash)
            if batchGroups[batchKey] == nil {
                batchGroups[batchKey] = BatchGroup(materialProps: mesh.material.clone())
                batchOrder.append(batchKey)
            }
            var group = batchGroups[batchKey]!
            group.meshes.append(mesh)
            group.totalInstances += 1
            if group.geometryStats[geometryHash] == nil {
                let vertices = mesh.geometry.attributes["position"]?.count ?? 0
                let indices = mesh.geometry.index?.count ?? 0
                group.geometryStats[geometryHash] = GeometryStats(vertices: vertices, indices: indices)
            }
            batchGroups[batchKey] = group
        }
        for key in batchOrder where batchGroups[key]?.totalInstances == 1 {
            if let group = batchGroups.removeValue(forKey: key) {
                singleGroups[key] = group
                singleOrder.append(key)
            }
        }
        let orderedBatchGroups = batchOrder.compactMap { batchGroups[$0] }
        let orderedSingleGroups = singleOrder.compactMap { singleGroups[$0] }
        return ModelAnalysis(
            batchGroups: orderedBatchGroups,
            singleGroups: orderedSingleGroups,
            uniqueGeometries: uniqueGeometries.count,
        )
    }

    private func createBatchedMeshes(_ batchGroups: [BatchGroup]) -> [Mesh] {
        var meshesToRemove: [Mesh] = []
        for group in batchGroups {
            let maxGeometries = group.totalInstances
            let maxVertices = group.geometryStats.values.reduce(0) { $0 + $1.vertices }
            let maxIndices = group.geometryStats.values.reduce(0) { $0 + $1.indices }
            let batchedMaterial = group.materialProps.clone()
            if materialColor(batchedMaterial) != nil {
                setMaterialColor(Color(1, 1, 1), on: batchedMaterial)
            }
            let batchedMesh = BatchedMesh(maxGeometries, maxVertices, maxIndices, batchedMaterial)
            let referenceMesh = group.meshes[0]
            batchedMesh.name = "\(referenceMesh.name)_batch"
            var geometryIds: [String: Int] = [:]
            var inverseParentMatrix = Matrix4()
            if let parent = referenceMesh.parent {
                parent.updateWorldMatrix(true, false)
                inverseParentMatrix.copy(parent.matrixWorld)
                inverseParentMatrix.invert()
            }
            for mesh in group.meshes {
                let hash = geometryHash(mesh.geometry)
                if geometryIds[hash] == nil {
                    geometryIds[hash] = try? batchedMesh.addGeometry(mesh.geometry)
                }
                guard let geometryId = geometryIds[hash],
                    let instanceId = try? batchedMesh.addInstance(geometryId)
                else { continue }
                var localMatrix = Matrix4()
                mesh.updateWorldMatrix(true, false)
                localMatrix.copy(mesh.matrixWorld)
                if referenceMesh.parent != nil {
                    localMatrix.premultiply(inverseParentMatrix)
                }
                _ = try? batchedMesh.setMatrixAt(instanceId, localMatrix)
                if let color = materialColor(mesh.material) {
                    _ = try? batchedMesh.setColorAt(instanceId, color)
                }
                meshesToRemove.append(mesh)
            }
            if let parent = referenceMesh.parent {
                parent.add(batchedMesh)
            }
        }
        return meshesToRemove
    }

    private func createInstancedMeshes(_ batchGroups: [BatchGroup]) -> [Mesh] {
        var meshesToRemove: [Mesh] = []
        for group in batchGroups {
            guard let referenceMesh = group.meshes.first else { continue }
            let instancedMaterial = group.materialProps.clone()
            if materialColor(instancedMaterial) != nil {
                setMaterialColor(Color(1, 1, 1), on: instancedMaterial)
            }
            let instancedMesh = InstancedMesh(
                referenceMesh.geometry,
                instancedMaterial,
                group.meshes.count,
            )
            instancedMesh.name = "\(referenceMesh.name)_instanced"
            var inverseParentMatrix = Matrix4()
            if let parent = referenceMesh.parent {
                parent.updateWorldMatrix(true, false)
                inverseParentMatrix.copy(parent.matrixWorld)
                inverseParentMatrix.invert()
            }
            for (instanceId, mesh) in group.meshes.enumerated() {
                var localMatrix = Matrix4()
                mesh.updateWorldMatrix(true, false)
                localMatrix.copy(mesh.matrixWorld)
                if referenceMesh.parent != nil {
                    localMatrix.premultiply(inverseParentMatrix)
                }
                instancedMesh.setMatrixAt(instanceId, localMatrix)
                if let color = materialColor(mesh.material) {
                    instancedMesh.setColorAt(instanceId, color)
                }
                meshesToRemove.append(mesh)
            }
            instancedMesh.instanceMatrix.needsUpdate = true
            if let parent = referenceMesh.parent {
                parent.add(instancedMesh)
            }
        }
        return meshesToRemove
    }

    /// Removes empty `Group` and `Object3D` descendants.
    public func removeEmptyNodes(_ object: Object3D) {
        for child in object.children {
            removeEmptyNodes(child)
            if (child is Group || type(of: child) == Object3D.self) && child.children.isEmpty {
                object.remove(child)
            }
        }
    }

    /// Removes meshes from the scene and disposes their geometries and materials.
    public func disposeMeshes(_ meshesToRemove: [Mesh]) {
        disposeMeshes(meshesToRemove, keepingGeometries: [], keepingMaterials: [])
    }

    private func disposeMeshes(
        _ meshesToRemove: [Mesh],
        keepingGeometries: Set<ObjectIdentifier>,
        keepingMaterials: Set<ObjectIdentifier>,
    ) {
        for mesh in meshesToRemove {
            mesh.parent?.remove(mesh)
            if !keepingGeometries.contains(ObjectIdentifier(mesh.geometry)) {
                mesh.geometry.dispose()
            }
            if let materialArray = mesh.materialArray {
                for material in materialArray where !keepingMaterials.contains(ObjectIdentifier(material)) {
                    material.dispose()
                }
            } else if !keepingMaterials.contains(ObjectIdentifier(mesh.material)) {
                mesh.material.dispose()
            }
        }
    }

    private func logDebugInfo(
        originalMeshes: Int,
        optimizedMeshes: Int,
        singleMeshes: Int,
        optimizedLabel: String,
        optimizedType: String,
    ) {
        let totalFinal = optimizedMeshes + singleMeshes
        let ratio = originalMeshes > 0 ? CGFloat(totalFinal) / CGFloat(originalMeshes) : 1
        let reduction = String(format: "%.1f", (1 - ratio) * 100)
        print("Scene Optimization Results")
        print("Original meshes: \(originalMeshes)")
        print("\(optimizedLabel): \(optimizedMeshes) \(optimizedType)")
        print("Single meshes: \(singleMeshes) Mesh")
        print("Total draw calls: \(totalFinal)")
        print("Reduction Ratio: \(reduction)% fewer draw calls")
    }

    /// Batches compatible scene meshes into `BatchedMesh` instances.
    @discardableResult
    public func toBatchedMesh() -> Scene {
        let analysis = analyzeModel(groupByGeometry: false)
        let meshesToRemove = createBatchedMeshes(analysis.batchGroups)
        disposeMeshes(meshesToRemove)
        removeEmptyNodes(scene)
        if debug {
            logDebugInfo(
                originalMeshes: meshesToRemove.count + analysis.singleGroups.count,
                optimizedMeshes: analysis.batchGroups.count,
                singleMeshes: analysis.singleGroups.count,
                optimizedLabel: "Batched into",
                optimizedType: "BatchedMesh",
            )
        }
        return scene
    }

    /// Performs auto-instancing by grouping meshes that share geometry and material.
    ///
    /// The method adds an `InstancedMesh` for each compatible group, writes the
    /// world transform and color of each mesh as an instance value, and removes
    /// the original meshes.
    ///
    /// - Returns: The optimized scene.
    @discardableResult
    public func toInstancingMesh() throws -> Scene {
        let analysis = analyzeModel(groupByGeometry: true)
        let meshesToRemove = createInstancedMeshes(analysis.batchGroups)
        let removedIDs = Set(meshesToRemove.map { ObjectIdentifier($0) })
        var keptGeometries = Set<ObjectIdentifier>()
        var keptMaterials = Set<ObjectIdentifier>()
        scene.traverse { node in
            guard let mesh = node as? Mesh, !removedIDs.contains(ObjectIdentifier(mesh)) else { return }
            keptGeometries.insert(ObjectIdentifier(mesh.geometry))
            if let materialArray = mesh.materialArray {
                for material in materialArray {
                    keptMaterials.insert(ObjectIdentifier(material))
                }
            } else {
                keptMaterials.insert(ObjectIdentifier(mesh.material))
            }
        }
        disposeMeshes(
            meshesToRemove,
            keepingGeometries: keptGeometries,
            keepingMaterials: keptMaterials,
        )
        removeEmptyNodes(scene)
        if debug {
            logDebugInfo(
                originalMeshes: meshesToRemove.count + analysis.singleGroups.count,
                optimizedMeshes: analysis.batchGroups.count,
                singleMeshes: analysis.singleGroups.count,
                optimizedLabel: "Instanced into",
                optimizedType: "InstancedMesh",
            )
        }
        return scene
    }
}

/// Errors produced by `SceneOptimizer`.
public enum SceneOptimizerError: Error, LocalizedError, Sendable {
    /// The requested optimization mode is not implemented.
    case notImplemented(String)

    public var errorDescription: String? {
        switch self {
        case .notImplemented(let message): return "THREE.SceneOptimizer: \(message)"
        }
    }
}
