import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// Utilities for merging LDraw models by material.
///
/// ```js
/// const merged = LDrawUtils.mergeObject( model );
/// scene.add( merged );
/// ```
///
/// ```swift
/// let merged = LDrawUtils.mergeObject(model)
/// scene.add(merged)
/// ```
@MainActor
public enum LDrawUtils {
    private struct Bucket {
        let material: Material
        var geometries: [BufferGeometry]
    }

    /// Merges meshes and line segments by material and returns a new group.
    public static func mergeObject(_ object: Object3D) -> Group {
        var meshBuckets: [String: Bucket] = [:]
        var lineBuckets: [String: Bucket] = [:]
        var conditionalBuckets: [String: Bucket] = [:]
        object.updateMatrixWorld(true)
        object.traverse { child in
            let isMesh = child is Mesh
            let isLine = child is LineSegments
            guard isMesh || isLine,
                let geometrySource = (child as? Mesh)?.geometry
                    ?? (child as? LineSegments)?.geometry
            else { return }
            let elementSize = isMesh ? 3 : 2
            let geometry = geometrySource.clone()
            let matrix = child.matrixWorld
            if matrix.determinant() < 0 {
                permuteAttribute(geometry.getAttribute("position") as? BufferAttribute, elementSize: elementSize)
                permuteAttribute(geometry.getAttribute("normal") as? BufferAttribute, elementSize: elementSize)
            }
            geometry.applyMatrix4(matrix)
            let conditional = child.userData["isConditionalLine"] as? Bool ?? false
            if conditional {
                transformAttribute(geometry.getAttribute("control0") as? BufferAttribute, matrix: matrix)
                transformAttribute(geometry.getAttribute("control1") as? BufferAttribute, matrix: matrix)
                if let direction = geometry.getAttribute("direction") as? BufferAttribute {
                    var normalMatrix = Matrix3()
                    normalMatrix.getNormalMatrix(matrix)
                    for index in 0..<direction.count {
                        var vector = Vector3(direction.getX(index), direction.getY(index), direction.getZ(index))
                        vector.applyMatrix3(normalMatrix)
                        direction.setXYZ(index, vector.x, vector.y, vector.z)
                    }
                }
            }
            let material = (child as? Mesh)?.material ?? (child as? LineSegments)?.material ?? MeshBasicMaterial()
            if let mesh = child as? Mesh, let materials = mesh.materialArray, !materials.isEmpty {
                for group in geometry.groups {
                    let index = max(0, min(group.materialIndex, materials.count - 1))
                    let selected = materials[index]
                    let extracted = extractGroup(
                        geometry,
                        group: group,
                        elementSize: elementSize,
                        conditional: conditional,
                    )
                    if isMesh {
                        add(extracted, material: selected, to: &meshBuckets)
                    } else if conditional {
                        add(extracted, material: selected, to: &conditionalBuckets)
                    } else {
                        add(extracted, material: selected, to: &lineBuckets)
                    }
                }
            } else {
                if isMesh {
                    add(geometry, material: material, to: &meshBuckets)
                } else if conditional {
                    add(geometry, material: material, to: &conditionalBuckets)
                } else {
                    add(geometry, material: material, to: &lineBuckets)
                }
            }
        }
        let merged = Group()
        for bucket in meshBuckets.values {
            if let mergedGeometry = mergeGeometries(bucket.geometries) {
                merged.add(Mesh(mergedGeometry, bucket.material))
            }
        }
        for bucket in lineBuckets.values {
            if let mergedGeometry = mergeGeometries(bucket.geometries) {
                merged.add(LineSegments(mergedGeometry, bucket.material))
            }
        }
        for bucket in conditionalBuckets.values {
            if let mergedGeometry = mergeGeometries(bucket.geometries) {
                let lines = LineSegments(mergedGeometry, bucket.material)
                lines.userData["isConditionalLine"] = true
                merged.add(lines)
            }
        }
        merged.userData["constructionStep"] = 0
        merged.userData["numConstructionSteps"] = 1
        return merged
    }

    private static func add(_ geometry: BufferGeometry, material: Material, to buckets: inout [String: Bucket]) {
        let key = material.uuid
        if var bucket = buckets[key] {
            bucket.geometries.append(geometry)
            buckets[key] = bucket
        } else {
            buckets[key] = Bucket(material: material, geometries: [geometry])
        }
    }

    private static func permuteAttribute(_ attribute: BufferAttribute?, elementSize: Int) {
        guard let attribute else { return }
        for index in stride(from: 0, to: attribute.count - elementSize, by: elementSize * 2) {
            for component in 0..<min(3, attribute.itemSize) {
                let first = attribute.getComponent(index, component)
                let second = attribute.getComponent(index + elementSize, component)
                attribute.setComponent(index, component, second)
                attribute.setComponent(index + elementSize, component, first)
            }
        }
    }

    private static func transformAttribute(_ attribute: BufferAttribute?, matrix: Matrix4) {
        guard let attribute else { return }
        for index in 0..<attribute.count {
            var vector = Vector3(attribute.getX(index), attribute.getY(index), attribute.getZ(index))
            vector.applyMatrix4(matrix)
            attribute.setXYZ(index, vector.x, vector.y, vector.z)
        }
    }

    private static func extractGroup(
        _ geometry: BufferGeometry,
        group: GeometryGroup,
        elementSize: Int,
        conditional: Bool,
    ) -> BufferGeometry {
        let result = BufferGeometry()
        let usableCount = max(0, group.count)
        for name in ["position", "normal", "control0", "control1", "direction"] {
            guard let source = geometry.getAttribute(name) as? BufferAttribute else { continue }
            if name == "normal" && elementSize != 3 { continue }
            if conditional == false && (name == "control0" || name == "control1" || name == "direction") { continue }
            let start = group.start
            let end = min(source.count, start + usableCount)
            guard start >= 0, start < end else { continue }
            var values: [CGFloat] = []
            values.reserveCapacity((end - start) * source.itemSize)
            for index in start..<end {
                for component in 0..<source.itemSize {
                    values.append(source.getComponent(index, component))
                }
            }
            result.setAttribute(name, Float32BufferAttribute(values, source.itemSize))
        }
        return result
    }

    private static func mergeGeometries(_ geometries: [BufferGeometry]) -> BufferGeometry? {
        guard let first = geometries.first else { return nil }
        let result = BufferGeometry()
        let attributeNames = Array(first.attributes.keys)
        for name in attributeNames {
            guard let sample = first.getAttribute(name) as? BufferAttribute else { continue }
            var values: [CGFloat] = []
            for geometry in geometries {
                guard let attribute = geometry.getAttribute(name) as? BufferAttribute else { continue }
                values.reserveCapacity(values.count + attribute.count * attribute.itemSize)
                for index in 0..<attribute.count {
                    for component in 0..<attribute.itemSize {
                        values.append(attribute.getComponent(index, component))
                    }
                }
            }
            result.setAttribute(name, Float32BufferAttribute(values, sample.itemSize))
        }
        return result
    }
}
