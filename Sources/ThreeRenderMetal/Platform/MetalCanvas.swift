import CoreGraphics
import Metal
import QuartzCore

/// A render destination that `MetalRenderer` draws into.
@MainActor
public protocol MetalCanvas: AnyObject {
    /// The size of the drawable surface in pixels.
    var drawableSize: CGSize { get set }

    /// The color attachment pixel format used by the canvas.
    var pixelFormat: MTLPixelFormat { get }

    /// The number of multisample samples per pixel used by the canvas.
    var sampleCount: Int { get }

    /// Creates a render pass descriptor for the next frame, cleared to `clearColor`.
    ///
    /// Returns `nil` when the canvas cannot currently provide a drawable.
    func makeRenderPassDescriptor(clearColor: MTLClearColor) -> MTLRenderPassDescriptor?

    /// Schedules presentation of the drawable acquired for the latest render pass.
    func present(commandBuffer: any MTLCommandBuffer)
}

@MainActor
extension MetalCanvas {
    /// The number of multisample samples per pixel used by the canvas.
    public var sampleCount: Int { 1 }

    public func present(commandBuffer: any MTLCommandBuffer) {}
}

/// A headless render canvas backed by a 2D Metal texture.
@MainActor
public final class OffscreenMetalCanvas: MetalCanvas {
    /// The Metal device that owns the render target texture.
    public let device: any MTLDevice

    /// The color attachment pixel format of the render target.
    public let pixelFormat: MTLPixelFormat

    /// The storage mode of the render target texture.
    public let storageMode: MTLStorageMode

    /// The number of multisample samples per pixel. Values greater than `1` render into a
    /// multisample color texture and resolve into the readable render target texture.
    public let sampleCount: Int

    /// The render target texture, recreated when the canvas size changes.
    ///
    /// For multisampled canvases this is the single-sample resolve texture.
    public private(set) var texture: any MTLTexture

    private var multisampleColorTexture: (any MTLTexture)?
    private var size: CGSize

    /// Creates an offscreen canvas with an RGBA8-compatible render target.
    ///
    /// - Parameters:
    ///   - device: The Metal device used to create the texture.
    ///   - width: The render target width in pixels; must be positive.
    ///   - height: The render target height in pixels; must be positive.
    ///   - pixelFormat: The color attachment pixel format. Defaults to `.bgra8Unorm_srgb`.
    ///   - storageMode: The texture storage mode. Defaults to `.private`.
    ///   - sampleCount: The MSAA sample count. Supports `1`, `2`, `4`, and `8` when the
    ///     device supports that sample count. Defaults to `1`.
    public init(
        device: any MTLDevice,
        width: Int,
        height: Int,
        pixelFormat: MTLPixelFormat = .bgra8Unorm_srgb,
        storageMode: MTLStorageMode = .private,
        sampleCount: Int = 1,
    ) throws {
        guard width > 0, height > 0 else {
            throw MetalRenderError.textureCreation
        }
        guard [1, 2, 4, 8].contains(sampleCount),
            sampleCount == 1 || device.supportsTextureSampleCount(sampleCount)
        else {
            throw MetalRenderError.textureCreation
        }
        guard
            let textures = Self.makeTextures(
                device: device,
                width: width,
                height: height,
                pixelFormat: pixelFormat,
                storageMode: storageMode,
                sampleCount: sampleCount,
            )
        else {
            throw MetalRenderError.textureCreation
        }
        self.device = device
        self.pixelFormat = pixelFormat
        self.storageMode = storageMode
        self.sampleCount = sampleCount
        self.size = CGSize(width: width, height: height)
        self.texture = textures.color
        self.multisampleColorTexture = textures.multisample
    }

    /// The width of the render target in pixels.
    public var width: Int { Int(size.width) }

    /// The height of the render target in pixels.
    public var height: Int { Int(size.height) }

    /// The drawable size in pixels. Setting a new size recreates the render target texture.
    public var drawableSize: CGSize {
        get { size }
        set {
            let newWidth = max(1, Int(newValue.width.rounded()))
            let newHeight = max(1, Int(newValue.height.rounded()))
            guard newWidth != width || newHeight != height else { return }
            guard
                let textures = Self.makeTextures(
                    device: device,
                    width: newWidth,
                    height: newHeight,
                    pixelFormat: pixelFormat,
                    storageMode: storageMode,
                    sampleCount: sampleCount,
                )
            else {
                return
            }
            size = CGSize(width: newWidth, height: newHeight)
            texture = textures.color
            multisampleColorTexture = textures.multisample
        }
    }

    /// Creates a render pass descriptor targeting the offscreen texture.
    public func makeRenderPassDescriptor(clearColor: MTLClearColor) -> MTLRenderPassDescriptor? {
        let descriptor = MTLRenderPassDescriptor()
        if sampleCount > 1, let multisampleColorTexture {
            descriptor.colorAttachments[0].texture = multisampleColorTexture
            descriptor.colorAttachments[0].resolveTexture = texture
            descriptor.colorAttachments[0].storeAction = .multisampleResolve
        } else {
            descriptor.colorAttachments[0].texture = texture
            descriptor.colorAttachments[0].storeAction = .store
        }
        descriptor.colorAttachments[0].loadAction = .clear
        descriptor.colorAttachments[0].clearColor = clearColor
        return descriptor
    }

