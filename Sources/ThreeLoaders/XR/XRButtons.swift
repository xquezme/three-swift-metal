import Foundation
import ThreeCore
import ThreeRenderMetal

#if os(macOS)
    import AppKit
#elseif os(iOS)
    import UIKit
#endif

/// A native session controlled by a native XR button.
///
/// Call `end()` when the application stops the native session. The button resets its label.
@MainActor
public final class XRButtonSession {
    /// Called when the session ends.
    public var onEnded: (() -> Void)?
    /// Whether the session has ended.
    public private(set) var isEnded = false

    public init() {}

    /// Ends the session and notifies the button.
    public func end() {
        if isEnded { return }
        isEnded = true
        onEnded?()
    }
}

/// Requests a native XR session for a mode and session options.
public typealias XRButtonSessionRequest = @MainActor (String, [String: Any]) async throws -> XRButtonSession

/// Optional native session offer function.
public typealias XRButtonSessionOffer = @MainActor (String, [String: Any]) async throws -> XRButtonSession

/// A native platform button view controlled by the XR button helpers.
///
/// On macOS this wraps an `NSButton`; on iOS it wraps a `UIButton`. On other Apple platforms
/// the element stores the title and click handler without a native control.
@MainActor
public final class XRButtonElement {
    /// The displayed button text.
    public var title: String = "" {
        didSet { applyTitle() }
    }
    /// Whether the button responds to clicks.
    public var enabled: Bool = true {
        didSet { applyEnabled() }
    }
    /// Button opacity in the range 0...1.
    public var opacity: CGFloat = 0.5
    /// The most recently created platform button view, when available.
    public private(set) var nativeButton: AnyObject?
    var clickHandler: (() -> Void)?
    var controller: AnyObject?
    #if os(macOS)
        private var nativeTarget: XRButtonNativeTarget?
    #endif

    public init() {
        #if os(macOS)
            let target = XRButtonNativeTarget { [weak self] in self?.click() }
            let button = NSButton(title: "", target: target, action: #selector(XRButtonNativeTarget.click))
            button.bezelStyle = .rounded
            nativeTarget = target
            nativeButton = button
        #elseif os(iOS)
            let button = UIButton(type: .system)
            button.addAction(UIAction { [weak self] _ in self?.click() }, for: .touchUpInside)
            nativeButton = button
        #endif
    }

    /// Simulates a button click.
    public func click() {
        guard enabled else { return }
        clickHandler?()
    }

    private func applyTitle() {
        #if os(macOS)
            (nativeButton as? NSButton)?.title = title
        #elseif os(iOS)
            (nativeButton as? UIButton)?.setTitle(title, for: .normal)
        #endif
    }

    private func applyEnabled() {
        #if os(macOS)
            (nativeButton as? NSButton)?.isEnabled = enabled
        #elseif os(iOS)
            (nativeButton as? UIButton)?.isEnabled = enabled
        #endif
    }
}

#if os(macOS)
    /// AppKit target-action receiver for the button selector.
    @MainActor
    private final class XRButtonNativeTarget {
        let onClick: () -> Void
        init(onClick: @escaping () -> Void) { self.onClick = onClick }
        @objc func click() { onClick() }
    }
#endif

@MainActor
private final class XRButtonController {
    weak var element: XRButtonElement?
    let startLabel: String
    let stopLabel: String
    let unsupportedLabel: String
    let modes: [String]
    let request: XRButtonSessionRequest?
    let offer: XRButtonSessionOffer?
    var currentSession: XRButtonSession?
    var currentMode: String?

    init(
        element: XRButtonElement,
        startLabel: String,
        stopLabel: String,
        unsupportedLabel: String,
        modes: [String],
        options: [String: Any],
    ) {
        self.element = element
        self.startLabel = startLabel
        self.stopLabel = stopLabel
        self.unsupportedLabel = unsupportedLabel
        self.modes = modes
        self.request = options["requestSession"] as? XRButtonSessionRequest
        self.offer = options["offerSession"] as? XRButtonSessionOffer
        element.opacity = 0.5
        if request != nil {
            element.title = startLabel
            element.enabled = true
            element.clickHandler = { [weak self] in self?.handleClick() }
        } else {
            element.title = unsupportedLabel
            element.enabled = false
        }
        element.controller = self
    }

    private func handleClick() {
        if let session = currentSession {
            session.end()
            return
        }
        let modes = self.modes
        let request = self.request
        let offer = self.offer
        Task { @MainActor in
            for mode in modes {
                if let offer {
                    do {
                        let session = try await offer(mode, [:])
                        self.startSession(session, mode: mode)
                        return
                    } catch { continue }
                }
                guard let request else { continue }
                do {
                    let session = try await request(mode, [:])
                    self.startSession(session, mode: mode)
                    return
                } catch { continue }
            }
        }
    }

    private func startSession(_ session: XRButtonSession, mode: String) {
        currentSession = session
        currentMode = mode
        element?.title = stopLabel
        session.onEnded = { [weak self, weak session] in
            guard let self, let session, self.currentSession === session else { return }
            self.currentSession = nil
            self.currentMode = nil
            self.element?.title = self.startLabel
        }
    }
}

/// Native equivalent of the WebXR `VRButton` helper.
@MainActor
public enum VRButton {
    /// Creates a native button that requests an immersive VR session.
    public static func createButton(renderer: MetalRenderer, sessionInit: [String: Any] = [:]) -> XRButtonElement {
        _ = renderer
        let element = XRButtonElement()
        _ = XRButtonController(
            element: element,
            startLabel: "ENTER VR",
            stopLabel: "EXIT VR",
            unsupportedLabel: "VR NOT SUPPORTED",
            modes: ["immersive-vr"],
            options: sessionInit,
        )
        return element
    }
}

/// Native equivalent of the WebXR `ARButton` helper.
@MainActor
public enum ARButton {
    /// Creates a native button that requests an immersive AR session.
    public static func createButton(renderer: MetalRenderer, sessionInit: [String: Any] = [:]) -> XRButtonElement {
        _ = renderer
        let element = XRButtonElement()
        _ = XRButtonController(
            element: element,
            startLabel: "START AR",
            stopLabel: "STOP AR",
            unsupportedLabel: "AR NOT SUPPORTED",
            modes: ["immersive-ar"],
            options: sessionInit,
        )
        return element
    }
}

/// Native equivalent of the WebXR `XRButton` helper.
@MainActor
public enum XRButton {
    /// Creates a native button that prefers an immersive AR session and falls back to VR.
    public static func createButton(renderer: MetalRenderer, sessionInit: [String: Any] = [:]) -> XRButtonElement {
        _ = renderer
        let element = XRButtonElement()
        _ = XRButtonController(
            element: element,
            startLabel: "START XR",
            stopLabel: "STOP XR",
            unsupportedLabel: "XR NOT SUPPORTED",
            modes: ["immersive-ar", "immersive-vr"],
            options: sessionInit,
        )
        return element
    }
}
