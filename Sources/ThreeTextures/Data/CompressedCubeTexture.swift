import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// Creates a cube texture based on data in compressed form.
///
/// Each face is supplied as a `CompressedTexture` holding the face mipmaps.
///
/// ```js
/// const texture = new THREE.CompressedCubeTexture( faceTextures, format, type );
/// ```
///
/// ```swift
/// let texture = CompressedCubeTexture(faceTextures, format, type)
/// ```
@MainActor
@ThreeFlag("isCompressedCubeTexture")
open class CompressedCubeTexture: CompressedTexture {
    /// Whether this texture is a cube texture.
    nonisolated public var isCubeTexture: Bool { true }

    public init(
        _ images: [CompressedTexture] = [],
        _ format: TextureFormat = RGBAFormat,
        _ type: TextureDataType = UnsignedByteType,
    ) {
        let width = images.first?.width ?? 0
        let height = images.first?.height ?? 0
        super.init([], width, height, format, type, CubeReflectionMapping)
        image = .compressedCube(images)
    }

    public required convenience init() {
        self.init([])
    }

    /// The compressed face textures.
    public var faces: [CompressedTexture] {
        get {
            if case .compressedCube(let images) = source.data {
                return images
            }
            return []
        }
        set {
            source.data = .compressedCube(newValue)
        }
    }
}
