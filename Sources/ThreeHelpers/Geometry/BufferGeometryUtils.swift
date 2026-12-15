import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMath
import ThreeObjects

/// Utility functions for merging, copying, and modifying buffer geometries.
///
/// ```js
/// import * as BufferGeometryUtils from 'three/addons/utils/BufferGeometryUtils.js';
/// const merged = BufferGeometryUtils.mergeGeometries( [ geometryA, geometryB ] );
/// ```
///
/// ```swift
/// let merged = BufferGeometryUtils.mergeGeometries([geometryA, geometryB])
/// ```
@MainActor
public enum BufferGeometryUtils {
    private static func component(_ attribute: any GeometryAttribute, _ index: Int, _ component: Int) -> CGFloat {
        switch component {
        case 0: return attribute.getX(index)
        case 1: return attribute.getY(index)
        case 2: return attribute.getZ(index)
        default: return attribute.getW(index)
        }
    }

    private static func setComponent(
        _ attribute: any GeometryAttribute,
        _ index: Int,
        _ component: Int,
        _ value: CGFloat,
    ) {
        if let attribute = attribute as? BufferAttribute {
            attribute.setComponent(index, component, value)
        } else if let attribute = attribute as? InterleavedBufferAttribute {
            attribute.setComponent(index, component, value)
        }
    }

    private static func copyAttributeValues(
        from attribute: any GeometryAttribute,
        to result: any GeometryAttribute,
        count: Int,
        itemSize: Int,
    ) {
        for index in 0..<count {
            for componentIndex in 0..<itemSize {
                setComponent(result, index, componentIndex, component(attribute, index, componentIndex))
            }
        }
    }

    /// Merges a set of geometries into one geometry.
    public static func mergeGeometries(
        _ geometries: [BufferGeometry],
        useGroups: Bool = false,
    ) -> BufferGeometry? {
        guard let first = geometries.first else { return nil }
        let isIndexed = first.index != nil
        let attributesUsed = Set(first.attributes.keys)
        let morphAttributesUsed = Set(first.morphAttributes.keys)
        var attributes: [String: [any GeometryAttribute]] = [:]
        var morphAttributes: [String: [[any GeometryAttribute]]] = [:]
        let morphTargetsRelative = first.morphTargetsRelative
        let merged = BufferGeometry()
        merged.morphTargetsRelative = morphTargetsRelative
        var offset = 0

        for (geometryIndex, geometry) in geometries.enumerated() {
            var attributesCount = 0
            var morphAttributesCount = 0
            if isIndexed != (geometry.index != nil) {
                ThreeCore.error(
                    "THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index \(geometryIndex). All geometries must have compatible attributes; make sure index attribute exists among all geometries, or in none of them."
                )
                return nil
            }
            for (name, attribute) in geometry.attributes {
                guard attributesUsed.contains(name) else {
                    ThreeCore.error(
                        "THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index \(geometryIndex). All geometries must have compatible attributes; make sure \"\(name)\" attribute exists among all geometries, or in none of them."
                    )
                    return nil
                }
                attributes[name, default: []].append(attribute)
                attributesCount += 1
            }
            if attributesCount != attributesUsed.count {
                ThreeCore.error(
                    "THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index \(geometryIndex). Make sure all geometries have the same number of attributes."
                )
                return nil
            }
            if morphTargetsRelative != geometry.morphTargetsRelative {
                ThreeCore.error(
                    "THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index \(geometryIndex). .morphTargetsRelative must be consistent throughout all geometries."
                )
                return nil
            }
            for (name, morph) in geometry.morphAttributes {
                guard morphAttributesUsed.contains(name) else {
                    ThreeCore.error(
                        "THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index \(geometryIndex). .morphAttributes must be consistent throughout all geometries."
                    )
                    return nil
                }
                if morph.count != first.morphAttributes[name]?.count {
                    ThreeCore.error(
                        "THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index \(geometryIndex). All geometries must have the same number of morph targets for the \"\(name)\" morph attribute."
                    )
                    return nil
                }
                morphAttributes[name, default: []].append(morph)
                morphAttributesCount += 1
            }
            if morphAttributesCount != morphAttributesUsed.count {
                ThreeCore.error(
                    "THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index \(geometryIndex). Make sure all geometries have the same number of morph attributes."
                )
                return nil
            }
            if useGroups {
                let count: Int
                if isIndexed, let index = geometry.index {
                    count = index.count
                } else if let position = geometry.attributes["position"] {
                    count = position.count
                } else {
                    ThreeCore.error(
                        "THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index \(geometryIndex). The geometry must have either an index or a position attribute"
                    )
                    return nil
                }
                merged.addGroup(offset, count, geometryIndex)
                offset += count
            }
        }

        if isIndexed {
            var indexOffset = 0
            var mergedIndex: [Int] = []
            for geometry in geometries {
                if let index = geometry.index {
                    for j in 0..<index.count {
                        mergedIndex.append(Int(index.getX(j)) + indexOffset)
                    }
                }
                indexOffset += geometry.attributes["position"]?.count ?? 0
            }
            merged.setIndex(mergedIndex)
        }

        for name in attributes.keys.sorted() {
            guard let mergedAttribute = mergeAttributes(attributes[name] ?? []) else {
                ThreeCore.error(
                    "THREE.BufferGeometryUtils: .mergeGeometries() failed while trying to merge the \(name) attribute."
                )
                return nil
            }
            merged.setAttribute(name, mergedAttribute)
        }

        for name in morphAttributes.keys.sorted() {
            guard let lists = morphAttributes[name], let targetCount = lists.first?.count, targetCount > 0 else {
                continue
            }
            var mergedList: [any GeometryAttribute] = []
            for targetIndex in 0..<targetCount {
                let toMerge = lists.map { $0[targetIndex] }
                guard let mergedMorph = mergeAttributes(toMerge) else {
                    ThreeCore.error(
                        "THREE.BufferGeometryUtils: .mergeGeometries() failed while trying to merge the \(name) morphAttribute."
                    )
                    return nil
                }
                mergedList.append(mergedMorph)
            }
            merged.morphAttributes[name] = mergedList
        }
        return merged
    }

