import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// A single mip level of a texture.
///
/// ```js
/// const mipmap = { data: pixels, width: 64, height: 64 };
/// ```
///
/// ```swift
/// let mipmap = TextureMipmap(data: pixels, width: 64, height: 64)
/// ```
@ThreeMemberwiseInit
public struct TextureMipmap: Sendable, Equatable {
    /// The typed data of the mip level.
    @ThreeInit(default: nil)
    public var data: TypedArray?

    /// The width of the mip level in pixels.
    @ThreeInit(default: 0)
    public var width: Int

    /// The height of the mip level in pixels.
    @ThreeInit(default: 0)
    public var height: Int

    /// The depth of the mip level in pixels.
    @ThreeInit(default: 0)
    public var depth: Int
}

/// Base class for all textures.
///
/// After the initial use of a texture, its dimensions, format, and type cannot be changed.
/// Call `dispose()` and instantiate a new texture instead.
///
/// ```js
/// const texture = new THREE.Texture( image );
/// texture.wrapS = THREE.RepeatWrapping;
/// texture.repeat.set( 2, 2 );
/// texture.needsUpdate = true;
/// ```
///
/// ```swift
/// let texture = Texture(.cgImage(cgImage))
/// texture.wrapS = RepeatWrapping
/// texture.repeat.set(2, 2)
/// texture.needsUpdate = true
/// ```
@MainActor
@ThreeFlag("isTexture")
open class Texture: EventDispatcher {
    /// The default image for all textures.
    public static let DEFAULT_IMAGE: ImageSource? = nil

    /// The default mapping for all textures.
    public static let DEFAULT_MAPPING: TextureMapping = UVMapping

    /// The default anisotropy value for all textures.
    public static let DEFAULT_ANISOTROPY: Int = 1

    /// The ID of the texture.
    public let id: Int

    /// The UUID of the texture.
    public var uuid: String

    /// The name of the texture.
    public var name: String = ""

    /// The shared data source of the texture.
    public var source: TextureSource

    /// User-defined mipmaps.
    public var mipmaps: [TextureMipmap] = []

    /// How the texture is applied to the object.
    public var mapping: TextureMapping = Texture.DEFAULT_MAPPING

    /// The UV attribute selected for mapping the texture.
    public var channel: Int = 0

    /// How the texture is wrapped horizontally.
    public var wrapS: TextureWrapping = ClampToEdgeWrapping

    /// How the texture is wrapped vertically.
    public var wrapT: TextureWrapping = ClampToEdgeWrapping

    /// How the texture is sampled when a texel covers more than one pixel.
    public var magFilter: TextureFilter = LinearFilter

    /// How the texture is sampled when a texel covers less than one pixel.
    public var minFilter: TextureFilter = LinearMipmapLinearFilter

    /// The number of anisotropic samples taken per pixel.
    public var anisotropy: Int = Texture.DEFAULT_ANISOTROPY

    /// The format of the texture.
    public var format: TextureFormat = RGBAFormat

    /// An optional internal GPU format override.
    public var internalFormat: String?

    /// The data type of the texture.
    public var type: TextureDataType = UnsignedByteType

    /// The offset of a single texture repetition in U and V.
    public var offset: Vector2 = Vector2(0, 0)

    /// How many times the texture repeats in U and V.
    public var `repeat`: Vector2 = Vector2(1, 1)

    /// The point around which rotation occurs.
    public var center: Vector2 = Vector2(0, 0)

    /// The rotation around the center point, in radians.
    public var rotation: CGFloat = 0

    /// Whether the UV transformation matrix is updated from the offset, repeat, rotation, and center.
    public var matrixAutoUpdate: Bool = true

    /// The UV-transformation matrix of the texture.
    public var matrix: Matrix3 = Matrix3()

    /// Whether the renderer generates mipmaps for the texture.
    public var generateMipmaps: Bool = true

    /// Whether the renderer regenerates mipmaps automatically whenever the texture is uploaded.
    public var mipmapsAutoUpdate: Bool = true

