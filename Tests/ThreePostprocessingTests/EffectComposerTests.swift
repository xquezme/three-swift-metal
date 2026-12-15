#if canImport(Metal)
    import Metal
    import Testing
    import ThreeCore
    import ThreeMaterials
    import ThreeMath
    import ThreeObjects
    import ThreePostprocessing
    import ThreeRenderMetal
    import ThreeTextures
    import CoreGraphics

    @MainActor
    private final class Recorder {
        var calls: [String] = []
        var flags: [(id: String, renderToScreen: Bool)] = []
        var sizes: [(id: String, width: Int, height: Int)] = []
        var deltas: [CGFloat] = []

        func resetCalls() {
            calls.removeAll()
            flags.removeAll()
            deltas.removeAll()
        }
    }

    @MainActor
    private final class RecordingPass: Pass {
        let id: String
        let recorder: Recorder

        init(id: String, recorder: Recorder, needsSwap: Bool = true) {
            self.id = id
            self.recorder = recorder
            super.init()
            self.needsSwap = needsSwap
        }

        override func setSize(width: Int, height: Int) {
            recorder.sizes.append((id, width, height))
        }

        override func render(
            renderer: MetalRenderer,
            writeBuffer: MetalRenderTarget,
            readBuffer: MetalRenderTarget,
            deltaTime: CGFloat,
            maskActive: Bool,
        ) {
            recorder.calls.append(id)
            recorder.flags.append((id, renderToScreen))
            recorder.deltas.append(deltaTime)
        }
    }

    @MainActor
    @Suite("EffectComposer")
    struct EffectComposerTests {
        @Test("Default buffers match the canvas size and pixel format")
        func defaultBuffers() throws {
            let renderer = try makeTestRenderer(width: 40, height: 30)
            let composer = try EffectComposer(renderer: renderer)
            #expect(composer.renderer === renderer)
            #expect(composer.renderTarget1.width == 40)
            #expect(composer.renderTarget1.height == 30)
            #expect(composer.renderTarget2.width == 40)
            #expect(composer.renderTarget2.height == 30)
            #expect(composer.renderTarget1.pixelFormat == renderer.canvas.pixelFormat)
            #expect(composer.renderTarget2.pixelFormat == renderer.canvas.pixelFormat)
            #expect(composer.renderTarget1.depthFormat == .depth32Float)
            #expect(composer.renderTarget2.depthFormat == .depth32Float)
            #expect(composer.renderTarget1.texture.name == "EffectComposer.rt1")
            #expect(composer.renderTarget2.texture.name == "EffectComposer.rt2")
            #expect(composer.writeBuffer === composer.renderTarget1)
            #expect(composer.readBuffer === composer.renderTarget2)
            #expect(composer.renderToScreen)
            #expect(composer.passes.isEmpty)
        }

        @Test("An explicit render target supplies dimensions and formats")
        func explicitRenderTarget() throws {
            let renderer = try makeTestRenderer(width: 40, height: 30)
            let template = try MetalRenderTarget(
                width: 16,
                height: 12,
                pixelFormat: .rgba8Unorm,
                depthFormat: .invalid,
            )
            let composer = try EffectComposer(renderer: renderer, renderTarget: template)
            #expect(composer.renderTarget1 === template)
            #expect(composer.renderTarget2 !== template)
            #expect(composer.renderTarget2.width == 16)
            #expect(composer.renderTarget2.height == 12)
            #expect(composer.renderTarget2.pixelFormat == .rgba8Unorm)
            #expect(composer.renderTarget2.depthFormat == .invalid)
            #expect(composer.renderTarget2.texture.name == "EffectComposer.rt2")
            #expect(composer.writeBuffer === template)
            #expect(composer.readBuffer === composer.renderTarget2)
        }

        @Test("swapBuffers exchanges read and write buffers")
        func swapBuffers() throws {
            let renderer = try makeTestRenderer()
            let composer = try EffectComposer(renderer: renderer)
            composer.swapBuffers()
            #expect(composer.readBuffer === composer.renderTarget1)
            #expect(composer.writeBuffer === composer.renderTarget2)
            composer.swapBuffers()
            #expect(composer.readBuffer === composer.renderTarget2)
            #expect(composer.writeBuffer === composer.renderTarget1)
        }

        @Test("Pass ordering, enabled flags, and renderToScreen assignment")
        func passOrderingAndEnabled() throws {
            let renderer = try makeTestRenderer(width: 64, height: 48)
            let composer = try EffectComposer(renderer: renderer)
            let recorder = Recorder()
            let a = RecordingPass(id: "A", recorder: recorder, needsSwap: true)
            let b = RecordingPass(id: "B", recorder: recorder, needsSwap: false)
            let c = RecordingPass(id: "C", recorder: recorder, needsSwap: false)
            composer.addPass(a)
            composer.addPass(b)
            composer.insertPass(c, 1)

            #expect(composer.passes.count == 3)
            #expect(composer.passes[0] === a)
            #expect(composer.passes[1] === c)
            #expect(composer.passes[2] === b)
            #expect(recorder.sizes.count == 3)
            #expect(recorder.sizes.allSatisfy { $0.width == 64 && $0.height == 48 })

            composer.render(deltaTime: 0.25)
            #expect(recorder.calls == ["A", "C", "B"])
            #expect(recorder.flags.map(\.id) == ["A", "C", "B"])
            #expect(recorder.flags.map(\.renderToScreen) == [false, false, true])
            #expect(recorder.deltas == [0.25, 0.25, 0.25])
            #expect(composer.readBuffer === composer.renderTarget1)
            #expect(composer.writeBuffer === composer.renderTarget2)

            recorder.resetCalls()
            b.enabled = false
            composer.render(deltaTime: 0.5)
            #expect(recorder.calls == ["A", "C"])
            #expect(recorder.flags.map(\.renderToScreen) == [false, true])
            #expect(recorder.deltas == [0.5, 0.5])

            recorder.resetCalls()
            c.enabled = false
            composer.render(deltaTime: 0.75)
            #expect(recorder.calls == ["A"])
            #expect(recorder.flags.map(\.renderToScreen) == [true])
            #expect(recorder.deltas == [0.75])
            #expect(composer.readBuffer === composer.renderTarget1)
            #expect(composer.writeBuffer === composer.renderTarget2)
        }

        @Test("isLastEnabledPass accounts for later disabled passes")
        func lastEnabledPass() throws {
            let renderer = try makeTestRenderer()
            let composer = try EffectComposer(renderer: renderer)
            let recorder = Recorder()
            let a = RecordingPass(id: "A", recorder: recorder)
            let b = RecordingPass(id: "B", recorder: recorder)
            let c = RecordingPass(id: "C", recorder: recorder)
            composer.addPass(a)
            composer.addPass(b)
            composer.addPass(c)

            #expect(composer.isLastEnabledPass(2))
            #expect(!composer.isLastEnabledPass(1))
            #expect(!composer.isLastEnabledPass(0))
            c.enabled = false
            #expect(composer.isLastEnabledPass(1))
            b.enabled = false
            #expect(composer.isLastEnabledPass(0))
            #expect(composer.isLastEnabledPass(2))
        }

        @Test("insertPass and removePass keep identity and clamp indices")
        func insertAndRemove() throws {
            let renderer = try makeTestRenderer()
            let composer = try EffectComposer(renderer: renderer)
            let recorder = Recorder()
            let a = RecordingPass(id: "A", recorder: recorder)
            let b = RecordingPass(id: "B", recorder: recorder)
            let c = RecordingPass(id: "C", recorder: recorder)
            composer.addPass(a)
            composer.addPass(b)
            composer.insertPass(c, 99)
            #expect(composer.passes[2] === c)

            composer.removePass(a)
            #expect(composer.passes.count == 2)
            #expect(composer.passes[0] === b)
            #expect(composer.passes[1] === c)

            composer.insertPass(a, -4)
            #expect(composer.passes[0] === a)

            let missing = RecordingPass(id: "Missing", recorder: recorder)
            composer.removePass(missing)
            #expect(composer.passes.count == 3)
        }

        @Test("setSize recreates buffers, keeps buffer roles, and resizes passes")
        func setSize() throws {
            let renderer = try makeTestRenderer(width: 64, height: 48)
            let composer = try EffectComposer(renderer: renderer)
            let recorder = Recorder()
            let pass = RecordingPass(id: "A", recorder: recorder)
            composer.addPass(pass)
            let oldTarget1 = composer.renderTarget1
            let oldTarget2 = composer.renderTarget2

            composer.setSize(width: 30, height: 20)

            #expect(composer.renderTarget1 !== oldTarget1)
            #expect(composer.renderTarget2 !== oldTarget2)
            #expect(composer.renderTarget1.width == 30)
            #expect(composer.renderTarget1.height == 20)
            #expect(composer.renderTarget2.width == 30)
            #expect(composer.renderTarget2.height == 20)
            #expect(recorder.sizes.last?.width == 30)
            #expect(recorder.sizes.last?.height == 20)
            #expect(composer.readBuffer === composer.renderTarget2)
            #expect(composer.writeBuffer === composer.renderTarget1)

            for target in [oldTarget1, oldTarget2] {
                do {
                    _ = try renderer.readRenderTargetPixels(target)
                    Issue.record("Expected disposed target readback to fail")
                } catch let error as MetalRenderError {
                    guard case .readbackFailed = error else {
                        Issue.record("Unexpected error: \(error)")
                        return
                    }
                }
            }

            composer.swapBuffers()
            let swappedRead = composer.readBuffer
            let swappedWrite = composer.writeBuffer
            composer.setSize(width: 16, height: 8)
            #expect(composer.renderTarget1.width == 16)
            #expect(composer.renderTarget1.height == 8)
            #expect(composer.renderTarget2.width == 16)
            #expect(composer.readBuffer !== swappedRead)
            #expect(composer.writeBuffer !== swappedWrite)
            #expect(composer.readBuffer === composer.renderTarget1)
            #expect(composer.writeBuffer === composer.renderTarget2)
        }

        @Test("setPixelRatio scales the effective buffer size")
        func pixelRatio() throws {
            let renderer = try makeTestRenderer(width: 64, height: 48)
            let composer = try EffectComposer(renderer: renderer)
            let recorder = Recorder()
            let pass = RecordingPass(id: "A", recorder: recorder)
            composer.addPass(pass)

            composer.setSize(width: 20, height: 10)
            composer.setPixelRatio(2)
            #expect(composer.renderTarget1.width == 40)
            #expect(composer.renderTarget1.height == 20)
            #expect(recorder.sizes.last?.width == 40)
            #expect(recorder.sizes.last?.height == 20)

            composer.setPixelRatio(0.5)
            #expect(composer.renderTarget1.width == 10)
            #expect(composer.renderTarget1.height == 5)
            #expect(recorder.sizes.last?.width == 10)
            #expect(recorder.sizes.last?.height == 5)
        }

        @Test("reset recreates buffers from the canvas or an explicit target")
        func reset() throws {
            let renderer = try makeTestRenderer(width: 32, height: 24)
            let composer = try EffectComposer(renderer: renderer)
            composer.swapBuffers()
            composer.setPixelRatio(2)
            #expect(composer.renderTarget1.width == 64)

            let scaledTarget = composer.renderTarget1
            composer.reset()
            #expect(composer.renderTarget1 !== scaledTarget)
            #expect(composer.renderTarget1.width == 32)
            #expect(composer.renderTarget1.height == 24)
            #expect(composer.renderTarget2.width == 32)
            #expect(composer.renderTarget2.height == 24)
            #expect(composer.readBuffer === composer.renderTarget2)
            #expect(composer.writeBuffer === composer.renderTarget1)

            composer.setSize(width: 20, height: 10)
            #expect(composer.renderTarget1.width == 20)
            #expect(composer.renderTarget1.height == 10)

            let template = try MetalRenderTarget(
                width: 12,
                height: 9,
                pixelFormat: .rgba8Unorm,
                depthFormat: .invalid,
            )
            composer.reset(template)
            #expect(composer.renderTarget1 === template)
            #expect(composer.renderTarget2.width == 12)
            #expect(composer.renderTarget2.height == 9)
            #expect(composer.renderTarget2.pixelFormat == .rgba8Unorm)
            #expect(composer.renderTarget2.depthFormat == .invalid)
            #expect(composer.readBuffer === composer.renderTarget2)
            #expect(composer.writeBuffer === composer.renderTarget1)
        }

        @Test("render without an explicit deltaTime still executes passes")
        func defaultDelta() throws {
            let renderer = try makeTestRenderer()
            let composer = try EffectComposer(renderer: renderer)
            let recorder = Recorder()
            composer.addPass(RecordingPass(id: "A", recorder: recorder))
            composer.render()
            #expect(recorder.calls == ["A"])
            #expect(recorder.deltas.count == 1)
            #expect(recorder.deltas[0] >= 0)
        }

        @Test("dispose disposes both internal buffers")
        func dispose() throws {
            let renderer = try makeTestRenderer()
            let composer = try EffectComposer(renderer: renderer)
            let target1 = composer.renderTarget1
            let target2 = composer.renderTarget2
            composer.dispose()
            composer.dispose()
            for target in [target1, target2] {
                do {
                    _ = try renderer.readRenderTargetPixels(target)
                    Issue.record("Expected disposed target readback to fail")
                } catch let error as MetalRenderError {
                    guard case .readbackFailed = error else {
                        Issue.record("Unexpected error: \(error)")
                        return
                    }
                }
            }
        }

        @Test("Sample count creates multisampled buffer pairs and preserves them across resize")
        func sampleCountBuffers() async throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            guard device.supportsTextureSampleCount(4) else { return }
            let renderer = try makeTestRenderer(width: 40, height: 30)
            let composer = try EffectComposer(renderer: renderer, sampleCount: 4)
            #expect(composer.renderTarget1.sampleCount == 4)
            #expect(composer.renderTarget2.sampleCount == 4)

            composer.addPass(RenderPass(scene: makeTestSolidScene(Color(0, 1, 0)), camera: makeTestOrthoCamera()))
            #expect(composer.writeBuffer !== composer.readBuffer)
            composer.render(deltaTime: 0)
            let output = try await renderer.readPixels()
            let center = (Int(output.height / 2) * output.width + Int(output.width / 2)) * 4
            #expect(Array(output.pixels[center..<(center + 4)]) == [0, 255, 0, 255])

            composer.setSize(width: 20, height: 12)
            #expect(composer.renderTarget1.sampleCount == 4)
            #expect(composer.renderTarget2.sampleCount == 4)
            composer.reset()
            #expect(composer.renderTarget1.sampleCount == 4)
            #expect(composer.renderTarget2.sampleCount == 4)

            let template = try MetalRenderTarget(width: 8, height: 8, sampleCount: 4)
            let fromTemplate = try EffectComposer(renderer: renderer, renderTarget: template)
            #expect(fromTemplate.renderTarget1 === template)
            #expect(fromTemplate.renderTarget2.sampleCount == 4)
        }

        @Test("Sample count rejects invalid values and template mismatches")
        func invalidSampleCount() throws {
            let renderer = try makeTestRenderer(width: 8, height: 8)
            do {
                _ = try EffectComposer(renderer: renderer, sampleCount: 3)
                Issue.record("Expected invalid render target error")
            } catch {
                guard case MetalRenderError.invalidRenderTarget(let message) = error else {
                    Issue.record("Unexpected error: \(error)")
                    return
                }
                #expect(message.contains("sample count"))
            }

            let template = try MetalRenderTarget(width: 8, height: 8)
            do {
                _ = try EffectComposer(renderer: renderer, renderTarget: template, sampleCount: 4)
                Issue.record("Expected invalid render target error")
            } catch {
                guard case MetalRenderError.invalidRenderTarget(let message) = error else {
                    Issue.record("Unexpected error: \(error)")
                    return
                }
                #expect(message.contains("sample count"))
            }
        }
    }
#endif
