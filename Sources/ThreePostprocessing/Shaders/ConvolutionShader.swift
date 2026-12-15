import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath
import ThreeTextures

enum ConvolutionShaderSource {
    static func gaussianKernel(sigma: CGFloat, maximumKernelSize: Int = 25) -> [CGFloat] {
        let safeSigma = max(sigma, 0.0001)
        let calculated = 2 * Int(ceil(safeSigma * 3)) + 1
        let kernelSize = min(max(1, calculated), maximumKernelSize)
        let halfWidth = CGFloat(kernelSize - 1) * 0.5
        var values: [CGFloat] = []
        values.reserveCapacity(kernelSize)
        var sum: CGFloat = 0
        for index in 0..<kernelSize {
            let x = CGFloat(index) - halfWidth
            let value = CGFloat(exp(-Double(x * x) / Double(2 * safeSigma * safeSigma)))
            values.append(value)
            sum += value
        }
        guard sum > 0 else { return values }
        return values.map { $0 / sum }
    }

    static func fragmentShader(weights: [CGFloat], kernelSize: Int) -> String {
        let count = max(1, kernelSize)
        let halfWidth = CGFloat(count - 1) * 0.5
        var lines: [String] = [
            "uniform sampler2D tDiffuse;",
            "uniform vec2 uImageIncrement;",
            "varying vec2 vUv;",
            "void main() {",
            "    vec4 sum = vec4(0.0, 0.0, 0.0, 0.0);",
        ]
        for index in 0..<count {
            let offset = CGFloat(index) - halfWidth
            let weight = index < weights.count ? weights[index] : 0
            let offsetText = String(format: "%.8f", offset)
            let weightText = String(format: "%.10f", weight)
            lines.append(
                "    sum = sum + texture2D(tDiffuse, vUv + uImageIncrement * \(offsetText)) * \(weightText);"
            )
        }
        lines.append("    gl_FragColor = sum;")
        lines.append("}")
        return lines.joined(separator: "\n")
    }
}

/// The convolution shader definition for `BloomPass` and ``ShaderPass``.
///
/// The kernel is baked into the fragment shader so it fits the translator subset. The
/// `cKernel` uniform is kept for API parity, and `KERNEL_SIZE_FLOAT` / `KERNEL_SIZE_INT`
/// defines describe the tap count; create a definition with ``init(sigma:kernelSize:)`` to
/// bake a different Gaussian kernel. The default definition bakes a 25-tap kernel with
/// `sigma = 4`.
///
/// ```js
/// const bloomPass = new BloomPass( 0.75 );
/// composer.addPass( bloomPass );
/// ```
///
/// ```swift
/// let bloomPass = BloomPass(strength: 0.75)
/// composer.addPass(bloomPass)
/// ```
@MainActor
public struct ConvolutionShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms: `tDiffuse`, `uImageIncrement`, and `cKernel`.
    public var uniforms: [String: Uniform]

    /// The vertex shader source.
    public var vertexShader: String

    /// The fragment shader source.
    public var fragmentShader: String

    /// Preprocessor definitions describing the kernel size.
    public var defines: [String: String]

    /// Creates a convolution shader definition with a baked Gaussian kernel.
    ///
    /// - Parameters:
    ///   - name: The shader name. Defaults to `"ConvolutionShader"`.
    ///   - sigma: The Gaussian sigma. Defaults to `4`.
    ///   - kernelSize: The number of taps. Defaults to `25`.
    ///   - uniforms: Uniform values for the shader.
    ///   - vertexShader: The vertex shader source.
    public init(
        name: String = "ConvolutionShader",
        sigma: CGFloat = 4,
        kernelSize: Int = 25,
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = CopyShader.defaultVertexShader,
    ) {
        let weights = ConvolutionShaderSource.gaussianKernel(sigma: sigma)
        let count = max(1, kernelSize)
        self.name = name
        self.uniforms =
            uniforms ?? [
                "tDiffuse": Uniform(Texture()),
                "uImageIncrement": Uniform(Vector2(0.001953125, 0)),
                "cKernel": Uniform([CGFloat]()),
            ]
        self.vertexShader = vertexShader
        self.fragmentShader = ConvolutionShaderSource.fragmentShader(weights: weights, kernelSize: count)
        self.defines = [
            "KERNEL_SIZE_FLOAT": String(format: "%.1f", CGFloat(count)),
            "KERNEL_SIZE_INT": "\(count)",
        ]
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
    /// The convolution shader definition with fresh uniform values.
    public static var convolution: ShaderPass.Shader {
        ConvolutionShader().shader
    }
}
