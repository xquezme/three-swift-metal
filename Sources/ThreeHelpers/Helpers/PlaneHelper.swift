import CoreGraphics
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// A helper object to visualize an instance of `Plane`.
///
/// ```js
/// const plane = new THREE.Plane( new THREE.Vector3( 1, 1, 0.2 ), 3 );
/// const helper = new THREE.PlaneHelper( plane, 1, 0xffff00 );
/// scene.add( helper );
/// ```
///
/// ```swift
/// let plane = Plane(Vector3(1, 1, 0.2), 3)
/// let helper = PlaneHelper(plane, 1, 0xffff00)
/// scene.add(helper)
/// ```
@MainActor
@ThreeFlag("isPlaneHelper")
open class PlaneHelper: Line {
    /// The plane being visualized.
    public var plane: Plane

    /// The side length of the plane helper.
    public var size: CGFloat

    public required init() {
        plane = Plane()
        size = 1
        super.init()
        configure(plane: plane, size: 1, color: Color(0xffff00))
    }

    /// Creates a plane helper for the given plane, size, and color.
    public convenience init(
        _ plane: Plane,
        _ size: CGFloat = 1,
        _ hex: any MaterialColorConvertible = Color(0xffff00),
    ) {
        self.init()
        configure(plane: plane, size: size, color: hex.materialColor)
    }

    private func configure(plane: Plane, size: CGFloat, color: Color) {
        clear()
        type = "PlaneHelper"
        self.plane = plane
        self.size = size

        let positions: [CGFloat] = [
            1, -1, 0, -1, 1, 0, -1, -1, 0, 1, 1, 0,
            -1, 1, 0, -1, -1, 0, 1, -1, 0, 1, 1, 0,
        ]
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute(positions, 3))
        geometry.computeBoundingSphere()
        self.geometry = geometry
        material = LineBasicMaterial(parameters: .init(toneMapped: false, color: color))

        let positions2: [CGFloat] = [
            1, 1, 0, -1, 1, 0, -1, -1, 0,
            1, 1, 0, -1, -1, 0, 1, -1, 0,
        ]
        let geometry2 = BufferGeometry()
        geometry2.setAttribute("position", Float32BufferAttribute(positions2, 3))
        geometry2.computeBoundingSphere()
        add(
            Mesh(
                geometry2,
                MeshBasicMaterial(
                    parameters: .init(
                        opacity: 0.2,
                        transparent: true,
                        depthWrite: false,
                        toneMapped: false,
                        color: color,
                    )
                ),
            )
        )
    }

    open override func updateMatrixWorld(_ force: Bool = false) {
        position.set(0, 0, 0)
        scale.set(0.5 * size, 0.5 * size, 1)
        lookAt(plane.normal)
        translateZ(-plane.constant)
        super.updateMatrixWorld(force)
    }

    /// Frees the GPU-related resources allocated by this instance.
    open override func dispose() {
        super.dispose()
        geometry.dispose()
        material.dispose()
        if let mesh = children.first as? Mesh {
            mesh.geometry.dispose()
            mesh.material.dispose()
        }
    }
}
