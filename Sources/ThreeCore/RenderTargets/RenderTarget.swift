import CoreGraphics
import ThreeMacros
import ThreeMath

/// A buffer where the GPU draws pixels for an offscreen render pass.
///
/// ```js
/// const renderTarget = new THREE.WebGLRenderTarget( 512, 512, { samples: 4 } );
/// renderTarget.setSize( 1024, 1024 );
/// ```
///
/// ```swift
/// let renderTarget = RenderTarget(512, 512, .init(samples: 4))
/// renderTarget.setSize(1024, 1024)
/// ```
@MainActor
@ThreeFlag("isRenderTarget")
public class RenderTarget: EventDispatcher {
    /// Configuration options for a render target.
    ///
    /// ```js
    /// const options = { depthBuffer: true, samples: 4 };
    /// ```
    ///
    /// ```swift
    /// let options = RenderTarget.Options(depthBuffer: true, samples: 4)
    /// ```
    @ThreeMemberwiseInit
    public struct Options: Sendable {
        @ThreeInit(default: false)
        public var generateMipmaps: Bool
        @ThreeInit(default: true)
        public var mipmapsAutoUpdate: Bool
        @ThreeInit(default: TextureFilter.linear)
        public var magFilter: TextureFilter
        @ThreeInit(default: TextureFilter.linear)
        public var minFilter: TextureFilter
        @ThreeInit(default: TextureFormat.rgba)
        public var format: TextureFormat
        @ThreeInit(default: TextureDataType.unsignedByte)
        public var type: TextureDataType
        @ThreeInit(default: nil)
        public var internalFormat: String?
        @ThreeInit(default: TextureWrapping.clampToEdge)
        public var wrapS: TextureWrapping
        @ThreeInit(default: TextureWrapping.clampToEdge)
        public var wrapT: TextureWrapping
        @ThreeInit(default: TextureWrapping.clampToEdge)
        public var wrapR: TextureWrapping
        @ThreeInit(default: 1)
        public var anisotropy: Int
        @ThreeInit(default: NoColorSpace)
        public var colorSpace: ColorSpace
        @ThreeInit(default: TextureMapping.uv)
        public var mapping: TextureMapping
        @ThreeInit(default: false)
        public var flipY: Bool
        @ThreeInit(default: true)
        public var depthBuffer: Bool
        @ThreeInit(default: false)
        public var stencilBuffer: Bool
        @ThreeInit(default: true)
        public var resolveColorBuffer: Bool
        @ThreeInit(default: true)
        public var resolveDepthBuffer: Bool
        @ThreeInit(default: true)
        public var resolveStencilBuffer: Bool
        @ThreeInit(default: true)
        public var storeMultisampledColorBuffer: Bool
        @ThreeInit(default: true)
        public var storeMultisampledDepthBuffer: Bool
        @ThreeInit(default: true)
        public var storeMultisampledStencilBuffer: Bool
        @ThreeInit(default: 0)
        public var samples: Int
        @ThreeInit(default: 1)
        public var count: Int
        @ThreeInit(default: 1)
        public var depth: Int
        @ThreeInit(default: false)
        public var multiview: Bool
        @ThreeInit(default: false)
        public var useArrayDepthTexture: Bool
    }

    /// The width of the render target.
    public var width: Int

    /// The height of the render target.
    public var height: Int

    /// The depth of the render target.
    public var depth: Int

    /// The viewport area that fragments outside of are discarded.
    public var scissor: Vector4

    /// Whether the scissor test is enabled.
    public var scissorTest: Bool = false

    /// The viewport of the render target.
    public var viewport: Vector4

    /// The color attachment textures.
    public var textures: [RenderTargetTexture] = []

    /// Whether to allocate a depth buffer.
    public var depthBuffer: Bool

    /// Whether to allocate a stencil buffer.
    public var stencilBuffer: Bool

    /// Whether to resolve the color buffer.
    public var resolveColorBuffer: Bool

    /// Whether to resolve the depth buffer.
    public var resolveDepthBuffer: Bool

    /// Whether to resolve the stencil buffer.
    public var resolveStencilBuffer: Bool

    /// Whether to store the multisampled color buffer.
    public var storeMultisampledColorBuffer: Bool

    /// Whether to store the multisampled depth buffer.
    public var storeMultisampledDepthBuffer: Bool

    /// Whether to store the multisampled stencil buffer.
    public var storeMultisampledStencilBuffer: Bool

    /// The number of MSAA samples.
    public var samples: Int

    /// Whether this target is used for multiview rendering.
    public var multiview: Bool

    /// Whether to create the depth texture as an array texture.
    public var useArrayDepthTexture: Bool

    private var _depthTexture: RenderTargetTexture?

