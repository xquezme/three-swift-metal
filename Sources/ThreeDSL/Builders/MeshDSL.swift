import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeObjects

@MainActor
extension Mesh {
    /// Creates a mesh from labeled geometry and material values.
    ///
    /// Layer: `ThreeDSL`.
    public convenience init(geometry: BufferGeometry, material: Material) {
        self.init(geometry, material)
    }

    /// Creates a mesh from a geometry and a material result builder.
    ///
    /// Layer: `ThreeDSL`.
    ///
    /// ```js
    /// const mesh = new THREE.Mesh(
    ///     new THREE.BoxGeometry( 1, 1, 1 ),
    ///     new THREE.MeshStandardMaterial( { color: 0x00ff00 } )
    /// );
    /// ```
    ///
    /// ```swift
    /// let mesh = Mesh(geometry: .box(1, 1, 1)) {
    ///     .standard(color: 0x00ff00)
    /// }
    /// ```
    public convenience init(geometry: BufferGeometry, @MaterialBuilder material: () -> Material) {
        self.init(geometry, material())
    }

    /// Creates a mesh with multiple materials collected by a result builder.
    ///
    /// Layer: `ThreeDSL`.
    public static func withMaterials(
        geometry: BufferGeometry,
        @MaterialArrayBuilder materials: () -> [Material],
    ) -> Mesh {
        Mesh(geometry, materials())
    }
}
