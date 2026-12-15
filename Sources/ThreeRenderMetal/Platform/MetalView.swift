import ThreeMacros

#if canImport(SwiftUI)
    import Foundation
    import Metal
    import SwiftUI
    import ThreeObjects

    @MainActor
    struct MetalViewConfiguration {
        var scene: ThreeObjects.Scene?
        var camera: Camera?
        var parameters: MetalRenderer.Parameters
        var lifecycle: MetalAppLifecycle?
        var onHostReady: ((MetalRenderHost) -> Void)?
        var onFrame: ((CFTimeInterval) -> Void)?
        var onDisplayTraitsChange: ((MetalDisplayTraits) -> Void)?
        var onMemoryWarning: (() -> Void)?
        var onDisplayConfigurationChange: (() -> Void)?
        var onReduceMotionChange: ((Bool) -> Void)?
        var onError: ((Error) -> Void)?

        init(_ view: MetalView) {
            scene = view.scene
            camera = view.camera
            parameters = view.parameters
            lifecycle = view.lifecycle
            onHostReady = view.onHostReady
            onFrame = view.onFrame
            onDisplayTraitsChange = view.onDisplayTraitsChange
            onMemoryWarning = view.onMemoryWarning
            onDisplayConfigurationChange = view.onDisplayConfigurationChange
            onReduceMotionChange = view.onReduceMotionChange
            onError = view.onError
        }
    }

    @MainActor
    final class MetalViewCoordinator {
        private(set) var host: MetalRenderHost?

        func makeView(_ configuration: MetalViewConfiguration) -> PlatformMetalView {
            let device = MTLCreateSystemDefaultDevice()
            let view = PlatformMetalView(frame: .zero, device: device)
            guard device != nil else {
                configuration.onError?(MetalRenderError.noDevice)
                return view
            }
            do {
                let host = try MetalRenderHost(
                    view: view,
                    parameters: configuration.parameters,
                    lifecycle: configuration.lifecycle,
                )
                self.host = host
                apply(configuration, to: host)
                configuration.onHostReady?(host)
                host.start()
            } catch {
                configuration.onError?(error)
            }
            return view
        }

        func update(_ configuration: MetalViewConfiguration) {
            guard let host else { return }
            apply(configuration, to: host)
        }

        func dismantle() {
            host?.dispose()
            host = nil
        }

        private func apply(_ configuration: MetalViewConfiguration, to host: MetalRenderHost) {
            if let scene = configuration.scene {
                host.scene = scene
            }
            if let camera = configuration.camera {
                host.camera = camera
            }
            if let onFrame = configuration.onFrame {
                host.onFrame = onFrame
            }
            if let onDisplayTraitsChange = configuration.onDisplayTraitsChange {
                host.onDisplayTraitsChange = onDisplayTraitsChange
            }
            if let onMemoryWarning = configuration.onMemoryWarning {
                host.onMemoryWarning = onMemoryWarning
            }
            if let onDisplayConfigurationChange = configuration.onDisplayConfigurationChange {
                host.onDisplayConfigurationChange = onDisplayConfigurationChange
            }
            if let onReduceMotionChange = configuration.onReduceMotionChange {
                host.onReduceMotionChange = onReduceMotionChange
            }
        }
    }

    #if os(macOS)
        private struct MetalViewRepresentable: NSViewRepresentable {
            let configuration: MetalViewConfiguration

            func makeCoordinator() -> MetalViewCoordinator {
                MetalViewCoordinator()
            }

            func makeNSView(context: Context) -> PlatformMetalView {
                context.coordinator.makeView(configuration)
            }

            func updateNSView(_ nsView: PlatformMetalView, context: Context) {
                context.coordinator.update(configuration)
            }

            static func dismantleNSView(_ nsView: PlatformMetalView, coordinator: MetalViewCoordinator) {
                coordinator.dismantle()
            }
        }
    #elseif canImport(UIKit)
        private struct MetalViewRepresentable: UIViewRepresentable {
            let configuration: MetalViewConfiguration

            func makeCoordinator() -> MetalViewCoordinator {
                MetalViewCoordinator()
            }

            func makeUIView(context: Context) -> PlatformMetalView {
                context.coordinator.makeView(configuration)
            }

            func updateUIView(_ uiView: PlatformMetalView, context: Context) {
                context.coordinator.update(configuration)
            }

            static func dismantleUIView(_ uiView: PlatformMetalView, coordinator: MetalViewCoordinator) {
                coordinator.dismantle()
            }
        }
    #endif
    @ThreeMemberwiseInit

    /// A SwiftUI view that hosts a ``PlatformMetalView`` and ``MetalRenderHost``.
    ///
    /// The view creates and starts a render host when SwiftUI mounts it. It updates the host's
    /// scene, camera, and callbacks when SwiftUI updates the view, and disposes the host when
    /// SwiftUI removes the view.
    ///
    /// ```js
    /// // SwiftUI is an Apple platform API. Use MetalView in Swift code.
    /// ```
    ///
    /// ```swift
    /// struct ContentView: View {
    ///     var body: some View {
    ///         MetalView(scene: scene, camera: camera)
    ///     }
    /// }
    /// ```
    @MainActor
    public struct MetalView: View {
        @ThreeInit(default: nil)
        let scene: ThreeObjects.Scene?
        @ThreeInit(default: nil)
        let camera: Camera?
        var parameters: MetalRenderer.Parameters = MetalRenderer.Parameters(antialias: true)
        @ThreeInit(default: nil)
        let lifecycle: MetalAppLifecycle?
        @ThreeInit(default: nil)
        let onHostReady: ((MetalRenderHost) -> Void)?
        @ThreeInit(default: nil)
        let onFrame: ((CFTimeInterval) -> Void)?
        @ThreeInit(default: nil)
        let onDisplayTraitsChange: ((MetalDisplayTraits) -> Void)?
        @ThreeInit(default: nil)
        let onMemoryWarning: (() -> Void)?
        @ThreeInit(default: nil)
        let onDisplayConfigurationChange: (() -> Void)?
        @ThreeInit(default: nil)
        let onReduceMotionChange: ((Bool) -> Void)?
        @ThreeInit(default: nil)
        let onError: ((Error) -> Void)?

        public var body: some View {
            MetalViewRepresentable(configuration: MetalViewConfiguration(self))
        }
    }
#endif
