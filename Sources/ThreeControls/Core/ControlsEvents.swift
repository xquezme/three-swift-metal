import CoreGraphics
import ThreeCore
import ThreeMacros
import ThreeMath

/// The kind of pointer that produced a controls event.
public enum ControlsPointerType: String, Sendable, Equatable {
    /// A mouse pointer.
    case mouse
    /// A pen or stylus pointer.
    case pen
    /// A touch pointer.
    case touch
}

/// A platform-neutral pointer event delivered to controls.
///
/// Browser pointer events are translated into this value type before they
/// reach a control's handler methods.
public struct ControlsPointerEvent: Sendable, Equatable {
    /// The identifier of the pointer.
    public var pointerId: Int
    /// The kind of pointer that produced the event.
    public var pointerType: ControlsPointerType
    /// The horizontal position relative to the viewport.
    public var clientX: CGFloat
    /// The vertical position relative to the viewport.
    public var clientY: CGFloat
    /// The horizontal position in document coordinates.
    public var pageX: CGFloat
    /// The vertical position in document coordinates.
    public var pageY: CGFloat
    /// The button that changed state.
    public var button: Int
    /// The bitmask of buttons currently pressed.
    public var buttons: Int
    /// Whether the control key was pressed.
    public var ctrlKey: Bool
    /// Whether the meta key was pressed.
    public var metaKey: Bool
    /// Whether the shift key was pressed.
    public var shiftKey: Bool
    /// Whether the alt key was pressed.
    public var altKey: Bool
    /// The horizontal movement since the previous event.
    public var movementX: CGFloat
    /// The vertical movement since the previous event.
    public var movementY: CGFloat

    public init(
        pointerId: Int = 0,
        pointerType: ControlsPointerType = .mouse,
        clientX: CGFloat = 0,
        clientY: CGFloat = 0,
        pageX: CGFloat? = nil,
        pageY: CGFloat? = nil,
        button: Int = -1,
        buttons: Int = 0,
        ctrlKey: Bool = false,
        metaKey: Bool = false,
        shiftKey: Bool = false,
        altKey: Bool = false,
        movementX: CGFloat = 0,
        movementY: CGFloat = 0,
    ) {
        self.pointerId = pointerId
        self.pointerType = pointerType
        self.clientX = clientX
        self.clientY = clientY
        self.pageX = pageX ?? clientX
        self.pageY = pageY ?? clientY
        self.button = button
        self.buttons = buttons
        self.ctrlKey = ctrlKey
        self.metaKey = metaKey
        self.shiftKey = shiftKey
        self.altKey = altKey
        self.movementX = movementX
        self.movementY = movementY
    }
}

/// The units used by a wheel event's deltas.
public enum ControlsWheelDeltaMode: Int, Sendable, Equatable {
    /// Deltas are in pixels.
    case pixel = 0
    /// Deltas are in lines.
    case line = 1
    /// Deltas are in pages.
    case page = 2
}

/// A platform-neutral wheel event delivered to controls.
///
/// Browser wheel events are translated into this value type before they reach
/// a control's `handleWheel(_:)` method.
@ThreeMemberwiseInit
public struct ControlsWheelEvent: Sendable, Equatable {
    /// The horizontal position relative to the viewport.
    @ThreeInit(default: 0)
    public var clientX: CGFloat
    /// The vertical position relative to the viewport.
    @ThreeInit(default: 0)
    public var clientY: CGFloat
    /// The horizontal scroll amount.
    @ThreeInit(default: 0)
    public var deltaX: CGFloat
    /// The vertical scroll amount.
    @ThreeInit(default: 0)
    public var deltaY: CGFloat
    /// The unit of the scroll deltas.
    @ThreeInit(default: ControlsWheelDeltaMode.pixel)
    public var deltaMode: ControlsWheelDeltaMode
    /// Whether the control key was pressed.
    @ThreeInit(default: false)
    public var ctrlKey: Bool
    /// Whether the meta key was pressed.
    @ThreeInit(default: false)
    public var metaKey: Bool
    /// Whether the shift key was pressed.
    @ThreeInit(default: false)
    public var shiftKey: Bool
    /// Whether the alt key was pressed.
    @ThreeInit(default: false)
    public var altKey: Bool
}

