import CoreGraphics
import Foundation

/// A clock that tracks elapsed time and frame deltas in seconds.
///
/// ```js
/// const clock = new THREE.Clock();
/// clock.start();
/// const delta = clock.getDelta();
/// ```
///
/// ```swift
/// let clock = Clock()
/// clock.start()
/// let delta = clock.getDelta()
/// ```
///
/// Prefer `Timer` for new code.
@MainActor
public final class Clock {
    /// Whether the clock starts automatically when `getDelta()` is first called.
    public var autoStart: Bool

    /// The time at which `start()` was last called, in milliseconds.
    public var startTime: CGFloat = 0

    /// The time at which the clock was last sampled, in milliseconds.
    public var oldTime: CGFloat = 0

    /// The total time the clock has been running, in seconds.
    public var elapsedTime: CGFloat = 0

    /// Whether the clock is running.
    public var running: Bool = false

    private let now: () -> CGFloat

    public init(
        _ autoStart: Bool = true,
        now: @escaping () -> CGFloat = { CGFloat(ProcessInfo.processInfo.systemUptime) * 1000 },
    ) {
        self.autoStart = autoStart
        self.now = now
    }

    /// Starts the clock.
    public func start() {
        startTime = now()
        oldTime = startTime
        elapsedTime = 0
        running = true
    }

    /// Stops the clock.
    public func stop() {
        _ = getElapsedTime()
        running = false
        autoStart = false
    }

    /// Returns the elapsed time in seconds.
    public func getElapsedTime() -> CGFloat {
        _ = getDelta()
        return elapsedTime
    }

    /// Returns the delta time in seconds.
    public func getDelta() -> CGFloat {
        var diff: CGFloat = 0

        if autoStart && !running {
            start()
            return 0
        }

        if running {
            let newTime = now()
            diff = (newTime - oldTime) / 1000
            oldTime = newTime
            elapsedTime += diff
        }

        return diff
    }
}
