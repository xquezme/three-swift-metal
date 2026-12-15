import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

/// Native texture blitting utilities corresponding to the WebGL texture helper.
///
/// Renders a texture into an offscreen Metal target and returns a readable texture.
///
/// ```js
/// const readable = WebGLTextureUtils.decompress( compressedTexture );
/// ```
///
/// ```swift
/// let readable = try WebGLTextureUtils.decompress(compressedTexture)
/// ```
@MainActor
public enum WebGLTextureUtils {
    private static let vertexShader = """
        varying vec2 vUv;
        void main() {
            vUv = uv;
            gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );
        }
        """

    private static let fragmentShader = """
        uniform sampler2D blitTexture;
        varying vec2 vUv;
        void main() {
            gl_FragColor = texture2D( blitTexture, vUv );
            #include <tonemapping_fragment>
            #include <colorspace_fragment>
        }
        """

    /// Returns an uncompressed readable texture by rendering the source texture.
    public static func decompress(
        _ texture: Texture,
        maxTextureSize: Int = Int.max,
        renderer: MetalRenderer? = nil,
    ) throws -> Texture {
        let width = min(max(1, texture.width), max(1, maxTextureSize))
        let height = min(max(1, texture.height), max(1, maxTextureSize))
        let material = ShaderMaterial(
            parameters: .init(
                name: "TextureUtilsBlit",
                uniforms: ["blitTexture": Uniform(texture)],
                vertexShader: vertexShader,
                fragmentShader: fragmentShader,
            )
        )
        material.depthTest = false
        material.depthWrite = false
        let quad = Mesh(PlaneGeometry(2, 2), material)
        quad.frustumCulled = false
        let scene = Scene()
        scene.add(quad)
        let camera = OrthographicCamera(-1, 1, 1, -1, 0, 1)

        let target = try MetalRenderTarget(width: width, height: height)
        let activeRenderer: MetalRenderer
        let previousTarget: MetalRenderTarget?
        if let renderer {
            activeRenderer = renderer
            previousTarget = renderer.renderTarget
        } else {
            activeRenderer = try MetalRenderer(offscreenWidth: width, offscreenHeight: height)
            previousTarget = nil
        }
        activeRenderer.setRenderTarget(target)
        scene.updateMatrixWorld(true)
        activeRenderer.render(scene, camera)
        let readback = try activeRenderer.readRenderTargetPixels()
        activeRenderer.setRenderTarget(previousTarget)

        let pixels = TypedArray(readback.pixels.map { CGFloat($0) }, kind: .uint8)
        let readable = DataTexture(pixels, width, height, RGBAFormat, UnsignedByteType)
        readable.minFilter = texture.minFilter
        readable.magFilter = texture.magFilter
        readable.wrapS = texture.wrapS
        readable.wrapT = texture.wrapT
        readable.colorSpace = texture.colorSpace
        readable.name = texture.name
        readable.needsUpdate = true
        return readable
    }
}

/// Native texture blitting utilities corresponding to the WebGPU texture helper.
///
/// ```js
/// const readable = await WebGPUTextureUtils.decompress( compressedTexture );
/// ```
///
/// ```swift
/// let readable = try await WebGPUTextureUtils.decompress(compressedTexture)
/// ```
@MainActor
public enum WebGPUTextureUtils {
    /// Asynchronously returns an uncompressed readable texture.
    public static func decompress(
        _ texture: Texture,
        maxTextureSize: Int = Int.max,
        renderer: MetalRenderer? = nil,
    ) async throws -> Texture {
        try WebGLTextureUtils.decompress(texture, maxTextureSize: maxTextureSize, renderer: renderer)
    }
}
