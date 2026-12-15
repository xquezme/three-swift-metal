import Metal
import ThreeMath
import ThreeTextures

/// An offscreen color and optional depth texture pair that `MetalRenderer` can draw into.
///
/// A render target owns a fixed-size color texture and, unless `depthFormat` is `.invalid`, a
/// depth texture. Select it with `MetalRenderer.setRenderTarget(_:)`, render or clear, then
/// switch back to the canvas with `nil`. Read pixels with
/// `MetalRenderer.readRenderTargetPixels(_:)`.
///
/// When `sampleCount` is greater than `1`, the target renders into multisample color and depth
/// textures and resolves the color attachment into a single-sample texture at the end of each
/// render pass. `texture` samples the resolved color texture and readback reads it as well.
///
/// ```js
/// const renderTarget = new THREE.WebGLRenderTarget( 256, 256, { samples: 4 } );
/// renderer.setRenderTarget( renderTarget );
/// renderer.render( scene, camera );
/// renderer.setRenderTarget( null );
/// ```
///
/// ```swift
/// let renderTarget = try MetalRenderTarget(width: 256, height: 256, sampleCount: 4)
/// renderer.setRenderTarget(renderTarget)
/// renderer.render(scene, camera)
/// renderer.setRenderTarget(nil)
/// ```
@MainActor
public final class MetalRenderTarget {
    /// The width of the render target in pixels.
    public let width: Int

    /// The height of the render target in pixels.
    public let height: Int

    /// The pixel format of the color attachment.
    public let pixelFormat: MTLPixelFormat

    /// The pixel format of the depth attachment, or `.invalid` when the target has no depth buffer.
    public let depthFormat: MTLPixelFormat

    /// Whether the renderer generates mipmaps for the color texture after each pass.
    public let generateMipmaps: Bool

    /// The number of multisample samples per pixel. Values greater than `1` enable multisample
    /// antialiasing with a resolve into the sampled color texture.
    public let sampleCount: Int

    /// A depth texture wrapper that samples the depth attachment after rendering.
    public let depthTextureView: Texture?

    /// A texture wrapper that samples the color attachment after the target has been rendered.
    ///
    /// Register the target with `MetalRenderer.setRenderTarget(_:)` before assigning this
    /// texture to `Material.map`. The color attachment is sampled in place, so its contents
    /// reflect the latest render into the target. For multisampled targets the resolved
    /// single-sample color texture is sampled. Use an sRGB target pixel format for
    /// color-correct sampling; non-sRGB formats hold display-encoded values that the sampler
    /// returns as stored.
    ///
    /// ```js
    /// material.map = renderTarget.texture;
    /// ```
    ///
    /// ```swift
    /// material.map = renderTarget.texture
    /// ```
    public let texture: Texture

    let device: any MTLDevice
    private var colorTextureStorage: (any MTLTexture)?
    private var multisampleColorTextureStorage: (any MTLTexture)?
    private var depthTextureStorage: (any MTLTexture)?

    static let supportedPixelFormats: Set<MTLPixelFormat> = [
        .bgra8Unorm_srgb,
        .bgra8Unorm,
        .rgba8Unorm,
        .rgba8Unorm_srgb,
        .rgba16Float,
    ]

    static let supportedSampleCounts: Set<Int> = [1, 2, 4, 8]

    /// Creates a render target using the system default Metal device.
    ///
    /// - Parameters:
    ///   - width: The color attachment width in pixels; must be positive.
    ///   - height: The color attachment height in pixels; must be positive.
    ///   - pixelFormat: The color attachment pixel format. Supports `.bgra8Unorm_srgb`,
    ///     `.bgra8Unorm`, `.rgba8Unorm`, `.rgba8Unorm_srgb`, and `.rgba16Float`.
    ///   - depthFormat: The depth attachment pixel format, or `.invalid` for no depth buffer.
    ///     Supports `.depth32Float`, `.depth16Unorm`, `.depth32Float_stencil8`, and `.invalid`.
    ///   - generateMipmaps: Whether the renderer generates mipmaps for the color texture after
    ///     each pass. Defaults to `false`.
    ///   - sampleCount: The number of MSAA samples per pixel. Supports `1` (no MSAA), `2`, `4`,
    ///     and `8` when the Metal device supports that sample count. Defaults to `1`.
    /// - Throws: `MetalRenderError.noDevice` when no Metal device is available,
    ///   `MetalRenderError.invalidRenderTarget` for non-positive dimensions, unsupported
    ///   formats, or an unsupported sample count, and `MetalRenderError.textureCreation` when
    ///   texture allocation fails.
    ///
    /// ```js
    /// const renderTarget = new THREE.WebGLRenderTarget( 512, 512, { depthBuffer: true, samples: 4 } );
    /// ```
    ///
    /// ```swift
    /// let renderTarget = try MetalRenderTarget(
    ///     width: 512,
    ///     height: 512,
    ///     depthFormat: .depth32Float,
    ///     sampleCount: 4
    /// )
    /// ```
    public convenience init(
        width: Int,
        height: Int,
        pixelFormat: MTLPixelFormat = .bgra8Unorm_srgb,
        depthFormat: MTLPixelFormat = .depth32Float,
        generateMipmaps: Bool = false,
        sampleCount: Int = 1,
    ) throws(MetalRenderError) {
        guard let device = MTLCreateSystemDefaultDevice() else {
            throw MetalRenderError.noDevice
        }
        try self.init(
            device: device,
            width: width,
            height: height,
            pixelFormat: pixelFormat,
            depthFormat: depthFormat,
            generateMipmaps: generateMipmaps,
            sampleCount: sampleCount,
        )
    }

