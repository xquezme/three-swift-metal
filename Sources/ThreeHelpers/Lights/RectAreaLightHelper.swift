import CoreGraphics
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// A helper object to visualize a `RectAreaLight`.
///
/// ```js
/// const light = new THREE.RectAreaLight( 0xffffff, 5, 4, 2 );
/// const helper = new RectAreaLightHelper( light );
/// scene.add( helper );
/// ```
///
/// ```swift
/// let light = RectAreaLight(0xffffff, 5, 4, 2)
/// let helper = RectAreaLightHelper(light)
/// scene.add(helper)
/// ```
@MainActor
@ThreeFlag("isRectAreaLightHelper")
open class RectAreaLightHelper: Line {
    /// The light being visualized.
    public var light: RectAreaLight
    /// An optional explicit helper color.
    public var color: Color?

    public required init() {
        light = RectAreaLight()
        color = nil
        super.init()
        configure(light: light, color: nil)
    }

    public convenience init(
        _ light: RectAreaLight,
        _ color: (any MaterialColorConvertible)? = nil,
    ) {
        self.init()
        configure(light: light, color: color?.materialColor)
    }

    private func configure(light: RectAreaLight, color: Color?) {
        type = "RectAreaLightHelper"
        self.light = light
        self.color = color
        let positions: [CGFloat] = [1, 1, 0, -1, 1, 0, -1, -1, 0, 1, -1, 0, 1, 1, 0]
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute(positions, 3))
        geometry.computeBoundingSphere()
        self.geometry = geometry
        material = LineBasicMaterial(parameters: .init(fog: false))
        let positions2: [CGFloat] = [1, 1, 0, -1, 1, 0, -1, -1, 0, 1, 1, 0, -1, -1, 0, 1, -1, 0]
        let geometry2 = BufferGeometry()
        geometry2.setAttribute("position", Float32BufferAttribute(positions2, 3))
        geometry2.computeBoundingSphere()
        let mesh = Mesh(
            geometry2,
            MeshBasicMaterial(parameters: .init(side: BackSide, fog: false)),
        )
        add(mesh)
    }

    open override func updateMatrixWorld(_ force: Bool = false) {
        scale.set(0.5 * light.width, 0.5 * light.height, 1)
        if let lineMaterial = material as? LineBasicMaterial {
            if let color {
                lineMaterial.color.copy(color)
            } else {
                lineMaterial.color.copy(light.color)
                lineMaterial.color.multiplyScalar(light.intensity)
                let maxComponent = max(lineMaterial.color.r, lineMaterial.color.g, lineMaterial.color.b)
                if maxComponent > 1 {
                    lineMaterial.color.multiplyScalar(1 / maxComponent)
                }
            }
            if let mesh = children.first as? Mesh, let meshMaterial = mesh.material as? MeshBasicMaterial {
                meshMaterial.color.copy(lineMaterial.color)
            }
        }
        matrixWorld.extractRotation(light.matrixWorld)
        matrixWorld.scale(scale)
        matrixWorld.copyPosition(light.matrixWorld)
        if let mesh = children.first as? Mesh {
            mesh.matrixWorld.copy(matrixWorld)
        }
    }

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
