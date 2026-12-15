import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWTileCreasedNormalsPlugin)
@MainActor
public final class TSWTileCreasedNormalsPlugin: NSObject {
    private let plugin: TileCreasedNormalsPlugin

    public override init() {
        plugin = TileCreasedNormalsPlugin()
        super.init()
    }

    @objc(initWithCreaseAngle:)
    public init(creaseAngle: CGFloat) {
        plugin = TileCreasedNormalsPlugin(creaseAngle: creaseAngle)
        super.init()
    }

    @objc public var creaseAngle: CGFloat {
        get { plugin.creaseAngle }
        set { plugin.creaseAngle = newValue }
    }

    @objc(processTileModel:completion:)
    public func processTileModel(_ scene: TSWObject3D, completion: @escaping () -> Void) {
        Task { @MainActor in
            await plugin.processTileModel(scene.object)
            completion()
        }
    }

    @objc public func dispose() {
        plugin.dispose()
    }
}
