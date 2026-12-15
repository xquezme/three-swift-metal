import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// Visualizes an `Octree` as yellow wireframe boxes.
///
/// ```js
/// const helper = new OctreeHelper( octree );
/// scene.add( helper );
/// ```
///
/// ```swift
/// let helper = OctreeHelper(octree: octree)
/// scene.add(helper)
/// ```
@MainActor
public final class OctreeHelper: LineSegments {
    public let octree: Octree
    public let color: Color

    public init(octree: Octree, color: Color = Color(0xffff00)) {
        self.octree = octree
        self.color = color
        super.init()
        let lineMaterial = LineBasicMaterial()
        lineMaterial.color.copy(color)
        lineMaterial.toneMapped = false
        material = lineMaterial
        type = "OctreeHelper"
        update()
    }

    public required init() {
        fatalError("Use init(octree:color:)")
    }

    public func update() {
        var vertices: [CGFloat] = []
        func traverse(_ trees: [Octree]) {
            for tree in trees {
                guard let box = tree.box else { continue }
                let min = box.min
                let max = box.max
                vertices.append(contentsOf: [max.x, max.y, max.z, min.x, max.y, max.z])
                vertices.append(contentsOf: [min.x, max.y, max.z, min.x, min.y, max.z])
                vertices.append(contentsOf: [min.x, min.y, max.z, max.x, min.y, max.z])
                vertices.append(contentsOf: [max.x, min.y, max.z, max.x, max.y, max.z])
                vertices.append(contentsOf: [max.x, max.y, min.z, min.x, max.y, min.z])
                vertices.append(contentsOf: [min.x, max.y, min.z, min.x, min.y, min.z])
                vertices.append(contentsOf: [min.x, min.y, min.z, max.x, min.y, min.z])
                vertices.append(contentsOf: [max.x, min.y, min.z, max.x, max.y, min.z])
                vertices.append(contentsOf: [max.x, max.y, max.z, max.x, max.y, min.z])
                vertices.append(contentsOf: [min.x, max.y, max.z, min.x, max.y, min.z])
                vertices.append(contentsOf: [min.x, min.y, max.z, min.x, min.y, min.z])
                vertices.append(contentsOf: [max.x, min.y, max.z, max.x, min.y, min.z])
                traverse(tree.subTrees)
            }
        }
        traverse(octree.subTrees)
        geometry.dispose()
        geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute(vertices, 3))
    }

    public override func dispose() {
        geometry.dispose()
        material.dispose()
    }
}
