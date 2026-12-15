import CoreGraphics
import Metal
import ThreeCore
import ThreeMaterials
import ThreeRenderMetal
import ThreeTextures

/// Manages a chain of post-processing passes that produce the final frame.
///
/// Passes run in the order they are added or inserted. The last enabled pass renders to the
/// canvas unless ``renderToScreen`` is `false`. The composer owns two internal render targets
/// and swaps them between passes as passes request through ``Pass/needsSwap``.
///
/// ```js
/// const composer = new EffectComposer( renderer );
/// const renderPass = new RenderPass( scene, camera );
/// composer.addPass( renderPass );
/// const shaderPass = new ShaderPass( CopyShader );
/// composer.addPass( shaderPass );
/// composer.render();
/// ```
///
/// ```swift
/// let composer = try EffectComposer(renderer: renderer)
/// let renderPass = RenderPass(scene: scene, camera: camera)
/// composer.addPass(renderPass)
/// let shaderPass = ShaderPass(shader: .copy)
/// composer.addPass(shaderPass)
/// composer.render()
/// ```
@MainActor
public final class EffectComposer {
    @MainActor
    private struct BufferConfiguration {
        let pixelFormat: MTLPixelFormat
        let depthFormat: MTLPixelFormat
        let generateMipmaps: Bool
        let sampleCount: Int

        init(target: MetalRenderTarget) {
            pixelFormat = target.pixelFormat
            depthFormat = target.depthFormat
            generateMipmaps = target.generateMipmaps
            sampleCount = target.sampleCount
        }

        init(
            pixelFormat: MTLPixelFormat,
            depthFormat: MTLPixelFormat,
            generateMipmaps: Bool,
            sampleCount: Int = 1,
        ) {
            self.pixelFormat = pixelFormat
            self.depthFormat = depthFormat
            self.generateMipmaps = generateMipmaps
            self.sampleCount = sampleCount
        }
    }

    /// The renderer executing the pass chain.
    public let renderer: MetalRenderer

    /// The first internal render target.
    public var renderTarget1: MetalRenderTarget

    /// The second internal render target.
    public var renderTarget2: MetalRenderTarget

    /// The buffer passes usually write their result into.
    public var writeBuffer: MetalRenderTarget

    /// The buffer holding the result of the previous pass.
    public var readBuffer: MetalRenderTarget

    /// Whether the final pass renders to the canvas instead of an internal buffer.
    /// Defaults to `true`.
    public var renderToScreen: Bool = true

    /// The ordered pass chain.
    public var passes: [Pass] = []

    private var logicalWidth: Int
    private var logicalHeight: Int
    private var pixelRatio: CGFloat = 1
    private let timer: ThreeCore.Timer
    private var copyPass: ShaderPass?

    /// Creates a composer with two internal render targets.
    ///
    /// When `renderTarget` is `nil`, the buffers use the renderer canvas dimensions and pixel
    /// format (falling back to `.bgra8Unorm_srgb` for unsupported canvas formats) with a
    /// `.depth32Float` depth attachment and the requested MSAA sample count. When a target is
    /// supplied, its dimensions, pixel format, depth format, mipmap setting, and sample count are
    /// used for both buffers.
    ///
    /// - Parameters:
    ///   - renderer: The renderer used to execute passes.
    ///   - renderTarget: An optional template render target for the internal buffers.
    ///   - sampleCount: The MSAA sample count for internally created buffers. Defaults to `1`,
    ///     or to the template target's sample count when `renderTarget` is supplied. A value that
    ///     differs from the template target's sample count throws
    ///     `MetalRenderError.invalidRenderTarget`.
    /// - Throws: `MetalRenderError` when the internal render targets cannot be created.
    public init(
        renderer: MetalRenderer,
        renderTarget: MetalRenderTarget? = nil,
        sampleCount: Int? = nil,
    ) throws(MetalRenderError) {
        self.renderer = renderer
        self.timer = ThreeCore.Timer()
        if let renderTarget {
            if let sampleCount, sampleCount != renderTarget.sampleCount {
                throw MetalRenderError.invalidRenderTarget(
                    "sample count does not match the template render target"
                )
            }
            logicalWidth = renderTarget.width
            logicalHeight = renderTarget.height
            let configuration = BufferConfiguration(target: renderTarget)
            let second = try Self.makeTarget(
                width: renderTarget.width,
                height: renderTarget.height,
                configuration: configuration,
            )
            renderTarget1 = renderTarget
            renderTarget2 = second
        } else {
            let size = renderer.canvas.drawableSize
            logicalWidth = max(1, Int(size.width.rounded()))
            logicalHeight = max(1, Int(size.height.rounded()))
            let configuration = BufferConfiguration(
                pixelFormat: Self.defaultPixelFormat(for: renderer.canvas),
                depthFormat: .depth32Float,
                generateMipmaps: false,
                sampleCount: sampleCount ?? 1,
            )
            let effectiveWidth = Self.effectiveSize(logicalWidth, pixelRatio: pixelRatio)
            let effectiveHeight = Self.effectiveSize(logicalHeight, pixelRatio: pixelRatio)
            let first = try Self.makeTarget(
                width: effectiveWidth,
                height: effectiveHeight,
                configuration: configuration,
            )
            let second = try Self.makeTarget(
                width: effectiveWidth,
                height: effectiveHeight,
                configuration: configuration,
            )
            renderTarget1 = first
            renderTarget2 = second
        }
        renderTarget1.texture.name = "EffectComposer.rt1"
        renderTarget2.texture.name = "EffectComposer.rt2"
        writeBuffer = renderTarget1
        readBuffer = renderTarget2
    }