    /// Merges a set of compatible attributes into one attribute.
    public static func mergeAttributes(_ attributes: [any GeometryAttribute]) -> BufferAttribute? {
        guard let first = attributes.first else { return nil }
        let kind = first.array.kind
        let itemSize = first.itemSize
        let normalized = first.normalized
        var gpuType: TextureDataType?
        var arrayLength = 0
        for attribute in attributes {
            if attribute.array.kind != kind {
                ThreeCore.error(
                    "THREE.BufferGeometryUtils: .mergeAttributes() failed. BufferAttribute.array must be of consistent array types across matching attributes."
                )
                return nil
            }
            if attribute.itemSize != itemSize {
                ThreeCore.error(
                    "THREE.BufferGeometryUtils: .mergeAttributes() failed. BufferAttribute.itemSize must be consistent across matching attributes."
                )
                return nil
            }
            if attribute.normalized != normalized {
                ThreeCore.error(
                    "THREE.BufferGeometryUtils: .mergeAttributes() failed. BufferAttribute.normalized must be consistent across matching attributes."
                )
                return nil
            }
            let attributeGpuType = (attribute as? BufferAttribute)?.gpuType ?? FloatType
            if gpuType == nil {
                gpuType = attributeGpuType
            } else if gpuType != attributeGpuType {
                ThreeCore.error(
                    "THREE.BufferGeometryUtils: .mergeAttributes() failed. BufferAttribute.gpuType must be consistent across matching attributes."
                )
                return nil
            }
            arrayLength += attribute.count * itemSize
        }
        let result = BufferAttribute(TypedArray(kind: kind, length: arrayLength), itemSize, normalized)
        var offset = 0
        for attribute in attributes {
            let tupleOffset = offset / itemSize
            for index in 0..<attribute.count {
                for componentIndex in 0..<itemSize {
                    result.setComponent(
                        index + tupleOffset,
                        componentIndex,
                        component(attribute, index, componentIndex),
                    )
                }
            }
            offset += attribute.count * itemSize
        }
        if let gpuType {
            result.gpuType = gpuType
        }
        return result
    }

