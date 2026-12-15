import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWReflectorOptions)
@MainActor
public final class TSWReflectorOptions: NSObject {
    @objc public var color: TSWColor = TSWColor(hex: 0x7F7F7F)
    @objc public var textureWidth: Int = 512
    @objc public var textureHeight: Int = 512
    @objc public var clipBias: CGFloat = 0

    public override init() {
        super.init()
    }
}

@objc(TSWReflector)
@MainActor
public final class TSWReflector: TSWObject3D {
    private var reflector: Reflector { object as! Reflector }

    public override init() {
        super.init(object: Reflector(geometry: PlaneGeometry(1, 1)))
    }

    @objc(initWithGeometry:options:)
    public init(geometry: TSWGeometry, options: TSWReflectorOptions) {
        super.init(
            object: Reflector(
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

    @objc public var forceUpdate: Bool {
        get { reflector.forceUpdate }
        set { reflector.forceUpdate = newValue }
    }

    @objc public func dispose() {
        reflector.dispose()
    }
}