/// A platform-neutral keyboard event delivered to controls.
///
/// Browser keyboard events are translated into this value type before they
/// reach a control's key handler methods.
@ThreeMemberwiseInit
public struct ControlsKeyEvent: Sendable, Equatable {
    /// The key value, such as `"ArrowUp"` or `"Control"`.
    @ThreeInit(default: "")
    public var key: String
    /// The physical key code, such as `"KeyW"` or `"ArrowLeft"`.
    @ThreeInit(default: "")
    public var code: String
    /// Whether the control key was pressed.
    @ThreeInit(default: false)
    public var ctrlKey: Bool
    /// Whether the meta key was pressed.
    @ThreeInit(default: false)
    public var metaKey: Bool
    /// Whether the shift key was pressed.
    @ThreeInit(default: false)
    public var shiftKey: Bool
    /// Whether the alt key was pressed.
    @ThreeInit(default: false)
    public var altKey: Bool
}

/// A rectangle describing the visible viewport of a controls host.
public typealias ControlsRect = CGRect

extension CGRect {
    /// Creates a rectangle from left, top, width, and height values.
    public init(left: CGFloat, top: CGFloat, width: CGFloat, height: CGFloat) {
        self.init(x: left, y: top, width: width, height: height)
    }

    /// The left edge.
    public var left: CGFloat { origin.x }
    /// The top edge.
    public var top: CGFloat { origin.y }
    /// The right edge.
    public var right: CGFloat { maxX }
    /// The bottom edge.
    public var bottom: CGFloat { maxY }
}

/// A platform view that controls use for sizing, pointer capture, cursor style,
/// and pointer lock.
///
/// The host replaces the browser DOM element. Controls never attach native
/// event listeners; the application translates platform events into
/// `ControlsPointerEvent`, `ControlsWheelEvent`, and `ControlsKeyEvent` values
/// and forwards them to the control's handler methods.
@MainActor
public protocol ControlsHost: AnyObject {
    /// The visible bounds of the host in viewport coordinates.
    var bounds: ControlsRect { get }

    /// Updates the cursor shown over the host.
    func setCursor(_ cursor: String)

    /// Captures pointer input for the given pointer.
    func setPointerCapture(_ pointerId: Int)

    /// Releases captured pointer input for the given pointer.
    func releasePointerCapture(_ pointerId: Int)

    /// Whether the host currently holds the pointer lock.
    var isPointerLocked: Bool { get }

    /// Requests pointer lock, optionally disabling system mouse acceleration.
    func requestPointerLock(unadjustedMovement: Bool)

    /// Releases pointer lock.
    func exitPointerLock()
}

extension ControlsHost {
    /// The width of the host viewport.
    public var clientWidth: CGFloat { bounds.width }
    /// The height of the host viewport.
    public var clientHeight: CGFloat { bounds.height }
    public func setCursor(_ cursor: String) {}
    public func setPointerCapture(_ pointerId: Int) {}
    public func releasePointerCapture(_ pointerId: Int) {}
    public var isPointerLocked: Bool { false }
    public func requestPointerLock(unadjustedMovement: Bool) {}
    public func exitPointerLock() {}
}

/// The mouse button actions understood by the controls.
public enum ControlsMouseAction: Int, Sendable, Equatable {
    /// Rotate the object.
    case rotate = 0
    /// Dolly or zoom the camera.
    case dolly = 1
    /// Pan the camera.
    case pan = 2
}

/// The touch actions understood by the controls.
public enum ControlsTouchAction: Int, Sendable, Equatable {
    /// Rotate with one finger.
    case rotate = 0
    /// Pan with one finger.
    case pan = 1
    /// Dolly and pan with two fingers.
    case dollyPan = 2
    /// Dolly and rotate with two fingers.
    case dollyRotate = 3
}

let defaultControlsViewport = ControlsRect(left: 0, top: 0, width: 800, height: 600)

@MainActor
extension Controls {
    /// The host backing `domElement`, when the element conforms to `ControlsHost`.
    var controlsHost: (any ControlsHost)? {
        domElement as? any ControlsHost
    }

    /// The host bounds, or a default viewport when no host is attached.
    var controlsBounds: ControlsRect {
        controlsHost?.bounds ?? defaultControlsViewport
    }

    /// The viewport width used by pan, rotate, and key handlers.
    var controlsClientWidth: CGFloat {
        CGFloat(controlsHost?.clientWidth ?? defaultControlsViewport.width)
    }

    /// The viewport height used by pan, rotate, and key handlers.
    var controlsClientHeight: CGFloat {
        CGFloat(controlsHost?.clientHeight ?? defaultControlsViewport.height)
    }
}