    /// Performs a deep clone of the given attribute.
    public static func deepCloneAttribute(_ attribute: any GeometryAttribute) -> BufferAttribute {
        if let attribute = attribute as? InterleavedBufferAttribute {
            return deinterleaveAttribute(attribute)
        }
        if let attribute = attribute as? InstancedBufferAttribute {
            let result = InstancedBufferAttribute(
                TypedArray(kind: attribute.array.kind, length: attribute.array.length),
                attribute.itemSize,
                attribute.normalized,
                attribute.meshPerAttribute,
            )
            result.copy(attribute)
            return result
        }
        if let attribute = attribute as? BufferAttribute {
            let result = BufferAttribute(
                TypedArray(kind: attribute.array.kind, length: attribute.array.length),
                attribute.itemSize,
                attribute.normalized,
            )
            result.copy(attribute)
            return result
        }
        return attribute.clone()
    }

    /// Interleaves a set of attributes that share one buffer.
    public static func interleaveAttributes(
        _ attributes: [any GeometryAttribute]
    ) -> [InterleavedBufferAttribute]? {
        guard let first = attributes.first else { return [] }
        let kind = first.array.kind
        var arrayLength = 0
        var stride = 0
        for attribute in attributes {
            if attribute.array.kind != kind {
                ThreeCore.error("AttributeBuffers of different types cannot be interleaved")
                return nil
            }
            arrayLength += attribute.array.length
            stride += attribute.itemSize
        }
        let interleavedBuffer = InterleavedBuffer(TypedArray(kind: kind, length: arrayLength), stride)
        var offset = 0
        var result: [InterleavedBufferAttribute] = []
        for attribute in attributes {
            let itemSize = attribute.itemSize
            let count = attribute.count
            let iba = InterleavedBufferAttribute(interleavedBuffer, itemSize, offset, attribute.normalized)
            result.append(iba)
            offset += itemSize
            for index in 0..<count {
                for componentIndex in 0..<itemSize {
                    iba.setComponent(index, componentIndex, component(attribute, index, componentIndex))
                }
            }
        }
        return result
    }

    /// Returns a new non-interleaved version of the given attribute.
    public static func deinterleaveAttribute(_ attribute: any GeometryAttribute) -> BufferAttribute {
        let count = attribute.count
        let itemSize = attribute.itemSize
        let normalized = attribute.normalized
        let array = TypedArray(kind: attribute.array.kind, length: count * itemSize)
        let result: BufferAttribute
        if let interleaved = attribute as? InterleavedBufferAttribute,
            let instancedBuffer = interleaved.data as? InstancedInterleavedBuffer
        {
            result = InstancedBufferAttribute(
                array,
                itemSize,
                normalized,
                instancedBuffer.meshPerAttribute,
            )
        } else {
            result = BufferAttribute(array, itemSize, normalized)
        }
        copyAttributeValues(from: attribute, to: result, count: count, itemSize: itemSize)
        result.name = attribute.name
        return result
    }

    /// Deinterleaves all attributes on the given geometry.
    public static func deinterleaveGeometry(_ geometry: BufferGeometry) {
        var cache: [ObjectIdentifier: BufferAttribute] = [:]
        for name in Array(geometry.attributes.keys) {
            guard let attribute = geometry.attributes[name] as? InterleavedBufferAttribute else { continue }
            let key = ObjectIdentifier(attribute)
            let deinterleaved = cache[key] ?? deinterleaveAttribute(attribute)
            cache[key] = deinterleaved
            geometry.attributes[name] = deinterleaved
        }
        for (name, morphList) in geometry.morphAttributes {
            var updated = morphList
            for index in 0..<updated.count {
                guard let attribute = updated[index] as? InterleavedBufferAttribute else { continue }
                let key = ObjectIdentifier(attribute)
                let deinterleaved = cache[key] ?? deinterleaveAttribute(attribute)
                cache[key] = deinterleaved
                updated[index] = deinterleaved
            }
            geometry.morphAttributes[name] = updated
        }
    }

    /// Returns the estimated number of bytes used by the geometry attributes.
    public static func estimateBytesUsed(_ geometry: BufferGeometry) -> Int {
        var memory = 0
        for attribute in geometry.attributes.values {
            let array = attribute.array
            let bytesPerElement = array.length > 0 ? array.byteLength / array.length : 0
            memory += attribute.count * attribute.itemSize * bytesPerElement
        }
        if let index = geometry.index {
            let array = index.array
            let bytesPerElement = array.length > 0 ? array.byteLength / array.length : 0
            memory += index.count * index.itemSize * bytesPerElement
        }
        return memory
    }

