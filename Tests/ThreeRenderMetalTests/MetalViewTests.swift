#if canImport(SwiftUI)
    import Foundation
    import SwiftUI
    import Testing
    import ThreeObjects
    @testable import ThreeRenderMetal

    @MainActor
    @Suite("MetalView")
    struct MetalViewTests {
        @Test("Defaults configure an antialiased Metal view")
        func defaults() {
            let view = MetalView()
            #expect(view.scene == nil)
            #expect(view.camera == nil)
            #expect(view.parameters.antialias)
            _ = view.body
        }

        @Test("Coordinator creates, updates, and disposes the render host")
        func coordinatorLifecycle() throws {
            let lifecycle = MetalAppLifecycle(center: NotificationCenter())
            let scene = ThreeObjects.Scene()
            let camera = PerspectiveCamera()
            var hostReady = false
            let configuration = MetalViewConfiguration(
                MetalView(
                    scene: scene,
                    camera: camera,
                    lifecycle: lifecycle,
                    onHostReady: { _ in hostReady = true },
                )
            )
            let coordinator = MetalViewCoordinator()
            let platformView = coordinator.makeView(configuration)
            #expect(coordinator.host != nil)
            #expect(coordinator.host?.scene === scene)
            #expect(coordinator.host?.camera === camera)
            #expect(hostReady)
            let updatedScene = ThreeObjects.Scene()
            let updatedCamera = OrthographicCamera()
            let updated = MetalViewConfiguration(
                MetalView(
                    scene: updatedScene,
                    camera: updatedCamera,
                    lifecycle: lifecycle,
                )
            )
            coordinator.update(updated)
            #expect(coordinator.host?.scene === updatedScene)
            #expect(coordinator.host?.camera === updatedCamera)
            coordinator.dismantle()
            #expect(coordinator.host == nil)
            _ = platformView
            lifecycle.stop()
        }

        @Test("Updates preserve callbacks installed by onHostReady")
        func preservesHostCallbacks() throws {
            let lifecycle = MetalAppLifecycle(center: NotificationCenter())
            let scene = ThreeObjects.Scene()
            let camera = PerspectiveCamera()
            var frames = 0
            let first = MetalViewConfiguration(
                MetalView(
                    scene: scene,
                    camera: camera,
                    lifecycle: lifecycle,
                    onHostReady: { host in
                        host.onFrame = { _ in frames += 1 }
                    },
                )
            )
            let coordinator = MetalViewCoordinator()
            _ = coordinator.makeView(first)
            let updatedScene = ThreeObjects.Scene()
            let updatedCamera = PerspectiveCamera()
            coordinator.update(
                MetalViewConfiguration(
                    MetalView(
                        scene: updatedScene,
                        camera: updatedCamera,
                        lifecycle: lifecycle,
                    )
                )
            )
            coordinator.host?.onFrame?(0)
            #expect(frames == 1)
            #expect(coordinator.host?.scene === updatedScene)
            #expect(coordinator.host?.camera === updatedCamera)
            coordinator.dismantle()
            lifecycle.stop()
        }
    }

#endif
