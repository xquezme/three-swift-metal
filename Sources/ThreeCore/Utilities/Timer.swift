import CoreGraphics
import Foundation

/// A timer with explicit update and query methods.
///
/// ```js
/// const timer = new THREE.Timer();
/// timer.update();
/// const delta = timer.getDelta();
/// ```
///
/// ```swift
/// let timer = Timer()
/// timer.update()
/// let delta = timer.getDelta()
/// ```
///
/// The browser Page Visibility integration is not available on Apple platforms;
/// `connect()` and `disconnect()` are retained as no-ops so the API translates.
@MainActor
public final class Timer {
    private var _previousTime: CGFloat = 0
    private var _currentTime: CGFloat = 0
    private var _startTime: CGFloat = 0
    private var _delta: CGFloat = 0
    private var _elapsed: CGFloat = 0
    private var _timescale: CGFloat = 1
    private let now: () -> CGFloat

    public init(now: @escaping () -> CGFloat = { CGFloat(ProcessInfo.processInfo.systemUptime) * 1000 }) {
        self.now = now
        _startTime = now()
    }

    /// Connects the timer to a visibility source.
    public func connect() {}

    /// Disconnects the timer from any visibility source.
    public func disconnect() {}

    /// Returns the time delta in seconds.
    public func getDelta() -> CGFloat {
        _delta / 1000
    }

    /// Returns the elapsed time in seconds.
    public func getElapsed() -> CGFloat {
        _elapsed / 1000
    }

    /// Returns the timescale.
    public func getTimescale() -> CGFloat {
        _timescale
    }

    /// Sets the timescale applied to delta values.
    @discardableResult
    public func setTimescale(_ timescale: CGFloat) -> Self {
        _timescale = timescale
        return self
    }

    /// Resets the time computation for the current simulation step.
    @discardableResult
    public func reset() -> Self {
        _currentTime = now() - _startTime
        return self
    }

    /// Frees internal resources.
    public func dispose() {
        disconnect()
    }

    /// Updates the internal state of the timer.
    @discardableResult
    public func update(_ timestamp: CGFloat? = nil) -> Self {
        _previousTime = _currentTime
        _currentTime = (timestamp ?? now()) - _startTime
        _delta = (_currentTime - _previousTime) * _timescale
        _elapsed += _delta
        return self
    }
}
