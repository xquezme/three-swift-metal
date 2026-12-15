import CoreGraphics
import ThreeCore
import ThreeMath
import ThreeTextures

/// The FXAA shader definition for ``ShaderPass``.
///
/// Unrolls the edge search taps of the FXAA algorithm using the `resolution` uniform, which
/// stores one pixel in texture coordinates.
///
/// ```js
/// const fxaaPass = new FXAAPass();
/// composer.addPass( fxaaPass );
/// ```
///
/// ```swift
/// let fxaaPass = FXAAPass()
/// composer.addPass(fxaaPass)
/// ```
@MainActor
public struct FXAAShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms: `tDiffuse` and `resolution`.
    public var uniforms: [String: Uniform]

    /// The vertex shader source.
    public var vertexShader: String

    /// The fragment shader source.
    public var fragmentShader: String

    /// The default fragment shader that applies FXAA.
    public static let defaultFragmentShader = """
        uniform sampler2D tDiffuse;
        uniform vec2 resolution;
        varying vec2 vUv;
        void main() {
            vec4 result = texture2D(tDiffuse, vUv);
            vec3 weights = vec3(0.3, 0.59, 0.11);
            float m = dot(result.rgb, weights);
            float n = dot(texture2D(tDiffuse, vUv + resolution * vec2(0.0, 1.0)).rgb, weights);
            float e = dot(texture2D(tDiffuse, vUv + resolution * vec2(1.0, 0.0)).rgb, weights);
            float s = dot(texture2D(tDiffuse, vUv + resolution * vec2(0.0, -1.0)).rgb, weights);
            float w = dot(texture2D(tDiffuse, vUv + resolution * vec2(-1.0, 0.0)).rgb, weights);
            float ne = dot(texture2D(tDiffuse, vUv + resolution * vec2(1.0, 1.0)).rgb, weights);
            float nw = dot(texture2D(tDiffuse, vUv + resolution * vec2(-1.0, 1.0)).rgb, weights);
            float se = dot(texture2D(tDiffuse, vUv + resolution * vec2(1.0, -1.0)).rgb, weights);
            float sw = dot(texture2D(tDiffuse, vUv + resolution * vec2(-1.0, -1.0)).rgb, weights);
            float highest = max(max(max(max(n, e), s), w), m);
            float lowest = min(min(min(min(n, e), s), w), m);
            float contrast = highest - lowest;
            float threshold = max(0.0312, 0.063 * highest);
            if (contrast >= threshold) {
                float blend = 2.0 * (n + e + s + w);
                blend = blend + ne + nw + se + sw;
                blend = blend * (1.0 / 12.0);
                blend = abs(blend - m);
                blend = clamp(blend / contrast, 0.0, 1.0);
                float pixelBlend = smoothstep(0.0, 1.0, blend);
                pixelBlend = pixelBlend * pixelBlend;
                float horizontal = abs(n + s - 2.0 * m) * 2.0
                    + abs(ne + se - 2.0 * e)
                    + abs(nw + sw - 2.0 * w);
                float vertical = abs(e + w - 2.0 * m) * 2.0
                    + abs(ne + nw - 2.0 * n)
                    + abs(se + sw - 2.0 * s);
                bool isHorizontal = horizontal >= vertical;
                float pLuminance;
                float nLuminance;
                if (isHorizontal) {
                    pLuminance = n;
                    nLuminance = s;
                } else {
                    pLuminance = e;
                    nLuminance = w;
                }
                float pGradient = abs(pLuminance - m);
                float nGradient = abs(nLuminance - m);
                float pixelStep;
                if (isHorizontal) {
                    pixelStep = resolution.y;
                } else {
                    pixelStep = resolution.x;
                }
                float oppositeLuminance;
                float gradient;
                if (pGradient < nGradient) {
                    pixelStep = -pixelStep;
                    oppositeLuminance = nLuminance;
                    gradient = nGradient;
                } else {
                    oppositeLuminance = pLuminance;
                    gradient = pGradient;
                }
                vec2 uvEdge = vUv;
                vec2 edgeStep;
                if (isHorizontal) {
                    uvEdge = vec2(uvEdge.x, uvEdge.y + pixelStep * 0.5);
                    edgeStep = vec2(resolution.x, 0.0);
                } else {
                    uvEdge = vec2(uvEdge.x + pixelStep * 0.5, uvEdge.y);
                    edgeStep = vec2(0.0, resolution.y);
                }
                float edgeLuminance = (m + oppositeLuminance) * 0.5;
                float gradientThreshold = gradient * 0.25;
                vec2 puv = uvEdge + edgeStep * 1.0;
                float pLuminanceDelta = dot(texture2D(tDiffuse, puv).rgb, weights) - edgeLuminance;
                bool pAtEnd = abs(pLuminanceDelta) >= gradientThreshold;
                if (!pAtEnd) {
                    puv = puv + edgeStep * 1.5;
                    pLuminanceDelta = dot(texture2D(tDiffuse, puv).rgb, weights) - edgeLuminance;
                    pAtEnd = abs(pLuminanceDelta) >= gradientThreshold;
                }
                if (!pAtEnd) {
                    puv = puv + edgeStep * 2.0;
                    pLuminanceDelta = dot(texture2D(tDiffuse, puv).rgb, weights) - edgeLuminance;
                    pAtEnd = abs(pLuminanceDelta) >= gradientThreshold;
                }
                if (!pAtEnd) {
                    puv = puv + edgeStep * 2.0;
                    pLuminanceDelta = dot(texture2D(tDiffuse, puv).rgb, weights) - edgeLuminance;
                    pAtEnd = abs(pLuminanceDelta) >= gradientThreshold;
                }
                if (!pAtEnd) {
                    puv = puv + edgeStep * 2.0;
                    pLuminanceDelta = dot(texture2D(tDiffuse, puv).rgb, weights) - edgeLuminance;
                    pAtEnd = abs(pLuminanceDelta) >= gradientThreshold;
                }
                if (!pAtEnd) {
                    puv = puv + edgeStep * 4.0;
                    pLuminanceDelta = dot(texture2D(tDiffuse, puv).rgb, weights) - edgeLuminance;
                    pAtEnd = abs(pLuminanceDelta) >= gradientThreshold;
                }
                if (!pAtEnd) {
                    puv = puv + edgeStep * 8.0;
                }
                vec2 nuv = uvEdge - edgeStep * 1.0;
                float nLuminanceDelta = dot(texture2D(tDiffuse, nuv).rgb, weights) - edgeLuminance;
                bool nAtEnd = abs(nLuminanceDelta) >= gradientThreshold;
                if (!nAtEnd) {
                    nuv = nuv - edgeStep * 1.5;
                    nLuminanceDelta = dot(texture2D(tDiffuse, nuv).rgb, weights) - edgeLuminance;
                    nAtEnd = abs(nLuminanceDelta) >= gradientThreshold;
                }
                if (!nAtEnd) {
                    nuv = nuv - edgeStep * 2.0;
                    nLuminanceDelta = dot(texture2D(tDiffuse, nuv).rgb, weights) - edgeLuminance;
                    nAtEnd = abs(nLuminanceDelta) >= gradientThreshold;
                }
                if (!nAtEnd) {
                    nuv = nuv - edgeStep * 2.0;
                    nLuminanceDelta = dot(texture2D(tDiffuse, nuv).rgb, weights) - edgeLuminance;
                    nAtEnd = abs(nLuminanceDelta) >= gradientThreshold;
                }
                if (!nAtEnd) {
                    nuv = nuv - edgeStep * 2.0;
                    nLuminanceDelta = dot(texture2D(tDiffuse, nuv).rgb, weights) - edgeLuminance;
                    nAtEnd = abs(nLuminanceDelta) >= gradientThreshold;
                }
                if (!nAtEnd) {
                    nuv = nuv - edgeStep * 4.0;
                    nLuminanceDelta = dot(texture2D(tDiffuse, nuv).rgb, weights) - edgeLuminance;
                    nAtEnd = abs(nLuminanceDelta) >= gradientThreshold;
                }
                if (!nAtEnd) {
                    nuv = nuv - edgeStep * 8.0;
                }
                float pDistance;
                float nDistance;
                if (isHorizontal) {
                    pDistance = puv.x - vUv.x;
                    nDistance = vUv.x - nuv.x;
                } else {
                    pDistance = puv.y - vUv.y;
                    nDistance = vUv.y - nuv.y;
                }
                float shortestDistance;
                bool deltaSign;
                if (pDistance <= nDistance) {
                    shortestDistance = pDistance;
                    deltaSign = pLuminanceDelta >= 0.0;
                } else {
                    shortestDistance = nDistance;
                    deltaSign = nLuminanceDelta >= 0.0;
                }
                float edgeBlend = 0.0;
                bool centerSign = (m - edgeLuminance) >= 0.0;
                if (deltaSign != centerSign) {
                    edgeBlend = 0.5 - shortestDistance / (pDistance + nDistance);
                }
                float finalBlend = max(pixelBlend, edgeBlend);
                vec2 finalUv = vUv;
                if (isHorizontal) {
                    finalUv = vec2(finalUv.x, finalUv.y + pixelStep * finalBlend);
                } else {
                    finalUv = vec2(finalUv.x + pixelStep * finalBlend, finalUv.y);
                }
                result = texture2D(tDiffuse, finalUv);
            }
            gl_FragColor = result;
        }
        """

    /// Creates the FXAA shader definition.
    ///
    /// - Parameters:
    ///   - name: The shader name. Defaults to `"FXAAShader"`.
    ///   - uniforms: Uniform values for the shader.
    ///   - vertexShader: The vertex shader source.
    ///   - fragmentShader: The fragment shader source.
    public init(
        name: String = "FXAAShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = CopyShader.defaultVertexShader,
        fragmentShader: String = FXAAShader.defaultFragmentShader,
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "tDiffuse": Uniform(Texture()),
                "resolution": Uniform(Vector2(1.0 / 1024.0, 1.0 / 512.0)),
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

/// A post-processing pass that applies FXAA antialiasing.
///
/// ```js
/// const fxaaPass = new FXAAPass();
/// composer.addPass( fxaaPass );
/// ```
///
/// ```swift
/// let fxaaPass = FXAAPass()
/// composer.addPass(fxaaPass)
/// ```
@MainActor
public final class FXAAPass: ShaderPass {
    /// Creates an FXAA pass.
    public init() {
        super.init(shader: .fxaa)
    }

    /// Sets the reciprocal resolution uniform from the buffer size.
    ///
    /// - Parameters:
    ///   - width: The effective width in pixels.
    ///   - height: The effective height in pixels.
    public override func setSize(width: Int, height: Int) {
        guard let uniform = material.uniforms["resolution"],
            var resolution = uniform.value as? Vector2
        else { return }
        resolution.set(1.0 / CGFloat(max(width, 1)), 1.0 / CGFloat(max(height, 1)))
        uniform.value = resolution
    }
}

extension ShaderPass.Shader {
    /// The FXAA shader definition with fresh uniform values.
    public static var fxaa: ShaderPass.Shader {
        FXAAShader().shader
    }
}
