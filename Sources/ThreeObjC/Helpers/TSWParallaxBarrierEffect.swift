import Foundation
import ThreeSwift

@objc(TSWParallaxBarrierEffect)
@MainActor
public final class TSWParallaxBarrierEffect: NSObject {
    private var effect: ParallaxBarrierEffect?

    @objc(initWithRenderer:)
    public init(renderer: TSWOffscreenRenderer) {
        if let metalRenderer = renderer.renderer {
            effect = ParallaxBarrierEffect(renderer: metalRenderer)
        }
        super.init()
    }

    @objc(setSizeWidth:height:)
    public func setSize(width: Int, height: Int) {
        effect?.setSize(width: width, height: height)
    }

    @objc(renderScene:camera:)
    public func render(_ scene: TSWScene, camera: TSWPerspectiveCamera) {
        effect?.render(scene.scene, camera.camera)
    }

    @objc public func dispose() {
        effect?.dispose()
        effect = nil
    }
}