    /// Whether alpha is multiplied into the color channels when uploaded.
    public var premultiplyAlpha: Bool = false

    /// Whether the texture is flipped along the vertical axis when uploaded.
    public var flipY: Bool = true

    /// The alignment requirements for the start of each pixel row in memory.
    public var unpackAlignment: Int = 4

    /// The unpack row length used when uploading the texture, or `0` for tightly packed rows.
    public var unpackRowLength: Int = 0

    /// The color space used to unpack the texture data.
    public var unpackColorSpace: ColorSpace = NoColorSpace

    /// The color space of the texture.
    public var colorSpace: ColorSpace = NoColorSpace

    /// Custom data attached to the texture.
    public var userData: [String: Any] = [:]

    /// Ranges of data marked for partial GPU upload.
    public var updateRanges: [UpdateRange] = []

    /// Incremented whenever `needsUpdate` is set to `true`.
    public var version: Int = 0

    /// A callback invoked when the renderer uploads the texture.
    public var onUpdate: ((Texture) -> Void)?

    /// An optional back reference to the render target that owns the texture.
    public weak var renderTarget: RenderTarget?

    /// Whether this texture belongs to a render target.
    public var isRenderTargetTexture: Bool = false

    /// Whether this texture should be handled as an array texture.
    public var isArrayTexture: Bool = false

    /// Incremented whenever `needsPMREMUpdate` is set to `true`.
    public var pmremVersion: Int = 0

    /// Whether this texture is a prefiltered cube environment map generated by PMREM.
    public var isPMREMTexture: Bool = false

    /// Whether 16-bit integer formats are normalized when sampled.
    public var normalized: Bool = false

    public required override init() {
        id = IDCounters.texture.next()
        uuid = MathUtils.generateUUID()
        source = TextureSource(Texture.DEFAULT_IMAGE)
        super.init()
    }

    public init(
        _ image: ImageSource? = Texture.DEFAULT_IMAGE,
        _ mapping: TextureMapping = Texture.DEFAULT_MAPPING,
        _ wrapS: TextureWrapping = ClampToEdgeWrapping,
        _ wrapT: TextureWrapping = ClampToEdgeWrapping,
        _ magFilter: TextureFilter = LinearFilter,
        _ minFilter: TextureFilter = LinearMipmapLinearFilter,
        _ format: TextureFormat = RGBAFormat,
        _ type: TextureDataType = UnsignedByteType,
        _ anisotropy: Int = Texture.DEFAULT_ANISOTROPY,
        _ colorSpace: ColorSpace = NoColorSpace,
    ) {
        id = IDCounters.texture.next()
        uuid = MathUtils.generateUUID()
        source = TextureSource(image)
        self.mapping = mapping
        self.wrapS = wrapS
        self.wrapT = wrapT
        self.magFilter = magFilter
        self.minFilter = minFilter
        self.format = format
        self.type = type
        self.anisotropy = anisotropy
        self.colorSpace = colorSpace
        super.init()
        let depth = image?.size.depth ?? 0
        isArrayTexture = depth > 1
    }

    /// The width of the texture in pixels.
    public var width: Int {
        var target = Vector3()
        source.getSize(&target)
        return Int(target.x)
    }

    /// The height of the texture in pixels.
    public var height: Int {
        var target = Vector3()
        source.getSize(&target)
        return Int(target.y)
    }

    /// The depth of the texture in pixels.
    public var depth: Int {
        var target = Vector3()
        source.getSize(&target)
        return Int(target.z)
    }

    /// The image holding the texture data.
    public var image: ImageSource? {
        get { source.data }
        set { source.data = newValue }
    }

    /// Indicates that the texture must be uploaded again.
    public var needsUpdate: Bool {
        get { false }
        set {
            if newValue {
                version += 1
                source.needsUpdate = true
            }
        }
    }

    /// Indicates that the PMREM must be regenerated for this texture.
    public var needsPMREMUpdate: Bool {
        get { false }
        set {
            if newValue {
                pmremVersion += 1
            }
        }
    }