    /// Returns a new geometry with close vertices merged.
    public static func mergeVertices(_ geometry: BufferGeometry, tolerance: CGFloat = 1e-4) -> BufferGeometry {
        let tolerance = max(Double(tolerance), Double.ulpOfOne)
        var hashToIndex: [String: Int] = [:]
        let indices = geometry.index
        guard let positions = geometry.attributes["position"] else { return geometry.clone() }
        let vertexCount = indices?.count ?? positions.count
        var nextIndex = 0
        let attributeNames = Array(geometry.attributes.keys).sorted()
        var sourceIndices: [Int] = []
        var newIndices: [Int] = []
        let halfTolerance = tolerance * 0.5
        let exponent = log10(1 / tolerance)
        let hashMultiplier = pow(10, exponent)
        let hashAdditive = halfTolerance * hashMultiplier
        for i in 0..<vertexCount {
            let index = indices.map { Int($0.getX(i)) } ?? i
            var hash = ""
            for name in attributeNames {
                guard let attribute = geometry.attributes[name] else { continue }
                for k in 0..<attribute.itemSize {
                    let value = Double(component(attribute, index, k)) * hashMultiplier + hashAdditive
                    hash += "\(Int64(value.rounded(.towardZero))),"
                }
            }
            if let existing = hashToIndex[hash] {
                newIndices.append(existing)
            } else {
                sourceIndices.append(index)
                hashToIndex[hash] = nextIndex
                newIndices.append(nextIndex)
                nextIndex += 1
            }
        }
        let result = geometry.clone()
        for name in geometry.attributes.keys {
            if let attribute = geometry.attributes[name] {
                result.setAttribute(name, remapAttribute(attribute, sourceIndices))
            }
        }
        for (name, morphList) in geometry.morphAttributes {
            result.morphAttributes[name] = morphList.map { remapAttribute($0, sourceIndices) }
        }
        result.setIndex(newIndices)
        return result
    }

    /// Converts a triangle fan or strip geometry to a triangles draw mode.
    public static func toTrianglesDrawMode(_ geometry: BufferGeometry, drawMode: Int) -> BufferGeometry {
        if drawMode == TrianglesDrawMode {
            ThreeCore.warn("THREE.BufferGeometryUtils.toTrianglesDrawMode(): Geometry already defined as triangles.")
            return geometry
        }
        guard drawMode == TriangleFanDrawMode || drawMode == TriangleStripDrawMode else {
            ThreeCore.error("THREE.BufferGeometryUtils.toTrianglesDrawMode(): Unknown draw mode: \(drawMode)")
            return geometry
        }
        var index = geometry.index
        if index == nil {
            guard let position = geometry.attributes["position"] else {
                ThreeCore.error(
                    "THREE.BufferGeometryUtils.toTrianglesDrawMode(): Undefined position attribute. Processing not possible."
                )
                return geometry
            }
            geometry.setIndex(Array(0..<position.count))
            index = geometry.index
        }
        guard let index else { return geometry }
        let numberOfTriangles = index.count - 2
        var newIndices: [Int] = []
        if drawMode == TriangleFanDrawMode {
            if numberOfTriangles >= 1 {
                for i in 1...numberOfTriangles {
                    newIndices.append(Int(index.getX(0)))
                    newIndices.append(Int(index.getX(i)))
                    newIndices.append(Int(index.getX(i + 1)))
                }
            }
        } else if numberOfTriangles >= 1 {
            for i in 0..<numberOfTriangles {
                if i % 2 == 0 {
                    newIndices.append(Int(index.getX(i)))
                    newIndices.append(Int(index.getX(i + 1)))
                    newIndices.append(Int(index.getX(i + 2)))
                } else {
                    newIndices.append(Int(index.getX(i + 2)))
                    newIndices.append(Int(index.getX(i + 1)))
                    newIndices.append(Int(index.getX(i)))
                }
            }
        }
        if newIndices.count / 3 != numberOfTriangles {
            ThreeCore.error(
                "THREE.BufferGeometryUtils.toTrianglesDrawMode(): Unable to generate correct amount of triangles."
            )
        }
        geometry.setIndex(newIndices)
        geometry.clearGroups()
        return geometry
    }

