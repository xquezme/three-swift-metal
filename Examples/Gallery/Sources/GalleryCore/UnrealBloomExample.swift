import CoreGraphics
import Foundation
import ThreeDSL
import ThreeSwift

@MainActor
enum UnrealBloomExample {
    static func make(assetRoot: URL, controls: GalleryControls) async throws -> GalleryScene {
        let camera = Object3D.perspectiveCamera(fov: 40, aspect: 16.0 / 10.0, near: 1, far: 100)
            .position(x: -5, y: 2.5, z: -3.5)
        camera.lookAt(0, 1, 0)
        let pointLight = Object3D.pointLight(color: 0xffffff, intensity: 100)
        camera.add(pointLight)
        let loader = GLTFLoader()
        let gltf = try await loader.loadAsync(assetRoot.appendingPathComponent("models/gltf/PrimaryIonDrive.glb").path)
        let scene = Scene {
            camera
            Object3D.ambientLight(color: 0xcccccc)
            gltf.scene
        }
        var mixer: AnimationMixer?
        if let clip = gltf.animations.first {
            let animationMixer = AnimationMixer(gltf.scene)
            animationMixer.clipAction(clip.optimize()).play()
            mixer = animationMixer
        }
        let composerHolder = ComposerHolder()
        return GalleryScene(
            scene: scene,
            camera: camera,
            configure: { renderer in
                renderer.toneMapping = ACESFilmicToneMapping
                let composer = try? EffectComposer(renderer: renderer)
                let bloom = UnrealBloomPass(
                    resolution: Vector2(800, 500),
                    strength: controls.bloomStrength,
                    radius: controls.bloomRadius,
                    threshold: controls.bloomThreshold,
                )
                composer?.addPass(RenderPass(scene: scene, camera: camera))
                composer?.addPass(bloom)
                composer?.addPass(OutputPass())
                composerHolder.composer = composer
                composerHolder.bloom = bloom
            },
            animate: { _, time in
                mixer?.update(CGFloat(time))
            },
            render: { renderer, scene, camera, _ in
                composerHolder.bloom?.threshold = controls.bloomThreshold
                composerHolder.bloom?.strength = controls.bloomStrength
                composerHolder.bloom?.radius = controls.bloomRadius
                renderer.toneMappingExposure = controls.exposure
                if let composer = composerHolder.composer {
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
        var bloom: UnrealBloomPass?
    }
}
