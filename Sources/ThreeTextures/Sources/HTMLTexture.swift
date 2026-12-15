import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// Creates a texture from a two-dimensional canvas element.
///
/// This mirrors Three.js `HTMLTexture`: the texture disables mipmap generation and marks
/// itself for upload immediately because canvas-backed images change outside the renderer.
///
/// ```js
/// const canvas = document.createElement( 'canvas' );
/// const texture = new THREE.HTMLTexture( canvas );
/// ```
///
/// ```swift
/// let canvas = createCanvasElement(width: 128, height: 128)
/// let texture = HTMLTexture(canvas)
/// ```
@MainActor
@ThreeFlag("isHTMLTexture")
open class HTMLTexture: Texture {
    public init(
        _ element: (any Canvas2D)? = nil,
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
            element.map { ImageSource.canvas($0) },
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
        generateMipmaps = false
        needsUpdate = true
    }

    public required convenience init() {
        self.init(nil)
    }
}
