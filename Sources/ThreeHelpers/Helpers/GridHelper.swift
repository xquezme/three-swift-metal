import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// An object to define two-dimensional grids of lines.
///
/// ```js
/// const size = 10;
/// const divisions = 10;
///
/// const gridHelper = new THREE.GridHelper( size, divisions );
/// scene.add( gridHelper );
/// ```
///
/// ```swift
/// let size: CGFloat = 10
/// let divisions: CGFloat = 10
///
/// let gridHelper = GridHelper(size, divisions)
/// scene.add(gridHelper)
/// ```
@MainActor
@ThreeFlag("isGridHelper")
open class GridHelper: LineSegments {
    public required init() {
        super.init()
        configure(size: 10, divisions: 10, color1: Color(0x444444), color2: Color(0x888888))
    }

    /// Creates a grid helper with the given size, divisions, and center and grid line colors.
    public convenience init(
        _ size: CGFloat,
        _ divisions: CGFloat = 10,
        _ color1: any MaterialColorConvertible = Color(0x444444),
        _ color2: any MaterialColorConvertible = Color(0x888888),
    ) {
        self.init()
        configure(
            size: size,
            divisions: divisions,
            color1: color1.materialColor,
            color2: color2.materialColor,
        )
    }

    private func configure(size: CGFloat, divisions: CGFloat, color1: Color, color2: Color) {
        type = "GridHelper"
        let center = divisions / 2
        let step = size / divisions
        let halfSize = size / 2
        var vertices: [CGFloat] = []
        var colors: [CGFloat] = []

        var i = 0
        var k = -halfSize
        while CGFloat(i) <= divisions {
            vertices.append(contentsOf: [-halfSize, 0, k, halfSize, 0, k])
            vertices.append(contentsOf: [k, 0, -halfSize, k, 0, halfSize])
            let color = CGFloat(i) == center ? color1 : color2
            for _ in 0..<4 {
                colors.append(contentsOf: [color.r, color.g, color.b])
            }
            i += 1
            k += step
        }

        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute(vertices, 3))
        geometry.setAttribute("color", Float32BufferAttribute(colors, 3))
        self.geometry = geometry
        material = LineBasicMaterial(parameters: .init(vertexColors: true, toneMapped: false))
    }

    /// Frees the GPU-related resources allocated by this instance.
    open override func dispose() {
        super.dispose()
        geometry.dispose()
        material.dispose()
    }
}
