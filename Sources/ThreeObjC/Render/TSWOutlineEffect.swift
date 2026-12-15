import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWOutlineEffect)
@MainActor
public final class TSWOutlineEffect: NSObject {
    private let value: OutlineEffect
    @objc(initWithRenderer:) public init(renderer: TSWOffscreenRenderer) {
        value = OutlineEffect(renderer: renderer.renderer!)
        super.init()
    }
    @objc public var enabled: Bool {
        get { value.enabled }
        set { value.enabled = newValue }
    }
    @objc public var autoClear: Bool {
        get { value.autoClear }
        set { value.autoClear = newValue }
    }
    @objc public var defaultThickness: CGFloat {
        get { value.parameters.defaultThickness }
        set { value.parameters.defaultThickness = newValue }
    }
    @objc public var defaultAlpha: CGFloat {
        get { value.parameters.defaultAlpha }
        set { value.parameters.defaultAlpha = newValue }
    }
    @objc public var defaultKeepAlive: Bool {
        get { value.parameters.defaultKeepAlive }
        set { value.parameters.defaultKeepAlive = newValue }
    }
    @objc(renderScene:camera:) public func render(scene: TSWScene, camera: TSWPerspectiveCamera) {
        value.render(scene: scene.scene, camera: camera.camera)
    }
    @objc(renderOutlineScene:camera:) public func renderOutline(scene: TSWScene, camera: TSWPerspectiveCamera) {
        value.renderOutline(scene: scene.scene, camera: camera.camera)
    }
    @objc(setSizeWidth:height:) public func setSize(_ width: Int, _ height: Int) { value.setSize(width, height) }
    @objc public func dispose() { value.dispose() }
}
