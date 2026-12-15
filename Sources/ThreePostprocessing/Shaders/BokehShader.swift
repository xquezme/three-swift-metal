import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath
import ThreeTextures

enum BokehShaderSource {
    static func fragmentShader() -> String {
        let regular: [(CGFloat, CGFloat)] = [
            (0.0, 0.4), (0.15, 0.37), (0.29, 0.29), (-0.37, 0.15),
            (0.40, 0.0), (0.37, -0.15), (0.29, -0.29), (-0.15, -0.37),
            (0.0, -0.4), (-0.15, 0.37), (-0.29, 0.29), (0.37, 0.15),
            (-0.4, 0.0), (-0.37, -0.15), (-0.29, -0.29), (0.15, -0.37),
        ]
        let dense: [(CGFloat, CGFloat)] = [
            (0.15, 0.37), (-0.37, 0.15), (0.37, -0.15), (-0.15, -0.37),
            (-0.15, 0.37), (0.37, 0.15), (-0.37, -0.15), (0.15, -0.37),
        ]
        let medium: [(CGFloat, CGFloat)] = [
            (0.29, 0.29), (0.40, 0.0), (0.29, -0.29), (0.0, -0.4),
            (-0.29, 0.29), (-0.4, 0.0), (-0.29, -0.29), (0.0, 0.4),
        ]
        let small: [(CGFloat, CGFloat)] = [
            (0.29, 0.29), (0.4, 0.0), (0.29, -0.29), (0.0, -0.4),
            (-0.29, 0.29), (-0.4, 0.0), (-0.29, -0.29), (0.0, 0.4),
        ]

        var lines: [String] = [
            "uniform sampler2D tColor;",
            "uniform sampler2D tDepth;",
            "uniform float maxblur;",
            "uniform float aperture;",
            "uniform float nearClip;",
            "uniform float farClip;",
            "uniform float focus;",
            "uniform float aspect;",
            "varying vec2 vUv;",
            "void main() {",
            "    vec4 depthSample = texture2D(tDepth, vUv);",
            "    float depth = dot(depthSample, vec4(0.99609375, 0.0038909912109375, 0.00001519918441772461, 0.00000005960464477539));",
            "    float viewZ = (nearClip * farClip) / ((farClip - nearClip) * depth - farClip);",
            "    vec2 aspectcorrect = vec2(1.0, aspect);",
            "    float factor = focus + viewZ;",
            "    float blur = clamp(factor * aperture, -maxblur, maxblur);",
            "    vec2 dofblur = vec2(blur, blur);",
            "    vec2 dofblur9 = dofblur * 0.9;",
            "    vec2 dofblur7 = dofblur * 0.7;",
            "    vec2 dofblur4 = dofblur * 0.4;",
            "    vec4 col = vec4(0.0, 0.0, 0.0, 0.0);",
            "    col = col + texture2D(tColor, vUv.xy);",
        ]

        func appendSamples(_ offsets: [(CGFloat, CGFloat)], blurName: String) {
            for offset in offsets {
                let x = String(format: "%.2f", offset.0)
                let y = String(format: "%.2f", offset.1)
                lines.append(
                    "    col = col + texture2D(tColor, vUv.xy + (vec2(\(x), \(y)) * aspectcorrect) * \(blurName));"
                )
            }
        }

        appendSamples(regular, blurName: "dofblur")
        appendSamples(dense, blurName: "dofblur9")
        appendSamples(medium, blurName: "dofblur7")
        appendSamples(small, blurName: "dofblur4")
        lines.append("    col = col / 41.0;")
        lines.append("    gl_FragColor = vec4(col.rgb, 1.0);")
        lines.append("}")
        return lines.joined(separator: "\n")
    }
}

/// The depth-of-field bokeh shader definition for `BokehPass`.
///
/// Samples an RGBA-packed depth texture and blurs the color texture with a 41-tap bokeh kernel
/// controlled by `focus`, `aperture`, and `maxblur`.
///
/// ```js
/// const bokehPass = new BokehPass( scene, camera, {
///   focus: 500,
///   aperture: 5,
///   maxblur: 0.01
/// } );
/// composer.addPass( bokehPass );
/// ```
///
/// ```swift
/// let bokehPass = BokehPass(scene: scene, camera: camera, focus: 500, aperture: 5, maxblur: 0.01)
/// composer.addPass(bokehPass)
/// ```
@MainActor
public struct BokehShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms: `tColor`, `tDepth`, `focus`, `aspect`, `aperture`, `maxblur`,
    /// `nearClip`, and `farClip`.
    public var uniforms: [String: Uniform]

    /// The vertex shader source.
    public var vertexShader: String

    /// The fragment shader source.
    public var fragmentShader: String

    /// Preprocessor definitions describing depth packing and projection.
    public var defines: [String: String]

    /// The default fragment shader that applies the bokeh blur.
    public static let defaultFragmentShader = BokehShaderSource.fragmentShader()

    /// The default preprocessor definitions.
    public static let defaultDefines = [
        "DEPTH_PACKING": "1",
        "PERSPECTIVE_CAMERA": "1",
    ]

    /// Creates the bokeh shader definition.
    ///
    /// - Parameters:
    ///   - name: The shader name. Defaults to `"BokehShader"`.
    ///   - uniforms: Uniform values for the shader.
    ///   - vertexShader: The vertex shader source.
    ///   - fragmentShader: The fragment shader source.
    ///   - defines: Preprocessor definitions.
    public init(
        name: String = "BokehShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = CopyShader.defaultVertexShader,
        fragmentShader: String = BokehShader.defaultFragmentShader,
        defines: [String: String] = BokehShader.defaultDefines,
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "tColor": Uniform(Texture()),
                "tDepth": Uniform(Texture()),
                "focus": Uniform(CGFloat(1)),
                "aspect": Uniform(CGFloat(1)),
                "aperture": Uniform(CGFloat(0.025)),
                "maxblur": Uniform(CGFloat(0.01)),
                "nearClip": Uniform(CGFloat(1)),
                "farClip": Uniform(CGFloat(1000)),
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

extension ShaderPass.Shader {
    /// The bokeh shader definition with fresh uniform values.
    public static var bokeh: ShaderPass.Shader {
        BokehShader().shader
    }
}

/// Alias exported by the Three.js addons index for `BokehShader`.
public typealias BokehShader2 = BokehShader
