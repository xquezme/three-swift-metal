import CoreGraphics
import Metal
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeNodes
import ThreeObjects
import ThreeTextures

/// A CPU copy of an offscreen render target in tightly packed RGBA8 pixel order.
@ThreeMemberwiseInit
public struct MetalReadback: Sendable, Equatable {
    /// The width of the image in pixels.
    public let width: Int

    /// The height of the image in pixels.
    public let height: Int

    /// Row-major RGBA8 bytes, four bytes per pixel, without row padding.
    public let pixels: [UInt8]

    /// The number of bytes in one tightly packed row.
    public var bytesPerRow: Int { width * 4 }
}

/// A Metal-backed renderer exposing the Three.js `WebGLRenderer` options and frame entry points.
///
/// ```js
/// const renderer = new THREE.WebGLRenderer( { antialias: true } );
/// renderer.setSize( window.innerWidth, window.innerHeight );
/// renderer.setClearColor( 0x000000, 0 );
/// renderer.clear();
/// ```
///
/// ```swift
/// let renderer = try MetalRenderer(offscreenWidth: 512, offscreenHeight: 512)
/// renderer.setSize(width: 512, height: 512)
/// renderer.setClearColor(Color(0x000000), alpha: 0)
/// renderer.clear()
/// ```
@MainActor
public final class MetalRenderer {
    /// Power preference hint mirroring the `WebGLRenderer` option. Metal does not switch GPUs
    /// based on this value, but the option is preserved for API compatibility.
    public enum PowerPreference: String, Sendable, CaseIterable {
        /// The default GPU selection.
        case `default` = "default"
        /// A hint to prefer a discrete or high-performance GPU.
        case highPerformance = "high-performance"
        /// A hint to prefer an integrated or low-power GPU.
        case lowPower = "low-power"
    }

    /// Renderer configuration mirroring the `WebGLRenderer` constructor parameters.
    ///
    /// ```js
    /// const renderer = new THREE.WebGLRenderer( { antialias: true, alpha: true, reversedDepthBuffer: true } );
    /// ```
    ///
    /// ```swift
    /// let parameters = MetalRenderer.Parameters(antialias: true, alpha: true, reversedDepthBuffer: true)
    /// ```
    @ThreeMemberwiseInit
    public struct Parameters: Sendable, Equatable {
        /// Whether to enable multisample antialiasing.
        @ThreeInit(default: false)
        public var antialias: Bool
        /// Whether the drawing buffer includes an alpha channel.
        @ThreeInit(default: false)
        public var alpha: Bool
        /// Whether the drawing buffer has a depth buffer.
        @ThreeInit(default: true)
        public var depth: Bool
        /// Whether the drawing buffer has a stencil buffer.
        @ThreeInit(default: false)
        public var stencil: Bool
        /// Whether colors are assumed to have premultiplied alpha.
        @ThreeInit(default: true)
        public var premultipliedAlpha: Bool
        /// Whether to preserve the drawing buffer until it is cleared or overwritten.
        @ThreeInit(default: false)
        public var preserveDrawingBuffer: Bool
        /// A hint describing the preferred GPU configuration.
        @ThreeInit(default: PowerPreference.default)
        public var powerPreference: PowerPreference
        /// Whether renderer creation should fail on a major performance caveat.
        @ThreeInit(default: false)
        public var failIfMajorPerformanceCaveat: Bool
        /// Whether depth values use a reversed depth range.
        @ThreeInit(default: false)
        public var reversedDepthBuffer: Bool
        /// Whether shadow maps are enabled when the renderer is created.
        @ThreeInit(default: false)
        public var shadowMapEnabled: Bool
    }

    /// The canvas this renderer draws into.
    public let canvas: MetalCanvas

    /// The parameters used to create the renderer.
    public let parameters: Parameters

    /// The shadow map settings for subsequent renders, mirroring `renderer.shadowMap`.
    ///
    /// Shadows are disabled by default and are initialized from `parameters.shadowMapEnabled`.
    /// Directional, point, and spot lights with `castShadow` contribute depth maps for meshes
    /// with `castShadow`, and lit meshes with `receiveShadow` sample them.
    ///
    /// ```js
    /// renderer.shadowMap.enabled = true;
    /// renderer.shadowMap.type = THREE.PCFShadowMap;
    /// ```
    ///
    /// ```swift
    /// renderer.shadowMap.enabled = true
    /// renderer.shadowMap.type = .pcf
    /// ```
    public var shadowMap: ShadowMapConfig

