import CoreGraphics
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeRenderMetal
import ThreeTextures

/// A post-processing pass that renders a full-screen quad with a custom GLSL shader.
///
/// The pass binds the read buffer's texture to the uniform named by `textureID` and renders the
/// quad into the write buffer or the canvas. The shader must fit the GLSL subset supported by
/// `ThreeShaderTranspiler`: object-like defines, scalar/vector/matrix expressions, `if`/`else`,
/// `discard`, `texture2D`, built-in math functions (`abs`, `sign`, `floor`, `ceil`, `fract`,
/// `sqrt`, `pow`, `min`, `max`, `clamp`, `mix`, `step`, `smoothstep`, `dot`, `length`,
/// `distance`, `normalize`, `cross`, trigonometric/exponential/logarithmic functions, `mod`,
/// `radians`, and `degrees`), and the built-in camera matrices. Loops, user-defined functions,
/// uniform arrays, structs, and GLSL ES 3.00 `in`/`out` syntax are not supported; shaders with
/// repeated taps are unrolled or generated in Swift instead.
///
/// The pass defaults to `needsSwap = true`. Because Metal render targets store rows top-first,
/// the full-screen quad flips its V coordinate so the read buffer samples upright; shaders that
/// use `vUv` as a screen-space position see `v = 0` at the top of the image.
///
/// ```js
/// const copyPass = new ShaderPass( CopyShader );
/// composer.addPass( copyPass );
/// ```
///
/// ```swift
/// let copyPass = ShaderPass(shader: .copy)
/// composer.addPass(copyPass)
/// ```
@MainActor
open class ShaderPass: Pass {
    /// A value-type shader definition for ``ShaderPass``.
    @MainActor
    public struct Shader: Sendable {
        /// The shader name.
        public var name: String

        /// The shader uniforms.
        public var uniforms: [String: Uniform]

        /// The vertex shader source.
        public var vertexShader: String

        /// The fragment shader source.
        public var fragmentShader: String

        /// Preprocessor definitions passed to the shader material.
        public var defines: [String: String]

        /// Creates a shader definition.
        ///
        /// - Parameters:
        ///   - name: The shader name. Defaults to `"unspecified"`, matching Three.js.
        ///   - uniforms: The uniforms. When `nil`, the definition contains a placeholder
        ///     `tDiffuse` texture uniform.
        ///   - vertexShader: The vertex shader source. Defaults to the copy-style vertex shader
        ///     that assigns `vUv = uv` and projects the quad.
        ///   - fragmentShader: The fragment shader source.
        ///   - defines: Preprocessor definitions.
        public init(
            name: String = "unspecified",
            uniforms: [String: Uniform]? = nil,
            vertexShader: String = ShaderPass.defaultVertexShader,
            fragmentShader: String,
            defines: [String: String] = [:],
        ) {
            self.name = name
            self.uniforms = uniforms ?? ["tDiffuse": Uniform(Texture())]
            self.vertexShader = vertexShader
            self.fragmentShader = fragmentShader
            self.defines = defines
        }
    }

    /// The default vertex shader that forwards `uv` to `vUv` and projects the quad.
    public static let defaultVertexShader = CopyShader.defaultVertexShader

    /// The name of the uniform that samples the read buffer. Defaults to `"tDiffuse"`.
    public let textureID: String

    /// The material used to render the full-screen quad.
    public var material: ShaderMaterial

    /// The pass uniforms, forwarded to ``material``.
    public var uniforms: [String: Uniform] {
        get { material.uniforms }
        set { material.uniforms = newValue }
    }

    /// The full-screen quad helper used to render the pass.
    public let fsQuad: FullScreenQuad

    /// Creates a shader pass from a shader definition.
    ///
    /// Uniform values are cloned from the definition and the read buffer texture is bound to
    /// the uniform named by `textureID` before every render.
    ///
    /// - Parameters:
    ///   - shader: The shader definition.
    ///   - textureID: The uniform name that receives the read buffer texture.
    public init(shader: Shader, textureID: String = "tDiffuse") {
        self.textureID = textureID
        var clonedUniforms: [String: Uniform] = [:]
        for (name, uniform) in shader.uniforms {
            clonedUniforms[name] = uniform.clone()
        }
        let vertexShader = shader.vertexShader.isEmpty ? Self.defaultVertexShader : shader.vertexShader
        let material = ShaderMaterial(
            parameters: .init(
                name: shader.name,
                defines: shader.defines,
                uniforms: clonedUniforms,
                vertexShader: vertexShader,
                fragmentShader: shader.fragmentShader,
            )
        )
        if material.uniforms[textureID] == nil {
            material.uniforms[textureID] = Uniform(Texture())
        }
        self.material = material
        self.fsQuad = FullScreenQuad(material: material, flipVerticalUV: true)
        super.init()
    }

    /// Renders the shader quad into the write buffer or the canvas.
    ///
    /// - Parameters:
    ///   - renderer: The renderer executing the chain.
    ///   - writeBuffer: The buffer used when the pass does not render to the canvas.
    ///   - readBuffer: The buffer whose texture is bound to the `textureID` uniform.
    ///   - deltaTime: The elapsed time in seconds.
    ///   - maskActive: Whether a mask is currently active.
    open override func render(
        renderer: MetalRenderer,
        writeBuffer: MetalRenderTarget,
        readBuffer: MetalRenderTarget,
        deltaTime: CGFloat,
        maskActive: Bool,
    ) {
        material.uniforms[textureID]?.value = readBuffer.texture
        fsQuad.material = material

        renderer.setRenderTarget(readBuffer)
        if renderToScreen {
            renderer.setRenderTarget(nil)
            fsQuad.render(renderer)
        } else {
            renderer.setRenderTarget(writeBuffer)
            if clear {
                renderer.clear()
            }
            fsQuad.render(renderer)
        }
    }

    /// Updates a `Vector2` uniform named `resolution` when the shader declares one.
    ///
    /// - Parameters:
    ///   - width: The effective width in pixels.
    ///   - height: The effective height in pixels.
    open override func setSize(width: Int, height: Int) {
        guard let uniform = material.uniforms["resolution"],
            var resolution = uniform.value as? Vector2
        else { return }
        resolution.set(CGFloat(width), CGFloat(height))
        uniform.value = resolution
    }

    /// Disposes the shader material and the full-screen quad geometry.
    open override func dispose() {
        material.dispose()
        fsQuad.dispose()
    }
}
