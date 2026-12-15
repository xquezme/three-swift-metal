import ThreeMacros
import ThreeMath

/// A lightweight texture descriptor owned by a `RenderTarget`.
///
/// Full texture sampling and image sources live in the `ThreeTextures` module;
/// this descriptor carries the render-target attachment settings available in the core module.
///
/// ```js
/// const texture = renderTarget.texture;
/// texture.magFilter = THREE.NearestFilter;
/// ```
///
/// ```swift
/// let texture = renderTarget.texture
/// texture.magFilter = NearestFilter
/// ```
@MainActor
@ThreeFlag("isRenderTargetTexture")
public final class RenderTargetTexture {
    /// The image dimensions of the render target attachment.
    ///
    /// ```js
    /// const width = renderTarget.texture.image.width;
    /// ```
    ///
    /// ```swift
    /// let width = renderTarget.texture.image.width
    /// ```
    @ThreeMemberwiseInit
    public struct Image: Sendable, Equatable {
        public var width: Int
        public var height: Int
        @ThreeInit(default: 1)
        public var depth: Int
    }

    /// The image dimensions of the attachment.
    public var image: Image

    /// Whether this attachment is backed by 3D texture storage.
    public let isData3DTexture: Bool

    /// Whether this attachment is an array texture.
    public var isArrayTexture: Bool = false

    /// The render target that owns this attachment.
    public weak var renderTarget: RenderTarget?

    public var name: String = ""
    public var mapping: TextureMapping = .uv
    public var wrapS: TextureWrapping = .clampToEdge
    public var wrapT: TextureWrapping = .clampToEdge
    public var wrapR: TextureWrapping = .clampToEdge
    public var magFilter: TextureFilter = .linear
    public var minFilter: TextureFilter = .linear
    public var format: TextureFormat = .rgba
    public var type: TextureDataType = .unsignedByte
    public var anisotropy: Int = 1
    public var colorSpace: ColorSpace = NoColorSpace
    public var generateMipmaps: Bool = false
    public var mipmapsAutoUpdate: Bool = true
    public var flipY: Bool = false
    public var internalFormat: String?

    public init(width: Int, height: Int, depth: Int = 1, isData3DTexture: Bool = false) {
        image = Image(width: width, height: height, depth: depth)
        self.isData3DTexture = isData3DTexture
    }

    /// Returns a copy of this attachment with no render target association.
    public func clone() -> RenderTargetTexture {
        let copy = RenderTargetTexture(
            width: image.width,
            height: image.height,
            depth: image.depth,
            isData3DTexture: isData3DTexture,
        )
        copy.isArrayTexture = isArrayTexture
        copy.name = name
        copy.mapping = mapping
        copy.wrapS = wrapS
        copy.wrapT = wrapT
        copy.wrapR = wrapR
        copy.magFilter = magFilter
        copy.minFilter = minFilter
        copy.format = format
        copy.type = type
        copy.anisotropy = anisotropy
        copy.colorSpace = colorSpace
        copy.generateMipmaps = generateMipmaps
        copy.mipmapsAutoUpdate = mipmapsAutoUpdate
        copy.flipY = flipY
        copy.internalFormat = internalFormat
        return copy
    }
}