    /// The current clear color in linear working color space.
    /// Whether rendering clears the active attachments.
    public var autoClear = true
    /// Whether automatic clearing includes the color target.
    public var autoClearColor = true
    /// Whether automatic clearing includes the depth target.
    public var autoClearDepth = true
    /// Whether automatic clearing includes the stencil target.
    public var autoClearStencil = true

    public private(set) var clearColor: Color

    /// The current clear alpha in the range `0...1`.
    public private(set) var clearAlpha: CGFloat

    /// The tone mapping operator applied to rendered materials.
    ///
    /// Defaults to `NoToneMapping` so linear output is unchanged unless an operator is selected.
    /// Materials with `toneMapped = false` skip the operator.
    ///
    /// ```js
    /// renderer.toneMapping = THREE.ACESFilmicToneMapping;
    /// ```
    ///
    /// ```swift
    /// renderer.toneMapping = ACESFilmicToneMapping
    /// ```
    public var toneMapping: ToneMapping = .noToneMapping

    /// The exposure multiplier applied before tone mapping.
    ///
    /// Changing this value takes effect on the next render without rebuilding shader pipelines.
    ///
    /// ```js
    /// renderer.toneMappingExposure = 1.5;
    /// ```
    ///
    /// ```swift
    /// renderer.toneMappingExposure = 1.5
    /// ```
    public var toneMappingExposure: CGFloat = 1

    /// The offscreen target that `render(_:_:)` and `clear()` draw into, or `nil` when drawing
    /// into the canvas.
    ///
    /// ```js
    /// const renderTarget = new THREE.WebGLRenderTarget( 128, 128 );
    /// renderer.setRenderTarget( renderTarget );
    /// const activeTarget = renderer.getRenderTarget();
    /// ```
    ///
    /// ```swift
    /// let renderTarget = try MetalRenderTarget(width: 128, height: 128)
    /// renderer.setRenderTarget(renderTarget)
    /// let activeTarget = renderer.renderTarget
    /// ```
    public private(set) var renderTarget: MetalRenderTarget?

    let context: MetalContext
    let pipelineCache: PipelineCache
    let bufferUploader: BufferUploader
    let sceneRenderer: SceneRenderer
    private lazy var frameCapture = MetalFrameCapture(device: context.device)
    private var multisampleCanvasTarget: MetalRenderTarget?
    private lazy var viewportNodeFrame: NodeFrame = {
        let frame = NodeFrame()
        frame.renderer = WebGLNodeRendererAdapter(rendererObject: self)
        return frame
    }()
    var scheduledComputeNodesStorage: [ComputeNode] = []
    var initializedComputeNodeIDs: Set<ObjectIdentifier> = []
    var lastComputeErrorStorage: (any Error)?

    var lastShaderMaterialError: MetalRenderError? {
        sceneRenderer.lastShaderMaterialError
    }

    /// Creates a renderer for an existing canvas.
    ///
    /// - Parameters:
    ///   - canvas: The canvas that owns the render target or drawable.
    ///   - parameters: Renderer options mirroring `WebGLRenderer`.
    public init(canvas: MetalCanvas, parameters: Parameters = Parameters()) throws {
        let device: (any MTLDevice)?
        if let offscreen = canvas as? OffscreenMetalCanvas {
            device = offscreen.device
        } else if let layerCanvas = canvas as? CAMetalLayerCanvas, let layerDevice = layerCanvas.layer.device {
            device = layerDevice
        } else if let mtkCanvas = canvas as? MTKViewCanvas, let viewDevice = mtkCanvas.view.device {
            device = viewDevice
        } else {
            device = MTLCreateSystemDefaultDevice()
        }
        let context = try MetalContext(device: device)
        let pipelineCache = PipelineCache(context: context)
        let bufferUploader = BufferUploader(device: context.device)
        self.canvas = canvas
        self.parameters = parameters
        self.context = context
        self.pipelineCache = pipelineCache
        self.bufferUploader = bufferUploader
        self.sceneRenderer = SceneRenderer(
            context: context,
            pipelineCache: pipelineCache,
            bufferUploader: bufferUploader,
        )
        self.clearColor = Color(0x000000)
        self.clearAlpha = parameters.alpha ? 0 : 1
        self.shadowMap = ShadowMapConfig(enabled: parameters.shadowMapEnabled)
    }

