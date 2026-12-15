import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWInteractiveGroup)
@MainActor
public final class TSWInteractiveGroup: TSWObject3D {
    private var interactive: InteractiveGroup { object as! InteractiveGroup }
    public override init() { super.init(object: InteractiveGroup()) }
    @objc public var listening: Bool { interactive.listening }
    @objc public var hasIntersected: Bool { interactive.lastIntersected != nil }
    @objc public var lastEventType: String? { interactive.lastEventType }
    @objc(listenToPointerEventsWithCamera:) public func listenToPointerEvents(camera: TSWPerspectiveCamera) {
        interactive.listenToPointerEvents(camera: camera.camera)
    }
    @objc public func disconnectPointerEvents() { interactive.disconnectPointerEvents() }
    @objc(onPointerEventX:y:type:) public func onPointerEvent(_ x: CGFloat, _ y: CGFloat, type: String) -> TSWObject3D?
    {
        interactive.onPointerEvent(x, y, type: type).map { TSWObject3D(object: $0) }
    }
    @objc(listenToXRControllerEventsWithController:) public func listenToXRControllerEvents(_ controller: TSWObject3D) {
        interactive.listenToXRControllerEvents(controller.object)
    }
    @objc(disconnectXrControllerEventsWithController:) public func disconnectXrControllerEvents(
        _ controller: TSWObject3D
    ) {
        interactive.disconnectXrControllerEvents(controller.object)
    }
    @objc public func disconnect() { interactive.disconnect() }
}
