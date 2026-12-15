import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// Creates a three-dimensional texture from raw data.
///
/// ```js
/// const data = new Uint8Array( 4 * 4 * 4 * 4 );
/// const texture = new THREE.Data3DTexture( data, 4, 4, 4 );
/// ```
///
/// ```swift
/// let data = TypedArray.uint8([UInt8](repeating: 255, count: 4 * 4 * 4 * 4))
/// let texture = Data3DTexture(data, 4, 4, 4)
/// ```
@MainActor
@ThreeFlag("isData3DTexture")
open class Data3DTexture: Texture {
    /// How the texture is wrapped in the depth direction.
    public var wrapR: TextureWrapping = ClampToEdgeWrapping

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
    }

    public required convenience init() {
        self.init(nil)
    }

    /// Copies the values of the given texture to this instance.
    @discardableResult
    public override func copy(_ source: Texture) -> Self {
        super.copy(source)
        if let source = source as? Data3DTexture {
            wrapR = source.wrapR
        }
        return self
    }
}