    /// An optional depth texture attachment.
    public var depthTexture: RenderTargetTexture? {
        get { _depthTexture }
        set {
            if let old = _depthTexture, old.renderTarget === self {
                old.renderTarget = nil
            }
            if let newValue, newValue.renderTarget == nil {
                newValue.renderTarget = self
            }
            _depthTexture = newValue
        }
    }

    /// The texture representing the default color attachment.
    public var texture: RenderTargetTexture {
        get { textures[0] }
        set { textures[0] = newValue }
    }

    public init(
        _ width: Int = 1,
        _ height: Int = 1,
        _ options: Options = Options(),
        depthTexture: RenderTargetTexture? = nil,
    ) {
        self.width = width
        self.height = height
        depth = options.depth
        scissor = Vector4(0, 0, CGFloat(width), CGFloat(height))
        viewport = Vector4(0, 0, CGFloat(width), CGFloat(height))
        depthBuffer = options.depthBuffer
        stencilBuffer = options.stencilBuffer
        resolveColorBuffer = options.resolveColorBuffer
        resolveDepthBuffer = options.resolveDepthBuffer
        resolveStencilBuffer = options.resolveStencilBuffer
        storeMultisampledColorBuffer = options.storeMultisampledColorBuffer
        storeMultisampledDepthBuffer = options.storeMultisampledDepthBuffer
        storeMultisampledStencilBuffer = options.storeMultisampledStencilBuffer
        samples = options.samples
        multiview = options.multiview
        useArrayDepthTexture = options.useArrayDepthTexture
        super.init()

        let count = options.count
        textures = []
        for _ in 0..<max(count, 0) {
            let attachment = RenderTargetTexture(width: width, height: height, depth: options.depth)
            attachment.renderTarget = self
            textures.append(attachment)
        }

        applyOptions(options)
        _depthTexture = nil
        self.depthTexture = depthTexture
    }

    func applyOptions(_ options: Options) {
        for texture in textures {
            texture.mapping = options.mapping
            texture.wrapS = options.wrapS
            texture.wrapT = options.wrapT
            texture.wrapR = options.wrapR
            texture.magFilter = options.magFilter
            texture.minFilter = options.minFilter
            texture.format = options.format
            texture.type = options.type
            texture.anisotropy = options.anisotropy
            texture.colorSpace = options.colorSpace
            texture.flipY = options.flipY
            texture.generateMipmaps = options.generateMipmaps
            texture.mipmapsAutoUpdate = options.mipmapsAutoUpdate
            texture.internalFormat = options.internalFormat
        }
    }

    /// Sets the size of this render target.
    public func setSize(_ width: Int, _ height: Int, _ depth: Int = 1) {
        if self.width != width || self.height != height || self.depth != depth {
            self.width = width
            self.height = height
            self.depth = depth

            for texture in textures {
                texture.image.width = width
                texture.image.height = height
                texture.image.depth = depth
                if !texture.isData3DTexture {
                    texture.isArrayTexture = texture.image.depth > 1
                }
            }

            dispose()
        }

        viewport.set(0, 0, CGFloat(width), CGFloat(height))
        scissor.set(0, 0, CGFloat(width), CGFloat(height))
    }

    /// Returns a new render target with copied values from this instance.
    public func clone() -> RenderTarget {
        let copy = RenderTarget()
        return copy.copy(self)
    }

    /// Copies the settings of the given render target.
    @discardableResult
    public func copy(_ source: RenderTarget) -> Self {
        width = source.width
        height = source.height
        depth = source.depth

        scissor.copy(source.scissor)
        scissorTest = source.scissorTest
        viewport.copy(source.viewport)

        textures = []
        for attachment in source.textures {
            let cloned = attachment.clone()
            cloned.renderTarget = self
            textures.append(cloned)
        }

        depthBuffer = source.depthBuffer
        stencilBuffer = source.stencilBuffer

        resolveColorBuffer = source.resolveColorBuffer
        resolveDepthBuffer = source.resolveDepthBuffer
        resolveStencilBuffer = source.resolveStencilBuffer

        storeMultisampledColorBuffer = source.storeMultisampledColorBuffer
        storeMultisampledDepthBuffer = source.storeMultisampledDepthBuffer
        storeMultisampledStencilBuffer = source.storeMultisampledStencilBuffer

        if let sourceDepth = source.depthTexture {
            if sourceDepth.renderTarget === source {
                let depthCopy = sourceDepth.clone()
                depthCopy.renderTarget = nil
                depthTexture = depthCopy
            } else {
                depthTexture = sourceDepth
            }
        } else {
            depthTexture = nil
        }

        samples = source.samples
        multiview = source.multiview
        useArrayDepthTexture = source.useArrayDepthTexture

        return self
    }

    /// Dispatches a `dispose` event for GPU resources associated with this target.
    public func dispose() {
        dispatchEvent("dispose")
    }
}
