import CoreGraphics
import ThreeCore
import ThreeMath
import ThreeTextures

/// A post-processing pass that quantizes the image into uniform pixel blocks.
///
/// ```js
/// const pixelationPass = new ShaderPass( pixelationShader );
/// composer.addPass( pixelationPass );
/// ```
///
/// ```swift
/// composer.addPass(PixelationPass(pixelSize: 4))
/// ```
@MainActor
public final class PixelationPass: ShaderPass {
    /// The size of a pixel block in pixels. Defaults to `4`.
    public var pixelSize: CGFloat {
        get { (uniforms["pixelSize"]?.value as? CGFloat) ?? 4 }
        set { uniforms["pixelSize"]?.value = max(newValue, 1) }
    }

    /// Creates a pixelation pass.
    ///
    /// - Parameter pixelSize: The size of a pixel block in pixels. Defaults to `4`.
    public init(pixelSize: CGFloat = 4) {
        super.init(
            shader: ShaderPass.Shader(
                name: "PixelationShader",
                uniforms: [
                    "tDiffuse": Uniform(Texture()),
                    "resolution": Uniform(Vector2()),
                    "pixelSize": Uniform(max(pixelSize, 1)),
                ],
                fragmentShader: """
                    uniform sampler2D tDiffuse;
                    uniform vec2 resolution;
                    uniform float pixelSize;
                    varying vec2 vUv;
                    void main() {
                        float size = max(pixelSize, 1.0);
                        vec2 blocks = resolution / size;
                        vec2 uv = (floor(vUv * blocks) + vec2(0.5)) / blocks;
                        gl_FragColor = texture2D(tDiffuse, uv);
                    }
                    """,
            )
        )
    }
}
