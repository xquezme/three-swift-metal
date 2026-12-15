import CoreGraphics
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// A helper object consisting of a spherical mesh for visualizing a `PointLight`.
///
/// ```js
/// const pointLight = new THREE.PointLight( 0xff0000, 1, 100 );
/// pointLight.position.set( 10, 10, 10 );
/// scene.add( pointLight );
///
/// const sphereSize = 1;
/// const pointLightHelper = new THREE.PointLightHelper( pointLight, sphereSize );
/// scene.add( pointLightHelper );
/// ```
///
/// ```swift
/// let pointLight = PointLight(0xff0000, 1, 100)
/// pointLight.position.set(10, 10, 10)
/// scene.add(pointLight)
///
/// let sphereSize: CGFloat = 1
/// let pointLightHelper = PointLightHelper(pointLight, sphereSize)
/// scene.add(pointLightHelper)
/// ```
@MainActor
@ThreeFlag("isPointLightHelper")
open class PointLightHelper: Mesh {
    /// The light being visualized.
    public var light: PointLight

    /// The color passed in the constructor, or `nil` to use the light's color.
    public var color: Color?

    public required init() {
        let defaultLight = PointLight()
        light = defaultLight
        color = nil
        super.init()
        configure(light: defaultLight, sphereSize: 1, color: nil)
    }

    /// Creates a point light helper for the given light, sphere size, and optional color.
    public convenience init(
        _ light: PointLight,
        _ sphereSize: CGFloat = 1,
        _ color: (any MaterialColorConvertible)? = nil,
    ) {
        self.init()
        configure(light: light, sphereSize: sphereSize, color: color?.materialColor)
    }

    private func configure(light: PointLight, sphereSize: CGFloat, color: Color?) {
        self.light = light
        self.color = color
        geometry = SphereGeometry(sphereSize, 4, 2)
        material = MeshBasicMaterial(
            parameters: .init(toneMapped: false, wireframe: true, fog: false)
        )
        type = "PointLightHelper"
        matrix.copy(light.matrixWorld)
        matrixAutoUpdate = false
        update()
    }

    /// Frees the GPU-related resources allocated by this instance.
    open override func dispose() {
        super.dispose()
        geometry.dispose()
        material.dispose()
    }

    /// Updates the helper to match the position of the light.
    public func update() {
        matrixWorldNeedsUpdate = true
        light.updateWorldMatrix(true, false)
        matrix.copy(light.matrixWorld)

        if let material = material as? MeshBasicMaterial {
            if let color {
                material.color.set(color)
            } else {
                material.color.copy(light.color)
            }
        }
    }

    open override func updateMatrixWorld(_ force: Bool = false) {
        matrix.copy(light.matrixWorld)
        super.updateMatrixWorld(force)
    }
}
