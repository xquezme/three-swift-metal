import CoreGraphics
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeRenderMetal
import ThreeTextures

/// The afterimage shader definition for ``ShaderPass``.
///
/// Mixes the previous frame (`tOld`) with the current frame (`tNew`) using `damp`.
///
/// ```js
/// const afterimagePass = new AfterimagePass( 0.9 );
/// composer.addPass( afterimagePass );
/// ```
///
/// ```swift
/// let afterimagePass = AfterimagePass(damp: 0.9)
/// composer.addPass(afterimagePass)
/// ```
@MainActor
public struct AfterimageShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms: `damp`, `tOld`, and `tNew`.
    public var uniforms: [String: Uniform]

    /// The vertex shader source.
    public var vertexShader: String

    /// The fragment shader source.
    public var fragmentShader: String

    /// The default fragment shader that combines the old and new frames.
    public static let defaultFragmentShader = """
        uniform float damp;
        uniform sampler2D tOld;
        uniform sampler2D tNew;
        varying vec2 vUv;
        void main() {
            vec4 texelOld = texture2D(tOld, vUv);
            vec4 texelNew = texture2D(tNew, vUv);
            texelOld = texelOld * (damp * max(sign(texelOld - vec4(0.1, 0.1, 0.1, 0.1)), vec4(0.0)));
            gl_FragColor = max(texelNew, texelOld);
        }
        """

    /// Creates the afterimage shader definition.
    ///
    /// - Parameters:
    ///   - name: The shader name. Defaults to `"AfterimageShader"`.
    ///   - uniforms: Uniform values for the shader.
    ///   - vertexShader: The vertex shader source.
    ///   - fragmentShader: The fragment shader source.
    public init(
        name: String = "AfterimageShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = CopyShader.defaultVertexShader,
        fragmentShader: String = AfterimageShader.defaultFragmentShader,
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "damp": Uniform(CGFloat(0.96)),
                "tOld": Uniform(Texture()),
                "tNew": Uniform(Texture()),
            ]
        self.vertexShader = vertexShader
        self.fragmentShader = fragmentShader
    }

    /// The shader definition wrapped for ``ShaderPass``.
    public var shader: ShaderPass.Shader {
        ShaderPass.Shader(
            name: name,
            uniforms: uniforms,
            vertexShader: vertexShader,
            fragmentShader: fragmentShader,
        )
    }
}

/// A post-processing pass that blends the previous frame into the current frame.
///
/// ```js
/// const afterimagePass = new AfterimagePass( 0.9 );
/// composer.addPass( afterimagePass );
/// ```
///
/// ```swift
/// let afterimagePass = AfterimagePass(damp: 0.9)
/// composer.addPass(afterimagePass)
/// ```
@MainActor
public final class AfterimagePass: Pass {
    /// The pass uniforms: `damp`, `tOld`, and `tNew`.
    public var uniforms: [String: Uniform] {
        compFsMaterial.uniforms
    }

    /// The damping intensity in `[0, 1]`. A higher value means a stronger afterimage.
    public var damp: CGFloat {
        get { (uniforms["damp"]?.value as? CGFloat) ?? 0.96 }
        set { uniforms["damp"]?.value = newValue }
    }

    /// The composition material.
    public let compFsMaterial: ShaderMaterial

    /// The copy material.
    public let copyFsMaterial: ShaderMaterial

    private let compFsQuad: FullScreenQuad
    private let copyFsQuad: FullScreenQuad
    private var textureComp: MetalRenderTarget?
    private var textureOld: MetalRenderTarget?
    private var logicalWidth = 1
    private var logicalHeight = 1
    private var needsInitialization = true

