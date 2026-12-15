import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeMath
import ThreeNodes
import ThreeTextures

@MainActor
@Suite("TSLDisplayEffectNodes")
struct TSLDisplayEffectTests {
    @Test("RGB shift, dot screen, and chromatic aberration nodes build")
    func effects() throws {
        let texture = DataTexture(TypedArray.uint8([UInt8](repeating: 255, count: 4)), 1, 1)
        let input = TextureNode(texture, uvNode: uv())
        let m1 = NodeMaterial()
        m1.colorNode = rgbShift(input, float(0.01), float(0.5)).xyz
        #expect(try m1.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).textures.count >= 1)

        let color = vec4(vec3(float(0.5)), float(1))
        let m2 = NodeMaterial()
        m2.colorNode = dotScreen(color, angle: float(1.2), scale: float(2), screenSize: vec2(800, 600)).xyz
        #expect(try !m2.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).source.isEmpty)

        let m3 = NodeMaterial()
        m3.colorNode = chromaticAberration(input, strength: float(1), center: vec2(0.5, 0.5), scale: float(1.1)).xyz
        #expect(try m3.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).textures.count >= 1)

        let m4 = NodeMaterial()
        m4.colorNode = sobel(input).xyz
        #expect(try m4.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).textures.count >= 1)

        let m5 = NodeMaterial()
        m5.colorNode = transition(input, input, input, float(0.5), float(0.1), float(1)).xyz
        #expect(try m5.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).textures.count >= 1)

        let m6 = NodeMaterial()
        m6.colorNode = sharpen(input, sharpness: float(0.2), denoise: float(1)).xyz
        #expect(try m6.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).textures.count >= 1)

        let colorNode = vec4(vec3(float(0.5)), float(1))
        let m7 = NodeMaterial()
        m7.colorNode = colorBleeding(input, amount: float(0.002))
        #expect(try m7.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).textures.count >= 1)
        let m8 = NodeMaterial()
        m8.colorNode = scanlines(
            vec3(float(0.5)),
            intensity: float(0.3),
            count: float(120),
            speed: float(1),
            time: float(0.5),
        )
        #expect(try !m8.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).source.isEmpty)
        let m9 = NodeMaterial()
        m9.colorNode = vignette(vec3(float(0.5)), intensity: float(0.4), smoothness: float(0.5))
        #expect(try !m9.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).source.isEmpty)
        let m10 = NodeMaterial()
        m10.colorNode = bayerDither(vec3(float(0.5)), float(32), screenPos: uv(), screenSize: vec2(800, 600))
        #expect(try !m10.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).source.isEmpty)

        let m11 = NodeMaterial()
        m11.colorNode = film(colorNode, intensity: float(0.5), time: float(1)).xyz
        #expect(try !m11.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).source.isEmpty)
        let m12 = NodeMaterial()
        m12.colorNode = film(colorNode).xyz
        #expect(try !m12.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).source.isEmpty)

        let m13 = NodeMaterial()
        m13.colorNode =
            denoise(
                input,
                depthNode: input,
                normalNode: input,
                lumaPhi: float(5),
                depthPhi: float(5),
                normalPhi: float(5),
                radius: 3,
            ).xyz
        #expect(try m13.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).textures.count >= 1)

        let m14 = NodeMaterial()
        m14.colorNode = fxaa(input).xyz
        #expect(try m14.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).textures.count >= 1)

        let m15 = NodeMaterial()
        m15.colorNode = smaa(input).xyz
        #expect(try m15.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).textures.count >= 1)

        let m16 = NodeMaterial()
        m16.colorNode = afterImage(input, input, damp: float(0.9)).xyz
        #expect(try m16.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).textures.count >= 1)

        let m17 = NodeMaterial()
        m17.colorNode = parallaxBarrierPass(input, input).xyz
        #expect(try m17.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).textures.count >= 1)
        let m18 = NodeMaterial()
        m18.colorNode = stereoPass(input, input).xyz
        #expect(try m18.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).textures.count >= 1)

        for algorithm in AnaglyphAlgorithm.allCases {
            for mode in AnaglyphColorMode.allCases {
                let material = NodeMaterial()
                material.colorNode = anaglyphPass(input, input, algorithm: algorithm, colorMode: mode).xyz
                #expect(try material.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).textures.count >= 1)
            }
        }
        let m19 = NodeMaterial()
        m19.colorNode = dof(input, depthNode: input, focusDistance: float(0.4), bokehScale: float(2)).xyz
        #expect(try m19.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).textures.count >= 1)
        let m20 = NodeMaterial()
        m20.colorNode = godrays(input, sunPosition: vec2(0.5, 0.5), density: float(1), samples: 8).xyz
        #expect(try m20.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).textures.count >= 1)
        let m21 = NodeMaterial()
        m21.colorNode = fsr1(input, sharpness: float(0.5)).xyz
        #expect(try m21.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).textures.count >= 1)
        let m22 = NodeMaterial()
        m22.colorNode = temporalReproject(input, history: input, damp: float(0.9)).xyz
        #expect(try m22.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).textures.count >= 1)
        let m23 = NodeMaterial()
        m23.colorNode = taau(input, history: input, damp: float(0.9)).xyz
        #expect(try m23.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).textures.count >= 1)
        let m24 = NodeMaterial()
        m24.colorNode = traa(input, history: input, damp: float(0.9)).xyz
        #expect(try m24.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).textures.count >= 1)
        let m25 = NodeMaterial()
        m25.colorNode = recurrentDenoise(input, depthNode: input, normalNode: input, history: input, radius: 3).xyz
        #expect(try m25.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).textures.count >= 1)
        let m26 = NodeMaterial()
        m26.colorNode = retroPass(input, pixelSize: 4, colorLevels: float(16)).xyz
        #expect(try m26.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).textures.count >= 1)
        let m27 = NodeMaterial()
        m27.colorNode = oitPass(input, accum: input, revealage: input).xyz
        #expect(try m27.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).textures.count >= 1)
        let m28 = NodeMaterial()
        m28.colorNode = ssgi(input, depthNode: input, normalNode: input, radius: float(4), intensity: float(0.5)).xyz
        #expect(try m28.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).textures.count >= 1)
        let m29 = NodeMaterial()
        m29.colorNode = sss(input, depthNode: input, thickness: float(0.05), tint: vec3(1, 0.3, 0.1)).xyz
        #expect(try m29.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).textures.count >= 1)
    }
}