    /// Updates the UV-transformation matrix from the offset, repeat, rotation, and center properties.
    public func updateMatrix() {
        matrix.setUvTransform(
            offset.x,
            offset.y,
            `repeat`.x,
            `repeat`.y,
            rotation,
            center.x,
            center.y,
        )
    }

    /// Adds a range of data to be updated on the GPU.
    public func addUpdateRange(_ start: Int, _ count: Int) {
        updateRanges.append(UpdateRange(start: start, count: count))
    }

    /// Clears the update ranges.
    public func clearUpdateRanges() {
        updateRanges.removeAll()
    }

    /// Returns a new texture with copied values from this instance.
    open func clone() -> Self {
        let copied = Self.init()
        return copied.copy(self)
    }

    /// Copies the values of the given texture to this instance.
    @discardableResult
    open func copy(_ source: Texture) -> Self {
        name = source.name

        self.source = source.source
        mipmaps = source.mipmaps

        mapping = source.mapping
        channel = source.channel

        wrapS = source.wrapS
        wrapT = source.wrapT

        magFilter = source.magFilter
        minFilter = source.minFilter

        anisotropy = source.anisotropy

        format = source.format
        internalFormat = source.internalFormat
        type = source.type
        normalized = source.normalized

        offset.copy(source.offset)
        `repeat`.copy(source.`repeat`)
        center.copy(source.center)
        rotation = source.rotation

        matrixAutoUpdate = source.matrixAutoUpdate
        matrix.copy(source.matrix)

        generateMipmaps = source.generateMipmaps
        mipmapsAutoUpdate = source.mipmapsAutoUpdate
        premultiplyAlpha = source.premultiplyAlpha
        flipY = source.flipY
        unpackAlignment = source.unpackAlignment
        unpackRowLength = source.unpackRowLength
        unpackColorSpace = source.unpackColorSpace
        colorSpace = source.colorSpace

        renderTarget = source.renderTarget
        isRenderTargetTexture = source.isRenderTargetTexture
        isPMREMTexture = source.isPMREMTexture
        isArrayTexture = source.isArrayTexture

        userData = Texture.deepCopyUserData(source.userData)

        needsUpdate = true

        return self
    }

    /// Dispatching a `dispose` event releases the GPU resources associated with this texture.
    open func dispose() {
        dispatchEvent("dispose")
    }

    /// Transforms the given UV vector with the texture's UV-transformation matrix.
    @discardableResult
    public func transformUv(_ uv: inout Vector2) -> Vector2 {
        if mapping != UVMapping { return uv }

        uv.applyMatrix3(matrix)

        if uv.x < 0 || uv.x > 1 {
            uv.x = Self.wrapCoordinate(uv.x, wrapS)
        }

        if uv.y < 0 || uv.y > 1 {
            uv.y = Self.wrapCoordinate(uv.y, wrapT)
        }

        if flipY {
            uv.y = 1 - uv.y
        }

        return uv
    }

    private static func wrapCoordinate(_ value: CGFloat, _ wrapping: TextureWrapping) -> CGFloat {
        switch wrapping {
        case .repeatMode:
            return value - value.rounded(.down)
        case .clampToEdge:
            return value < 0 ? 0 : 1
        case .mirroredRepeat:
            let floorValue = value.rounded(.down)
            if abs(floorValue.truncatingRemainder(dividingBy: 2)) == 1 {
                return value.rounded(.up) - value
            }
            return value - floorValue
        }
    }

    private static func deepCopyUserData(_ userData: [String: Any]) -> [String: Any] {
        guard !userData.isEmpty else { return [:] }
        guard JSONSerialization.isValidJSONObject(userData),
            let data = try? JSONSerialization.data(withJSONObject: userData),
            let object = try? JSONSerialization.jsonObject(with: data),
            let dictionary = object as? [String: Any]
        else {
            return userData
        }
        return dictionary
    }
}