    /// Swaps the read and write buffers.
    public func swapBuffers() {
        let temporary = readBuffer
        readBuffer = writeBuffer
        writeBuffer = temporary
    }

    /// Adds a pass to the end of the chain and sets its size to the effective buffer size.
    ///
    /// - Parameter pass: The pass to add.
    public func addPass(_ pass: Pass) {
        passes.append(pass)
        pass.setSize(
            width: Self.effectiveSize(logicalWidth, pixelRatio: pixelRatio),
            height: Self.effectiveSize(logicalHeight, pixelRatio: pixelRatio),
        )
    }

    /// Inserts a pass at the given index and sets its size to the effective buffer size.
    ///
    /// - Parameters:
    ///   - pass: The pass to insert.
    ///   - index: The position in the chain; values past the end append the pass.
    public func insertPass(_ pass: Pass, _ index: Int) {
        passes.insert(pass, at: min(max(index, 0), passes.count))
        pass.setSize(
            width: Self.effectiveSize(logicalWidth, pixelRatio: pixelRatio),
            height: Self.effectiveSize(logicalHeight, pixelRatio: pixelRatio),
        )
    }

    /// Removes the given pass from the chain.
    ///
    /// - Parameter pass: The pass to remove.
    public func removePass(_ pass: Pass) {
        if let index = passes.firstIndex(where: { $0 === pass }) {
            passes.remove(at: index)
        }
    }

    /// Returns whether the pass at the given index is the last enabled pass in the chain.
    ///
    /// - Parameter passIndex: The index of the pass to test.
    /// - Returns: `true` when no later pass in the chain is enabled.
    public func isLastEnabledPass(_ passIndex: Int) -> Bool {
        guard passIndex + 1 < passes.count else { return true }
        for index in (passIndex + 1)..<passes.count where passes[index].enabled {
            return false
        }
        return true
    }

    /// Runs all enabled passes and restores the renderer's active render target.
    ///
    /// - Parameter deltaTime: The elapsed time in seconds. When `nil`, the composer computes the
    ///   delta from its internal timer.
    public func render(deltaTime: CGFloat? = nil) {
        timer.update()
        let frameDelta = deltaTime ?? timer.getDelta()
        let currentRenderTarget = renderer.renderTarget

        renderer.setRenderTarget(readBuffer)
        renderer.setRenderTarget(writeBuffer)

        var maskActive = false
        for (index, pass) in passes.enumerated() where pass.enabled {
            pass.renderToScreen = renderToScreen && isLastEnabledPass(index)
            pass.render(
                renderer: renderer,
                writeBuffer: writeBuffer,
                readBuffer: readBuffer,
                deltaTime: frameDelta,
                maskActive: maskActive,
            )
            if pass.needsSwap {
                if maskActive {
                    let copy =
                        copyPass
                        ?? {
                            let created = ShaderPass(shader: .copy)
                            created.clear = false
                            created.needsSwap = false
                            copyPass = created
                            return created
                        }()
                    renderer.setStencilFunc(NotEqualStencilFunc, reference: 1, mask: 0xff)
                    let previousAutoClear = renderer.autoClear
                    renderer.autoClear = false
                    copy.render(
                        renderer: renderer,
                        writeBuffer: writeBuffer,
                        readBuffer: readBuffer,
                        deltaTime: frameDelta,
                        maskActive: true,
                    )
                    renderer.autoClear = previousAutoClear
                    renderer.setStencilFunc(EqualStencilFunc, reference: 1, mask: 0xff)
                }
                swapBuffers()
            }
            if pass is MaskPass {
                maskActive = true
            } else if pass is ClearMaskPass {
                maskActive = false
            }
        }

        renderer.setRenderTarget(currentRenderTarget)
    }