    /// Computes morphed position and normal attributes for a mesh.
    public static func computeMorphedAttributes(
        _ object: Mesh
    ) -> (
        positionAttribute: (any GeometryAttribute)?,
        normalAttribute: (any GeometryAttribute)?,
        morphedPositionAttribute: BufferAttribute,
        morphedNormalAttribute: BufferAttribute
    ) {
        let geometry = object.geometry
        let index = geometry.index
        let positionAttribute = geometry.attributes["position"]
        let normalAttribute = geometry.attributes["normal"]
        let morphPosition = geometry.morphAttributes["position"]
        let morphNormal = geometry.morphAttributes["normal"]
        let morphTargetsRelative = geometry.morphTargetsRelative
        let skinnedMesh = object as? SkinnedMesh
        let positionCount = positionAttribute?.count ?? 0
        let normalCount = normalAttribute?.count ?? 0
        var modifiedPosition = [CGFloat](repeating: 0, count: positionCount * 3)
        var modifiedNormal = [CGFloat](repeating: 0, count: normalCount * 3)

        func calculate(
            _ attribute: (any GeometryAttribute)?,
            _ morphAttribute: [any GeometryAttribute]?,
            _ a: Int,
            _ b: Int,
            _ c: Int,
            _ target: inout [CGFloat],
        ) {
            guard let attribute else { return }
            var vA = Vector3(attribute.getX(a), attribute.getY(a), attribute.getZ(a))
            var vB = Vector3(attribute.getX(b), attribute.getY(b), attribute.getZ(b))
            var vC = Vector3(attribute.getX(c), attribute.getY(c), attribute.getZ(c))
            var morphA = Vector3()
            var morphB = Vector3()
            var morphC = Vector3()
            if let morphAttribute, let influences = object.morphTargetInfluences {
                for i in 0..<min(morphAttribute.count, influences.count) {
                    let influence = influences[i]
                    if influence == 0 { continue }
                    let morph = morphAttribute[i]
                    var tempA = Vector3(morph.getX(a), morph.getY(a), morph.getZ(a))
                    var tempB = Vector3(morph.getX(b), morph.getY(b), morph.getZ(b))
                    var tempC = Vector3(morph.getX(c), morph.getY(c), morph.getZ(c))
                    if morphTargetsRelative {
                        morphA.addScaledVector(tempA, influence)
                        morphB.addScaledVector(tempB, influence)
                        morphC.addScaledVector(tempC, influence)
                    } else {
                        tempA.sub(vA)
                        tempB.sub(vB)
                        tempC.sub(vC)
                        morphA.addScaledVector(tempA, influence)
                        morphB.addScaledVector(tempB, influence)
                        morphC.addScaledVector(tempC, influence)
                    }
                }
                vA.add(morphA)
                vB.add(morphB)
                vC.add(morphC)
            }
            if let skinnedMesh {
                skinnedMesh.applyBoneTransform(a, &vA)
                skinnedMesh.applyBoneTransform(b, &vB)
                skinnedMesh.applyBoneTransform(c, &vC)
            }
            target[a * 3] = vA.x
            target[a * 3 + 1] = vA.y
            target[a * 3 + 2] = vA.z
            target[b * 3] = vB.x
            target[b * 3 + 1] = vB.y
            target[b * 3 + 2] = vB.z
            target[c * 3] = vC.x
            target[c * 3 + 1] = vC.y
            target[c * 3 + 2] = vC.z
        }

        let useGroups = object.materialArray != nil
        let drawStart = geometry.drawRange.start
        let drawCount = geometry.drawRange.count.isFinite ? Int(geometry.drawRange.count) : Int.max
        if let index {
            if useGroups {
                for group in geometry.groups {
                    let start = max(group.start, drawStart)
                    let end = min(group.start + group.count, drawStart + drawCount)
                    var j = start
                    while j + 2 < end {
                        let a = Int(index.getX(j))
                        let b = Int(index.getX(j + 1))
                        let c = Int(index.getX(j + 2))
                        calculate(positionAttribute, morphPosition, a, b, c, &modifiedPosition)
                        calculate(normalAttribute, morphNormal, a, b, c, &modifiedNormal)
                        j += 3
                    }
                }
            } else {
                let start = drawStart
                let end = min(index.count, drawStart + drawCount)
                var i = start
                while i + 2 < end {
                    let a = Int(index.getX(i))
                    let b = Int(index.getX(i + 1))
                    let c = Int(index.getX(i + 2))
                    calculate(positionAttribute, morphPosition, a, b, c, &modifiedPosition)
                    calculate(normalAttribute, morphNormal, a, b, c, &modifiedNormal)
                    i += 3
                }
            }
        } else if useGroups {
            for group in geometry.groups {
                let start = max(group.start, drawStart)
                let end = min(group.start + group.count, drawStart + drawCount)
                var j = start
                while j + 2 < end {
                    calculate(positionAttribute, morphPosition, j, j + 1, j + 2, &modifiedPosition)
                    calculate(normalAttribute, morphNormal, j, j + 1, j + 2, &modifiedNormal)
                    j += 3
                }
            }
        } else {
            let start = max(0, drawStart)
            let end = min(positionCount, drawStart + drawCount)
            var i = start
            while i + 2 < end {
                calculate(positionAttribute, morphPosition, i, i + 1, i + 2, &modifiedPosition)
                calculate(normalAttribute, morphNormal, i, i + 1, i + 2, &modifiedNormal)
                i += 3
            }
        }

        return (
            positionAttribute,
            normalAttribute,
            Float32BufferAttribute(modifiedPosition, 3),
            Float32BufferAttribute(modifiedNormal, 3),
        )
    }

