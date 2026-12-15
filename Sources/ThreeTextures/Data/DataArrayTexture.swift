import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// Creates an array of textures directly from raw buffer data.
///
/// ```js
/// const data = new Uint8Array( 4 * 4 * 8 * 4 );
/// const texture = new THREE.DataArrayTexture( data, 4, 4, 8 );
/// ```
///
/// ```swift
/// let data = TypedArray.uint8([UInt8](repeating: 255, count: 4 * 4 * 8 * 4))
/// let texture = DataArrayTexture(data, 4, 4, 8)
/// ```
@MainActor
@ThreeFlag("isDataArrayTexture")
open class DataArrayTexture: Texture {
    /// How the texture is wrapped in the depth direction.
    public var wrapR: TextureWrapping = ClampToEdgeWrapping

    /// A set of layer indices that need to be updated.
    public var layerUpdates: Set<Int> = []

    public init(
        _ data: TypedArray? = nil,
        _ width: Int = 1,
        _ height: Int = 1,
        _ depth: Int = 1,
    ) {
        super.init(nil)
        image = .typedArray(data, width: width, height: height, depth: depth)
        magFilter = NearestFilter
        minFilter = NearestFilter
        wrapR = ClampToEdgeWrapping
        generateMipmaps = false
        flipY = false
        unpackAlignment = 1
        layerUpdates = []
    }

    public required convenience init() {
        self.init(nil)
    }

    /// Copies the values of the given texture to this instance.
    @discardableResult
    public override func copy(_ source: Texture) -> Self {
        super.copy(source)
        if let source = source as? DataArrayTexture {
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
