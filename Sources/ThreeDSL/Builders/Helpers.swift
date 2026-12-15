import CoreGraphics
import ThreeCore
import ThreeHelpers
import ThreeMaterials
import ThreeMath

@MainActor
extension Object3D {
    /// Creates a grid helper with the given size, divisions, and line colors.
    ///
    /// Layer: `ThreeDSL`.
    public static func gridHelper(
        size: CGFloat,
        divisions: CGFloat = 10,
        color1: any MaterialColorConvertible = Color(0x444444),
        color2: any MaterialColorConvertible = Color(0x888888),
    ) -> GridHelper {
        GridHelper(size, divisions, color1, color2)
    }
}
