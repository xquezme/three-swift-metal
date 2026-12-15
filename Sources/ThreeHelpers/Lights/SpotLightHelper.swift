import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// A cone-shaped helper object for visualizing a `SpotLight`.
///
/// When the spot light or its target are transformed or light properties
/// change, call `update()`.
///
/// ```js
/// const spotLight = new THREE.SpotLight( 0xffffff );
/// spotLight.position.set( 10, 10, 10 );
/// scene.add( spotLight );
///
/// const spotLightHelper = new THREE.SpotLightHelper( spotLight );
/// scene.add( spotLightHelper );
/// ```
///
/// ```swift
/// let spotLight = SpotLight(0xffffff)
/// spotLight.position.set(10, 10, 10)
/// scene.add(spotLight)
///
/// let spotLightHelper = SpotLightHelper(spotLight)
/// scene.add(spotLightHelper)
/// ```
@MainActor
@ThreeFlag("isSpotLightHelper")
open class SpotLightHelper: Object3D {
    /// The light being visualized.
    public var light: SpotLight

    /// The color passed in the constructor, or `nil` to use the light's color.
    public var color: Color?

    /// The cone representing the spot light's range.
    public var cone: LineSegments

    public required init() {
        let defaultLight = SpotLight()
        light = defaultLight
        color = nil
        cone = LineSegments()
        super.init()
        configure(light: defaultLight, color: nil)
    }

    /// Creates a spot light helper for the given light and optional color.
    public convenience init(
        _ light: SpotLight,
        _ color: (any MaterialColorConvertible)? = nil,
    ) {
        self.init()
        configure(light: light, color: color?.materialColor)
    }

    private func configure(light: SpotLight, color: Color?) {
        clear()
        type = "SpotLightHelper"
        self.light = light
        self.color = color
        matrixAutoUpdate = false

        var positions: [CGFloat] = [
            0, 0, 0, 0, 0, 1,
            0, 0, 0, 1, 0, 1,
            0, 0, 0, -1, 0, 1,
            0, 0, 0, 0, 1, 1,
            0, 0, 0, 0, -1, 1,
        ]
        let segmentCount = 32
        for i in 0..<segmentCount {
            let p1 = CGFloat(i) / CGFloat(segmentCount) * (.pi * 2)
            let p2 = CGFloat(i + 1) / CGFloat(segmentCount) * (.pi * 2)
            positions.append(contentsOf: [
                cos(p1), sin(p1), 1,
                cos(p2), sin(p2), 1,
            ])
        }

        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute(positions, 3))
        let material = LineBasicMaterial(parameters: .init(toneMapped: false, fog: false))
        cone = LineSegments(geometry, material)
        add(cone)
        update()
    }

    /// Frees the GPU-related resources allocated by this instance.
    open override func dispose() {
        super.dispose()
        cone.geometry.dispose()
        cone.material.dispose()
    }

    /// Updates the helper to match the position and direction of the light.
    public func update() {
        light.updateWorldMatrix(true, false)
        light.target.updateWorldMatrix(true, false)

        if let parent {
            parent.updateWorldMatrix(true)
            matrix.copy(parent.matrixWorld)
            matrix.invert()
            matrix.multiply(light.matrixWorld)
        } else {
            matrix.copy(light.matrixWorld)
        }
        matrixWorldNeedsUpdate = true

        let coneLength = light.distance != 0 ? light.distance : 1000
        let coneWidth = coneLength * tan(light.angle)
        cone.scale.set(coneWidth, coneWidth, coneLength)

        var targetPosition = Vector3()
        targetPosition.setFromMatrixPosition(light.target.matrixWorld)
        cone.lookAt(targetPosition)

        if let material = cone.material as? LineBasicMaterial {
            if let color {
                material.color.set(color)
            } else {
                material.color.copy(light.color)
            }
        }
    }
}
