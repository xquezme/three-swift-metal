import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWInteractionManager)
@MainActor
public final class TSWInteractionManager: NSObject {
    let value = InteractionManager()
    public override init() { super.init() }
    @objc public var objectCount: Int { value.objects.count }
    @objc(add:) public func add(_ object: TSWObject3D) { value.add(object.object) }
    @objc(remove:) public func remove(_ object: TSWObject3D) { value.remove(object.object) }
    @objc(connectWithRenderer:camera:) public func connect(
        renderer: TSWOffscreenRenderer,
        camera: TSWPerspectiveCamera,
    ) {
        value.connect(renderer: renderer.renderer!, camera: camera.camera)
    }
    @objc(setViewportWidth:height:) public func setViewport(width: CGFloat, height: CGFloat) {
        value.viewportSize = Vector2(width, height)
    }
    @objc public func update() { value.update() }
    @objc public func disconnect() { value.disconnect() }
}
