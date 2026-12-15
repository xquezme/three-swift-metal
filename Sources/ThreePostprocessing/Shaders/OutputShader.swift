import CoreGraphics
import Metal
import ThreeCore
import ThreeMath
import ThreeRenderMetal
import ThreeTextures

/// The output shader definition for ``OutputPass``.
///
/// Applies tone mapping and color space transfer using preprocessor defines. The fragment
/// shader supports the same `*_TONE_MAPPING` and `SRGB_TRANSFER` defines as Three.js.
///
/// ```js
/// const outputPass = new OutputPass();
/// composer.addPass( outputPass );
/// ```
///
/// ```swift
/// let outputPass = OutputPass()
/// composer.addPass(outputPass)
/// ```
@MainActor
public struct OutputShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms: `tDiffuse` and `toneMappingExposure`.
    public var uniforms: [String: Uniform]

    /// The vertex shader source.
    public var vertexShader: String

    /// The fragment shader source.
    public var fragmentShader: String

    /// The preprocessor definitions selecting tone mapping and color transfer.
    public var defines: [String: String]

    /// The default fragment shader that applies tone mapping and output transfer.
    public static let defaultFragmentShader = """
        uniform sampler2D tDiffuse;
        uniform float toneMappingExposure;
        varying vec2 vUv;
        void main() {
            vec4 color = texture2D(tDiffuse, vUv);
            vec3 rgb = color.rgb;
        #ifdef LINEAR_TONE_MAPPING
            rgb = clamp(toneMappingExposure * rgb, 0.0, 1.0);
        #endif
        #ifdef REINHARD_TONE_MAPPING
            rgb = rgb * toneMappingExposure;
            rgb = clamp(rgb / (vec3(1.0) + rgb), 0.0, 1.0);
        #endif
        #ifdef CINEON_TONE_MAPPING
            rgb = rgb * toneMappingExposure;
            rgb = max(vec3(0.0), rgb - vec3(0.004));
            rgb = pow(
                (rgb * (6.2 * rgb + vec3(0.5))) / (rgb * (6.2 * rgb + vec3(1.7)) + vec3(0.06)),
                vec3(2.2)
            );
        #endif
        #ifdef ACES_FILMIC_TONE_MAPPING
            mat3 acesInput = mat3(
                0.59719, 0.07600, 0.02840,
                0.35458, 0.90834, 0.13383,
                0.04823, 0.01566, 0.83777
            );
            mat3 acesOutput = mat3(
                1.60475, -0.10208, -0.00327,
                -0.53108, 1.10813, -0.07276,
                -0.07367, -0.00605, 1.07602
            );
            rgb = rgb * (toneMappingExposure / 0.6);
            rgb = acesInput * rgb;
            rgb = (rgb * (rgb + vec3(0.0245786)) - vec3(0.000090537))
                / (rgb * (0.983729 * rgb + vec3(0.4329510)) + vec3(0.238081));
            rgb = acesOutput * rgb;
            rgb = clamp(rgb, 0.0, 1.0);
        #endif
        #ifdef AGX_TONE_MAPPING
            mat3 rec2020ToSRGB = mat3(
                1.6605, -0.1246, -0.0182,
                -0.5876, 1.1329, -0.1006,
                -0.0728, -0.0083, 1.1187
            );
            mat3 srgbToRec2020 = mat3(
                0.6274, 0.0691, 0.0164,
                0.3293, 0.9195, 0.0880,
                0.0433, 0.0113, 0.8956
            );
            mat3 agxInset = mat3(
                0.856627153315983, 0.137318972929847, 0.11189821299995,
                0.0951212405381588, 0.761241990602591, 0.0767994186031903,
                0.0482516061458583, 0.101439036467562, 0.811302368396859
            );
            mat3 agxOutset = mat3(
                1.1271005818144368, -0.1413297634984383, -0.14132976349843826,
                -0.11060664309660323, 1.157823702216272, -0.11060664309660294,
                -0.016493938717834573, -0.016493938717834257, 1.2519364065950405
            );
            rgb = rgb * toneMappingExposure;
            rgb = srgbToRec2020 * rgb;
            rgb = agxInset * rgb;
            rgb = max(rgb, vec3(1e-10));
            rgb = log2(rgb);
            rgb = (rgb - vec3(-12.47393)) / (vec3(4.026069) - vec3(-12.47393));
            rgb = clamp(rgb, 0.0, 1.0);
            vec3 x2 = rgb * rgb;
            vec3 x4 = x2 * x2;
            rgb = 15.5 * x4 * x2
                - 40.14 * x4 * rgb
                + 31.96 * x4
                - 6.868 * x2 * rgb
                + 0.4298 * x2
                + 0.1191 * rgb
                - 0.00232;
            rgb = agxOutset * rgb;
            rgb = pow(max(rgb, vec3(0.0)), vec3(2.2));
            rgb = rec2020ToSRGB * rgb;
            rgb = clamp(rgb, 0.0, 1.0);
        #endif
        #ifdef NEUTRAL_TONE_MAPPING
            rgb = rgb * toneMappingExposure;
            float lowest = min(rgb.r, min(rgb.g, rgb.b));
            float offset = 0.04;
            if (lowest < 0.08) {
                offset = lowest - 6.25 * lowest * lowest;
            }
            rgb = rgb - vec3(offset);
            float peak = max(rgb.r, max(rgb.g, rgb.b));
            if (peak >= 0.76) {
                float d = 1.0 - 0.76;
                float newPeak = 1.0 - d * d / (peak + d - 0.76);
                rgb = rgb * (newPeak / peak);
                float g = 1.0 - 1.0 / (0.15 * (peak - newPeak) + 1.0);
                rgb = mix(rgb, vec3(newPeak), g);
            }
        #endif
        #ifdef SRGB_TRANSFER
            float r = rgb.r;
            float g = rgb.g;
            float b = rgb.b;
            if (r <= 0.0031308) {
                r = r * 12.92;
            } else {
                r = pow(r, 0.41666) * 1.055 - 0.055;
            }
            if (g <= 0.0031308) {
                g = g * 12.92;
            } else {
                g = pow(g, 0.41666) * 1.055 - 0.055;
            }
            if (b <= 0.0031308) {
                b = b * 12.92;
            } else {
                b = pow(b, 0.41666) * 1.055 - 0.055;
            }
            rgb = vec3(r, g, b);
        #endif
            gl_FragColor = vec4(rgb, color.a);
        }
        """

    /// Creates the output shader definition.
    ///
    /// - Parameters:
    ///   - name: The shader name. Defaults to `"OutputShader"`.
    ///   - uniforms: Uniform values for the shader.
    ///   - vertexShader: The vertex shader source.
    ///   - fragmentShader: The fragment shader source.
    ///   - defines: Preprocessor definitions.
    public init(
        name: String = "OutputShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = CopyShader.defaultVertexShader,
        fragmentShader: String = OutputShader.defaultFragmentShader,
        defines: [String: String] = [:],
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "tDiffuse": Uniform(Texture()),
                "toneMappingExposure": Uniform(CGFloat(1)),
            ]
        self.vertexShader = vertexShader
        self.fragmentShader = fragmentShader
        self.defines = defines
    }

    /// The shader definition wrapped for ``ShaderPass``.
    public var shader: ShaderPass.Shader {
        ShaderPass.Shader(
            name: name,
            uniforms: uniforms,
            vertexShader: vertexShader,
            fragmentShader: fragmentShader,
            defines: defines,
        )
    }
}

