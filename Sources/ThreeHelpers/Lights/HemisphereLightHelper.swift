import CoreGraphics
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// A helper that creates a visual aid consisting of a spherical mesh for a
/// given `HemisphereLight`.
///
/// When the hemisphere light is transformed or its light properties change,
/// call `update()`.
///
/// ```js
/// const light = new THREE.HemisphereLight( 0xffffbb, 0x080820, 1 );
/// const helper = new THREE.HemisphereLightHelper( light, 5 );
/// scene.add( helper );
/// ```
///
/// ```swift
/// let light = HemisphereLight(0xffffbb, 0x080820, 1)
/// let helper = HemisphereLightHelper(light, 5)
/// scene.add(helper)
/// ```
@MainActor
@ThreeFlag("isHemisphereLightHelper")
open class HemisphereLightHelper: Object3D {
    /// The light being visualized.
    public var light: HemisphereLight

    /// The helper's material.
    public var material: MeshBasicMaterial

    /// The color passed in the constructor, or `nil` to use the light's colors.
    public var color: Color?

    public required init() {
        let defaultLight = HemisphereLight()
        light = defaultLight
        material = MeshBasicMaterial()
        color = nil
        super.init()
        configure(light: defaultLight, size: 1, color: nil)
    }

    /// Creates a hemisphere light helper for the given light, size, and optional color.
    public convenience init(
        _ light: HemisphereLight,
        _ size: CGFloat = 1,
        _ color: (any MaterialColorConvertible)? = nil,
    ) {
        self.init()
        configure(light: light, size: size, color: color?.materialColor)
    }

    private func configure(light: HemisphereLight, size: CGFloat, color: Color?) {
        clear()
        type = "HemisphereLightHelper"
        self.light = light
        self.color = color
        matrix.copy(light.matrixWorld)
        matrixAutoUpdate = false

        let geometry = OctahedronGeometry(size)
        geometry.rotateY(.pi * 0.5)

        material = MeshBasicMaterial(
            parameters: .init(toneMapped: false, wireframe: true, fog: false)
        )
        if color == nil {
            material.vertexColors = true
        }

        let vertexCount = geometry.attributes["position"]?.count ?? 0
        let colors = BufferAttribute(
            TypedArray(kind: .float32, length: vertexCount * 3),
            3,
        )
        geometry.setAttribute("color", colors)
        add(Mesh(geometry, material))
        update()
    }

    /// Frees the GPU-related resources allocated by this instance.
    open override func dispose() {
        super.dispose()
        if let mesh = children.first as? Mesh {
            mesh.geometry.dispose()
            mesh.material.dispose()
        }
    }

    /// Updates the helper to match the position and direction of the light.
    public func update() {
        guard let mesh = children.first as? Mesh else { return }
        if let color {
            material.color.set(color)
        } else {
            if let colorAttribute = mesh.geometry.attributes["color"] as? BufferAttribute {
                let color1 = light.color
                let color2 = light.groundColor
                let count = colorAttribute.count
                for index in 0..<count {
                    let color = CGFloat(index) < CGFloat(count) / 2 ? color1 : color2
                    colorAttribute.setXYZ(index, color.r, color.g, color.b)
                }
                colorAttribute.needsUpdate = true
            }
        }
        matrixWorldNeedsUpdate = true
        light.updateWorldMatrix(true, false)
        matrix.copy(light.matrixWorld)

        var target = Vector3()
        target.setFromMatrixPosition(light.matrixWorld)
        target.negate()
        mesh.lookAt(target)
    }

    open override func updateMatrixWorld(_ force: Bool = false) {
        matrix.copy(light.matrixWorld)
        super.updateMatrixWorld(force)
    }
}
