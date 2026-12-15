import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWStereoEffect)
@MainActor
public final class TSWStereoEffect: NSObject {
    private let effect: StereoEffect
    @objc(initWithRenderer:) public init(renderer: TSWOffscreenRenderer) {
        effect = StereoEffect(renderer: renderer.renderer!)
        super.init()
    }
    @objc(setEyeSeparation:) public func setEyeSeparation(_ value: CGFloat) { effect.setEyeSeparation(value) }
    @objc(setSizeWidth:height:) public func setSize(_ width: Int, _ height: Int) { effect.setSize(width, height) }
    @objc(renderScene:camera:) public func render(scene: TSWScene, camera: TSWPerspectiveCamera) {
        effect.render(scene: scene.scene, camera: camera.camera)
    }
}