/// A post-processing pass that applies tone mapping and output color space transfer.
///
/// The renderer writes linear values into sRGB attachments and applies `SRGB_TRANSFER` for
/// non-sRGB destinations. `OutputPass` follows that rule: it enables the shader's sRGB transfer
/// only when the destination is not an sRGB attachment, avoiding a double transfer when writing
/// to sRGB composer buffers or the canvas. Tone mapping operators are available through the
/// material's defines or the renderer's `toneMapping` setting.
///
/// ```js
/// const outputPass = new OutputPass();
/// composer.addPass( outputPass );
/// ```
///
/// ```swift
/// let outputPass = OutputPass()
/// composer.addPass(outputPass)
/// ```
@MainActor
public final class OutputPass: ShaderPass {
    /// Creates an output pass.
    public init() {
        super.init(shader: .output)
        material.toneMapped = false
    }

    /// Renders the output shader with transfer defines matching the destination format.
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
        let destinationFormat = renderToScreen ? renderer.canvas.pixelFormat : writeBuffer.pixelFormat
        let needsTransfer = Self.isSRGBFormat(destinationFormat) == false
        var defines = material.defines
        if needsTransfer {
            defines["SRGB_TRANSFER"] = ""
        } else {
            defines.removeValue(forKey: "SRGB_TRANSFER")
        }
        material.defines = defines
        super.render(
            renderer: renderer,
            writeBuffer: writeBuffer,
            readBuffer: readBuffer,
            deltaTime: deltaTime,
            maskActive: maskActive,
        )
    }

    private static func isSRGBFormat(_ format: MTLPixelFormat) -> Bool {
        format == .bgra8Unorm_srgb || format == .rgba8Unorm_srgb
    }
}

extension ShaderPass.Shader {
    /// The output shader definition with fresh uniform values.
    public static var output: ShaderPass.Shader {
        OutputShader().shader
    }
}
