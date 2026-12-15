import CoreGraphics
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// A helper object that visualizes vertex tangents of a mesh.
///
/// ```js
/// const helper = new VertexTangentsHelper( mesh, 1, 0x00ffff );
/// scene.add( helper );
/// ```
///
/// ```swift
/// let helper = VertexTangentsHelper(mesh, 1, 0x00ffff)
/// scene.add(helper)
/// ```
@MainActor
open class VertexTangentsHelper: LineSegments {
    /// The mesh whose vertex tangents are visualized.
    public var object: Mesh
    /// The length of each tangent line.
    public var size: CGFloat

    private var v1 = Vector3()
    private var v2 = Vector3()

    public required init() {
        object = Mesh()
        size = 1
        super.init()
        configure(object: Mesh(), size: 1, color: Color(0x00ffff))
    }

    public convenience init(
        _ object: Mesh,
        _ size: CGFloat = 1,
        _ color: any MaterialColorConvertible = Color(0x00ffff),
    ) {
        self.init()
        configure(object: object, size: size, color: color.materialColor)
    }

    private func configure(object: Mesh, size: CGFloat, color: Color) {
        let tangentCount = (object.geometry.getAttribute("tangent") as? BufferAttribute)?.count ?? 0
        let values = [CGFloat](repeating: 0, count: tangentCount * 2 * 3)
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute(values, 3))
        self.geometry = geometry
        material = LineBasicMaterial(parameters: .init(toneMapped: false, color: color))
        self.object = object
        self.size = size
        type = "VertexTangentsHelper"
        matrixAutoUpdate = false
        update()
    }

    /// Rebuilds the tangent line positions from the current mesh geometry and transform.
    public func update() {
        object.updateMatrixWorld(true)
        let matrixWorld = object.matrixWorld
        guard let position = geometry.getAttribute("position") as? BufferAttribute else { return }
        guard let objPos = object.geometry.getAttribute("position") as? BufferAttribute,
            let objTan = object.geometry.getAttribute("tangent") as? BufferAttribute
        else { return }
        let count = min(objPos.count, objTan.count)
        var idx = 0
        for j in 0..<count {
            v1.fromBufferAttribute(objPos, j)
            v1.applyMatrix4(matrixWorld)
            v2.fromBufferAttribute(objTan, j)
            v2.transformDirection(matrixWorld)
            v2.multiplyScalar(size)
            v2.add(v1)
            position.setXYZ(idx, v1.x, v1.y, v1.z)
            idx += 1
            position.setXYZ(idx, v2.x, v2.y, v2.z)
            idx += 1
        }
        position.needsUpdate = true
    }

    open override func dispose() {
        geometry.dispose()
        material.dispose()
        super.dispose()
    }
}
