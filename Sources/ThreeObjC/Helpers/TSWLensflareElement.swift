import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWLensflareElement)
@MainActor
public final class TSWLensflareElement: NSObject {
    let value: LensflareElement

    @objc(initWithTexture:size:distance:)
    public init(texture: TSWTexture, size: CGFloat, distance: CGFloat) {
        value = LensflareElement(texture: texture.texture, size: size, distance: distance)
        super.init()
    }

    @objc public var size: CGFloat {
        get { value.size }
        set { value.size = newValue }
    }

    @objc public var distance: CGFloat {
        get { value.distance }
        set { value.distance = newValue }
    }

    @objc public var color: TSWColor {
        get { TSWColor(value: value.color) }
        set { value.color = newValue.value }
    }
}
