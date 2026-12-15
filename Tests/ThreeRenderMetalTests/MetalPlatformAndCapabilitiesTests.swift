#if canImport(Metal)
    import CoreGraphics
    import Metal
    import MetalKit
    import Testing
    import ThreeGeometries
    import ThreeMaterials
    import ThreeMath
    import ThreeObjects
    import ThreeRenderMetal
    import ThreeSnapshotTesting

    #if canImport(AppKit)
        import AppKit
    #endif

    @MainActor
    @Suite("Metal platform and capabilities")
    struct MetalPlatformAndCapabilitiesTests {
        @Test("Device capabilities describe the renderer device")
        func deviceCapabilities() throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let renderer = try MetalRenderer(offscreenWidth: 16, offscreenHeight: 16)
            let capabilities = renderer.deviceCapabilities
            #expect(!capabilities.name.isEmpty)
            #expect(capabilities.maxBufferLength > 0)
            #expect(capabilities.maxThreadsPerThreadgroup.width > 0)
            #if targetEnvironment(simulator)
                // The iOS Simulator reports no recommended working-set size.
                #expect(capabilities.recommendedMaxWorkingSetSize >= 0)
            #else
                #expect(capabilities.recommendedMaxWorkingSetSize > 0)
            #endif
            #expect(capabilities.supportedSampleCounts.contains(4))
            #expect(!renderer.isCapturing)
            #expect(MetalCaptureError.alreadyCapturing.description.contains("already"))
        }

        @Test("Offscreen canvas supports multisampling and readback")
        func multisampledOffscreenCanvas() async throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let canvas = try OffscreenMetalCanvas(
                device: device,
                width: 32,
                height: 32,
                sampleCount: 4,
            )
            #expect(canvas.sampleCount == 4)
            #expect(canvas.texture.width == 32)
            #expect(canvas.texture.height == 32)
            let renderer = try MetalRenderer(canvas: canvas)
            renderer.setClearColor(Color(1, 0.5, 0))
            renderer.clear()
            let readback = try await renderer.readPixels()
            #expect(readback.width == 32)
            #expect(readback.height == 32)
            let center = (16 * 32 + 16) * 4
            #expect(readback.pixels[center] > 200)
            #expect(readback.pixels[center + 2] < 20)
        }

        @Test("Antialiasing smooths primitive edges compared with single-sample rendering")
        func antialiasingEdges() async throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            func intermediatePixelCount(antialias: Bool) async throws -> Int {
                let renderer = try MetalRenderer(
                    offscreenWidth: 128,
                    offscreenHeight: 128,
                    parameters: .init(antialias: antialias),
                )
                let scene = Scene()
                scene.background = Color(0, 0, 0)
                let plane = Mesh(
                    PlaneGeometry(1.6, 1.6),
                    MeshBasicMaterial(parameters: .init(color: 0xffffff)),
                )
                plane.rotation.z = 0.35
                scene.add(plane)
                let camera = OrthographicCamera(-1, 1, 1, -1, 0.1, 10)
                camera.position.set(0, 0, 2)
                renderer.render(scene, camera)
                let readback = try await renderer.readPixels()
                var count = 0
                for index in stride(from: 0, to: readback.pixels.count, by: 4) {
                    let value = readback.pixels[index]
                    if value > 10 && value < 245 { count += 1 }
                }
                return count
            }
            let plain = try await intermediatePixelCount(antialias: false)
            let smooth = try await intermediatePixelCount(antialias: true)
            #expect(plain == 0)
            #expect(smooth > 0)
        }

        @Test("Async render target readback matches synchronous readback")
        func asyncTargetReadback() async throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let renderer = try MetalRenderer(offscreenWidth: 32, offscreenHeight: 32)
            let target = try MetalRenderTarget(width: 32, height: 32, sampleCount: 4)
            renderer.setRenderTarget(target)
            renderer.setClearColor(Color(0.25, 0.5, 0.75))
            renderer.clear()
            let asyncReadback = try await renderer.readRenderTargetPixelsAsync(target)
            let syncReadback = try renderer.readRenderTargetPixels(target)
            #expect(asyncReadback == syncReadback)
            #expect(asyncReadback.width == 32)
            #expect(asyncReadback.height == 32)
        }

        @Test("Display traits report Retina scale, ProMotion, Reduce Motion, and displays")
        func displayTraits() {
            let current = MetalDisplayTraits.current
            #expect(current.pixelScale > 0)
            #expect(current.nativeScale > 0)
            #expect(current.maximumFramesPerSecond >= 60)
            #expect(current.displayCount >= 0)
            #expect(current.isProMotion == (current.maximumFramesPerSecond >= 120))
            #expect(
                current.preferredFramesPerSecond
                    == (current.isReduceMotionEnabled
                        ? min(60, current.maximumFramesPerSecond)
                        : current.maximumFramesPerSecond)
            )

            let proMotion = MetalDisplayTraits(
                pixelScale: 3,
                nativeScale: 3,
                maximumFramesPerSecond: 120,
                displayCount: 2,
                isReduceMotionEnabled: false,
                screenPixelSize: CGPoint(x: 2796, y: 1290),
                screenPointSize: CGPoint(x: 932, y: 430),
            )
            #expect(proMotion.isProMotion)
            #expect(proMotion.preferredFramesPerSecond == 120)
            #expect(proMotion.displayCount == 2)
            #expect(proMotion.screenPixelSize == CGPoint(x: 2796, y: 1290))

            let reduced = MetalDisplayTraits(
                pixelScale: 2,
                nativeScale: 2,
                maximumFramesPerSecond: 120,
                displayCount: 1,
                isReduceMotionEnabled: true,
            )
            #expect(reduced.isProMotion)
            #expect(reduced.preferredFramesPerSecond == 60)
        }

        @Test("Platform view and render host expose current display traits")
        func viewDisplayTraits() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let view = PlatformMetalView(frame: CGRect(x: 0, y: 0, width: 32, height: 32), device: device)
            let traits = view.refreshDisplayTraits()
            #expect(view.displayTraits == traits)
            #expect(view.preferredFramesPerSecond == traits.preferredFramesPerSecond)
            let lifecycle = MetalAppLifecycle(center: NotificationCenter())
            #expect(lifecycle.isReduceMotionEnabled == MetalDisplayTraits.current.isReduceMotionEnabled)
            let host = try MetalRenderHost(view: view, lifecycle: lifecycle)
            #expect(host.displayTraits == view.displayTraits)
            lifecycle.stop()
        }

        #if os(macOS)
            @Test("Lifecycle monitor emits Reduce Motion changes")
            func lifecycleReduceMotion() async throws {
                let center = NotificationCenter()
                var reduceMotion = false
                let lifecycle = MetalAppLifecycle(
                    center: center,
                    traitsProvider: {
                        MetalDisplayTraits(
                            pixelScale: 2,
                            nativeScale: 2,
                            maximumFramesPerSecond: 120,
                            displayCount: 1,
                            isReduceMotionEnabled: reduceMotion,
                        )
                    },
                )
                #expect(!lifecycle.isReduceMotionEnabled)
                var iterator = lifecycle.events.makeAsyncIterator()
                reduceMotion = true
                NSWorkspace.shared.notificationCenter.post(
                    name: NSWorkspace.accessibilityDisplayOptionsDidChangeNotification,
                    object: nil,
                )
                let event = await iterator.next()
                #expect(event == .reduceMotionChanged(true))
                #expect(lifecycle.isReduceMotionEnabled)
                lifecycle.stop()
            }
        #endif

        @Test("Render target async readback uses the renderer command queue")
        func renderTargetAsyncReadback() async throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let renderer = try MetalRenderer(offscreenWidth: 16, offscreenHeight: 16)
            let target = try MetalRenderTarget(width: 16, height: 16)
            renderer.setRenderTarget(target)
            renderer.setClearColor(Color(1, 0, 0))
            renderer.clear()
            let readback = try await renderer.readRenderTargetPixelsAsync()
            #expect(readback.width == 16)
            #expect(readback.pixels[0] > 200)
            #expect(readback.pixels[2] < 20)
        }

        @Test("Platform view and canvas expose MetalKit configuration")
        func platformViewConfiguration() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let view = PlatformMetalView(frame: CGRect(x: 0, y: 0, width: 64, height: 64), device: device)
            #expect(view.colorPixelFormat == .bgra8Unorm_srgb)
            #expect(view.depthStencilPixelFormat == .depth32Float)
            #expect(view.sampleCount == 4)
            #expect(view.framebufferOnly)
            #expect(view.isPaused)
            let canvas = MTKViewCanvas(view: view)
            #expect(canvas.sampleCount == 4)
            #expect(canvas.pixelFormat == .bgra8Unorm_srgb)
            canvas.drawableSize = CGSize(width: 128, height: 64)
            #expect(view.drawableSize == CGSize(width: 128, height: 64))
        }

        #if os(macOS)
            @Test("Platform Metal view forwards lifecycle pause and resume to the render host")
            func renderHostLifecycle() async throws {
                let device = try #require(MTLCreateSystemDefaultDevice())
                let center = NotificationCenter()
                let lifecycle = MetalAppLifecycle(center: center)
                let view = PlatformMetalView(frame: CGRect(x: 0, y: 0, width: 32, height: 32), device: device)
                let host = try MetalRenderHost(view: view, lifecycle: lifecycle)
                host.start()
                #expect(host.isStarted)
                #expect(!view.isPaused)

                center.post(name: NSApplication.willResignActiveNotification, object: nil)
                for _ in 0..<100 where !view.isPaused {
                    try await Task.sleep(for: .milliseconds(10))
                }
                #expect(lifecycle.state == .inactive)
                #expect(view.isPaused)

                center.post(name: NSApplication.didBecomeActiveNotification, object: nil)
                for _ in 0..<100 where view.isPaused {
                    try await Task.sleep(for: .milliseconds(10))
                }
                #expect(lifecycle.state == .active)
                #expect(!view.isPaused)

                host.stop()
                #expect(!host.isStarted)
                #expect(view.isPaused)
                lifecycle.stop()
            }
        #endif

        #if os(macOS)
            @Test("Lifecycle monitor emits screen configuration changes")
            func lifecycleDisplayChange() async throws {
                let center = NotificationCenter()
                let lifecycle = MetalAppLifecycle(center: center)
                var iterator = lifecycle.events.makeAsyncIterator()
                center.post(name: NSApplication.didChangeScreenParametersNotification, object: nil)
                let event = await iterator.next()
                #expect(event == .displayConfigurationChanged)
                lifecycle.stop()
            }
        #endif

        @Test("Platform events carry normalized input data")
        func eventValues() async {
            var modifiers: MetalModifiers = [.shift, .command]
            modifiers.insert(.option)
            let pointer = MetalPointerEvent(
                phase: .began,
                location: CGPoint(x: 10, y: 20),
                pixelLocation: CGPoint(x: 20, y: 40),
                button: .primary,
                modifiers: modifiers,
                timestamp: 1.5,
                pointerId: 7,
                pressure: 0.5,
            )
            #expect(pointer.location == CGPoint(x: 10, y: 20))
            #expect(pointer.pixelLocation == CGPoint(x: 20, y: 40))
            #expect(pointer.modifiers.contains(.shift))
            #expect(pointer.modifiers.contains(.command))
            #expect(!pointer.modifiers.contains(.control))
            let key = MetalKeyEvent(phase: .down, keyCode: 13, characters: "w", isRepeat: true)
            #expect(key.phase == .down)
            #expect(key.isRepeat)
            let scroll = MetalScrollEvent(
                location: CGPoint(x: 0, y: 0),
                pixelLocation: CGPoint(x: 0, y: 0),
                deltaX: 1,
                deltaY: -2,
                isPrecise: true,
            )
            #expect(scroll.deltaY == -2)
            let gesture = MetalGestureEvent(
                kind: .pinch,
                value: 1.2,
                location: CGPoint(x: 4, y: 5),
                pixelLocation: CGPoint(x: 8, y: 10),
                isActive: true,
            )
            let events: [MetalViewEvent] = [
                .pointer(pointer),
                .key(key),
                .scroll(scroll),
                .gesture(gesture),
            ]
            #expect(events.count == 4)
            let recorder = MetalFrameMetricsRecorder(capacity: 4)
            await recorder.record(0)
            await recorder.record(0.5)
            await recorder.record(1.0)
            await recorder.record(1.25)
            await recorder.record(1.75)
            let metrics = await recorder.snapshot()
            #expect(metrics.frameCount == 4)
            #expect(metrics.minimumFrameTime == 0.25)
            #expect(metrics.maximumFrameTime == 0.5)
            #expect(abs(metrics.averageFrameTime - 0.4166666667) < 0.001)
            #expect(abs(metrics.framesPerSecond - 2.4) < 0.01)
            await recorder.reset()
            let empty = await recorder.snapshot()
            #expect(empty.frameCount == 0)
            #expect(empty.framesPerSecond == 0)
        }
    }
#endif