    /// Creates a renderer with an offscreen canvas of the given pixel dimensions.
    ///
    /// - Parameters:
    ///   - offscreenWidth: The offscreen render target width in pixels.
    ///   - offscreenHeight: The offscreen render target height in pixels.
    ///   - pixelFormat: The color attachment pixel format. Defaults to `.bgra8Unorm_srgb`.
    ///   - parameters: Renderer options mirroring `WebGLRenderer`.
    public convenience init(
        offscreenWidth: Int,
        offscreenHeight: Int,
        pixelFormat: MTLPixelFormat = .bgra8Unorm_srgb,
        parameters: Parameters = Parameters(),
    ) throws {
        let context = try MetalContext()
        let sampleCount =
            parameters.antialias
            ? (context.device.supportsTextureSampleCount(4) ? 4 : 1)
            : 1
        let canvas = try OffscreenMetalCanvas(
            device: context.device,
            width: offscreenWidth,
            height: offscreenHeight,
            pixelFormat: pixelFormat,
            sampleCount: sampleCount,
        )
        try self.init(canvas: canvas, parameters: parameters)
    }

    /// Resizes the canvas drawable to the given pixel dimensions.
    public func setSize(width: Int, height: Int) {
        canvas.drawableSize = CGSize(width: max(1, width), height: max(1, height))
    }

    /// Sets the clear color and alpha.
    public func setClearColor(_ color: Color, alpha: CGFloat = 1) {
        clearColor = color
        clearAlpha = alpha
    }

    /// Sets the clear alpha.
    public func setClearAlpha(_ alpha: CGFloat) {
        clearAlpha = alpha
    }

    /// Returns the current clear color.
    public func getClearColor() -> Color {
        clearColor
    }

    /// Returns the current clear alpha.
    public func getClearAlpha() -> CGFloat {
        clearAlpha
    }

    /// Sets the offscreen render target that subsequent `render(_:_:)` and `clear()` calls draw
    /// into, or `nil` to draw into the canvas again.
    ///
    /// The renderer uses the target's color and depth pixel formats, dimensions, and textures;
    /// switching targets or back to the canvas resets the viewport to the active attachment size.
    /// The target must have been created with the same Metal device as the renderer's canvas.
    ///
    /// ```js
    /// const renderTarget = new THREE.WebGLRenderTarget( 128, 128 );
    /// renderer.setRenderTarget( renderTarget );
    /// renderer.render( scene, camera );
    /// renderer.setRenderTarget( null );
    /// ```
    ///
    /// ```swift
    /// let renderTarget = try MetalRenderTarget(width: 128, height: 128)
    /// renderer.setRenderTarget(renderTarget)
    /// renderer.render(scene, camera)
    /// renderer.setRenderTarget(nil)
    /// ```
    public func setRenderTarget(_ target: MetalRenderTarget?) {
        renderTarget = target
        if let target {
            sceneRenderer.registerRenderTarget(target)
        }
    }

    /// Returns the active offscreen render target as an opaque reference.
    ///
    /// Viewport texture nodes use this method through ``NodeViewportFramebufferProvider``.
    public func getRenderTarget() -> AnyObject? {
        renderTarget
    }

    /// Returns the canvas target for the active drawing surface.
    ///
    /// Viewport texture nodes use this method through ``NodeViewportFramebufferProvider``.
    public func getCanvasTarget() -> AnyObject? {
        canvas
    }

    /// Returns the active drawing buffer size in pixels.
    ///
    /// The size is the active render target size, or the canvas drawable size when no render
    /// target is selected.
    public func getDrawingBufferSize() -> (width: Int, height: Int) {
        if let renderTarget {
            return (renderTarget.width, renderTarget.height)
        }
        let size = canvas.drawableSize
        return (max(1, Int(size.width.rounded())), max(1, Int(size.height.rounded())))
    }

    /// Returns the active drawing buffer size in the given vector.
    @discardableResult
    public func getDrawingBufferSize(_ target: inout Vector2) -> Vector2 {
        let size = getDrawingBufferSize()
        target.set(CGFloat(size.width), CGFloat(size.height))
        return target
    }

