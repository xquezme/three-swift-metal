import Foundation
import Metal
import ThreeCore
import ThreeMacros
import ThreeMath
import ThreeTextures

/// A cube render target compatible with the Three.js `WebGLCubeRenderTarget` surface.
///
/// On Apple platforms cube textures are rendered through `MetalCubeRenderTarget` and
/// `PMREMGenerator`; this type keeps the translated API and exposes its cube texture and
/// equirectangular conversion behavior.
///
/// ```js
/// const cubeTarget = new THREE.WebGLCubeRenderTarget( 256 );
/// cubeTarget.fromEquirectangularTexture( renderer, texture );
/// ```
///
/// ```swift
/// let cubeTarget = WebGLCubeRenderTarget(256)
/// try cubeTarget.fromEquirectangularTexture(renderer: renderer, texture: texture)
/// ```
@MainActor
@ThreeFlag("isWebGLCubeRenderTarget")
public final class WebGLCubeRenderTarget {
    /// The face size in pixels.
    public var width: Int
    /// The height in pixels.
    public var height: Int { width }
    /// The cube depth, always one.
    public var depth: Int = 1
    /// The cube texture owned by this target.
    public var texture: CubeTexture
    /// The render target options used to configure the cube texture.
    public let options: RenderTarget.Options

    public init(_ size: Int = 1, _ options: RenderTarget.Options = RenderTarget.Options()) {
        width = size
        self.options = options
        let image = ImageSource.dimensions(ImageDimensions(width: size, height: size, depth: 0))
        let images = Array(repeating: image, count: 6)
        let cube = CubeTexture(
            images,
            CubeReflectionMapping,
            options.wrapS,
            options.wrapT,
            options.magFilter,
            options.minFilter,
            options.format,
            options.type,
            options.anisotropy,
            options.colorSpace,
        )
        cube.generateMipmaps = options.generateMipmaps
        cube.minFilter = options.minFilter
        cube.magFilter = options.magFilter
        cube.isRenderTargetTexture = true
        texture = cube
    }

    /// Converts an equirectangular texture into a prefiltered cube texture on this target.
    @discardableResult
    public func fromEquirectangularTexture(
        renderer: MetalRenderer,
        texture source: Texture,
    ) throws -> WebGLCubeRenderTarget {
        texture.type = source.type
        texture.colorSpace = source.colorSpace
        texture.generateMipmaps = source.generateMipmaps
        texture.minFilter = source.minFilter
        texture.magFilter = source.magFilter
        let generator = PMREMGenerator(renderer: renderer)
        let generated = try generator.fromEquirectangular(source)
        texture = generated.texture
        return self
    }

    /// Clears the renderer's current target.
    public func clear(
        renderer: MetalRenderer,
        color: Bool = true,
        depth: Bool = true,
        stencil: Bool = true,
    ) {
        renderer.clear(color: color, depth: depth, stencil: stencil)
    }

    /// Releases the cube texture resources.
    public func dispose() {
        texture.dispose()
    }
}
