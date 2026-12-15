import CoreGraphics
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// A helper object to visualize an instance of `Box3`.
///
/// ```js
/// const box = new THREE.Box3();
/// box.setFromCenterAndSize( new THREE.Vector3( 1, 1, 1 ), new THREE.Vector3( 2, 1, 3 ) );
///
/// const helper = new THREE.Box3Helper( box, 0xffff00 );
/// scene.add( helper );
/// ```
///
/// ```swift
/// var box = Box3()
/// box.setFromCenterAndSize(Vector3(1, 1, 1), Vector3(2, 1, 3))
///
/// let helper = Box3Helper(box, 0xffff00)
/// scene.add(helper)
/// ```
@MainActor
@ThreeFlag("isBox3Helper")
open class Box3Helper: LineSegments {
    /// The box being visualized.
    public var box: Box3

    public required init() {
        box = Box3()
        super.init()
        configure(color: Color(0xffff00))
    }

    /// Creates a box helper for the given box and color.
    public convenience init(
        _ box: Box3,
        _ color: any MaterialColorConvertible = Color(0xffff00),
    ) {
        self.init()
        self.box = box
        configure(color: color.materialColor)
    }

    private func configure(color: Color) {
        type = "Box3Helper"
        let indices = [0, 1, 1, 2, 2, 3, 3, 0, 4, 5, 5, 6, 6, 7, 7, 4, 0, 4, 1, 5, 2, 6, 3, 7]
        let positions: [CGFloat] = [
            1, 1, 1, -1, 1, 1, -1, -1, 1, 1, -1, 1,
            1, 1, -1, -1, 1, -1, -1, -1, -1, 1, -1, -1,
        ]
        let geometry = BufferGeometry()
        geometry.setIndex(indices)
        geometry.setAttribute("position", Float32BufferAttribute(positions, 3))
        self.geometry = geometry
        material = LineBasicMaterial(parameters: .init(toneMapped: false, color: color))
        geometry.computeBoundingSphere()
    }

    open override func updateMatrixWorld(_ force: Bool = false) {
        let box = self.box
        if box.isEmpty() { return }
        var center = Vector3()
        var size = Vector3()
        box.getCenter(&center)
        box.getSize(&size)
        position.copy(center)
        scale.copy(size)
        scale.multiplyScalar(0.5)
        super.updateMatrixWorld(force)
    }

    /// Frees the GPU-related resources allocated by this instance.
    open override func dispose() {
        super.dispose()
        geometry.dispose()
        material.dispose()
    }
}