    /// Copies the active framebuffer into a framebuffer texture.
    ///
    /// The copy uses the active render target or the offscreen canvas color attachment. For a
    /// depth texture, the copy uses the active depth attachment. The destination texture must
    /// have non-zero image dimensions; viewport texture nodes resize the texture before copying.
    ///
    /// ```js
    /// renderer.copyFramebufferToTexture( framebufferTexture );
    /// ```
    ///
    /// ```swift
    /// renderer.copyFramebufferToTexture(framebufferTexture)
    /// ```
    public func copyFramebufferToTexture(_ texture: Texture) {
        copyFramebufferToTexture(texture, position: nil, level: 0)
    }

    /// Copies a region of the active framebuffer into a framebuffer texture.
    public func copyFramebufferToTexture(_ texture: Texture, position: Vector2?, level: Int) {
        if texture is DepthTexture {
            let depthSource = renderTarget?.depthTexture ?? sceneRenderer.activeDepthTexture
            sceneRenderer.copyFramebuffer(
                to: texture,
                depthSource: depthSource,
                position: position,
                level: level,
            )
            return
        }
        let source: (any MTLTexture)?
        if let renderTarget {
            source = renderTarget.colorTexture
        } else if let offscreen = canvas as? OffscreenMetalCanvas {
            source = offscreen.texture
        } else {
            source = nil
        }
        sceneRenderer.copyFramebuffer(
            to: texture,
            source: source,
            position: position,
            level: level,
        )
    }

    /// Clears the active color, depth, and stencil targets as requested.
    ///
    /// When a render target is selected, its color attachment and, when present, its depth
    /// attachment are cleared. Otherwise the canvas drawable is cleared.
    ///
    /// - Parameters:
    ///   - color: Whether to clear the color target.
    ///   - depth: Whether to clear the depth target.
    ///   - stencil: Whether to clear the stencil target.
    public func clear(color: Bool = true, depth: Bool = true, stencil: Bool = true) {
        renderClear(color: color, depth: depth, stencil: stencil)
    }
    /// Enables or disables color writes for subsequent draws and clears.
    public func setColorWrite(_ enabled: Bool) {
        sceneRenderer.colorWriteMask = enabled
    }

    /// Enables or disables depth writes for subsequent draws and clears.
    public func setDepthWrite(_ enabled: Bool) {
        sceneRenderer.depthWriteMask = enabled
    }

    /// Enables or disables the global stencil test.
    public func setStencilTest(_ enabled: Bool) {
        sceneRenderer.stencilState.enabled = enabled
    }

    /// Sets the global stencil comparison function, reference value, and read mask.
    public func setStencilFunc(_ function: StencilFunc, reference: Int = 0, mask: Int = 0xff) {
        sceneRenderer.stencilState.compare = function
        sceneRenderer.stencilState.reference = reference
        sceneRenderer.stencilState.readMask = mask
    }

    /// Sets the global stencil write mask.
    public func setStencilWriteMask(_ mask: Int) {
        sceneRenderer.stencilState.writeMask = mask
    }

    /// Sets the global stencil operations for failed, depth-failed, and passing tests.
    public func setStencilOp(fail: StencilOp, zFail: StencilOp, zPass: StencilOp) {
        sceneRenderer.stencilState.fail = fail
        sceneRenderer.stencilState.zFail = zFail
        sceneRenderer.stencilState.zPass = zPass
    }

    /// Sets the value used to clear the stencil buffer.
    public func setStencilClear(_ value: Int) {
        sceneRenderer.stencilState.clearValue = UInt32(truncatingIfNeeded: value)
    }

    /// Locks or unlocks the stencil state so automatic clears preserve the mask.
    public func setStencilLocked(_ locked: Bool) {
        sceneRenderer.stencilState.locked = locked
    }

