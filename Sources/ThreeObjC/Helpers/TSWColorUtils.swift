import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWColorUtils)
@MainActor
public final class TSWColorUtils: NSObject {
    @objc(setKelvin:kelvin:)
    public static func setKelvin(_ color: TSWColor, kelvin: CGFloat) -> TSWColor {
        ColorUtils.setKelvin(&color.value, kelvin)
        return color
    }
}