    /// Merges the geometry groups by material index.
    public static func mergeGroups(_ geometry: BufferGeometry) -> BufferGeometry {
        if geometry.groups.isEmpty {
            ThreeCore.warn("THREE.BufferGeometryUtils.mergeGroups(): No groups are defined. Nothing to merge.")
            return geometry
        }
        var groups = geometry.groups.sorted {
            if $0.materialIndex != $1.materialIndex {
                return $0.materialIndex < $1.materialIndex
            }
            return $0.start < $1.start
        }
        if geometry.index == nil {
            let positionCount = geometry.attributes["position"]?.count ?? 0
            var indices: [Int] = []
            var i = 0
            while i + 2 < positionCount {
                indices.append(contentsOf: [i, i + 1, i + 2])
                i += 3
            }
            geometry.setIndex(indices)
        }
        guard let index = geometry.index else { return geometry }
        var newIndices: [Int] = []
        for var group in groups {
            if CGFloat(group.count) == .infinity {
                group.count = index.count - group.start
            }
            let end = group.start + group.count
            var j = group.start
            while j < end && j < index.count {
                newIndices.append(Int(index.getX(j)))
                j += 1
            }
        }
        geometry.dispose()
        geometry.setIndex(newIndices)
        var start = 0
        for i in 0..<groups.count {
            groups[i].start = start
            start += groups[i].count
        }
        var merged: [GeometryGroup] = []
        if var current = groups.first {
            for i in 1..<groups.count {
                let group = groups[i]
                if current.materialIndex == group.materialIndex {
                    current.count += group.count
                } else {
                    merged.append(current)
                    current = group
                }
            }
            merged.append(current)
        }
        geometry.groups = merged
        return geometry
    }

