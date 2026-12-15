import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// Creates a texture from a two-dimensional canvas.
///
/// The texture marks itself for upload immediately because the canvas can be used for rendering
/// directly.
///
/// ```js
/// const canvas = document.createElement( 'canvas' );
/// const texture = new THREE.CanvasTexture( canvas );
/// ```
///
/// ```swift
/// let canvas = CGContextCanvas(width: 128, height: 128)
/// let texture = CanvasTexture(canvas)
/// ```
@MainActor
@ThreeFlag("isCanvasTexture")
open class CanvasTexture: Texture {
    public init(
        _ canvas: (any Canvas2D)? = nil,
        _ mapping: TextureMapping = UVMapping,
        _ wrapS: TextureWrapping = ClampToEdgeWrapping,
        _ wrapT: TextureWrapping = ClampToEdgeWrapping,
        _ magFilter: TextureFilter = LinearFilter,
        _ minFilter: TextureFilter = LinearMipmapLinearFilter,
        _ format: TextureFormat = RGBAFormat,
        _ type: TextureDataType = UnsignedByteType,
        _ anisotropy: Int = Texture.DEFAULT_ANISOTROPY,
    ) {
        super.init(
            canvas.map { ImageSource.canvas($0) },
            mapping,
            wrapS,
            wrapT,
            magFilter,
            minFilter,
            format,
            type,
            anisotropy,
            NoColorSpace,
        )
        needsUpdate = true
    }

    public required convenience init() {
        self.init(nil)
    }
}
