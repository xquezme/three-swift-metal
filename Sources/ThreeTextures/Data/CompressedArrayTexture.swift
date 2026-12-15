import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// Creates a two-dimensional array texture based on data in compressed form.
///
/// ```js
/// const texture = new THREE.CompressedArrayTexture( mipmaps, width, height, depth, format, type );
/// ```
///
/// ```swift
/// let texture = CompressedArrayTexture(mipmaps, width, height, depth, format, type)
/// ```
@MainActor
@ThreeFlag("isCompressedArrayTexture")
open class CompressedArrayTexture: CompressedTexture {
    /// How the texture is wrapped in the depth direction.
    public var wrapR: TextureWrapping = ClampToEdgeWrapping

    /// A set of layer indices that need to be updated.
    public var layerUpdates: Set<Int> = []

    public init(
        _ mipmaps: [TextureMipmap] = [],
        _ width: Int = 0,
        _ height: Int = 0,
        _ depth: Int = 0,
        _ format: TextureFormat = RGBAFormat,
        _ type: TextureDataType = UnsignedByteType,
    ) {
        super.init(mipmaps, width, height, format, type)
        if case .dimensions(var dimensions) = image {
            dimensions.depth = depth
            image = .dimensions(dimensions)
        }
        wrapR = ClampToEdgeWrapping
        layerUpdates = []
    }

    public required convenience init() {
        self.init([])
    }

    /// Copies the values of the given texture to this instance.
    @discardableResult
    public override func copy(_ source: Texture) -> Self {
        super.copy(source)
        if let source = source as? CompressedArrayTexture {
            wrapR = source.wrapR
        }
        return self
    }

    /// Describes that a specific layer of the texture needs to be updated.
    public func addLayerUpdate(_ layerIndex: Int) {
        layerUpdates.insert(layerIndex)
    }

    /// Resets the layer updates registry.
    public func clearLayerUpdates() {
        layerUpdates.removeAll()
    }
}