    /// Creates smooth normals that preserve creases above the given angle.
    public static func toCreasedNormals(_ geometry: BufferGeometry, creaseAngle: CGFloat = .pi / 3) -> BufferGeometry {
        let resultGeometry = geometry.index != nil ? geometry.toNonIndexed() : geometry
        guard let posAttr = resultGeometry.attributes["position"] else { return resultGeometry }
        let vertexCount = posAttr.count
        var positions = [CGFloat](repeating: 0, count: vertexCount * 3)
        for i in 0..<vertexCount {
            positions[3 * i] = posAttr.getX(i)
            positions[3 * i + 1] = posAttr.getY(i)
            positions[3 * i + 2] = posAttr.getZ(i)
        }
        let creaseDot = cos(creaseAngle)
        let hashMultiplier: CGFloat = (1 + 1e-10) * 100
        let faceCount = vertexCount / 3
        var faceNormals = [CGFloat](repeating: 0, count: faceCount * 3)
        for face in 0..<faceCount {
            let f9 = 9 * face
            let ax = positions[f9]
            let ay = positions[f9 + 1]
            let az = positions[f9 + 2]
            let bx = positions[f9 + 3]
            let by = positions[f9 + 4]
            let bz = positions[f9 + 5]
            let cx = positions[f9 + 6]
            let cy = positions[f9 + 7]
            let cz = positions[f9 + 8]
            let v1x = cx - bx
            let v1y = cy - by
            let v1z = cz - bz
            let v2x = ax - bx
            let v2y = ay - by
            let v2z = az - bz
            let nx = v1y * v2z - v1z * v2y
            let ny = v1z * v2x - v1x * v2z
            let nz = v1x * v2y - v1y * v2x
            let length = sqrt(nx * nx + ny * ny + nz * nz)
            let invLength: CGFloat = 1 / (length == 0 ? 1 : length)
            faceNormals[3 * face] = nx * invLength
            faceNormals[3 * face + 1] = ny * invLength
            faceNormals[3 * face + 2] = nz * invLength
        }
        var vertexIds = [Int](repeating: 0, count: vertexCount)
        var uniquePositions: [(Int32, Int32, Int32)] = []
        var hashToId: [String: Int] = [:]
        for i in 0..<vertexCount {
            let i3 = 3 * i
            let qx = Int32((positions[i3] * hashMultiplier).rounded(.towardZero))
            let qy = Int32((positions[i3 + 1] * hashMultiplier).rounded(.towardZero))
            let qz = Int32((positions[i3 + 2] * hashMultiplier).rounded(.towardZero))
            let key = "\(qx),\(qy),\(qz)"
            if let id = hashToId[key] {
                vertexIds[i] = id
            } else {
                let id = uniquePositions.count
                uniquePositions.append((qx, qy, qz))
                hashToId[key] = id
                vertexIds[i] = id
            }
        }
        var buckets = [[Int]](repeating: [], count: uniquePositions.count)
        for face in 0..<faceCount {
            let f3 = 3 * face
            for n in 0..<3 {
                buckets[vertexIds[f3 + n]].append(face)
            }
        }
        var normalArray = [CGFloat](repeating: 0, count: vertexCount * 3)
        for face in 0..<faceCount {
            let f3 = 3 * face
            let nx = faceNormals[f3]
            let ny = faceNormals[f3 + 1]
            let nz = faceNormals[f3 + 2]
            for n in 0..<3 {
                let i = f3 + n
                let id = vertexIds[i]
                var sumX: CGFloat = 0
                var sumY: CGFloat = 0
                var sumZ: CGFloat = 0
                for other in buckets[id] {
                    let o3 = 3 * other
                    let ox = faceNormals[o3]
                    let oy = faceNormals[o3 + 1]
                    let oz = faceNormals[o3 + 2]
                    if nx * ox + ny * oy + nz * oz > creaseDot {
                        sumX += ox
                        sumY += oy
                        sumZ += oz
                    }
                }
                let length = sqrt(sumX * sumX + sumY * sumY + sumZ * sumZ)
                let invLength: CGFloat = 1 / (length == 0 ? 1 : length)
                normalArray[3 * i] = sumX * invLength
                normalArray[3 * i + 1] = sumY * invLength
                normalArray[3 * i + 2] = sumZ * invLength
            }
        }
        resultGeometry.setAttribute("normal", BufferAttribute(TypedArray(normalArray, kind: .float32), 3, false))
        return resultGeometry
    }

