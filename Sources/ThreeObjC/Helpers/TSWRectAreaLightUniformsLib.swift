import Foundation
import ThreeSwift

@objc(TSWRectAreaLightUniformsLib)
@MainActor
public final class TSWRectAreaLightUniformsLib: NSObject {
    @objc(setup) public static func setup() { RectAreaLightUniformsLib.initialize() }
    @objc public static var ltcFloat1: TSWDataTexture? {
        RectAreaLightUniformsLib.LTC_FLOAT_1.map { TSWDataTexture(texture: $0) }
    }
    @objc public static var ltcFloat2: TSWDataTexture? {
        RectAreaLightUniformsLib.LTC_FLOAT_2.map { TSWDataTexture(texture: $0) }
    }
    @objc public static var ltcHalf1: TSWDataTexture? {
        RectAreaLightUniformsLib.LTC_HALF_1.map { TSWDataTexture(texture: $0) }
    }
    @objc public static var ltcHalf2: TSWDataTexture? {
        RectAreaLightUniformsLib.LTC_HALF_2.map { TSWDataTexture(texture: $0) }
    }
}
