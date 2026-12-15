import CoreGraphics
import ThreeMacros

/// Abstract base class for controls.
///
/// ```js
/// class MyControls extends THREE.Controls {
///   update( delta ) {}
/// }
/// ```
///
/// ```swift
/// final class MyControls: Controls {
///     override func update(_ delta: CGFloat = 0) {}
/// }
/// ```
@MainActor
open class Controls: EventDispatcher {
    /// The mouse-button action assignments.
    ///
    /// ```js
    /// controls.mouseButtons.LEFT = MOUSE.ROTATE;
    /// ```
    ///
    /// ```swift
    /// controls.mouseButtons.LEFT = 0
    /// ```
    @ThreeMemberwiseInit
    public struct MouseButtons: Sendable, Equatable {
        @ThreeInit(default: nil)
        public var LEFT: Int?
        @ThreeInit(default: nil)
        public var MIDDLE: Int?
        @ThreeInit(default: nil)
        public var RIGHT: Int?
    }

    /// The touch action assignments.
    ///
    /// ```js
    /// controls.touches.ONE = TOUCH.ROTATE;
    /// ```
    ///
    /// ```swift
    /// controls.touches.ONE = 0
    /// ```
    @ThreeMemberwiseInit
    public struct TouchButtons: Sendable, Equatable {
        @ThreeInit(default: nil)
        public var ONE: Int?
        @ThreeInit(default: nil)
        public var TWO: Int?
    }

    /// The object managed by the controls.
    public var object: Object3D

    /// The platform element used for event listeners.
    public var domElement: AnyObject?

    /// Whether the controls respond to user input.
    public var enabled: Bool = true

    /// The internal state of the controls.
    public var state: Int = -1

    /// Keyboard input definitions.
    public var keys: [String: Any] = [:]

    /// Mouse button action assignments.
    public var mouseButtons: MouseButtons = MouseButtons()

    /// Touch action assignments.
    public var touches: TouchButtons = TouchButtons()

    public init(_ object: Object3D, _ domElement: AnyObject? = nil) {
        self.object = object
        self.domElement = domElement
        super.init()
    }

    /// Connects the controls to the given element.
    open func connect(_ element: AnyObject) {
        if domElement != nil {
            disconnect()
        }
        domElement = element
    }

    /// Disconnects the controls from their element.
    open func disconnect() {}

    /// Frees internal resources and removes event listeners.
    open func dispose() {}

    /// Updates the controls for a simulation step.
    open func update(_ delta: CGFloat = 0) {}
}