    /// Renders a scene from a camera into the active render target, or into the canvas when no
    /// render target is selected.
    ///
    /// Updates scene world matrices, camera world and projection matrices, collects visible
    /// `Mesh`, `Line`, `LineSegments`, `LineLoop`, `Points`, and `Sprite` objects with single
    /// supported materials into sorted opaque and transparent lists, and draws them with depth
    /// testing.
    ///
    /// Meshes use `MeshBasicMaterial`, `MeshLambertMaterial`, `MeshPhongMaterial`,
    /// `MeshStandardMaterial`, or `MeshPhysicalMaterial`, as well as `ShaderMaterial` and
    /// `RawShaderMaterial`. Lines use `LineBasicMaterial` with one-pixel Metal line primitives,
    /// so `linewidth`, `linecap`, and `linejoin` have no effect; `LineDashedMaterial` is skipped
    /// until the dashed shader is implemented. Points use `PointsMaterial` point sprites with `size`,
    /// perspective `sizeAttenuation`, optional vertex colors, and point-coordinate map sampling.
    /// Sprites use `SpriteMaterial` camera-facing billboards with `center`, `rotation`, world
    /// scale, optional `sizeAttenuation`, vertex-free quad generation, and map sampling. Visible
    /// ambient, hemisphere, directional, point, and spot lights (up to four of each type) are
    /// packed into fixed view-space uniforms for lit materials, and scene fog is applied when the
    /// material enables it. When `shadowMap.enabled` is true, lights with `castShadow` render
    /// offscreen depth-only shadow maps (directional orthographic, spot perspective, and point
    /// cube faces up to four lights of each type), and lit meshes with `receiveShadow` use the
    /// `Basic`, `PCF`, or `PCFSoft` shadow sampling configured by `shadowMap.type`.
    /// `ShaderMaterial` and `RawShaderMaterial` GLSL is translated to Metal
    /// Shading Language with built-in declarations, per-stage uniform buffers, and `sampler2D`
    /// texture bindings; a mesh whose shader fails translation or pipeline creation is skipped
    /// with a diagnostic for that frame. When `toneMapping` is not `NoToneMapping`, materials
    /// with `toneMapped = true` apply the selected operator scaled by `toneMappingExposure`
    /// before output color-space encoding. A `Color` scene background overrides the renderer clear
    /// color. Other object and material types, multi-material arrays, `LineDashedMaterial`,
    /// point and sprite `alphaMap` textures, sprite vertex colors, and point geometry UV mapping
    /// are skipped.
    ///
    /// ```js
    /// renderer.render( scene, camera );
    /// ```
    ///
    /// ```swift
    /// renderer.render(scene, camera)
    /// ```
    ///
    /// - Parameters:
    ///   - scene: The scene to traverse and render.
    ///   - camera: The camera providing view and projection matrices.
    public func render(_ scene: Scene, _ camera: Camera) {
        updateViewportNodes(in: scene, camera: camera)
        scene.traverseVisible { object in
            guard let mesh = object as? Mesh, let hook = mesh.onBeforeRender else { return }
            hook(self, scene, camera, mesh.geometry, mesh.material, nil)
        }
        if let renderTarget {
            sceneRenderer.registerRenderTarget(renderTarget)
        }
        if renderTarget == nil, let canvasTarget = try? multisampleCanvasTargetForCurrentCanvas() {
            try? sceneRenderer.render(
                scene: scene,
                camera: camera,
                canvas: canvas,
                target: canvasTarget,
                parameters: parameters,
                clearColor: clearColor,
                clearAlpha: CGFloat(clearAlpha),
                shadowMap: shadowMap,
                toneMapping: toneMapping,
                toneMappingExposure: CGFloat(toneMappingExposure),
                clearColorAttachment: autoClear && autoClearColor && sceneRenderer.colorWriteMask,
                clearDepthAttachment: autoClear && autoClearDepth && sceneRenderer.depthWriteMask,
                clearStencilAttachment: autoClear && autoClearStencil && !sceneRenderer.stencilState.locked,
            )
            if shadowMap.needsUpdate {
                shadowMap.needsUpdate = false
            }
            presentToCanvas(canvasTarget)
            return
        }
        try? sceneRenderer.render(
            scene: scene,
            camera: camera,
            canvas: canvas,
            target: renderTarget,
            parameters: parameters,
            clearColor: clearColor,
            clearAlpha: CGFloat(clearAlpha),
            shadowMap: shadowMap,
            toneMapping: toneMapping,
            toneMappingExposure: CGFloat(toneMappingExposure),
            clearColorAttachment: autoClear && autoClearColor && sceneRenderer.colorWriteMask,
            clearDepthAttachment: autoClear && autoClearDepth && sceneRenderer.depthWriteMask,
            clearStencilAttachment: autoClear && autoClearStencil && !sceneRenderer.stencilState.locked,
        )
        if shadowMap.needsUpdate {
            shadowMap.needsUpdate = false
        }
    }

