import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// Helper functions for scene graph and instanced mesh utilities.
///
/// ```js
/// const group = SceneUtils.createMultiMaterialObject( geometry, materials );
/// ```
///
/// ```swift
/// let group = SceneUtils.createMultiMaterialObject(geometry, materials)
/// ```
@MainActor
public enum SceneUtils {
    /// Creates a group with one mesh per material.
    public static func createMultiMaterialObject(
        _ geometry: BufferGeometry,
        _ materials: [Material],
    ) -> Group {
        let group = Group()
        for material in materials {
            group.add(Mesh(geometry, material))
        }
        return group
    }

    /// Creates one mesh per instanced mesh entry.
    public static func createMeshesFromInstancedMesh(_ instancedMesh: InstancedMesh) -> Group {
        let group = Group()
        for index in 0..<instancedMesh.count {
            let mesh = Mesh(instancedMesh.geometry, instancedMesh.material)
            var matrix = Matrix4()
            instancedMesh.getMatrixAt(index, &matrix)
            matrix.decompose(&mesh.position, &mesh.quaternion, &mesh.scale)
            group.add(mesh)
        }
        group.name = instancedMesh.name
        group.updateMatrixWorld()
        return group
    }

    /// Creates a mesh for each geometry group of a multi-material mesh.
    public static func createMeshesFromMultiMaterialMesh(_ mesh: Mesh) -> Object3D {
        guard let materials = mesh.materialArray, !materials.isEmpty else {
            return mesh
        }
        let group = Group()
        group.position.copy(mesh.position)
        group.quaternion.copy(mesh.quaternion)
        group.scale.copy(mesh.scale)
        for geometryGroup in mesh.geometry.groups {
            let materialIndex = max(0, min(geometryGroup.materialIndex, materials.count - 1))
            let extracted = extractGroup(mesh.geometry, group: geometryGroup)
            group.add(Mesh(extracted, materials[materialIndex]))
        }
        group.updateMatrixWorld()
        return group
    }

    /// Reduces visible vertex positions in world space.
    public static func reduceVertices(
        _ object: Object3D,
        initialValue: CGFloat,
        _ reduce: (CGFloat, Vector3) -> CGFloat,
    ) -> CGFloat {
        var value = initialValue
        object.updateWorldMatrix(true, true)
        object.traverseVisible { child in
            guard let geometry = (child as? Mesh)?.geometry ?? (child as? Line)?.geometry,
                let position = geometry.getAttribute("position") as? BufferAttribute
            else {
                return
            }
            for index in 0..<position.count {
                var vertex = Vector3(position.getX(index), position.getY(index), position.getZ(index))
                if !(child is SkinnedMesh) {
                    vertex.applyMatrix4(child.matrixWorld)
                }
                value = reduce(value, vertex)
            }
        }
        return value
    }

    /// Sorts instances by a custom comparison.
    public static func sortInstancedMesh(
        _ mesh: InstancedMesh,
        _ compare: (Int, Int) -> Bool,
    ) {
        guard mesh.count > 1 else { return }
        let matrices = (0..<mesh.count).map { index in mesh.getMatrixAt(index) }
        let colors: BufferAttribute? = mesh.instanceColor.map { attribute in
            BufferAttribute(TypedArray(attribute.array.toArray()), attribute.itemSize, attribute.normalized)
        }
        let order = (0..<mesh.count).sorted(by: compare)
        for (target, source) in order.enumerated() {
            mesh.setMatrixAt(target, matrices[source])
            if let sourceColor = colors, let targetColor = mesh.instanceColor {
                for component in 0..<sourceColor.itemSize {
                    targetColor.setComponent(target, component, sourceColor.getComponent(source, component))
                }
            }
        }
        mesh.instanceMatrix.needsUpdate = true
        mesh.instanceColor?.needsUpdate = true
    }

    /// Returns objects in depth-first order.
    public static func traverseGenerator(_ object: Object3D) -> [Object3D] {
        var result = [object]
        for child in object.children {
            result.append(contentsOf: traverseGenerator(child))
        }
        return result
    }

    /// Returns visible objects in depth-first order.
    public static func traverseVisibleGenerator(_ object: Object3D) -> [Object3D] {
        guard object.visible else { return [] }
        var result = [object]
        for child in object.children {
            result.append(contentsOf: traverseVisibleGenerator(child))
        }
        return result
    }

    /// Returns ancestor objects from parent to root.
    public static func traverseAncestorsGenerator(_ object: Object3D) -> [Object3D] {
        var result: [Object3D] = []
        var current = object.parent
        while let node = current {
            result.append(node)
            current = node.parent
        }
        return result
    }

    private static func extractGroup(_ geometry: BufferGeometry, group: GeometryGroup) -> BufferGeometry {
        let result = BufferGeometry()
        let index = geometry.getIndex()
        let start = group.start
        let end = min(group.start + group.count, index?.count ?? 0)
        var vertices: [Int] = []
        if let index, start < end {
            for i in start..<end {
                vertices.append(Int(index.getX(i)))
            }
        }
        for (name, attribute) in geometry.attributes {
            guard let source = attribute as? BufferAttribute else { continue }
            var values: [CGFloat] = []
            for vertex in vertices {
                for component in 0..<source.itemSize {
                    values.append(source.getComponent(vertex, component))
                }
            }
            result.setAttribute(name, Float32BufferAttribute(values, source.itemSize))
        }
        return result
    }
}
