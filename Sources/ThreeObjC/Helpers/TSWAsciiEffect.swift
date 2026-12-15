import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWAsciiEffect)
@MainActor
public final class TSWAsciiEffect: NSObject {
    private let value: AsciiEffect
    @objc(initWithRenderer:charSet:) public init(renderer: TSWOffscreenRenderer, charSet: String) {
        value = AsciiEffect(renderer: renderer.renderer!, charSet: charSet)
        super.init()
    }
    @objc public var lastFrame: String { value.lastFrame }
    @objc public var resolution: CGFloat { value.options.resolution }
    @objc(setSizeWidth:height:) public func setSize(_ width: Int, _ height: Int) { value.setSize(width, height) }
    @objc(renderScene:camera:) public func render(scene: TSWScene, camera: TSWPerspectiveCamera) {
        value.render(scene: scene.scene, camera: camera.camera)
    }
    @objc public func dispose() { value.dispose() }
}