    init(
        device: any MTLDevice,
        width: Int,
        height: Int,
        pixelFormat: MTLPixelFormat = .bgra8Unorm_srgb,
        depthFormat: MTLPixelFormat = .depth32Float,
        generateMipmaps: Bool = false,
        sampleCount: Int = 1,
    ) throws(MetalRenderError) {
        guard width > 0, height > 0 else {
            throw MetalRenderError.invalidRenderTarget("width and height must be positive")
        }
        guard Self.supportedPixelFormats.contains(pixelFormat) else {
            throw MetalRenderError.invalidRenderTarget(
                "unsupported color pixel format \(pixelFormat.rawValue)"
            )
        }
        guard
            depthFormat == .invalid || depthFormat == .depth32Float || depthFormat == .depth16Unorm
                || depthFormat == .depth32Float_stencil8
        else {
            throw MetalRenderError.invalidRenderTarget(
                "unsupported depth pixel format \(depthFormat.rawValue)"
            )
        }
        guard Self.supportedSampleCounts.contains(sampleCount) else {
            throw MetalRenderError.invalidRenderTarget(
                "unsupported sample count \(sampleCount); supported values are 1, 2, 4, and 8"
            )
        }
        guard sampleCount == 1 || device.supportsTextureSampleCount(sampleCount) else {
            throw MetalRenderError.invalidRenderTarget(
                "device does not support sample count \(sampleCount)"
            )
        }

        let colorTexture: any MTLTexture
        var multisampleColorTexture: (any MTLTexture)?
        if sampleCount > 1 {
            let resolveDescriptor = MTLTextureDescriptor.texture2DDescriptor(
                pixelFormat: pixelFormat,
                width: width,
                height: height,
                mipmapped: generateMipmaps,
            )
            resolveDescriptor.usage = [.renderTarget, .shaderRead]
            resolveDescriptor.storageMode = .private
            guard let resolveTexture = device.makeTexture(descriptor: resolveDescriptor) else {
                throw MetalRenderError.textureCreation
            }
            let multisampleDescriptor = MTLTextureDescriptor()
            multisampleDescriptor.textureType = .type2DMultisample
            multisampleDescriptor.pixelFormat = pixelFormat
            multisampleDescriptor.width = width
            multisampleDescriptor.height = height
            multisampleDescriptor.sampleCount = sampleCount
            multisampleDescriptor.mipmapLevelCount = 1
            multisampleDescriptor.usage = .renderTarget
            multisampleDescriptor.storageMode = .private
            guard let createdMultisample = device.makeTexture(descriptor: multisampleDescriptor) else {
                throw MetalRenderError.textureCreation
            }
            colorTexture = resolveTexture
            multisampleColorTexture = createdMultisample
        } else {
            let colorDescriptor = MTLTextureDescriptor.texture2DDescriptor(
                pixelFormat: pixelFormat,
                width: width,
                height: height,
                mipmapped: generateMipmaps,
            )
            colorDescriptor.usage = [.renderTarget, .shaderRead]
            colorDescriptor.storageMode = .private
            guard let createdColor = device.makeTexture(descriptor: colorDescriptor) else {
                throw MetalRenderError.textureCreation
            }
            colorTexture = createdColor
        }

        var depthTexture: (any MTLTexture)?
        if depthFormat != .invalid {
            let depthDescriptor: MTLTextureDescriptor
            if sampleCount > 1 {
                depthDescriptor = MTLTextureDescriptor()
                depthDescriptor.textureType = .type2DMultisample
                depthDescriptor.sampleCount = sampleCount
                depthDescriptor.mipmapLevelCount = 1
            } else {
                depthDescriptor = MTLTextureDescriptor.texture2DDescriptor(
                    pixelFormat: depthFormat,
                    width: width,
                    height: height,
                    mipmapped: false,
                )
            }
            depthDescriptor.pixelFormat = depthFormat
            depthDescriptor.width = width
            depthDescriptor.height = height
            depthDescriptor.usage = .renderTarget
            depthDescriptor.storageMode = .private
            guard let createdDepth = device.makeTexture(descriptor: depthDescriptor) else {
                throw MetalRenderError.textureCreation
            }
            depthTexture = createdDepth
        }

        self.device = device
        self.width = width
        self.height = height
        self.pixelFormat = pixelFormat
        self.depthFormat = depthFormat
        self.generateMipmaps = generateMipmaps
        self.sampleCount = sampleCount
        self.colorTextureStorage = colorTexture
        self.multisampleColorTextureStorage = multisampleColorTexture
        self.depthTextureStorage = depthTexture

        let texture = Texture(
            .dimensions(ImageDimensions(width: width, height: height, depth: 0)),
            .uv,
            .clampToEdge,
            .clampToEdge,
            .linear,
            generateMipmaps ? .linearMipmapLinear : .linear,
            .rgba,
            .unsignedByte,
            1,
            isSRGBPixelFormat(pixelFormat) ? SRGBColorSpace : NoColorSpace,
        )
        texture.name = "MetalRenderTarget"
        texture.flipY = false
        texture.generateMipmaps = generateMipmaps
        texture.isRenderTargetTexture = true
        self.texture = texture
        if depthFormat != .invalid {
            let depthWrapper = DepthTexture(width, height)
            depthWrapper.name = "MetalRenderTarget.depth"
            depthWrapper.isRenderTargetTexture = true
            self.depthTextureView = depthWrapper
        } else {
            self.depthTextureView = nil
        }
    }

