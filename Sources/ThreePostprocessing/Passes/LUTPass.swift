import CoreGraphics
import Foundation
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeTextures

/// Applies color grading through a 3D lookup table.
///
/// ```js
/// const lutPass = new LUTPass( { lut: lut.texture3D } );
/// composer.addPass( lutPass );
/// ```
///
/// ```swift
/// let lutPass = LUTPass(lut: lut.texture3D)
/// composer.addPass(lutPass)
/// ```
@MainActor
public final class LUTPass: ShaderPass {
    public var lut: Data3DTexture? {
        get { uniforms["lut"]?.value as? Data3DTexture }
        set {
            uniforms["lut"]?.value = newValue as Any
            if let newValue, let size = newValue.image?.size.width {
                uniforms["lutSize"]?.value = CGFloat(size)
            } else {
                uniforms["lutSize"]?.value = CGFloat(0)
            }
        }
    }

    public var intensity: CGFloat {
        get { (uniforms["intensity"]?.value as? CGFloat) ?? 1 }
        set { uniforms["intensity"]?.value = newValue }
    }

    public init(lut: Data3DTexture? = nil, intensity: CGFloat = 1) {
        super.init(
            shader: ShaderPass.Shader(
                name: "LUTShader",
                uniforms: [
                    "tDiffuse": Uniform(Texture()),
                    "lut": Uniform(Texture()),
                    "lutSize": Uniform(CGFloat(0)),
                    "intensity": Uniform(CGFloat(intensity)),
                ],
                vertexShader: LUTPass.vertexShader,
                fragmentShader: LUTPass.fragmentShader,
            )
        )
        self.lut = lut
        self.intensity = intensity
    }

    public override init(shader: ShaderPass.Shader, textureID: String = "tDiffuse") {
        super.init(shader: shader, textureID: textureID)
    }

    public required init() {
        fatalError("Use init(lut:intensity:)")
    }

    private static let vertexShader = """
        varying vec2 vUv;
        void main() {
            vUv = uv;
            gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
        }
        """

    private static let fragmentShader = """
        uniform float lutSize;
        uniform sampler3D lut;
        uniform sampler2D tDiffuse;
        uniform float intensity;
        varying vec2 vUv;
        void main() {
            vec4 val = texture2D(tDiffuse, vUv);
            float pixelWidth = 1.0 / max(lutSize, 1.0);
            float halfPixelWidth = 0.5 / max(lutSize, 1.0);
            vec3 uvw = vec3(halfPixelWidth) + val.rgb * (1.0 - pixelWidth);
            vec4 lutVal = vec4(texture(lut, uvw).rgb, val.a);
            gl_FragColor = mix(val, lutVal, intensity);
        }
        """
}
