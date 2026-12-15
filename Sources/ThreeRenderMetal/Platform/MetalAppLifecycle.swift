import Foundation

#if canImport(UIKit)
    import UIKit
#elseif canImport(AppKit)
    import AppKit
#endif

/// Tracks application lifecycle transitions and system memory warnings for a Metal render host.
///
/// Observers are registered on the main notification center and forwarded as an `AsyncStream`
/// of lifecycle events so render hosts can pause, resume, and release GPU resources using
/// structured concurrency.
@MainActor
public final class MetalAppLifecycle {
    /// The coarse application lifecycle state.
    public enum State: Sendable, Equatable {
        /// The application is active and accepting events.
        case active
        /// The application is transitioning or inactive.
        case inactive
        /// The application is in the background.
        case background
        /// The application is terminating.
        case terminated
    }

    /// A lifecycle event emitted by the monitor.
    public enum Event: Sendable, Equatable {
        /// The application moved to a new lifecycle state.
        case stateChanged(State)
        /// The system reported a memory warning.
        case memoryWarning
        /// The display configuration or screen parameters changed.
        case displayConfigurationChanged
        /// The Reduce Motion accessibility setting changed.
        case reduceMotionChanged(Bool)
    }

    /// The current application lifecycle state.
    public private(set) var state: State

    /// Whether the Reduce Motion accessibility setting is currently enabled.
    public private(set) var isReduceMotionEnabled: Bool

    /// A stream of lifecycle events. The stream remains open until `stop()` is called.
    public let events: AsyncStream<Event>

    private let continuation: AsyncStream<Event>.Continuation
    private let center: NotificationCenter
    private let traitsProvider: @MainActor () -> MetalDisplayTraits
    private var observers: [NSObjectProtocol] = []
    #if canImport(AppKit)
        private var workspaceObservers: [NSObjectProtocol] = []
    #endif
    private var isObserving = false

    /// Creates a lifecycle monitor for the given notification center.
    ///
    /// - Parameters:
    ///   - center: The notification center that delivers application lifecycle notifications.
    ///   - traitsProvider: An optional display-traits provider used to read Reduce Motion state.
    ///     Defaults to `MetalDisplayTraits.current`.
    public init(
        center: NotificationCenter = .default,
        traitsProvider: (@MainActor () -> MetalDisplayTraits)? = nil,
    ) {
        let provider = traitsProvider ?? { MetalDisplayTraits.current }
        let (stream, continuation) = AsyncStream.makeStream(of: Event.self)
        self.center = center
        self.traitsProvider = provider
        self.events = stream
        self.continuation = continuation
        #if canImport(UIKit)
            switch UIApplication.shared.applicationState {
            case .active:
                self.state = .active
            case .inactive:
                self.state = .inactive
            case .background:
                self.state = .background
            @unknown default:
                self.state = .inactive
            }
        #elseif canImport(AppKit)
            self.state = NSApplication.shared.isRunning && !NSApplication.shared.isActive ? .inactive : .active
        #else
            self.state = .active
        #endif
        self.isReduceMotionEnabled = provider().isReduceMotionEnabled
        registerObservers()
    }

    /// Whether the application is currently active.
    public var isActive: Bool { state == .active }

    /// Stops observing notifications and finishes the event stream.
    public func stop() {
        guard isObserving else { return }
        let tokens = observers
        observers.removeAll()
        isObserving = false
        for token in tokens {
            center.removeObserver(token)
        }
        #if canImport(AppKit)
            let workspaceTokens = workspaceObservers
            workspaceObservers.removeAll()
            for token in workspaceTokens {
                NSWorkspace.shared.notificationCenter.removeObserver(token)
            }
        #endif
        continuation.finish()
    }

    private func registerObservers() {
        guard !isObserving else { return }
        isObserving = true
        #if canImport(UIKit)
            observe(UIApplication.didBecomeActiveNotification) { [weak self] in
                self?.transition(to: .active)
            }
            observe(UIApplication.willResignActiveNotification) { [weak self] in
                self?.transition(to: .inactive)
            }
            observe(UIApplication.didEnterBackgroundNotification) { [weak self] in
                self?.transition(to: .background)
            }
            observe(UIApplication.willEnterForegroundNotification) { [weak self] in
                self?.transition(to: .inactive)
            }
            observe(UIApplication.didReceiveMemoryWarningNotification) { [weak self] in
                self?.emit(.memoryWarning)
            }
            #if os(iOS)
                observe(UIDevice.orientationDidChangeNotification) { [weak self] in
                    self?.emit(.displayConfigurationChanged)
                }
            #endif
            #if !os(visionOS)
                observe(UIScreen.didConnectNotification) { [weak self] in
                    self?.emit(.displayConfigurationChanged)
                }
                observe(UIScreen.didDisconnectNotification) { [weak self] in
                    self?.emit(.displayConfigurationChanged)
                }
                observe(UIScreen.modeDidChangeNotification) { [weak self] in
                    self?.emit(.displayConfigurationChanged)
                }
            #endif
            observe(UIAccessibility.reduceMotionStatusDidChangeNotification) { [weak self] in
                self?.refreshReduceMotion()
            }
        #elseif canImport(AppKit)
            observe(NSApplication.didBecomeActiveNotification) { [weak self] in
                self?.transition(to: .active)
            }
            observe(NSApplication.willResignActiveNotification) { [weak self] in
                self?.transition(to: .inactive)
            }
            observe(NSApplication.didHideNotification) { [weak self] in
                self?.transition(to: .background)
            }
            observe(NSApplication.willUnhideNotification) { [weak self] in
                self?.transition(to: .inactive)
            }
            observe(NSApplication.willTerminateNotification) { [weak self] in
                self?.transition(to: .terminated)
            }
            observe(NSApplication.didChangeScreenParametersNotification) { [weak self] in
                self?.emit(.displayConfigurationChanged)
            }
            observeWorkspace(NSWorkspace.accessibilityDisplayOptionsDidChangeNotification) { [weak self] in
                self?.refreshReduceMotion()
            }
        #endif
    }

    private func refreshReduceMotion() {
        let current = traitsProvider().isReduceMotionEnabled
        guard current != isReduceMotionEnabled else { return }
        isReduceMotionEnabled = current
        emit(.reduceMotionChanged(current))
    }

    #if canImport(AppKit)
        private func observeWorkspace(_ name: Notification.Name, action: @escaping @MainActor () -> Void) {
            let workspaceCenter = NSWorkspace.shared.notificationCenter
            let token = workspaceCenter.addObserver(forName: name, object: nil, queue: nil) { _ in
                if Thread.isMainThread {
                    MainActor.assumeIsolated {
                        action()
                    }
                } else {
                    Task { @MainActor in
                        action()
                    }
                }
            }
            workspaceObservers.append(token)
        }
    #endif

    private func observe(_ name: Notification.Name, action: @escaping @MainActor () -> Void) {
        let token = center.addObserver(forName: name, object: nil, queue: nil) { _ in
            if Thread.isMainThread {
                MainActor.assumeIsolated {
                    action()
                }
            } else {
                Task { @MainActor in
                    action()
                }
            }
        }
        observers.append(token)
    }

    private func transition(to newState: State) {
        guard newState != state else { return }
        state = newState
        emit(.stateChanged(newState))
    }

    private func emit(_ event: Event) {
        continuation.yield(event)
    }
}