    /// Creates an afterimage pass.
    ///
    /// - Parameter damp: The damping intensity. Defaults to `0.96`.
    public init(damp: CGFloat = 0.96) {
        let compUniforms = AfterimageShader().uniforms
        let compMaterial = ShaderMaterial(
            parameters: .init(
                name: "AfterimageShader",
                uniforms: compUniforms,
                vertexShader: CopyShader.defaultVertexShader,
                fragmentShader: AfterimageShader.defaultFragmentShader,
            )
        )
        let copyUniforms = CopyShader().uniforms
        let copyMaterial = ShaderMaterial(
            parameters: .init(
                name: "CopyShader",
                blending: NoBlending,
                depthTest: false,
                depthWrite: false,
                uniforms: copyUniforms,
                vertexShader: CopyShader.defaultVertexShader,
                fragmentShader: CopyShader.defaultFragmentShader,
            )
        )
        self.compFsMaterial = compMaterial
        self.copyFsMaterial = copyMaterial
        self.compFsQuad = FullScreenQuad(material: compMaterial)
        self.copyFsQuad = FullScreenQuad(material: copyMaterial)
        super.init()
        compUniforms["damp"]?.value = damp
    }

    /// Renders the composition into an internal buffer and copies it to the destination.
    ///
    /// - Parameters:
    ///   - renderer: The renderer executing the chain.
    ///   - writeBuffer: The destination buffer when not rendering to the canvas.
    ///   - readBuffer: The buffer holding the previous pass result.
    ///   - deltaTime: The elapsed time in seconds.
    ///   - maskActive: Whether a mask is currently active.
    public override func render(
        renderer: MetalRenderer,
        writeBuffer: MetalRenderTarget,
        readBuffer: MetalRenderTarget,
        deltaTime: CGFloat,
        maskActive: Bool,
    ) {
        guard let textureComp, let textureOld else { return }
        if needsInitialization {
            let oldClearColor = renderer.getClearColor()
            let oldClearAlpha = renderer.getClearAlpha()
            renderer.setClearColor(Color(0, 0, 0), alpha: 0)
            renderer.setRenderTarget(textureOld)
            renderer.clear()
            renderer.setRenderTarget(textureComp)
            renderer.clear()
            renderer.setClearColor(oldClearColor, alpha: oldClearAlpha)
            needsInitialization = false
        }

        uniforms["tOld"]?.value = textureOld.texture
        uniforms["tNew"]?.value = readBuffer.texture
        renderer.setRenderTarget(textureComp)
        compFsQuad.render(renderer)

        copyFsMaterial.uniforms["tDiffuse"]?.value = textureComp.texture
        if renderToScreen {
            renderer.setRenderTarget(nil)
            copyFsQuad.render(renderer)
        } else {
            renderer.setRenderTarget(writeBuffer)
            if clear {
                renderer.clear()
            }
            copyFsQuad.render(renderer)
        }

        let temporary = self.textureOld
        self.textureOld = self.textureComp
        self.textureComp = temporary
    }

    /// Resizes the internal history buffers.
    ///
    /// - Parameters:
    ///   - width: The effective width in pixels.
    ///   - height: The effective height in pixels.
    public override func setSize(width: Int, height: Int) {
        let newWidth = max(1, width)
        let newHeight = max(1, height)
        guard newWidth != logicalWidth || newHeight != logicalHeight || textureComp == nil else { return }
        logicalWidth = newWidth
        logicalHeight = newHeight
        textureComp?.dispose()
        textureOld?.dispose()
        if let comp = try? MetalRenderTarget(
            width: newWidth,
            height: newHeight,
            pixelFormat: .rgba16Float,
            depthFormat: .invalid,
        ),
            let old = try? MetalRenderTarget(
                width: newWidth,
                height: newHeight,
                pixelFormat: .rgba16Float,
                depthFormat: .invalid,
            )
        {
            comp.texture.name = "AfterimagePass.comp"
            old.texture.name = "AfterimagePass.old"
            comp.texture.magFilter = .nearest
            old.texture.magFilter = .nearest
            textureComp = comp
            textureOld = old
        } else {
            textureComp = nil
            textureOld = nil
        }
        needsInitialization = true
    }

    /// Disposes the internal buffers, materials, and quad geometry.
    public override func dispose() {
        textureComp?.dispose()
        textureOld?.dispose()
        compFsMaterial.dispose()
        copyFsMaterial.dispose()
        compFsQuad.dispose()
        copyFsQuad.dispose()
    }
}

extension ShaderPass.Shader {
    /// The afterimage shader definition with fresh uniform values.
    public static var afterimage: ShaderPass.Shader {
        AfterimageShader().shader
    }
}