    /// Releases the color and depth textures owned by this render target.
    ///
    /// Rendering into or reading back from a disposed target fails; the renderer skips the pass
    /// and readback throws `MetalRenderError.readbackFailed`.
    ///
    /// ```js
    /// renderTarget.dispose();
    /// ```
    ///
    /// ```swift
    /// renderTarget.dispose()
    /// ```
    public func dispose() {
        colorTextureStorage = nil
        multisampleColorTextureStorage = nil
        depthTextureStorage = nil
    }

    /// Asynchronously reads the render target into tightly packed RGBA8 pixel bytes.
    public func readbackRGBA8Async(using commandQueue: any MTLCommandQueue) async throws -> [UInt8] {
        guard let texture = colorTexture else {
            throw MetalRenderError.readbackFailed
        }
        return try await MetalTextureReadback.rgba8Async(
            texture: texture,
            width: width,
            height: height,
            pixelFormat: pixelFormat,
            using: commandQueue,
        )
    }

    /// The single-sample color texture that receives resolves and is sampled or read back.
    var colorTexture: (any MTLTexture)? {
        colorTextureStorage
    }

    /// The multisample color attachment texture, or `nil` when `sampleCount` is `1`.
    var multisampleColorTexture: (any MTLTexture)? {
        multisampleColorTextureStorage
    }

    /// The depth attachment texture used by the render pass.
    var depthTexture: (any MTLTexture)? {
        depthTextureStorage
    }

    func makeRenderPassDescriptor(clearColor: MTLClearColor) -> MTLRenderPassDescriptor? {
        guard let colorTextureStorage else { return nil }
        let descriptor = MTLRenderPassDescriptor()
        if let multisampleColorTextureStorage {
            descriptor.colorAttachments[0].texture = multisampleColorTextureStorage
            descriptor.colorAttachments[0].resolveTexture = colorTextureStorage
            descriptor.colorAttachments[0].storeAction = .multisampleResolve
        } else {
            descriptor.colorAttachments[0].texture = colorTextureStorage
            descriptor.colorAttachments[0].storeAction = .store
        }
        descriptor.colorAttachments[0].loadAction = .clear
        descriptor.colorAttachments[0].clearColor = clearColor
        return descriptor
    }

    func readbackRGBA8(using commandQueue: any MTLCommandQueue) throws -> [UInt8] {
        guard let colorTextureStorage else {
            throw MetalRenderError.readbackFailed
        }
        return try MetalTextureReadback.rgba8(
            texture: colorTextureStorage,
            width: width,
            height: height,
            pixelFormat: pixelFormat,
            using: commandQueue,
        )
    }
}
