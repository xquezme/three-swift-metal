import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// Creates a cube texture made up of six images.
///
/// ```js
/// const loader = new THREE.CubeTextureLoader();
/// loader.setPath( 'textures/cube/pisa/' );
/// const textureCube = loader.load( [
///     'px.png', 'nx.png', 'py.png', 'ny.png', 'pz.png', 'nz.png'
/// ] );
/// ```
///
/// ```swift
/// let faces = faceImages.map { ImageSource.cgImage($0) }
/// let textureCube = CubeTexture(faces)
/// ```
@MainActor
@ThreeFlag("isCubeTexture")
open class CubeTexture: Texture {
    public init(
        _ images: [ImageSource] = [],
        _ mapping: TextureMapping = CubeReflectionMapping,
        _ wrapS: TextureWrapping = ClampToEdgeWrapping,
        _ wrapT: TextureWrapping = ClampToEdgeWrapping,
        _ magFilter: TextureFilter = LinearFilter,
        _ minFilter: TextureFilter = LinearMipmapLinearFilter,
        _ format: TextureFormat = RGBAFormat,
        _ type: TextureDataType = UnsignedByteType,
        _ anisotropy: Int = Texture.DEFAULT_ANISOTROPY,
        _ colorSpace: ColorSpace = NoColorSpace,
    ) {
        super.init(
            .images(images),
            mapping,
            wrapS,
            wrapT,
            magFilter,
            minFilter,
            format,
            type,
            anisotropy,
            colorSpace,
        )
        flipY = false
    }

    public required convenience init() {
        self.init([])
    }

    /// An alias for `image` holding the six face images.
    public var images: [ImageSource] {
        get {
            if case .images(let images) = source.data {
                return images
            }
            if let image = source.data {
                return [image]
            }
            return []
        }
        set {
            source.data = .images(newValue)
        }
    }
}
