import CoreGraphics
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// A helper object to assist with visualizing a `DirectionalLight`'s effect on
/// the scene.
///
/// This consists of a plane and a line representing the light's position and
/// direction. When the directional light or its target are transformed or light
/// properties change, call `update()`.
///
/// ```js
/// const light = new THREE.DirectionalLight( 0xFFFFFF );
/// scene.add( light );
///
/// const helper = new THREE.DirectionalLightHelper( light, 5 );
/// scene.add( helper );
/// ```
///
/// ```swift
/// let light = DirectionalLight(0xFFFFFF)
/// scene.add(light)
///
/// let helper = DirectionalLightHelper(light, 5)
/// scene.add(helper)
/// ```
@MainActor
@ThreeFlag("isDirectionalLightHelper")
open class DirectionalLightHelper: Object3D {
    /// The light being visualized.
    public var light: DirectionalLight

    /// The color passed in the constructor, or `nil` to use the light's color.
    public var color: Color?

    /// Contains the line showing the location of the directional light.
    public var lightPlane: Line

    /// The target line of the directional light.
    public var targetLine: Line

    public required init() {
        let defaultLight = DirectionalLight()
        light = defaultLight
        color = nil
        lightPlane = Line()
        targetLine = Line()
        super.init()
        configure(light: defaultLight, size: 1, color: nil)
    }

    /// Creates a directional light helper for the given light, plane size, and optional color.
    public convenience init(
        _ light: DirectionalLight,
        _ size: CGFloat = 1,
        _ color: (any MaterialColorConvertible)? = nil,
    ) {
        self.init()
        configure(light: light, size: size, color: color?.materialColor)
    }

    private func configure(light: DirectionalLight, size: CGFloat, color: Color?) {
        clear()
        type = "DirectionalLightHelper"
        self.light = light
        self.color = color
        matrix.copy(light.matrixWorld)
        matrixAutoUpdate = false

        var geometry = BufferGeometry()
        geometry.setAttribute(
            "position",
            Float32BufferAttribute(
                [
                    -size, size, 0,
                    size, size, 0,
                    size, -size, 0,
                    -size, -size, 0,
                    -size, size, 0,
                ],
                3,
            ),
        )
        let material = LineBasicMaterial(parameters: .init(toneMapped: false, fog: false))
        lightPlane = Line(geometry, material)
        add(lightPlane)

        geometry = BufferGeometry()
        geometry.setAttribute(
            "position",
            Float32BufferAttribute([0, 0, 0, 0, 0, 1], 3),
        )
        targetLine = Line(geometry, material)
        add(targetLine)

        update()
    }

    /// Frees the GPU-related resources allocated by this instance.
    open override func dispose() {
        super.dispose()
        lightPlane.geometry.dispose()
        lightPlane.material.dispose()
        targetLine.geometry.dispose()
        targetLine.material.dispose()
    }

    /// Updates the helper to match the position and direction of the light.
    public func update() {
        matrixWorldNeedsUpdate = true
        light.updateWorldMatrix(true, false)
        light.target.updateWorldMatrix(true, false)
        matrix.copy(light.matrixWorld)

        var v1 = Vector3()
        var v2 = Vector3()
        var v3 = Vector3()
        v1.setFromMatrixPosition(light.matrixWorld)
        v2.setFromMatrixPosition(light.target.matrixWorld)
        v3.subVectors(v2, v1)

        lightPlane.lookAt(v2)

        if let color {
            if let material = lightPlane.material as? LineBasicMaterial {
                material.color.set(color)
            }
            if let material = targetLine.material as? LineBasicMaterial {
                material.color.set(color)
            }
        } else {
            if let material = lightPlane.material as? LineBasicMaterial {
                material.color.copy(light.color)
            }
            if let material = targetLine.material as? LineBasicMaterial {
                material.color.copy(light.color)
            }
        }

        targetLine.lookAt(v2)
        targetLine.scale.z = v3.length()
    }

    open override func updateMatrixWorld(_ force: Bool = false) {
        matrix.copy(light.matrixWorld)
        super.updateMatrixWorld(force)
    }
}