    /// Reads the render target into tightly packed RGBA8 pixel bytes.
    ///
    /// The texture is blitted into a shared buffer with a 256-byte aligned bytes-per-row
    /// stride, then converted from the canvas pixel format to RGBA8 order. Supported formats
    /// are `.bgra8Unorm`, `.bgra8Unorm_srgb`, `.rgba8Unorm`, `.rgba8Unorm_srgb`, and
    /// `.rgba16Float`.
    public func readbackRGBA8(using commandQueue: any MTLCommandQueue) throws -> [UInt8] {
        try MetalTextureReadback.rgba8(
            texture: texture,
            width: width,
            height: height,
            pixelFormat: pixelFormat,
            using: commandQueue,
        )
    }

    /// Asynchronously reads the render target into tightly packed RGBA8 pixel bytes.
    public func readbackRGBA8Async(using commandQueue: any MTLCommandQueue) async throws -> [UInt8] {
        try await MetalTextureReadback.rgba8Async(
            texture: texture,
            width: width,
            height: height,
            pixelFormat: pixelFormat,
            using: commandQueue,
        )
    }

    private static func makeTextures(
        device: any MTLDevice,
        width: Int,
        height: Int,
        pixelFormat: MTLPixelFormat,
        storageMode: MTLStorageMode,
        sampleCount: Int,
    ) -> (color: any MTLTexture, multisample: (any MTLTexture)?)? {
        let descriptor = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: pixelFormat,
            width: width,
            height: height,
            mipmapped: false,
        )
        descriptor.usage = .renderTarget
        descriptor.storageMode = storageMode
        guard let color = device.makeTexture(descriptor: descriptor) else { return nil }
        guard sampleCount > 1 else { return (color, nil) }
        let multisampleDescriptor = MTLTextureDescriptor()
        multisampleDescriptor.textureType = .type2DMultisample
        multisampleDescriptor.pixelFormat = pixelFormat
        multisampleDescriptor.width = width
        multisampleDescriptor.height = height
        multisampleDescriptor.sampleCount = sampleCount
        multisampleDescriptor.mipmapLevelCount = 1
        multisampleDescriptor.usage = .renderTarget
        multisampleDescriptor.storageMode = .private
        guard let multisample = device.makeTexture(descriptor: multisampleDescriptor) else { return nil }
        return (color, multisample)
    }
}

/// A Metal canvas that acquires drawables and presents frames through a `CAMetalLayer`.
@MainActor
public final class CAMetalLayerCanvas: MetalCanvas {
    /// The layer that owns the drawable surface.
    public let layer: CAMetalLayer

    private var currentDrawable: (any CAMetalDrawable)?

    /// Creates a canvas around an existing layer.
    public init(layer: CAMetalLayer) {
        self.layer = layer
    }

    /// Creates a canvas around a new layer with the given pixel format and optional device.
    ///
    /// - Parameters:
    ///   - pixelFormat: The color attachment pixel format.
    ///   - device: The Metal device used by the layer.
    ///   - maximumDrawableCount: The maximum number of drawables in flight. Defaults to 3.
    ///   - displaySyncEnabled: Whether presentation synchronizes with the display. Defaults to true.
    ///   - allowsNextDrawableTimeout: Whether `nextDrawable()` may time out. Defaults to false.
    public convenience init(
        pixelFormat: MTLPixelFormat = .bgra8Unorm,
        device: (any MTLDevice)? = nil,
        maximumDrawableCount: Int = 3,
        displaySyncEnabled: Bool = true,
        allowsNextDrawableTimeout: Bool = false,
    ) {
        let layer = CAMetalLayer()
        layer.pixelFormat = pixelFormat
        if let device {
            layer.device = device
        }
        layer.maximumDrawableCount = max(2, min(3, maximumDrawableCount))
        #if os(macOS)
            layer.displaySyncEnabled = displaySyncEnabled
        #endif
        layer.allowsNextDrawableTimeout = allowsNextDrawableTimeout
        layer.framebufferOnly = true
        self.init(layer: layer)
    }

    /// The drawable size in pixels, forwarded to the layer.
    public var drawableSize: CGSize {
        get { layer.drawableSize }
        set { layer.drawableSize = newValue }
    }

    /// The color attachment pixel format, forwarded to the layer.
    public var pixelFormat: MTLPixelFormat { layer.pixelFormat }

    /// Acquires the next drawable and creates a render pass descriptor targeting it.
    public func makeRenderPassDescriptor(clearColor: MTLClearColor) -> MTLRenderPassDescriptor? {
        guard let drawable = layer.nextDrawable() else { return nil }
        currentDrawable = drawable
        let descriptor = MTLRenderPassDescriptor()
        descriptor.colorAttachments[0].texture = drawable.texture
        descriptor.colorAttachments[0].loadAction = .clear
        descriptor.colorAttachments[0].storeAction = .store
        descriptor.colorAttachments[0].clearColor = clearColor
        return descriptor
    }

    /// Presents the drawable acquired by the latest render pass descriptor.
    public func present(commandBuffer: any MTLCommandBuffer) {
        guard let drawable = currentDrawable else { return }
        currentDrawable = nil
        commandBuffer.present(drawable)
    }
}
