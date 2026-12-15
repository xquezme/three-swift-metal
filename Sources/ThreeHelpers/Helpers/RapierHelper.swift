import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeObjects

/// Displays collider outlines supplied by a physics debug renderer.
///
/// Native Swift equivalent: supply a closure that returns vertex and color
/// float arrays instead of an external Rapier world object.
///
/// ```js
/// const helper = new RapierHelper( world );
/// helper.update();
/// ```
///
/// ```swift
/// let helper = RapierHelper { ([vertices], colors) }
/// helper.update()
/// ```
@MainActor
public final class RapierHelper: LineSegments {
    /// The debug render closure returning line vertices and per-vertex colors.
    public var debugRender: () -> (vertices: [CGFloat], colors: [CGFloat])

    /// Creates a debug helper from a render closure.
    public init(debugRender: @escaping () -> (vertices: [CGFloat], colors: [CGFloat])) {
        self.debugRender = debugRender
        super.init()
        configure()
    }

    /// Creates an empty debug helper.
    public required init() {
        self.debugRender = { ([], []) }
        super.init()
        configure()
    }

    private func configure() {
        let material = LineBasicMaterial()
        material.vertexColors = true
        self.material = material
        frustumCulled = false
        type = "RapierHelper"
    }

    /// Rebuilds position and color attributes from the latest debug render.
    public func update() {
        let (vertices, colors) = debugRender()
        geometry.deleteAttribute("position")
        geometry.deleteAttribute("color")
        geometry.setAttribute("position", BufferAttribute(TypedArray(vertices, kind: .float32), 3))
        geometry.setAttribute("color", BufferAttribute(TypedArray(colors, kind: .float32), 4))
    }

    /// Releases geometry and material resources.
    public override func dispose() {
        super.dispose()
        geometry.dispose()
        material.dispose()
    }
}
