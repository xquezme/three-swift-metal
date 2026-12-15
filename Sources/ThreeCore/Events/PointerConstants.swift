import Foundation

/// Mouse button and action identifiers mirroring the Three.js `MOUSE` constants.
///
/// ```js
/// controls.mouseButtons.LEFT = THREE.MOUSE.ROTATE;
/// ```
///
/// ```swift
/// controls.mouseButtons.LEFT = MOUSE.ROTATE
/// ```
public enum MOUSE: Sendable {
    /// The left mouse button.
    public static let LEFT = 0
    /// The middle mouse button.
    public static let MIDDLE = 1
    /// The right mouse button.
    public static let RIGHT = 2
    /// Rotation action.
    public static let ROTATE = 0
    /// Dolly action.
    public static let DOLLY = 1
    /// Pan action.
    public static let PAN = 2
}

/// Touch action identifiers mirroring the Three.js `TOUCH` constants.
///
/// ```js
/// controls.touches.ONE = THREE.TOUCH.ROTATE;
/// ```
///
/// ```swift
/// controls.touches.ONE = TOUCH.ROTATE
/// ```
public enum TOUCH: Sendable {
    /// One-finger rotation.
    public static let ROTATE = 0
    /// One-finger pan.
    public static let PAN = 1
    /// Two-finger dolly and pan.
    public static let DOLLY_PAN = 2
    /// Two-finger dolly and rotate.
    public static let DOLLY_ROTATE = 3
}
