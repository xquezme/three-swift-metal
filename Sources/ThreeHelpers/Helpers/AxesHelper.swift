import CoreGraphics
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// An axis object to visualize the 3 axes in a simple way.
///
/// The X axis is red, the Y axis is green, and the Z axis is blue.
///
/// ```js
/// const axesHelper = new THREE.AxesHelper( 5 );
/// scene.add( axesHelper );
/// ```
///
/// ```swift
/// let axesHelper = AxesHelper(5)
/// scene.add(axesHelper)
/// ```
@MainActor
@ThreeFlag("isAxesHelper")
open class AxesHelper: LineSegments {
    public required init() {
        super.init()
        configure(size: 1)
    }

    /// Creates an axes helper with lines of the given size.
    public convenience init(_ size: CGFloat) {
        self.init()
        configure(size: size)
    }

    private func configure(size: CGFloat) {
        type = "AxesHelper"
        let vertices: [CGFloat] = [
            0, 0, 0, size, 0, 0,
            0, 0, 0, 0, size, 0,
            0, 0, 0, 0, 0, size,
        ]
        let colors: [CGFloat] = [
            1, 0, 0, 1, 0.6, 0,
            0, 1, 0, 0.6, 1, 0,
            0, 0, 1, 0, 0.6, 1,
        ]
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute(vertices, 3))
        geometry.setAttribute("color", Float32BufferAttribute(colors, 3))
        self.geometry = geometry
        material = LineBasicMaterial(parameters: .init(vertexColors: true, toneMapped: false))
    }

    /// Defines the colors of the axes helper.
    @discardableResult
    public func setColors(
        _ xAxisColor: any MaterialColorConvertible,
        _ yAxisColor: any MaterialColorConvertible,
        _ zAxisColor: any MaterialColorConvertible,
    ) -> Self {
        guard let colorAttribute = geometry.attributes["color"] as? BufferAttribute else {
            return self
        }
        let xColor = xAxisColor.materialColor
        let yColor = yAxisColor.materialColor
        let zColor = zAxisColor.materialColor
        let colors = [xColor, xColor, yColor, yColor, zColor, zColor]
        for (index, color) in colors.enumerated() {
            colorAttribute.setXYZ(index, color.r, color.g, color.b)
        }
        colorAttribute.needsUpdate = true
        return self
    }

    /// Frees the GPU-related resources allocated by this instance.
    open override func dispose() {
        super.dispose()
        geometry.dispose()
        material.dispose()
    }
}
