import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath

/// A scene with a uniform color for PMREM environment generation.
///
/// ```js
/// const environment = new ColorEnvironment( 0x00ff00 );
/// const envMap = pmremGenerator.fromScene( environment ).texture;
/// scene.environment = envMap;
/// ```
///
/// ```swift
/// let environment = ColorEnvironment(0x00ff00)
/// let envMap = generator.fromScene(environment).texture
/// scene.environment = envMap
/// ```
@MainActor
public final class ColorEnvironment: Scene {
    public required init() {
        super.init()
        configure(color: Color(0xffffff))
    }

    /// Creates a color environment scene.
    public init(color: Color) {
        super.init()
        configure(color: color)
    }

    /// Creates a color environment scene from a hex color.
    public convenience init(_ hex: Int) {
        self.init(color: Color(hex))
    }

    private func configure(color: Color) {
        name = "ColorEnvironment"
        let geometry = SphereGeometry(1, 16, 16)
        let material = MeshBasicMaterial(parameters: .init(side: BackSide, color: color))
        add(Mesh(geometry, material))
    }

    /// Releases the sphere geometry and material.
    public override func dispose() {
        guard let mesh = children.first as? Mesh else { return }
        mesh.geometry.dispose()
        mesh.material.dispose()
    }
}
