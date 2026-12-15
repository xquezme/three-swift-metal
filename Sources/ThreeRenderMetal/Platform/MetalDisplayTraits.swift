import Foundation
import ThreeMacros

#if canImport(UIKit)
    import UIKit
#elseif canImport(AppKit)
    import AppKit
#endif

/// A snapshot of display, scaling, refresh-rate, and accessibility environment traits.
///
/// Captures Retina/backing scale, native scale, ProMotion maximum refresh, connected display count,
/// current screen pixel and point dimensions, and Reduce Motion accessibility state.
///
/// ```js
/// // Three.js reads window.devicePixelRatio and matchMedia('(prefers-reduced-motion)');
/// // ThreeSwift exposes the platform values together as MetalDisplayTraits.
/// ```
///
/// ```swift
/// let traits = MetalDisplayTraits.current
/// let scale = traits.pixelScale
/// let reduceMotion = traits.isReduceMotionEnabled
/// ```
@ThreeMemberwiseInit
public struct MetalDisplayTraits: Sendable, Equatable {
    /// The number of logical points per pixel (Retina backing scale).
    @ThreeInit(default: 1)
    public let pixelScale: Double

    /// The native scale of the current display.
    @ThreeInit(default: 1)
    public let nativeScale: Double

    /// The maximum frames per second supported by the current display.
    @ThreeInit(default: 60)
    public let maximumFramesPerSecond: Int

    /// The number of connected displays or screens.
    @ThreeInit(default: 1)
    public let displayCount: Int

    /// Whether the Reduce Motion accessibility setting is enabled.
    @ThreeInit(default: false)
    public let isReduceMotionEnabled: Bool

    /// The current screen size in pixels.
    @ThreeInit(default: CGPoint(x: 0, y: 0))
    public let screenPixelSize: CGPoint

    /// The current screen size in logical points.
    @ThreeInit(default: CGPoint(x: 0, y: 0))
    public let screenPointSize: CGPoint

    /// The current display traits gathered from the active platform screen and accessibility state.
    @MainActor
    public static var current: MetalDisplayTraits {
        #if canImport(UIKit) && !os(visionOS)
            guard let screen = UIScreen.screens.first else { return MetalDisplayTraits() }
            return current(for: screen)
        #elseif os(visionOS)
            return MetalDisplayTraits(
                pixelScale: 1,
                nativeScale: 1,
                maximumFramesPerSecond: 90,
                displayCount: 1,
                isReduceMotionEnabled: UIAccessibility.isReduceMotionEnabled,
            )
        #elseif canImport(AppKit)
            return current(for: NSScreen.main ?? NSScreen.screens.first)
        #else
            return MetalDisplayTraits()
        #endif
    }

    #if canImport(UIKit) && !os(visionOS)
        /// Returns display traits for a specific screen.
        @MainActor
        static func current(for screen: UIScreen) -> MetalDisplayTraits {
            let screens = UIScreen.screens
            let scale = Double(screen.scale)
            let nativeScale = Double(screen.nativeScale)
            let bounds = screen.bounds.size
            return MetalDisplayTraits(
                pixelScale: scale,
                nativeScale: nativeScale,
                maximumFramesPerSecond: screen.maximumFramesPerSecond,
                displayCount: max(1, screens.count),
                isReduceMotionEnabled: UIAccessibility.isReduceMotionEnabled,
                screenPixelSize: CGPoint(x: Double(bounds.width) * scale, y: Double(bounds.height) * scale),
                screenPointSize: CGPoint(x: Double(bounds.width), y: Double(bounds.height)),
            )
        }
    #elseif canImport(AppKit)
        /// Returns display traits for a specific screen.
        @MainActor
        static func current(for screen: NSScreen?) -> MetalDisplayTraits {
            let screens = NSScreen.screens
            let scale = Double(screen?.backingScaleFactor ?? 1)
            let bounds = screen?.frame.size ?? .zero
            return MetalDisplayTraits(
                pixelScale: scale,
                nativeScale: scale,
                maximumFramesPerSecond: screen?.maximumFramesPerSecond ?? 60,
                displayCount: max(1, screens.count),
                isReduceMotionEnabled: NSWorkspace.shared.accessibilityDisplayShouldReduceMotion,
                screenPixelSize: CGPoint(x: Double(bounds.width) * scale, y: Double(bounds.height) * scale),
                screenPointSize: CGPoint(x: Double(bounds.width), y: Double(bounds.height)),
            )
        }
    #endif

    /// Whether the current display supports ProMotion refresh rates of 120 Hz or higher.
    public var isProMotion: Bool {
        maximumFramesPerSecond >= 120
    }

    /// The preferred frame rate for rendering at the current display and motion setting.
    ///
    /// Returns the display maximum when motion is unrestricted, or at most 60 FPS when Reduce
    /// Motion is enabled.
    public var preferredFramesPerSecond: Int {
        let maximum = max(1, maximumFramesPerSecond)
        return isReduceMotionEnabled ? min(60, maximum) : maximum
    }
}
