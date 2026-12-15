import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath
import ThreeObjects

/// Groups interactive child objects and raycasts pointer events against them.
///
/// ```js
/// const group = new InteractiveGroup();
/// group.listenToPointerEvents( renderer, camera );
/// ```
///
/// ```swift
/// let group = InteractiveGroup()
/// group.listenToPointerEvents(camera: camera)
/// ```
@MainActor
public final class InteractiveGroup: Group {
    public let raycaster = Raycaster()
    public var camera: Camera?
    public var controllers: [Object3D] = []
    public private(set) var lastIntersected: Object3D?
    public private(set) var lastUV: Vector2?
    public private(set) var lastEventType: String?
    public private(set) var listening = false

    public required init() {
        super.init()
        type = "InteractiveGroup"
    }

    /// Raycasts normalized pointer coordinates and records the first hit.
    @discardableResult
    public func onPointerEvent(_ x: CGFloat, _ y: CGFloat, type: String = "click") -> Object3D? {
        guard let rayCamera = camera as? RaycasterCamera else { return nil }
        raycaster.setFromCamera(Vector2(x, y), rayCamera)
        let intersections = raycaster.intersectObjects(children, recursive: false)
        guard let intersection = intersections.first else {
            lastIntersected = nil
            lastUV = nil
            lastEventType = nil
            return nil
        }
        let object = intersection.object
        let uv = intersection.uv
        lastIntersected = object
        lastUV = uv.map { Vector2($0.x, 1 - $0.y) }
        lastEventType = type
        return object
    }

    /// Marks the group as listening for pointer gestures from the given camera.
    public func listenToPointerEvents(camera: Camera) {
        self.camera = camera
        listening = true
    }

    /// Stops pointer gesture tracking.
    public func disconnectPointerEvents() {
        listening = false
    }

    /// Registers an XR controller for raycast gestures.
    public func listenToXRControllerEvents(_ controller: Object3D) {
        if !controllers.contains(where: { $0 === controller }) {
            controllers.append(controller)
        }
    }

    /// Removes a registered XR controller.
    public func disconnectXrControllerEvents(_ controller: Object3D) {
        controllers.removeAll { $0 === controller }
    }

    /// Stops tracking pointer and controller events and clears state.
    public func disconnect() {
        listening = false
        camera = nil
        controllers.removeAll()
        lastIntersected = nil
        lastUV = nil
        lastEventType = nil
    }
}
