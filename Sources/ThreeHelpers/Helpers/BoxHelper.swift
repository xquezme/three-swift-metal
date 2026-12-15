import CoreGraphics
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// A helper object that graphically shows the world-axis-aligned bounding box
/// around an object.
///
/// The actual bounding box is handled with `Box3`; this is a visual helper for
/// debugging. It can be resized with `update()` when the object it was created
/// from is transformed. The object must have a geometry for this to work, so it
/// does not work with sprites.
///
/// ```js
/// const sphere = new THREE.SphereGeometry();
/// const object = new THREE.Mesh( sphere, new THREE.MeshBasicMaterial( 0xff0000 ) );
/// const box = new THREE.BoxHelper( object, 0xffff00 );
/// scene.add( box );
/// ```
///
/// ```swift
/// let sphere = SphereGeometry()
/// let object = Mesh(sphere, MeshBasicMaterial(parameters: .init(color: 0xff0000)))
/// let box = BoxHelper(object, 0xffff00)
/// scene.add(box)
/// ```
@MainActor
@ThreeFlag("isBoxHelper")
open class BoxHelper: LineSegments {
    /// The 3D object being visualized.
    public var object: Object3D?

    private var workingBox = Box3()

    public required init() {
        object = nil
        super.init()
        configure(object: nil, color: Color(0xffff00))
    }

    /// Creates a box helper for the given object and color.
    public convenience init(
        _ object: Object3D?,
        _ color: any MaterialColorConvertible = Color(0xffff00),
    ) {
        self.init()
        configure(object: object, color: color.materialColor)
    }

    private func configure(object: Object3D?, color: Color) {
        type = "BoxHelper"
        let indices = [0, 1, 1, 2, 2, 3, 3, 0, 4, 5, 5, 6, 6, 7, 7, 4, 0, 4, 1, 5, 2, 6, 3, 7]
        let positions = [CGFloat](repeating: 0, count: 8 * 3)
        let geometry = BufferGeometry()
        geometry.setIndex(indices)
        geometry.setAttribute("position", Float32BufferAttribute(positions, 3))
        self.geometry = geometry
        material = LineBasicMaterial(parameters: .init(toneMapped: false, color: color))
        self.object = object
        matrixAutoUpdate = false
        update()
    }

    /// Updates the helper's geometry to match the dimensions of the object,
    /// including any children.
    public func update() {
        if let object {
            workingBox.setFromObject(object)
        }
        if workingBox.isEmpty() { return }

        let min = workingBox.min
        let max = workingBox.max
        guard let position = geometry.attributes["position"] as? BufferAttribute else {
            return
        }
        position.setXYZ(0, max.x, max.y, max.z)
        position.setXYZ(1, min.x, max.y, max.z)
        position.setXYZ(2, min.x, min.y, max.z)
        position.setXYZ(3, max.x, min.y, max.z)
        position.setXYZ(4, max.x, max.y, min.z)
        position.setXYZ(5, min.x, max.y, min.z)
        position.setXYZ(6, min.x, min.y, min.z)
        position.setXYZ(7, max.x, min.y, min.z)
        position.needsUpdate = true
        geometry.computeBoundingSphere()
    }

    /// Updates the wireframe box for the passed object.
    @discardableResult
    public func setFromObject(_ object: Object3D) -> Self {
        self.object = object
        update()
        return self
    }

    @discardableResult
    open override func copy(_ source: Object3D, recursive: Bool = true) -> Self {
        super.copy(source, recursive: recursive)
        if let source = source as? BoxHelper {
            object = source.object
        }
        return self
    }

    /// Frees the GPU-related resources allocated by this instance.
    open override func dispose() {
        super.dispose()
        geometry.dispose()
        material.dispose()
    }
}
