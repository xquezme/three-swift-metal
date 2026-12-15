import CoreGraphics
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// A helper object that visualizes vertex normals of a mesh.
///
/// ```js
/// const helper = new VertexNormalsHelper( mesh, 1, 0xff0000 );
/// scene.add( helper );
/// ```
///
/// ```swift
/// let helper = VertexNormalsHelper(mesh, 1, 0xff0000)
/// scene.add(helper)
/// ```
@MainActor
@ThreeFlag("isVertexNormalsHelper")
open class VertexNormalsHelper: LineSegments {
    /// The mesh whose vertex normals are visualized.
    public var object: Mesh
    /// The length of each normal line.
    public var size: CGFloat

    private var helperNormalMatrix = Matrix3()
    private var v1 = Vector3()
    private var v2 = Vector3()

    public required init() {
        object = Mesh()
        size = 1
        super.init()
        configure(object: Mesh(), size: 1, color: Color(0xff0000))
    }

    public convenience init(
        _ object: Mesh,
        _ size: CGFloat = 1,
        _ color: any MaterialColorConvertible = Color(0xff0000),
    ) {
        self.init()
        configure(object: object, size: size, color: color.materialColor)
    }

    private func configure(object: Mesh, size: CGFloat, color: Color) {
        let normalCount = (object.geometry.getAttribute("normal") as? BufferAttribute)?.count ?? 0
        let values = [CGFloat](repeating: 0, count: normalCount * 2 * 3)
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute(values, 3))
        self.geometry = geometry
        material = LineBasicMaterial(parameters: .init(toneMapped: false, color: color))
        self.object = object
        self.size = size
        type = "VertexNormalsHelper"
        matrixAutoUpdate = false
        update()
    }

    /// Rebuilds the normal line positions from the current mesh geometry and transform.
    public func update() {
        object.updateMatrixWorld(true)
        helperNormalMatrix.getNormalMatrix(object.matrixWorld)
        let matrixWorld = object.matrixWorld
        guard let position = geometry.getAttribute("position") as? BufferAttribute else { return }
        guard let objPos = object.geometry.getAttribute("position") as? BufferAttribute,
            let objNorm = object.geometry.getAttribute("normal") as? BufferAttribute
        else { return }
        var idx = 0
        for j in 0..<objPos.count {
            v1.fromBufferAttribute(objPos, j)
            v1.applyMatrix4(matrixWorld)
            v2.fromBufferAttribute(objNorm, j)
            v2.applyMatrix3(helperNormalMatrix)
            v2.normalize()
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
