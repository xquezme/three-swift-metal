import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWRefractorOptions)
@MainActor
public final class TSWRefractorOptions: NSObject {
    @objc public var color: TSWColor = TSWColor(hex: 0x7F7F7F)
    @objc public var textureWidth: Int = 512
    @objc public var textureHeight: Int = 512
    @objc public var clipBias: CGFloat = 0

    public override init() {
        super.init()
    }
}

@objc(TSWRefractor)
@MainActor
public final class TSWRefractor: TSWObject3D {
    private var refractor: Refractor { object as! Refractor }

    public override init() {
        super.init(object: Refractor(geometry: PlaneGeometry(1, 1)))
    }

    @objc(initWithGeometry:options:)
    public init(geometry: TSWGeometry, options: TSWRefractorOptions) {
        super.init(
            object: Refractor(
                geometry: geometry.geometry,
                options: .init(
                    color: options.color.value,
                    textureWidth: options.textureWidth,
                    textureHeight: options.textureHeight,
                    clipBias: options.clipBias,
                ),
            )
        )
    }

    @objc public func dispose() {
        refractor.dispose()
    }
}