    /// Copies attribute entries in the order specified by source vertex indices.
    public static func remapAttribute(
        _ attribute: any GeometryAttribute,
        _ sourceIndices: [Int],
        _ buffers: inout [ObjectIdentifier: InterleavedBuffer],
    ) -> any GeometryAttribute {
        if let interleaved = attribute as? InterleavedBufferAttribute {
            let source = interleaved.data
            let key = ObjectIdentifier(source)
            let data: InterleavedBuffer
            if let cached = buffers[key] {
                data = cached
            } else {
                let stride = source.stride
                let array = TypedArray(kind: source.array.kind, length: sourceIndices.count * stride)
                for i in 0..<sourceIndices.count {
                    for j in 0..<stride {
                        array[i * stride + j] = source.array[sourceIndices[i] * stride + j]
                    }
                }
                if let instanced = source as? InstancedInterleavedBuffer {
                    data = InstancedInterleavedBuffer(array, stride, instanced.meshPerAttribute)
                } else {
                    data = InterleavedBuffer(array, stride)
                }
                data.setUsage(source.usage)
                buffers[key] = data
            }
            let result = InterleavedBufferAttribute(
                data,
                interleaved.itemSize,
                interleaved.offset,
                interleaved.normalized,
            )
            result.name = interleaved.name
            return result
        }
        let source = attribute
        let stride = source.itemSize
        let array = TypedArray(kind: source.array.kind, length: sourceIndices.count * stride)
        for i in 0..<sourceIndices.count {
            for j in 0..<stride {
                array[i * stride + j] = source.array[sourceIndices[i] * stride + j]
            }
        }
        let result: BufferAttribute
        if let instanced = source as? InstancedBufferAttribute {
            let copied = InstancedBufferAttribute(
                array,
                source.itemSize,
                source.normalized,
                instanced.meshPerAttribute,
            )
            copied.usage = instanced.usage
            result = copied
        } else if let bufferAttribute = source as? BufferAttribute {
            let copied = BufferAttribute(array, source.itemSize, source.normalized)
            copied.usage = bufferAttribute.usage
            result = copied
        } else {
            result = BufferAttribute(array, source.itemSize, source.normalized)
        }
        result.name = source.name
        if let gpuType = (source as? BufferAttribute)?.gpuType {
            result.gpuType = gpuType
        }
        return result
    }

    /// Copies attribute entries in the order specified by source vertex indices.
    public static func remapAttribute(
        _ attribute: any GeometryAttribute,
        _ sourceIndices: [Int],
    ) -> any GeometryAttribute {
        var buffers: [ObjectIdentifier: InterleavedBuffer] = [:]
        return remapAttribute(attribute, sourceIndices, &buffers)
    }

    /// Computes tangent attributes for a geometry with position, normal, and uv attributes.
    public static func computeMikkTSpaceTangents(
        _ geometry: BufferGeometry,
        negateSign: Bool = true,
    ) -> BufferGeometry {
        guard geometry.hasAttribute("position"),
            geometry.hasAttribute("normal"),
            geometry.hasAttribute("uv")
        else {
            ThreeCore.error(
                "THREE.BufferGeometryUtils: Tangents require \"position\", \"normal\", and \"uv\" attributes."
            )
            return geometry
        }
        let source = geometry.index != nil ? geometry.toNonIndexed() : geometry
        let positionAttr = source.attributes["position"]!
        let normalAttr = source.attributes["normal"]!
        let uvAttr = source.attributes["uv"]!
        let count = positionAttr.count
        var position: [CGFloat] = []
        var normal: [CGFloat] = []
        var uv: [CGFloat] = []
        position.reserveCapacity(count * 3)
        normal.reserveCapacity(count * 3)
        uv.reserveCapacity(count * 2)
        for i in 0..<count {
            position.append(positionAttr.getX(i))
            position.append(positionAttr.getY(i))
            position.append(positionAttr.getZ(i))
            normal.append(normalAttr.getX(i))
            normal.append(normalAttr.getY(i))
            normal.append(normalAttr.getZ(i))
            uv.append(uvAttr.getX(i))
            uv.append(uvAttr.getY(i))
        }
        var tangents: [CGFloat]
        do {
            tangents = try MikkTSpaceGenerator.generateTangents(position: position, normal: normal, texcoord: uv)
        } catch {
            ThreeCore.error("THREE.BufferGeometryUtils: Expected matching unindexed triangle attributes.")
            return geometry
        }
        if negateSign {
            var i = 3
            while i < tangents.count {
                tangents[i] *= -1
                i += 4
            }
        }
        let normalArray = normalAttr.array
        if normalAttr.normalized && (normalArray.kind == .int8 || normalArray.kind == .int16) {
            let quantized = TypedArray(kind: normalArray.kind, length: tangents.count)
            for i in 0..<tangents.count {
                quantized.setElement(at: i, MathUtils.normalize(tangents[i], normalArray.kind))
            }
            source.setAttribute("tangent", BufferAttribute(quantized, 4, true))
        } else {
            source.setAttribute("tangent", BufferAttribute(TypedArray(tangents, kind: .float32), 4))
        }
        if geometry !== source {
            geometry.copy(source)
        }
        return geometry
    }
}
