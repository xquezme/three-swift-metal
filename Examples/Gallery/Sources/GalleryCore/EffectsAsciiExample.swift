import CoreGraphics
import Foundation
import ThreeDSL
import ThreeSwift

@MainActor
enum EffectsAsciiExample {
    static func make(assetRoot: URL) async throws -> GalleryScene {
        let camera = Object3D.perspectiveCamera(fov: 70, aspect: 16.0 / 10.0, near: 1, far: 1000)
            .position(x: 0, y: 150, z: 500)
        camera.lookAt(0, 0, 0)
        let sphere = Mesh(geometry: .sphere(radius: 200, widthSegments: 20, heightSegments: 10)) {
            .phong(parameters: .init(flatShading: true))
        }
        let scene = Scene {
            Object3D.pointLight(color: 0xffffff, intensity: 3, distance: 0, decay: 0)
                .position(x: 500, y: 500, z: 500)
            Object3D.pointLight(color: 0xffffff, intensity: 1, distance: 0, decay: 0)
                .position(x: -500, y: -500, z: -500)
            sphere
            Mesh(geometry: .plane(width: 400, height: 400)) {
                .basic(color: 0xe0e0e0)
            }
            .position(x: 0, y: -200, z: 0)
            .rotation(x: -CGFloat.pi / 2, y: 0, z: 0)
        }
        .background(Color(0, 0, 0))
        let holder = ComposerHolder()
        let atlas = makeAsciiAtlas()
        let shader = ShaderPass.Shader(
            name: "AsciiShader",
            uniforms: ["tDiffuse": Uniform(Texture()), "tAscii": Uniform(atlas)],
            fragmentShader: asciiFragmentShader,
        )
        return GalleryScene(
            scene: scene,
            camera: camera,
            configure: { renderer in
                let composer = try? EffectComposer(renderer: renderer)
                let bloomPass = ShaderPass(shader: shader)
                composer?.addPass(RenderPass(scene: scene, camera: camera))
                composer?.addPass(bloomPass)
                composer?.addPass(OutputPass())
                holder.composer = composer
            },
            animate: { _, time in
                let t = CGFloat(time) * 1000
                sphere.position.y = abs(sin(t * 0.002)) * 150
                sphere.rotation.x = t * 0.0003
                sphere.rotation.z = t * 0.0002
            },
            render: { renderer, scene, camera, _ in
                if let composer = holder.composer {
                    composer.render()
                } else {
                    renderer.render(scene, camera)
                }
            },
        )
    }

    @MainActor
    final class ComposerHolder {
        var composer: EffectComposer?
    }

    static func makeAsciiAtlas() -> Texture {
        let chars = " .:-+*=%@#"
        let glyphs: [[String]] = [
            ["00000", "00000", "00000", "00000", "00000", "00000", "00000"],
            ["00000", "00100", "00100", "00100", "00000", "00100", "00000"],
            ["00000", "00100", "00100", "00100", "00000", "00100", "00000"],
            ["00000", "01010", "01010", "00000", "01010", "01010", "00000"],
            ["00000", "00100", "01110", "00100", "01110", "00100", "00000"],
            ["00000", "01010", "00100", "00100", "00100", "01010", "00000"],
            ["00000", "01100", "10010", "00100", "01000", "10010", "01100"],
            ["00000", "01010", "10101", "10101", "10101", "01010", "00000"],
            ["00000", "01110", "10001", "10001", "10001", "01110", "00000"],
            ["00000", "01110", "11111", "11111", "11111", "01110", "00000"],
        ]
        let canvas = CGContextCanvas(width: chars.count * 6, height: 8)
        canvas.withContext { context in
            context.setFillColor(CGColor(red: 0, green: 0, blue: 0, alpha: 1))
            context.fill(CGRect(x: 0, y: 0, width: chars.count * 6, height: 8))
            context.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
            for (index, rows) in glyphs.enumerated() {
                for (row, bits) in rows.enumerated() {
                    for (column, bit) in bits.enumerated() where bit == "1" {
                        context.fill(CGRect(x: index * 6 + column, y: 7 - row, width: 1, height: 1))
                    }
                }
            }
        }
        let texture = CanvasTexture(canvas)
        texture.magFilter = NearestFilter
        texture.minFilter = NearestFilter
        texture.generateMipmaps = false
        texture.colorSpace = SRGBColorSpace
        return texture
    }

    static let asciiFragmentShader = """
        uniform sampler2D tDiffuse;
        uniform sampler2D tAscii;
        varying vec2 vUv;
        void main() {
            vec2 cells = vec2(120.0, 48.0);
            vec2 cell = floor(vUv * cells);
            vec2 f = fract(vUv * cells);
            vec3 c = texture2D(tDiffuse, (cell + 0.5) / cells).rgb;
            float lum = dot(c, vec3(0.299, 0.587, 0.114));
            float gi = floor(clamp(lum, 0.0, 0.999) * 10.0);
            vec2 auv = vec2((gi + clamp(floor(f.x * 5.0) / 5.0, 0.0, 0.99)) / 10.0, 1.0 - clamp(floor(f.y * 7.0) / 7.0, 0.0, 0.99));
            float ink = texture2D(tAscii, auv).r;
            gl_FragColor = vec4(vec3(ink), 1.0);
        }
        """
}
