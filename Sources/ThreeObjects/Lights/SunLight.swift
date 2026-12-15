import CoreGraphics
import Foundation
import ThreeCore
import ThreeMaterials
import ThreeMath

/// Sun-like parallel light with a cascaded shadow configuration.
///
/// ```js
/// const sun = new SunLight( 0xfff2e3, 3 );
/// sun.position.set( 1, 1, 1 );
/// ```
///
/// ```swift
/// let sun = SunLight(0xfff2e3, 3)
/// sun.position.set(1, 1, 1)
/// ```
@MainActor
public final class SunLight: Light {
    public let isSunLight = true
    public var shadow = SunLightShadow()

    public required init() {
        super.init()
        type = "SunLight"
        position.copy(Object3D.DEFAULT_UP)
        updateMatrix()
    }

    public convenience init(_ color: any MaterialColorConvertible, _ intensity: CGFloat = 1) {
        self.init()
        self.color = color.materialColor
        self.intensity = intensity
    }

    public override func dispose() {
        super.dispose()
        shadow.dispose()
    }

    @discardableResult
    public override func copy(_ source: Object3D, recursive: Bool = true) -> Self {
        super.copy(source, recursive: recursive)
        if let source = source as? SunLight {
            shadow = SunLightShadow()
            shadow.copy(source.shadow)
        }
        return self
    }
}
