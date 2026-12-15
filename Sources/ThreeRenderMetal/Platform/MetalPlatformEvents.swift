import CoreGraphics
import Foundation
import ThreeMacros

/// A two-dimensional point in view or pixel coordinates.
public typealias MetalPoint = CGPoint

/// A pointer button identifier.
public enum MetalPointerButton: Sendable, Equatable, CaseIterable {
    /// The primary button or touch contact.
    case primary
    /// The secondary button.
    case secondary
    /// The middle button.
    case middle
    /// No button, used for hover and move events.
    case none
}

/// Keyboard and pointer modifier flags.
@ThreeMemberwiseInit
public struct MetalModifiers: OptionSet, Sendable, Equatable {
    /// The raw option bitmask.
    public let rawValue: Int

    /// Shift is held.
    public static let shift = MetalModifiers(rawValue: 1 << 0)
    /// Control is held.
    public static let control = MetalModifiers(rawValue: 1 << 1)
    /// Option or Alt is held.
    public static let option = MetalModifiers(rawValue: 1 << 2)
    /// Command or Meta is held.
    public static let command = MetalModifiers(rawValue: 1 << 3)
    /// Caps Lock is active.
    public static let capsLock = MetalModifiers(rawValue: 1 << 4)
    /// Function is held.
    public static let function = MetalModifiers(rawValue: 1 << 5)
}

/// A pointer or touch event delivered by a platform view.
@ThreeMemberwiseInit
public struct MetalPointerEvent: Sendable, Equatable {
    /// The pointer event phase.
    public enum Phase: Sendable, Equatable {
        /// A pointer or touch began.
        case began
        /// A pointer or touch moved.
        case moved
        /// A pointer or touch ended.
        case ended
        /// A pointer or touch was cancelled.
        case cancelled
        /// A pointer hovered without a button press.
        case hover
    }

    /// The event phase.
    public let phase: Phase
    /// The location in logical view coordinates.
    public let location: CGPoint
    /// The location in drawable pixel coordinates.
    public let pixelLocation: CGPoint
    /// The button associated with the event.
    @ThreeInit(default: MetalPointerButton.primary)
    public let button: MetalPointerButton
    /// The active modifier keys.
    @ThreeInit(default: [])
    public let modifiers: MetalModifiers
    /// The event timestamp in seconds.
    @ThreeInit(default: 0)
    public let timestamp: TimeInterval
    /// The pointer or touch identifier.
    @ThreeInit(default: 0)
    public let pointerId: Int
    /// The normalized pressure for touch or force-capable pointers.
    @ThreeInit(default: 0)
    public let pressure: Double
}

/// A keyboard event delivered by a platform view.
@ThreeMemberwiseInit
public struct MetalKeyEvent: Sendable, Equatable {
    /// The key event phase.
    public enum Phase: Sendable, Equatable {
        /// A key was pressed.
        case down
        /// A key was released.
        case up
    }

    /// The event phase.
    public let phase: Phase
    /// The platform key code or key identifier.
    public let keyCode: Int
    /// The characters produced by the key, if any.
    @ThreeInit(default: "")
    public let characters: String
    /// Whether this is an auto-repeat key event.
    @ThreeInit(default: false)
    public let isRepeat: Bool
    /// The active modifier keys.
    @ThreeInit(default: [])
    public let modifiers: MetalModifiers
    /// The event timestamp in seconds.
    @ThreeInit(default: 0)
    public let timestamp: TimeInterval
}

/// A scroll wheel or trackpad scroll event.
@ThreeMemberwiseInit
public struct MetalScrollEvent: Sendable, Equatable {
    /// The location in logical view coordinates.
    public let location: CGPoint
    /// The location in drawable pixel coordinates.
    public let pixelLocation: CGPoint
    /// The horizontal scroll delta.
    public let deltaX: Double
    /// The vertical scroll delta.
    public let deltaY: Double
    /// Whether the event originates from a precise trackpad.
    @ThreeInit(default: false)
    public let isPrecise: Bool
    /// The active modifier keys.
    @ThreeInit(default: [])
    public let modifiers: MetalModifiers
    /// The event timestamp in seconds.
    @ThreeInit(default: 0)
    public let timestamp: TimeInterval
}

/// The kind of continuous gesture recognized by a platform view.
public enum MetalGestureKind: Sendable, Equatable {
    /// A pinch or magnification gesture.
    case pinch
    /// A rotation gesture.
    case rotate
}

/// A continuous gesture event delivered by a platform view.
@ThreeMemberwiseInit
public struct MetalGestureEvent: Sendable, Equatable {
    /// The gesture kind.
    public let kind: MetalGestureKind
    /// The cumulative scale or rotation value.
    public let value: Double
    /// The gesture center in logical view coordinates.
    public let location: CGPoint
    /// The gesture center in drawable pixel coordinates.
    public let pixelLocation: CGPoint
    /// Whether the gesture is still active.
    public let isActive: Bool
    /// The event timestamp in seconds.
    @ThreeInit(default: 0)
    public let timestamp: TimeInterval
}

/// An input event delivered by a platform Metal view.
public enum MetalViewEvent: Sendable, Equatable {
    /// A pointer or touch event.
    case pointer(MetalPointerEvent)
    /// A keyboard event.
    case key(MetalKeyEvent)
    /// A scroll event.
    case scroll(MetalScrollEvent)
    /// A pinch or rotation gesture.
    case gesture(MetalGestureEvent)
}