    func renderClear(color: Bool = true, depth: Bool = true, stencil: Bool = true) {
        let clearColorRequested = color && sceneRenderer.colorWriteMask
        let clearDepthRequested = depth && sceneRenderer.depthWriteMask
        let pixelFormat = renderTarget?.pixelFormat ?? canvas.pixelFormat
        let clearColor = displayClearColor(clearColor, alpha: clearAlpha, pixelFormat: pixelFormat)
        let descriptor: MTLRenderPassDescriptor?
        if let renderTarget {
            guard (renderTarget.device as AnyObject) === (context.device as AnyObject) else {
                return
            }
            descriptor = renderTarget.makeRenderPassDescriptor(clearColor: clearColor)
        } else {
            descriptor = canvas.makeRenderPassDescriptor(clearColor: clearColor)
        }
        guard let descriptor else {
            return
        }
        if !clearColorRequested {
            descriptor.colorAttachments[0]?.loadAction = .load
        }
        if let renderTarget, let depthTexture = renderTarget.depthTexture {
            descriptor.depthAttachment.texture = depthTexture
            descriptor.depthAttachment.loadAction = clearDepthRequested ? .clear : .load
            descriptor.depthAttachment.storeAction = .dontCare
            descriptor.depthAttachment.clearDepth = 1.0
            if renderTarget.depthFormat == .depth32Float_stencil8 {
                descriptor.stencilAttachment.texture = depthTexture
                descriptor.stencilAttachment.loadAction = stencil ? .clear : .load
                descriptor.stencilAttachment.storeAction = .store
                descriptor.stencilAttachment.clearStencil = sceneRenderer.stencilState.clearValue
            }
        }
        guard let commandBuffer = try? context.makeCommandBuffer() else {
            return
        }
        guard let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: descriptor) else {
            return
        }
        encoder.endEncoding()
        if let renderTarget, renderTarget.generateMipmaps,
            let colorTexture = renderTarget.colorTexture,
            let blit = commandBuffer.makeBlitCommandEncoder()
        {
            blit.generateMipmaps(for: colorTexture)
            blit.endEncoding()
        }
        if renderTarget == nil {
            canvas.present(commandBuffer: commandBuffer)
        }
        commandBuffer.commit()
    }

    /// Reads a render target back into RGBA8 pixel bytes.
    ///
    /// Reads `target` when supplied, otherwise the active render target. Throws
    /// `MetalRenderError.readbackFailed` when no target is supplied or active, when the target
    /// has been disposed, or when its pixel format is not readable. Supported formats are
    /// `.bgra8Unorm`, `.bgra8Unorm_srgb`, `.rgba8Unorm`, `.rgba8Unorm_srgb`, and `.rgba16Float`.
    ///
    /// ```js
    /// const renderTarget = new THREE.WebGLRenderTarget( 64, 64 );
    /// renderer.setRenderTarget( renderTarget );
    /// renderer.clear();
    /// const pixels = new Uint8Array( 64 * 64 * 4 );
    /// renderer.readRenderTargetPixels( renderTarget, 0, 0, 64, 64, pixels );
    /// ```
    ///
    /// ```swift
    /// let renderTarget = try MetalRenderTarget(width: 64, height: 64)
    /// renderer.setRenderTarget(renderTarget)
    /// renderer.clear()
    /// let readback = try renderer.readRenderTargetPixels(renderTarget)
    /// ```
    public func readRenderTargetPixels(_ target: MetalRenderTarget? = nil) throws -> MetalReadback {
        guard let resolved = target ?? renderTarget else {
            throw MetalRenderError.readbackFailed
        }
        guard (resolved.device as AnyObject) === (context.device as AnyObject) else {
            throw MetalRenderError.readbackFailed
        }
        let pixels = try resolved.readbackRGBA8(using: context.commandQueue)
        return MetalReadback(width: resolved.width, height: resolved.height, pixels: pixels)
    }

    /// Reads the offscreen canvas back into RGBA8 pixel bytes.
    ///
    /// Throws `MetalRenderError.readbackFailed` when the canvas is not an `OffscreenMetalCanvas`.
    public func readPixels() async throws -> MetalReadback {
        guard let offscreen = canvas as? OffscreenMetalCanvas else {
            throw MetalRenderError.readbackFailed
        }
        let pixels = try await offscreen.readbackRGBA8Async(using: context.commandQueue)
        return MetalReadback(width: offscreen.width, height: offscreen.height, pixels: pixels)
    }

    /// Asynchronously reads a render target back into RGBA8 pixel bytes.
    public func readRenderTargetPixelsAsync(_ target: MetalRenderTarget? = nil) async throws -> MetalReadback {
        guard let resolved = target ?? renderTarget else {
            throw MetalRenderError.readbackFailed
        }
        guard (resolved.device as AnyObject) === (context.device as AnyObject) else {
            throw MetalRenderError.readbackFailed
        }
        let pixels = try await resolved.readbackRGBA8Async(using: context.commandQueue)
        return MetalReadback(width: resolved.width, height: resolved.height, pixels: pixels)
    }

    /// The Metal device backing this renderer.
    public var device: any MTLDevice { context.device }

    /// The Metal command queue used by this renderer.
    public var commandQueue: any MTLCommandQueue { context.commandQueue }

    /// The capabilities of the Metal device backing this renderer.
    public var deviceCapabilities: MetalDeviceCapabilities {
        MetalDeviceCapabilities(device: context.device)
    }

    /// Whether a Metal GPU frame capture is currently active.
    public var isCapturing: Bool { frameCapture.isCapturing }

    /// Starts a Metal GPU frame capture for this renderer's device.
    public func startCapture(
        destination: MetalFrameCapture.Destination = .gpuTrace,
        outputURL: URL? = nil,
    ) throws {
        try frameCapture.start(destination: destination, outputURL: outputURL)
    }

    /// Stops an active Metal GPU frame capture.
    public func stopCapture() {
        frameCapture.stop()
    }

    /// Releases cached pipelines and buffers owned by the renderer.
    public func dispose() {
        multisampleCanvasTarget?.dispose()
        multisampleCanvasTarget = nil
        scheduledComputeNodesStorage.removeAll()
        initializedComputeNodeIDs.removeAll()
        lastComputeErrorStorage = nil
        pipelineCache.removeAll()
        bufferUploader.invalidateAll()
        sceneRenderer.dispose()
    }

    private func updateViewportNodes(in scene: Scene, camera: Camera) {
        let frame = viewportNodeFrame
        frame.update()
        frame.frameId += 1
        frame.renderId += 1
        frame.scene = scene
        frame.camera = camera
        frame.renderTarget = renderTarget
        frame.canvasTarget = renderTarget == nil ? canvas : nil
        var visited: Set<ObjectIdentifier> = []
        var visitedMaterials: Set<ObjectIdentifier> = []

        for computeNode in scheduledComputeNodesStorage where visited.insert(ObjectIdentifier(computeNode)).inserted {
            frame.updateBeforeNode(computeNode)
        }

        func updateMaterial(_ material: Material) {
            let key = ObjectIdentifier(material)
            guard visitedMaterials.insert(key).inserted else { return }
            let nodeMaterial: NodeMaterial?
            if let direct = material as? NodeMaterial {
                nodeMaterial = direct
            } else if let instance = material as? NodeMaterialInstance {
                nodeMaterial = instance.nodeMaterial
            } else {
                nodeMaterial = nil
            }
            guard let nodeMaterial else { return }
            let roots: [Node?] = [
                nodeMaterial.vertexNode, nodeMaterial.positionNode, nodeMaterial.colorNode,
                nodeMaterial.opacityNode, nodeMaterial.normalNode, nodeMaterial.fragmentNode,
                nodeMaterial.alphaTestNode, nodeMaterial.maskNode, nodeMaterial.aoNode,
                nodeMaterial.contextNode,
            ]
            for root in roots {
                root?.traverse { node in
                    guard node.getUpdateBeforeType(frame) != .none,
                        visited.insert(ObjectIdentifier(node)).inserted
                    else { return }
                    frame.updateBeforeNode(node)
                }
            }
        }

        scene.traverseVisible { object in
            guard let mesh = object as? Mesh else { return }
            updateMaterial(mesh.material)
            if let materials = mesh.materialArray {
                for material in materials {
                    updateMaterial(material)
                }
            }
        }
        if let overrideMaterial = scene.overrideMaterial {
            updateMaterial(overrideMaterial)
        }
    }

    private func multisampleCanvasTargetForCurrentCanvas() throws -> MetalRenderTarget? {
        guard parameters.antialias, canvas.sampleCount == 1, canvas is CAMetalLayerCanvas else {
            return nil
        }
        guard MetalRenderTarget.supportedPixelFormats.contains(canvas.pixelFormat),
            context.device.supportsTextureSampleCount(4)
        else {
            return nil
        }
        let size = canvas.drawableSize
        let width = max(1, Int(size.width.rounded()))
        let height = max(1, Int(size.height.rounded()))
        if let target = multisampleCanvasTarget,
            target.width == width, target.height == height,
            target.pixelFormat == canvas.pixelFormat
        {
            return target
        }
        let target = try MetalRenderTarget(
            device: context.device,
            width: width,
            height: height,
            pixelFormat: canvas.pixelFormat,
            depthFormat: .depth32Float,
            sampleCount: 4,
        )
        multisampleCanvasTarget?.dispose()
        multisampleCanvasTarget = target
        return target
    }

    private func presentToCanvas(_ target: MetalRenderTarget) {
        guard let source = target.colorTexture,
            let descriptor = canvas.makeRenderPassDescriptor(
                clearColor: MTLClearColor(red: 0, green: 0, blue: 0, alpha: 0)
            ),
            let destination = descriptor.colorAttachments[0].texture,
            let commandBuffer = try? context.makeCommandBuffer()
        else {
            return
        }
        if let blit = commandBuffer.makeBlitCommandEncoder() {
            blit.copy(
                from: source,
                sourceSlice: 0,
                sourceLevel: 0,
                sourceOrigin: MTLOrigin(x: 0, y: 0, z: 0),
                sourceSize: MTLSize(width: target.width, height: target.height, depth: 1),
                to: destination,
                destinationSlice: 0,
                destinationLevel: 0,
                destinationOrigin: MTLOrigin(x: 0, y: 0, z: 0),
            )
            blit.endEncoding()
        }
        canvas.present(commandBuffer: commandBuffer)
        commandBuffer.commit()
    }

    /// Draws a full-screen triangle filled with `color`, proving pipeline, draw, and readback.
    func renderTestTriangle(color: Color) throws {
        guard let descriptor = canvas.makeRenderPassDescriptor(clearColor: metalClearColor) else {
            throw MetalRenderError.renderPass
        }
        let pipeline = try testTrianglePipeline()
        let commandBuffer = try context.makeCommandBuffer()
        guard let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: descriptor) else {
            throw MetalRenderError.commandBuffer
        }
        encoder.setRenderPipelineState(pipeline)
        var rgba = SIMD4<Float>(Float(color.r), Float(color.g), Float(color.b), 1)
        withUnsafeBytes(of: &rgba) { bytes in
            if let baseAddress = bytes.baseAddress {
                encoder.setFragmentBytes(baseAddress, length: bytes.count, index: 0)
            }
        }
        encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
        encoder.endEncoding()
        canvas.present(commandBuffer: commandBuffer)
        commandBuffer.commit()
        commandBuffer.waitUntilCompleted()
        guard commandBuffer.status == .completed else {
            throw MetalRenderError.commandBuffer
        }
    }

    private var metalClearColor: MTLClearColor {
        displayClearColor(clearColor, alpha: clearAlpha, pixelFormat: canvas.pixelFormat)
    }

    private func testTrianglePipeline() throws -> any MTLRenderPipelineState {
        let source = try ShaderAssembler().assemble(source: Self.testTriangleShaderSource)
        let key = PipelineKey(
            source: source,
            vertexFunction: "threeTestTriangleVertex",
            fragmentFunction: "threeTestTriangleFragment",
            colorPixelFormat: canvas.pixelFormat,
            depthPixelFormat: .invalid,
            sampleCount: canvas.sampleCount,
            blendingEnabled: false,
            premultipliedAlpha: parameters.premultipliedAlpha,
        )
        return try pipelineCache.pipelineState(for: key, source: source, material: "ThreeRenderMetal.TestTriangle")
    }

    private static let testTriangleShaderSource = """
        #include <three:common>

        struct ThreeTestTriangleOut {
            float4 position [[position]];
        };

        vertex ThreeTestTriangleOut threeTestTriangleVertex(uint vertexID [[vertex_id]]) {
            float2 position = float2(
                vertexID == 2 ? 3.0f : -1.0f,
                vertexID == 1 ? 3.0f : -1.0f
            );
            ThreeTestTriangleOut out;
            out.position = float4(position, 0.0f, 1.0f);
            return out;
        }

        fragment float4 threeTestTriangleFragment(
            ThreeTestTriangleOut in [[stage_in]],
            constant float4 &color [[buffer(0)]]
        ) {
            return color;
        }
        """
}

extension MetalRenderer: NodeViewportFramebufferProvider {}
