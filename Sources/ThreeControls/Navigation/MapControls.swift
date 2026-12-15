import CoreGraphics
import ThreeCore
import ThreeMath
import ThreeObjects

/// Controls for transforming a camera over a map from a bird's eye view.
///
/// Shares its implementation with `OrbitControls` but uses a preset for
/// mouse and touch interaction and disables screen-space panning by default.
///
/// - Orbit: Right mouse, or left mouse + ctrl/meta/shift / touch: two-finger rotate.
/// - Zoom: Middle mouse, or mouse wheel / touch: two-finger spread or squish.
/// - Pan: Left mouse, or arrow keys / touch: one-finger move.
///
/// ```js
/// const controls = new MapControls( camera, renderer.domElement );
/// controls.update();
/// ```
///
/// ```swift
/// let controls = MapControls(camera, host)
/// controls.update()
/// ```
@MainActor
open class MapControls: OrbitControls {
    private var plane: Plane = Plane()
    private var mapRaycaster: Raycaster = Raycaster()
    private var mapMouse: Vector2 = Vector2()
    private var panCurrent: Vector3 = Vector3()
    private var panWorldStart: Vector3 = Vector3()

    /// Creates a map controls instance.
    public override init(_ object: Object3D, _ host: (any ControlsHost)? = nil) {
        super.init(object, host)
        screenSpacePanning = false
        mouseButtons = Controls.MouseButtons(
            LEFT: ControlsMouseAction.pan.rawValue,
            MIDDLE: ControlsMouseAction.dolly.rawValue,
            RIGHT: ControlsMouseAction.rotate.rawValue,
        )
        touches = Controls.TouchButtons(
            ONE: ControlsTouchAction.pan.rawValue,
            TWO: ControlsTouchAction.dollyRotate.rawValue,
        )
    }

    override func handleMouseDownPan(_ event: ControlsPointerEvent) {
        super.handleMouseDownPan(event)
        panOffset.set(0, 0, 0)
        if screenSpacePanning { return }
        plane.setFromNormalAndCoplanarPoint(object.up, target)
        let rect = controlsBounds
        let left = CGFloat(rect.left)
        let top = CGFloat(rect.top)
        let width = CGFloat(rect.width)
        let height = CGFloat(rect.height)
        mapMouse.x = ((event.clientX - left) / width) * 2 - 1
        mapMouse.y = -((event.clientY - top) / height) * 2 + 1
        if let camera = object as? any RaycasterCamera {
            mapRaycaster.setFromCamera(mapMouse, camera)
            var hit = Vector3()
            if mapRaycaster.ray.intersectPlane(plane, &hit) != nil {
                panWorldStart.copy(hit)
            }
        }
    }

    override func handleMouseMovePan(_ event: ControlsPointerEvent) {
        if screenSpacePanning {
            super.handleMouseMovePan(event)
            return
        }
        let rect = controlsBounds
        let left = CGFloat(rect.left)
        let top = CGFloat(rect.top)
        let width = CGFloat(rect.width)
        let height = CGFloat(rect.height)
        mapMouse.x = ((event.clientX - left) / width) * 2 - 1
        mapMouse.y = -((event.clientY - top) / height) * 2 + 1
        guard let camera = object as? any RaycasterCamera else { return }
        mapRaycaster.setFromCamera(mapMouse, camera)
        var hit = Vector3()
        if mapRaycaster.ray.intersectPlane(plane, &hit) != nil {
            panCurrent.copy(hit)
            panCurrent.sub(panWorldStart)
            panOffset.copy(panCurrent)
            panOffset.negate()
            update()
        }
    }
}