    /// Disposes the internal render targets and recreates them.
    ///
    /// When `renderTarget` is `nil`, the buffers are recreated at the renderer canvas size with
    /// a pixel ratio of `1`. When a target is supplied, it becomes the first buffer and a new
    /// matching buffer becomes the second. Passes are not resized or disposed.
    ///
    /// - Parameter renderTarget: An optional replacement render target.
    public func reset(_ renderTarget: MetalRenderTarget? = nil) {
        if let renderTarget {
            let configuration = BufferConfiguration(target: renderTarget)
            guard
                let second = try? Self.makeTarget(
                    width: renderTarget.width,
                    height: renderTarget.height,
                    configuration: configuration,
                )
            else { return }
            renderTarget1.dispose()
            renderTarget2.dispose()
            renderTarget1 = renderTarget
            renderTarget2 = second
            renderTarget1.texture.name = "EffectComposer.rt1"
            renderTarget2.texture.name = "EffectComposer.rt2"
            writeBuffer = renderTarget1
            readBuffer = renderTarget2
            return
        }

        let size = renderer.canvas.drawableSize
        let width = max(1, Int(size.width.rounded()))
        let height = max(1, Int(size.height.rounded()))
        pixelRatio = 1
        let configuration = BufferConfiguration(target: renderTarget1)
        guard
            let first = try? Self.makeTarget(
                width: width,
                height: height,
                configuration: configuration,
            ),
            let second = try? Self.makeTarget(
                width: width,
                height: height,
                configuration: configuration,
            )
        else { return }
        logicalWidth = width
        logicalHeight = height
        renderTarget1.dispose()
        renderTarget2.dispose()
        renderTarget1 = first
        renderTarget2 = second
        renderTarget1.texture.name = "EffectComposer.rt1"
        renderTarget2.texture.name = "EffectComposer.rt2"
        writeBuffer = renderTarget1
        readBuffer = renderTarget2
    }

    /// Resizes the internal render targets and every pass in the chain.
    ///
    /// The effective buffer size is the logical size multiplied by ``setPixelRatio(_:)``.
    ///
    /// - Parameters:
    ///   - width: The logical width in pixels.
    ///   - height: The logical height in pixels.
    public func setSize(width: Int, height: Int) {
        let newWidth = max(1, width)
        let newHeight = max(1, height)
        let effectiveWidth = Self.effectiveSize(newWidth, pixelRatio: pixelRatio)
        let effectiveHeight = Self.effectiveSize(newHeight, pixelRatio: pixelRatio)
        guard
            let first = try? Self.makeTarget(
                width: effectiveWidth,
                height: effectiveHeight,
                configuration: BufferConfiguration(target: renderTarget1),
            ),
            let second = try? Self.makeTarget(
                width: effectiveWidth,
                height: effectiveHeight,
                configuration: BufferConfiguration(target: renderTarget2),
            )
        else { return }

        let oldTarget1 = renderTarget1
        let oldTarget2 = renderTarget2
        let oldReadBuffer = readBuffer
        let oldWriteBuffer = writeBuffer

        first.texture.name = "EffectComposer.rt1"
        second.texture.name = "EffectComposer.rt2"
        renderTarget1 = first
        renderTarget2 = second
        if oldReadBuffer === oldTarget1 {
            readBuffer = first
        } else if oldReadBuffer === oldTarget2 {
            readBuffer = second
        } else {
            readBuffer = second
        }
        if oldWriteBuffer === oldTarget1 {
            writeBuffer = first
        } else if oldWriteBuffer === oldTarget2 {
            writeBuffer = second
        } else {
            writeBuffer = first
        }

        oldTarget1.dispose()
        oldTarget2.dispose()
        logicalWidth = newWidth
        logicalHeight = newHeight

        for pass in passes {
            pass.setSize(width: effectiveWidth, height: effectiveHeight)
        }
    }

    /// Sets the device pixel ratio and resizes the internal render targets and passes.
    ///
    /// - Parameter pixelRatio: The ratio applied to the logical composer size.
    public func setPixelRatio(_ pixelRatio: CGFloat) {
        self.pixelRatio = max(pixelRatio, 0)
        setSize(width: logicalWidth, height: logicalHeight)
    }

    /// Disposes the two internal render targets.
    ///
    /// As in Three.js, passes are owned by the caller and are not disposed by the composer.
    public func dispose() {
        renderTarget1.dispose()
        renderTarget2.dispose()
        copyPass?.dispose()
        copyPass = nil
        timer.dispose()
    }

    private static func makeTarget(
        width: Int,
        height: Int,
        configuration: BufferConfiguration,
    ) throws(MetalRenderError) -> MetalRenderTarget {
        try MetalRenderTarget(
            width: width,
            height: height,
            pixelFormat: configuration.pixelFormat,
            depthFormat: configuration.depthFormat,
            generateMipmaps: configuration.generateMipmaps,
            sampleCount: configuration.sampleCount,
        )
    }

    private static func defaultPixelFormat(for canvas: MetalCanvas) -> MTLPixelFormat {
        switch canvas.pixelFormat {
        case .bgra8Unorm_srgb, .bgra8Unorm, .rgba8Unorm, .rgba8Unorm_srgb, .rgba16Float:
            return canvas.pixelFormat
        default:
            return .bgra8Unorm_srgb
        }
    }

    private static func effectiveSize(_ logical: Int, pixelRatio: CGFloat) -> Int {
        max(1, Int((CGFloat(logical) * pixelRatio).rounded()))
    }
}
